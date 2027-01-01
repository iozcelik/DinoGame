extends RefCounted

const Book = preload("res://game/catalog.gd")
const Atlas = preload("res://game/atlas.gd")
const Wilds = preload("res://game/wilds.gd")
const STEPS := [
	["flowers", "tracks", "watch", "escort", "pals", "fly", "fossils", "gem"],
	["stones", "tracks", "watch", "escort", "bridge", "rainbow", "gem"],
	["shells", "tracks", "watch", "escort", "shoal", "pearl", "gem"],
	["lights", "tracks", "watch", "escort", "shrooms", "listen", "gem"],
	["party", "tracks", "watch", "escort", "invite", "river", "tree"]
]
const PUZZLES := ["rainbow", "pearl", "listen", "fossils", "river"]
const FOLLOW := ["pals", "shoal", "invite"]
const ORDERED := ["bridge", "fly", "lights", "trial", "tracks", "watch", "escort"]
const TRIALS := ["Yapraklara uzan", "Rüzgârda süzül", "Dibe dal", "Kokuyla iz bul", "Kütükleri it", "Akıntıyı aş"]
const PROMPTS := [
	"Yüksek dal düğmesine dokun",
	"Yükselmek için Süzül düğmesine dokun",
	"Usta dalış düğmesine dokun",
	"Koku izi düğmesine dokun",
	"Güçlü itiş düğmesine dokun",
	"Kuyruk gücü düğmesine dokun",
]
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
	"party": ["Renkli tüyleri bul", "air"],
	"invite": ["Herkesi davet et", "land"],
	"tree": ["Altın kristali al", "gem"],
	"roam": ["Keşif çantası", "bag"],
	"tracks": ["İzleri takip et", "track"],
	"watch": ["Canlıları gözle", "binoculars"],
	"escort": ["Yavruya yol göster", "family"]
}
const TRAIL := [Vector2(67, 26), Vector2(79, 6), Vector2(59, -26), Vector2(35, -40), Vector2(12, -48)]
const FIREFLIES := [
	Vector2(1, 21),
	Vector2(18, 17),
	Vector2(31, 4),
	Vector2(47, -17),
	Vector2(68, -36),
	Vector2(46, -45),
	Vector2(12, -47)
]
const BRIDGE := [Vector2(-8, 9), Vector2(-8, 6), Vector2(-8, 3), Vector2(-8, 0), Vector2(-8, -3), Vector2(-8, -6)]
const STAGE := Atlas.STAGE
const SPAWN := Atlas.SPAWN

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
var itinerary := []
var stations := []


func _init(data, resume_campaign := true):
	profile = data
	zone = profile.island
	habitat = profile.mode()
	level = profile.difficulty
	guided = level == 0
	expert = level == 2
	# An unfinished story (even a just-completed step) must be read and
	# advanced only when that story is opened. Outings have their own records.
	var record: Dictionary = profile.checkpoints.get(zone, {}) if resume_campaign else {}
	expedition_seed = record.get("seed", randi_range(1, 10000000))
	phase = clampi(record.get("phase", 0), 0, STEPS[zone].size() - 1)
	# Use step names to keep checkpoints stable when a puzzle is added.
	if record.has("step") and record.step in STEPS[zone]:
		phase = STEPS[zone].find(record.step)
	# Coordinates in v0.2 belonged to a much smaller island. Keep objective
	# indices and puzzle state, but do not load a player inside a new cliff.
	at = record.get("at", SPAWN) if record.get("layout", 0) == 3 else SPAWN
	if not at.is_finite():
		at = SPAWN
	yaw = record.get("yaw", 0.0)
	if not is_finite(yaw):
		yaw = 0
	if Wilds.valid(record.get("itinerary")):
		itinerary = record.itinerary.duplicate()
	if record.get("puzzle") is Dictionary:
		puzzle = record.puzzle.duplicate(true)
	_setup()
	# Pre-atlas saves shuffled these clues differently. Keep their exact
	# collected IDs as the sequence prefix, then finish the new circuit.
	for id in record.get("found", []):
		if not (id is int) or not visible_goal(id):
			continue
		if searching():
			sequence.erase(id)
			sequence.insert(found.size(), id)
		if available(id):
			found.append(id)
	if complete_step():
		advance()


