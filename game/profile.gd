extends RefCounted

const Catalog = preload("res://game/catalog.gd")
const Atlas = preload("res://game/atlas.gd")
const PATH := "user://dino.cfg"
const LEVELS := ["Minik", "Kaşif", "Usta"]
enum Level { LITTLE, EXPLORER, EXPERT }

var friend := Catalog.Friend.BONCUK
var paints := []
var hats := []
var favorites := 0
var read_pages := 0
var sound := true
var narration := true
var reduced_motion := false
var economy := OS.has_feature("mobile")
var difficulty := Level.EXPLORER
var guide: bool:
	get:
		return difficulty == Level.LITTLE
var island := 0
var checkpoints := {}
var gems := [false, false, false, false, false]
var storage_path: String
var saved := true
var _books := {}
# Land and flight share sites. Each island also has a distinct marine survey.
var sightings := {}
var camps := {}
var badges := {}
const Life = preload("res://game/horizon/life.gd")
var lives := {}
var collection := preload("res://game/collection.gd").new()


func _init(path := PATH):
	storage_path = path
	paints.resize(Catalog.COUNT)
	paints.fill(0)
	hats.resize(Catalog.COUNT)
	hats.fill(-1)
	var data := ConfigFile.new()
	var loaded := not path.is_empty() and data.load(path) == OK
	collection.read(data if loaded else ConfigFile.new(), path)
	if not loaded:
		return
	for id in Catalog.COUNT:
		if not data.has_section_key("horizon", str(id)):
			continue
		var record = data.get_value("horizon", str(id))
		if record is Dictionary:
			var animal := Life.new()
			animal.read(record)
			if not animal.nickname.is_empty():
				lives[id] = animal
	favorites = _bookmarks(data, "stars")
	read_pages = _bookmarks(data, "read")
	for key in ["sound", "narration", "reduced_motion", "economy"]:
		set(key, bool(data.get_value("prefs", key, get(key))))
	friend = clampi(data.get_value("play", "friend", 0), 0, paints.size() - 1)
	for i in paints.size():
		paints[i] = clampi(data.get_value("paint", str(i), 0), 0, Catalog.PAINTS.size())
	# Each difficulty has its own progress. Cosmetics belong to the child across all three.
	var legacy := not data.has_section_key("prefs", "difficulty")
	var level := Level.LITTLE if data.get_value("prefs", "guide", true) else Level.EXPLORER
	difficulty = clampi(data.get_value("prefs", "difficulty", level), 0, 2) as Level
	for tier in 3:
		var section := "route%d" % tier
		var migrate := legacy and tier == difficulty
		if migrate:
			section = "play"
		var badges := [false, false, false, false, false]
		for i in 5:
			badges[i] = bool(data.get_value("gems" if migrate else section, str(i), false))
		var records = data.get_value(section, "checkpoints", {})
		var valid := {}
		if records is Dictionary:
			for key in records:
				if not (key is int and key >= 0 and key < 5):
					continue
				var entry = records[key]
				if entry is Dictionary and entry.get("found") is Array and entry.get("at") is Vector2:
					valid[key] = entry
		_books[tier] = {
			"island": clampi(data.get_value(section, "island", 0), 0, 4), "gems": badges, "checkpoints": valid
		}
	_open_book()
	for i in Catalog.COUNT * 5:
		badges[i] = clampi(int(data.get_value("talents", str(i), 0)), 0, 3)
	for i in 10:
		sightings[i] = clampi(int(data.get_value("atlas", str(i), 0)), 0, (1 << Atlas.TOTAL) - 1)
		var pos = data.get_value("camp", str(i), Atlas.SPAWN)
		if pos is Vector2 and pos.is_finite():
			camps[i] = Atlas.limit(pos)
	for i in hats.size():
		var id := clampi(data.get_value("hats", str(i), -1), -1, 4)
		if unlocked(id):
			hats[i] = id


