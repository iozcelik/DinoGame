extends RefCounted

# One life per species. The expedition, three pins and the little field
# journal never grow with the number of kilometres the player explores.
const Book = preload("res://game/catalog.gd")
const STAGES := ["Yavru", "Genç", "Yetişkin"]
const SIZES := [.61, .82, 1.08]
const GOALS := [300, 1500]
const FINDS := [1, 3]
const PINS := 3
const STAMPS := 6
const LETTERS := "ABCÇDEFGĞHIİJKLMNOÖPRSŞTUÜVYZ"
const NAMES := ["Çınar", "Derin", "İnci", "Efe", "Yağmur", "Çakıl", "Toprak", "Güneş",
	"Kıvılcım", "Rüzgâr", "Poyraz", "Ada", "Deniz", "Şimşek", "Bulut", "Yıldız"]
const HOME := {"cell": Vector2i.ZERO, "at": Vector2.ZERO, "yaw": 0.}
const LIMIT := 2000000000
var nickname := ""
var stage := 0
var meters := 0.
var cared := 0
var stamps := 0
var position := HOME.duplicate()
var pins := [{}, {}, {}]
var needs := Vector3(.71, .68, .74)
var time := 0.
var daylight := 0
var weather := 0
var seen := 0
var tours := 0
var quest := {}
var spring := {}


static func valid_name(value) -> String:
	if value is not String:
		return ""
	var result := ""
	for c in value:
		if c in LETTERS or c in "abcçdefgğhıijklmnoöprsştuüvyz":
			result += c
			if result.length() == 10:
				break
	return result


static func location(record) -> Dictionary:
	if record is not Dictionary:
		return {}
	var cell = record.get("cell")
	var at = record.get("at")
	var yaw = record.get("yaw")
	if not (cell is Vector2i and at is Vector2 and (yaw is float or yaw is int)):
		return {}
	if absi(cell.x) > LIMIT or absi(cell.y) > LIMIT or not at.is_finite() or not is_finite(yaw):
		return {}
	if absf(at.x) > 32.01 or absf(at.y) > 32.01:
		return {}
	return {"cell": cell, "at": at, "yaw": wrapf(yaw, -PI, PI)}


static func _int(record: Dictionary, key: String, max_value: int) -> int:
	var n = record.get(key)
	return clampi(n, 0, max_value) if n is int else 0


static func _float(record: Dictionary, key: String, max_value: float) -> float:
	var n = record.get(key)
	return clampf(n, 0., max_value) if (n is int or n is float) and is_finite(n) else 0.


func read(record: Dictionary):
	nickname = valid_name(record.get("nickname"))
	stage = _int(record, "stage", 2)
	meters = _float(record, "meters", 1.e15)
	cared = _int(record, "cared", 7)
	stamps = _int(record, "stamps", (1 << STAMPS) - 1)
	seen = _int(record, "seen", (1 << Book.COUNT) - 1)
	tours = _int(record, "tours", 2000000000)
	var restored = record.get("spring")
	if restored is Vector2i and _valid_region(restored) and tours > 0:
		spring = {"id": restored}
	var story = record.get("quest")
	if story is Dictionary and _valid_region(story.get("base")):
		var level := _int(story, "level", 2)
		quest = {"base": story.base, "level": level, "step": _int(story, "step", 3 + level),
			"active": story.get("active") == true, "anchor": location(story.get("anchor"))}
	daylight = _int(record, "daylight", 3)
	weather = _int(record, "weather", 3)
	time = _float(record, "time", 1.e12)
	var here := location(record.get("position"))
	if not here.is_empty():
		position = here
	var body = record.get("needs")
	if body is Vector3 and body.is_finite():
		needs = body.clampf(0., 1.)
	var markers = record.get("pins")
	if markers is Array:
		for i in mini(markers.size(), PINS):
			pins[i] = location(markers[i])


func _valid_region(id) -> bool:
	return id is Vector2i and absi(id.x) < LIMIT / 2 - 32 and absi(id.y) < LIMIT / 2 - 32


func record() -> Dictionary:
	return {"nickname": nickname, "stage": stage, "meters": meters, "cared": cared,
		"stamps": stamps, "position": position, "needs": needs, "time": time,
		"daylight": daylight, "weather": weather, "pins": pins, "seen": seen, "tours": tours, "quest": quest, "spring": spring.get("id")}


static func distance(value: float) -> String:
	if value >= 1000.:
		return ("%.1f" % (value / 1000.)).replace(".", ",") + " km"
	return "%d m" % floori(value)


func count() -> int:
	var total := 0
	for i in STAMPS:
		if stamps & (1 << i):
			total += 1
	return total


func growth() -> float:
	if stage >= 2:
		return 1.
	var start := 0 if stage == 0 else 1
	var done := 0.
	for i in 3:
		done += float(bool(cared & (1 << i)))
	done += minf(float(count() - start) / (FINDS[stage] - start), 1.)
	var beginning := 0 if stage == 0 else GOALS[0]
	done += 2. * clampf((meters - beginning) / (GOALS[stage] - beginning), 0., 1.)
	return clampf(done / 6., 0., 1.)


func grow() -> bool:
	if stage >= 2 or cared != 7 or meters < GOALS[stage] or count() < FINDS[stage]:
		return false
	stage += 1
	if stage < 2:
		cared = 0
	return true


func tip() -> String:
	if stage == 2:
		return "Yetenek fazladan 2 saniye sürer"
	for i in 3:
		if not (cared & (1 << i)):
			return ["Yemek ye", "Su iç", "Uyku tuşuyla dinlen"][i]
	if count() < FINDS[stage]:
		return "Yıldızla yeni bir yer bul"
	return distance(maxf(0., GOALS[stage] - meters)) + " daha keşfet"