func _shuffle(items: Array, rng: RandomNumberGenerator):
	for i in range(items.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var value = items[j]
		items[j] = items[i]
		items[i] = value


# Measure the ordinary story legs once, using the actual seed, clues and
# difficulty. A fast glider has room for more passes than a slow sauropod.
# The resulting list, not play time, is saved. Stopping or taking a detour
# never changes the route, and switching species keeps all completed stops.
func _plan():
	var sketch = get_script().new(profile, false)
	sketch.expedition_seed = expedition_seed
	var p := SPAWN
	var rejoin := Vector2.INF
	var core := 0.
	for i in STEPS[zone].size():
		var key: String = STEPS[zone][i]
		if key in Wilds.CHAPTERS or key in PUZZLES:
			continue
		sketch.phase = i
		sketch.found.clear()
		sketch._setup()
		for j in sketch.count:
			var id: int = sketch.nearest(p)
			var q: Vector2 = sketch.points[id]
			if i > 0 and not rejoin.is_finite():
				rejoin = q
			else:
				core += p.distance_to(q)
			sketch.take(id)
			p = q
	# Leave room for small turns, height changes and animal observations.
	# Timings are calibrated with movement simulations, never a countdown.
	var distance: float = Book.TRAVEL_SPEED[profile.friend] * [273., 275., 281.][level]
	var direction := 1 if (expedition_seed + zone) % 2 == 0 else -1
	itinerary = Wilds.plan(zone, at, rejoin, distance - core, direction)


func passed(key: String) -> bool:
	var index: int = STEPS[zone].find(key)
	return index >= 0 and phase > index


func on_trail() -> bool:
	return step in Wilds.CHAPTERS


func meeting(id: int) -> bool:
	return step == "watch" or (step == "escort" and id == count - 1)


func family(id: int) -> int:
	return stations[id] / 2


func family_species(id: int) -> int:
	return Wilds.species(zone, habitat == Book.Habitat.SEA, family(id))


func _setup():
	step = STEPS[zone][phase]
	var rng := RandomNumberGenerator.new()
	# Preserve the positions and order of pre-existing story objectives.
	var old_index := phase - Wilds.CHAPTERS.size() if phase > Wilds.CHAPTERS.size() else phase
	rng.seed = expedition_seed * 673 + zone * 31 + old_index * 7
	stations = []
	match step:
		"tracks", "watch", "escort":
			if itinerary.is_empty():
				_plan()
			stations = Wilds.segment(itinerary, step)
			points = []
			for id in stations:
				points.append(Wilds.point(zone, id))
		"flowers", "stones", "shells", "party", "shrooms":
			var amount: int = {"flowers": 5, "stones": 4, "shells": 5, "party": 5, "shrooms": 4}[step]
			var map: Array = Atlas.SITES[zone]
			points = (
				[
					Vector2(-3.4, 21),
					Vector2(24, 33),
					map[2][0] + Vector2(0, 3),
					map[0][0] + Vector2(3, 4),
					map[4][0] + Vector2(3, 2),
					map[1][0] + Vector2(-2, 3),
					map[5][0] + Vector2(2, 3)
				]
				. slice(0, amount + level)
			)
		"pals", "shoal", "invite":
			var map: Array = Atlas.SITES[zone]
			points = ([map[3][0] + Vector2(3, 3), Vector2(-48, 41), Vector2(19, -22), Vector2(53, 21)].slice(
				0, 4 if step == "invite" or expert else 3
			))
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
		if (
			guided
			and not on_trail()
			and step not in ["bridge", "gem", "tree"]
			and (i > 0 or step in FOLLOW or step == "fly")
		):
			# Shorter walks for little explorers. Free exploration still spans the whole island.
			p = SPAWN.lerp(p, .53)
		points[i] = Atlas.limit(p)
	count = points.size()
	sequence = range(count)
	signs = range(SIGNS.size())
	_shuffle(signs, rng)
	if searching():
		_shuffle(sequence, rng)
		if phase == 0 and expert:
			# Avoid repeated full crossings in the same search. Keep the
			# shuffled clues and the more demanding heights on this tier.
			for attempt in 14:
				var p := SPAWN
				var length := 0.
				for id in sequence:
					length += p.distance_to(points[id])
					p = points[id]
				if length <= 476.:
					break
				_shuffle(sequence, rng)
		# Put the first sample within sight for a child's first expedition.
		if phase == 0 and not expert:
			# Follow a circuit on the large islands instead of criss-crossing them.
			var circuit := [0, 1, 2, 5, 3, 4] if count == 6 else [0, 1, 2, 3, 4]
			if rng.randi() % 2:
				circuit.reverse()
				circuit.erase(0)
				circuit.push_front(0)
			sequence = circuit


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
	if id < 0 or guided or meeting(id) or step in ["gem", "tree", "roam", "trial"]:
		return false
	if step == "tracks" and habitat == Book.Habitat.LAND:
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
	if guided or meeting(id):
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
	if step == "trial":
		profile.trial_save(zone, found.size())
		return
	if step == "roam":
		return
	profile.checkpoints[zone] = {
		"layout": 3,
		"phase": phase,
		"step": step,
		"at": at,
		"found": found.duplicate(),
		"seed": expedition_seed,
		"itinerary": itinerary.duplicate(),
		"yaw": yaw,
		"puzzle": puzzle.duplicate(true)
	}
	profile.save()


# A species outing is optional. Its three milestones live outside the
# story checkpoint, including during a replay of an earned badge.
func trial():
	step = "trial"
	phase = 0
	found.clear()
	puzzle.clear()
	var stops: Array = Atlas.SITES[zone]
	points = [
		Vector2(-3., 19.), stops[0][0] + Vector2(-1., 4.), stops[1 + (profile.friend + zone) % 5][0] + Vector2(0, 2.8)
	]
	count = 3
	sequence = [0, 1, 2]
	var progress: int = profile.trial_progress(zone)
	if progress < 3:
		found = range(progress)


func roam():
	step = "roam"
	points = []
	sequence = []
	count = 0
	found.clear()


const AERIAL := {
	"tracks": ["Tüyleri takip et", "air"],
	"flowers": ["Tohumları bul", "leaf"],
	"stones": ["Tüyleri topla", "air"],
	"bridge": ["Rüzgârı izle", "air"],
	"shells": ["Bulutları say", "air"],
	"shrooms": ["Güveleri bul", "twinkle"]
}
const MARINE := {
	"tracks": ["Köpükleri takip et", "sea"],
	"flowers": ["Mercanları bul", "sea"],
	"fly": ["Vatozu izle", "sea"],
	"lights": ["Denizanalarını izle", "twinkle"],
	"shrooms": ["Süngerleri bul", "sea"],
	"party": ["Köpükleri topla", "sea"]
}


func task_info() -> Array:
	if step == "trial":
		return [TRIALS[Book.FRIENDS[profile.friend].style], Book.FRIENDS[profile.friend].icon]
	if habitat == Book.Habitat.AIR and AERIAL.has(step):
		return AERIAL[step]
	if habitat == Book.Habitat.SEA and MARINE.has(step):
		return MARINE[step]
	return TASKS[step]


func task_voice() -> String:
	if step == "trial":
		return "trial%d" % Book.FRIENDS[profile.friend].style
	if habitat == Book.Habitat.AIR and AERIAL.has(step):
		return "air_" + step
	if habitat == Book.Habitat.SEA and MARINE.has(step):
		return "sea_" + step
	return step
