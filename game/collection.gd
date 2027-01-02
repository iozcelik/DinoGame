extends RefCounted

# Saved separately from story checkpoints. Indices never come from file paths.
const Book = preload("res://game/catalog.gd")
const OUTSIDE := 5
const COURSES := 3 * 5 * Book.COUNT
var supplies := []
var cracks := []
var care := []
var named := []
var stay := []
var records := {}
var fossils := 0
var nights := 0
var echoes := 0
var longest := 0
var photos := {}
var _directory := ""
var _memory := {}


func _init():
	for slots in [supplies, cracks, care, named, stay]:
		slots.resize(Book.COUNT)
		slots.fill(0)
	stay.fill(false)


func read(data: ConfigFile, path: String):
	if not path.is_empty():
		_directory = path.get_basename() + "_album"
	fossils = _number(data, "fossils", 31)
	nights = _number(data, "nights", 31)
	echoes = _number(data, "calls", (1 << Book.COUNT) - 1)
	longest = _number(data, "trail", 2000)
	for id in Book.COUNT:
		supplies[id] = _number(data, "nest%d" % id, 3)
		cracks[id] = _number(data, "egg%d" % id, 3) if supplies[id] == 3 else 0
		care[id] = _number(data, "growth%d" % id, 7) if cracks[id] == 3 else 0
		named[id] = _number(data, "name%d" % id, 2)
		stay[id] = _number(data, "rest%d" % id, 1) == 1
	for id in COURSES:
		var best := _number(data, "course%d" % id, 86400000)
		if best > 0:
			records[id] = best
	for id in Book.COUNT:
		var place := _number(data, "photo%d" % id, OUTSIDE + 1)
		if place > 0 and FileAccess.file_exists(_path(id)):
			photos[id] = place - 1


func _number(data: ConfigFile, key: String, limit: int) -> int:
	var value = data.get_value("outdoors", key, 0)
	return value if value is int and value >= 0 and value <= limit else 0


func write(data: ConfigFile):
	data.set_value("outdoors", "fossils", fossils)
	data.set_value("outdoors", "nights", nights)
	data.set_value("outdoors", "calls", echoes)
	data.set_value("outdoors", "trail", longest)
	for id in Book.COUNT:
		if not supplies[id]:
			continue
		data.set_value("outdoors", "nest%d" % id, supplies[id])
		data.set_value("outdoors", "egg%d" % id, cracks[id])
		data.set_value("outdoors", "growth%d" % id, care[id])
		data.set_value("outdoors", "name%d" % id, named[id])
		data.set_value("outdoors", "rest%d" % id, int(stay[id]))
	for id in records:
		data.set_value("outdoors", "course%d" % id, records[id])
	for id in photos:
		data.set_value("outdoors", "photo%d" % id, photos[id] + 1)


func _path(id: int) -> String:
	return _directory.path_join("tur_%d.jpg" % id)


# The entire album is bounded to one postcard per species. A failed capture
# cannot replace the last readable card. Empty profiles never touch disk.
func capture(id: int, place: int, image: Image) -> bool:
	if id < 0 or id >= Book.COUNT or place < 0 or place > OUTSIDE or not image or image.is_empty():
		return false
	if image.get_width() > 1280:
		image.resize(1280, maxi(1, roundi(1280. * image.get_height() / image.get_width())), Image.INTERPOLATE_BILINEAR)
	if _directory.is_empty():
		_memory[id] = image.duplicate()
	else:
		if DirAccess.make_dir_recursive_absolute(_directory) != OK:
			return false
		var path := _path(id)
		var scratch := _directory.path_join("taslak.jpg")
		if image.save_jpg(scratch, .89) != OK or DirAccess.rename_absolute(scratch, path) != OK:
			return false
	photos[id] = place
	return true


func load_photo(id: int, small := false) -> Texture2D:
	if not photos.has(id):
		return null
	var image: Image = _memory[id].duplicate() if _directory.is_empty() else Image.load_from_file(_path(id))
	if not image or image.is_empty():
		return null
	if small and image.get_width() > 392:
		image.resize(392, maxi(1, roundi(392. * image.get_height() / image.get_width())), Image.INTERPOLATE_BILINEAR)
	return ImageTexture.create_from_image(image)


static func count(bits: int) -> int:
	var total := 0
	while bits > 0:
		total += bits & 1
		bits >>= 1
	return total
