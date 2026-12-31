extends "res://game/ui.gd"

# Shared by the field bag, the excavation table and the photo album.
const Book = preload("res://game/catalog.gd")
const Wilds = preload("res://game/wilds.gd")
const FOSSILS := ["Ayak izi", "Eğrelti otu", "Ammonit", "Yusufçuk", "Balık"]
const DESCRIPTIONS := [
	"Bu üç parmaklı iz, yumuşak toprağa basan bir hayvandan kaldı. Ayak izleri de fosilleşebilir.",
	"Eğrelti otunun izine bak. Küçük yaprakların içindeki ince damarları görüyor musun?",
	"Bu bir ammonit. Denizlerde yaşayan bu canlının sarmal bir kabuğu vardı.",
	"Yusufçuğun incecik kanatlarının izleri taşa geçmiş. Dördünü de sayabiliyor musun?",
	"Balığın yüzgeçlerini ve kuyruğunu bul. Başından kuyruğuna kadar uzanan kemik dizisi onun omurgası."
]
const ICONS := ["track", "frond", "ammonite", "dragonfly", "fish_print"]
var app
var w
var kit
var book
var zone: int
var q: Vector2


# A single textured polygon clips the rounded corners of an illustration.
# Each card reads straight from the shared atlas, without any extra viewports.
class Print:
	extends Control
	var source: Texture2D
	var area: Rect2
	var radius: float

	func _draw():
		var crop := area
		crop.size = size * minf(area.size.x / size.x, area.size.y / size.y)
		crop.position += (area.size - crop.size) * .5
		var polygon := PackedVector2Array()
		var uv := PackedVector2Array()
		var r := minf(radius, minf(size.x, size.y) * .49)
		for j in 4:
			var center: Vector2 = [
				Vector2(size.x - r, r), size - Vector2.ONE * r, Vector2(r, size.y - r), Vector2.ONE * r
			][j]
			for i in 7:
				var point := center + Vector2.from_angle(PI * .5 * (j - 1 + i / 6.)) * r
				polygon.append(point)
				uv.append((crop.position + point / size * crop.size) / source.get_size())
		draw_polygon(polygon, PackedColorArray([Color.WHITE]), uv, source)


func prepare(controller):
	app = controller
	w = app.world
	kit = w.kit
	book = app.profile.collection
	zone = w.route.zone
	size = get_viewport_rect().size
	q = size * .5


func header(caption: String, icon: String, y := -278.):
	circle("back", q + Vector2(-551, y), app.back, PAPER, 79)
	glyph(icon, q + Vector2(-456, y), 56, HONEY)
	var width := Display.get_string_size(caption, HORIZONTAL_ALIGNMENT_CENTER, -1, 55).x
	title(caption, q + Vector2(-412 + width * .5, y - 2), 55)


func specimen(index: int) -> AtlasTexture:
	return _cut(kit.sheet("specimens"), index, Vector2(627, 418))


func illustration(index: int) -> AtlasTexture:
	var cell := Vector2(543, 362)
	if w.ground.submerged and index in [0, 1, 2, 3, 6, 8]:
		var marine := [0, 1, 2, 3, 6, 8].find(index)
		return _cut(kit.sheet("reef"), marine, cell)
	if w.route.habitat == Book.Habitat.AIR and index in [2, 8]:
		return _cut(kit.sheet("reef"), 6 if index == 2 else 7, cell)
	if index in [6, 7]:
		return specimen(5 if index == 6 else zone)
	return _cut(kit.sheet("adventures"), index if index < 6 else index - 2, cell)


func _cut(atlas: Texture2D, index: int, cell: Vector2) -> AtlasTexture:
	var photo := AtlasTexture.new()
	photo.atlas = atlas
	photo.region = Rect2(Vector2(index % 2, index / 2) * cell, cell).grow(-5.)
	photo.filter_clip = true
	return photo


func picture(texture: Texture2D, at: Vector2, extent: Vector2, parent: Node = self, radius := 14.) -> Print:
	var shot := Print.new()
	shot.mouse_filter = MOUSE_FILTER_IGNORE
	shot.radius = radius
	if texture is AtlasTexture:
		shot.source = texture.atlas
		shot.area = texture.region
	else:
		shot.source = texture
		shot.area = Rect2(Vector2.ZERO, texture.get_size())
	return put(shot, at, extent, parent)


func fit(caption: String, at: Vector2, width: float, pt: int, tint := INK, parent: Node = self) -> Label:
	while pt > 14 and FontBlack.get_string_size(caption, HORIZONTAL_ALIGNMENT_CENTER, -1, pt).x > width:
		pt -= 1
	return label(caption, at, pt, tint, 0, parent)


func dots(done: int, total: int, at: Vector2):
	for i in total:
		var p := at + Vector2((i - (total - 1) * .5) * 56, 0)
		panel(p, Vector2.ONE * 41, TEAL if i < done else Color("e0d7bf"), 21)
		if i < done:
			glyph("check", p, 26, PAPER)
		else:
			label(str(i + 1), p, 22, TEAL)


func has_fossil(id: int) -> bool:
	return (book.fossils & (1 << id)) != 0
