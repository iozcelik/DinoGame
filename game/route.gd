extends RefCounted

const Book = preload("res://game/catalog.gd")
const STEPS := [
	["flowers", "pals", "fly", "fossils", "gem"],
	["stones", "bridge", "rainbow", "gem"],
	["shells", "shoal", "pearl", "gem"],
	["lights", "shrooms", "listen", "gem"],
	["party", "invite", "river", "tree"]
]
const PUZZLES := ["rainbow", "pearl", "listen", "fossils", "river"]
const FOLLOW := ["pals", "shoal", "invite"]
const ORDERED := ["bridge", "fly", "lights"]
const TASKS := {
	"flowers": ["Çiçekleri aç", "flower"],
	"pals": ["Arkadaşlarını bul", "land"],
	"fly": ["Kelebeği izle", "air"],
	"gem": ["Kristali al", "gem"],
	"stones": ["Taşları topla", "gem"],
	"bridge": ["Köprüyü tamamla", "star"],
	"shells": ["Kabukları say", "sea"],
	"shoal": ["Arkadaşlarını bul", "star"],
	"lights": ["Ateş böceklerini izle", "twinkle"],
	"shrooms": ["Mantarları bul", "music"],
	"party": ["Balonları topla", "star"],
	"invite": ["Herkesi davet et", "land"],
	"tree": ["Altın kristali al", "gem"],
	"roam": ["Serbest keşif", "star"]
}
const SCATTER := [
	Vector2(-3, 6),
	Vector2(6, 4),
	Vector2(12, -5),
	Vector2(-2, -10),
	Vector2(-13, -3),
	Vector2(-13, 9),
	Vector2(7, -12),
	Vector2(17, 2)
]
const PALS := [Vector2(-12, 7), Vector2(10, 6), Vector2(0, -7), Vector2(-16, -4)]
const TRAIL := [Vector2(5, 2), Vector2(13, 6), Vector2(14, -3), Vector2(7, -10), Vector2(-5, -10)]
const FIREFLIES := [
	Vector2(2, 6), Vector2(9, 1), Vector2(6, -7), Vector2(-4, -12), Vector2(-13, -6), Vector2(-15, 3), Vector2(-7, 9)
]
const BRIDGE := [Vector2(-8, 9), Vector2(-8, 6), Vector2(-8, 3), Vector2(-8, 0), Vector2(-8, -3), Vector2(-8, -6)]
const STAGE := Vector2(0, -13.5)
const SPAWN := Vector2(0, 11.4)

# The same icons appear in the notebook clue and above each specimen.
const SIGNS := ["leaf", "land", "air", "sun", "sea", "flower", "gem", "music"]
const SEARCH := ["flowers", "stones", "shells", "shrooms", "party", "pals", "shoal", "invite"]
const COLORS := ["ffd261", "91df96", "87d9ff", "ffa879", "83ebe0", "ff9cac", "c8b2ff", "f8fb95"]
var profile
var zone: int
var habitat: int
var phase := 0
var found := []
var count := 0
var step := ""
var points := []
var at := SPAWN
var guided := false
var expert := false
var puzzle := {}
var expedition_seed: int
var sequence := []
var signs := []
var level: int
var yaw := 0.0


func _init(data):
	profile = data
	zone = profile.island
	habitat = profile.mode()
	level = profile.difficulty
	guided = level == 0
	expert = level == 2
	var record: Dictionary = profile.checkpoints.get(zone, {})
	expedition_seed = record.get("seed", randi_range(1, 10000000))
	phase = clampi(record.get("phase", 0), 0, STEPS[zone].size() - 1)
	# Use step names to keep checkpoints stable when a puzzle is added.
	if record.has("step") and record.step in STEPS[zone]:
		phase = STEPS[zone].find(record.step)
	at = record.get("at", SPAWN)
	if not at.is_finite():
		at = SPAWN
	yaw = record.get("yaw", 0.0)
	if not is_finite(yaw):
		yaw = 0
	if record.get("puzzle") is Dictionary:
		puzzle = record.puzzle.duplicate(true)
	_setup()
	for id in record.get("found", []):
		if id is int and available(id):
			found.append(id)
	if complete_step():
		advance()