# All 54 flags fit in a signed Godot integer. Reject corrupt values.
func _bookmarks(data: ConfigFile, key: String) -> int:
	var flags = data.get_value("diopedia", key, 0)
	return flags if flags is int and flags >= 0 and flags < (1 << Catalog.COUNT) else 0


func star(id: int):
	if id >= 0 and id < Catalog.COUNT:
		favorites ^= 1 << id
		save()


func open_card(id: int):
	if id >= 0 and id < Catalog.COUNT and not (read_pages & (1 << id)):
		read_pages |= 1 << id
		save()


func _store():
	_books[difficulty] = {"island": island, "checkpoints": checkpoints, "gems": gems}


func _open_book():
	var book: Dictionary = _books.get(difficulty, {})
	island = book.get("island", 0)
	gems = book.get("gems", [false, false, false, false, false])
	checkpoints = book.get("checkpoints", {})


func set_difficulty(tier: int):
	if difficulty == tier or tier not in [0, 1, 2]:
		return
	_store()
	difficulty = tier as Level
	_open_book()
	save()


func unlocked(id: int) -> bool:
	if id < 0 or id >= 5:
		return false
	if gems[id]:
		return true
	for book in _books.values():
		if book.gems[id]:
			return true
	return false


func save():
	_store()
	if storage_path.is_empty():
		return
	var data := ConfigFile.new()
	data.set_value("diopedia", "stars", favorites)
	data.set_value("diopedia", "read", read_pages)
	for key in ["sound", "narration", "reduced_motion", "economy", "difficulty"]:
		data.set_value("prefs", key, get(key))
	for tier in _books:
		var section := "route%d" % tier
		var book: Dictionary = _books[tier]
		for i in 5:
			data.set_value(section, str(i), book.gems[i])
		data.set_value(section, "island", book.island)
		data.set_value(section, "checkpoints", book.checkpoints)
	for i in paints.size():
		if paints[i] > 0:
			data.set_value("paint", str(i), paints[i])
		if hats[i] >= 0:
			data.set_value("hats", str(i), hats[i])
	data.set_value("play", "friend", friend)
	for i in sightings:
		data.set_value("atlas", str(i), sightings[i])
	for i in badges:
		if badges[i]:
			data.set_value("talents", str(i), badges[i])
	for i in camps:
		data.set_value("camp", str(i), camps[i])
	for id in lives:
		var animal: Life = lives[id]
		if not animal.nickname.is_empty():
			data.set_value("horizon", str(id), animal.record())
	collection.write(data)
	var temp := storage_path + ".new"
	saved = data.save(temp) == OK
	if saved:
		saved = DirAccess.rename_absolute(temp, storage_path) == OK
	if not saved:
		push_warning("İlerleme kaydedilemedi.")


func life_for(id: int) -> Life:
	if not lives.has(id):
		lives[id] = Life.new()
	return lives[id]


func observations() -> int:
	var combined := 0
	for life: Life in lives.values():
		combined |= life.seen
	return combined


func trial_progress(zone: int) -> int:
	return badges.get(friend * 5 + zone, 0)


func trial_save(zone: int, steps: int):
	var key := friend * 5 + zone
	badges[key] = maxi(trial_progress(zone), clampi(steps, 0, 3))
	save()


func survey_id(zone: int) -> int:
	return zone + (5 if mode() == Catalog.Habitat.SEA else 0)


func seen(zone: int, id: int) -> bool:
	return id >= 0 and id < Atlas.TOTAL and (int(sightings.get(survey_id(zone), 0)) & (1 << id)) != 0


func discover(zone: int, id: int):
	if id < 0 or id >= Atlas.TOTAL or seen(zone, id):
		return
	var key := survey_id(zone)
	sightings[key] = int(sightings.get(key, 0)) | (1 << id)
	save()


func visited(zone: int) -> int:
	var count := 0
	for i in Atlas.TOTAL:
		count += int(seen(zone, i))
	return count


func mode() -> int:
	return Catalog.FRIENDS[friend].mode


func festival_open() -> bool:
	return not gems.slice(0, 4).has(false)