func _shuffle(items: Array, rng: RandomNumberGenerator):
	for i in range(items.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var value = items[j]
		items[j] = items[i]
		items[i] = value


func _setup():
	step = STEPS[zone][phase]
	var rng := RandomNumberGenerator.new()
	rng.seed = expedition_seed * 673 + zone * 31 + phase * 7
	match step:
		"flowers", "stones", "shells", "party", "shrooms":
			var amount: int = {"flowers": 5, "stones": 4, "shells": 5, "party": 5, "shrooms": 4}[step]
			points = SCATTER.slice(0, amount + level)
		"pals", "shoal", "invite":
			points = PALS.slice(0, 4 if step == "invite" or expert else 3)
		"fly":
			points = TRAIL.duplicate()
		"lights":
			points = FIREFLIES.duplicate()
		"bridge":
			points = BRIDGE.duplicate()
		"gem", "tree":
			points = [STAGE]
		_:
			points = []
	for i in points.size():
		var p: Vector2 = points[i]
		if step in SEARCH and not guided:
			var spread := 1.8 if expert else 1.12
			p += Vector2(rng.randf_range(-spread, spread), rng.randf_range(-spread, spread))
			# Keep collection points on the banks. The crossing opens later.
			if zone == Book.Island.MOUNTAINS and absf(p.x + 8.0) < 4.4 and absf(p.y - 1.5) < 7.3:
				p.x = -12.6 if p.x < -8 else -3.4
		points[i] = position_for(p)
	count = points.size()
	sequence = range(count)
	signs = range(SIGNS.size())
	_shuffle(signs, rng)
	if searching():
		_shuffle(sequence, rng)
		# Put the first sample within sight for a child's first expedition.
		if zone == 0 and phase == 0 and not expert:
			sequence.erase(0)
			sequence.push_front(0)


func position_for(p: Vector2) -> Vector2:
	if habitat == Book.Habitat.AIR:
		return Vector2(-p.x, p.y)
	if habitat == Book.Habitat.SEA and p != STAGE:
		return p * Vector2(1.09, 0.85)
	return p


func searching() -> bool:
	return not guided and step in SEARCH


func sign_for(id: int) -> String:
	return SIGNS[signs[id]]


func sign_color(id: int) -> Color:
	return Color(COLORS[signs[id]])


func target() -> int:
	if count == 0 or found.size() >= count:
		return -1
	return sequence[found.size()]


# Draw every open sample, including lookalikes. Only the pictured sample counts.
func visible_goal(id: int) -> bool:
	return id >= 0 and id < count and id not in found and (step not in ORDERED or id == target())


func available(id: int) -> bool:
	return visible_goal(id) and (not searching() or id == target())


func nearest(from: Vector2) -> int:
	var chosen := -1
	var distance := INF
	for i in count:
		if available(i):
			var d := from.distance_squared_to(points[i])
			if d < distance:
				distance = d
				chosen = i
	return chosen


# Clearance is measured from the terrain for runners, from glide level for
# flyers and from the surface for swimmers. The signs are independent of tint.
func elevated(id: int) -> bool:
	if id < 0 or guided or step in ["gem", "tree", "roam"]:
		return false
	if step == "bridge":
		return habitat == Book.Habitat.AIR and (id == 1 or id == 4)
	if habitat == Book.Habitat.SEA and step in ["flowers", "stones", "shrooms", "shells"]:
		return true
	var order := sequence.find(id)
	if phase == 0 and zone == 0 and order == 0 and not expert:
		return false
	if step in FOLLOW and habitat == Book.Habitat.LAND:
		return false
	return order % 3 != 1 if expert else order % 2 == 1


func correct_height(id: int, lift: float) -> bool:
	if guided:
		return true
	if elevated(id):
		match habitat:
			Book.Habitat.LAND:
				return lift > (0.81 if expert else 0.49)
			Book.Habitat.AIR:
				return lift > (2.28 if expert else 1.73)
			Book.Habitat.SEA:
				return lift < (-1.11 if expert else -0.83)
	if habitat == Book.Habitat.LAND:
		return true
	return absf(lift) < (0.62 if expert else 0.93)


func reach() -> float:
	return [1.68, 1.34, 1.09][level]


func take(id: int) -> bool:
	if not available(id):
		return false
	found.append(id)
	return true


func complete_step() -> bool:
	return count > 0 and found.size() == count


func advance():
	found.clear()
	puzzle.clear()
	phase += 1
	if phase < STEPS[zone].size():
		_setup()
		save()
	else:
		roam()
		profile.checkpoints.erase(zone)
		profile.save()


func save():
	if step == "roam":
		return
	profile.checkpoints[zone] = {
		"phase": phase,
		"step": step,
		"at": at,
		"found": found.duplicate(),
		"seed": expedition_seed,
		"yaw": yaw,
		"puzzle": puzzle.duplicate(true)
	}
	profile.save()


func roam():
	step = "roam"
	points = []
	sequence = []
	count = 0
	found.clear()


const AERIAL := {
	"flowers": ["Tohumları bul", "leaf"],
	"stones": ["Tüyleri topla", "air"],
	"bridge": ["Rüzgârı izle", "air"],
	"shells": ["Bulutları say", "air"],
	"shrooms": ["Güveleri bul", "twinkle"]
}
const MARINE := {
	"flowers": ["Mercanları bul", "sea"],
	"fly": ["Vatozu izle", "sea"],
	"lights": ["Denizanalarını izle", "twinkle"],
	"shrooms": ["Süngerleri bul", "sea"],
	"party": ["Köpükleri topla", "sea"]
}


func task_info() -> Array:
	if habitat == Book.Habitat.AIR and AERIAL.has(step):
		return AERIAL[step]
	if habitat == Book.Habitat.SEA and MARINE.has(step):
		return MARINE[step]
	return TASKS[step]


func task_voice() -> String:
	if habitat == Book.Habitat.AIR and AERIAL.has(step):
		return "air_" + step
	if habitat == Book.Habitat.SEA and MARINE.has(step):
		return "sea_" + step
	return step
