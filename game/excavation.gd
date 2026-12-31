extends "res://game/fieldbook.gd"

# First expose the slab with real strokes, then restore its mixed-up tiles.
const GRID := Vector2i(144, 96)
const SLAB := Vector2(720, 480)
const NONE := -7
enum Phase { BRUSH, UNCOVERED, ARRANGE, MUSEUM }
var phase := Phase.BRUSH
var cloth: Image
var mask: ImageTexture
var count := 0
var goal := 0
var pointer := NONE
var last: Vector2
var start: Vector2
var dims: Vector2i
var parts: Array[int] = []
var selected := -1
var sheet: Control
var bar: Panel
var percent: Label
var tool: Control
var sound_time := 0.


class Brush:
	extends Control

	func _draw():
		draw_set_transform(Vector2(0, 5), .73)
		draw_line(Vector2(0, -92), Vector2(0, -28), Color("562b14"), 22, true)
		draw_line(Vector2(-2, -91), Vector2(-2, -29), Color("d58941"), 13, true)
		for i in range(-14, 15):
			var hair := Color("dfb068").lerp(Color("f4e6bd"), sin(i * .71) * .36 + .58)
			draw_line(Vector2(i * 1.37, -38), Vector2(i * 1.94, 4 + 3 * sin(i * .57)), hair, 3.1, true)
		draw_rect(Rect2(-22, -52, 44, 21), Color("3a7b70"))
		draw_rect(Rect2(-22, -37, 44, 5), Color("b1c8a8"))


func display(controller, previous = null):
	prepare(controller)
	dim(.68)
	header("Fosil kazısı", "track")
	label(Book.NAMES[zone], q + Vector2(398, -278), 30, PAPER)
	start = q + Vector2(-562, -202)
	dims = [Vector2i(3, 1), Vector2i(2, 2), Vector2i(3, 2)][w.route.level]
	goal = roundi(GRID.x * GRID.y * [.69, .776, .858][w.route.level])
	if previous:
		phase = previous.phase
		cloth = previous.cloth
		count = previous.count
		parts = previous.parts.duplicate()
		selected = previous.selected
	else:
		cloth = Image.create_empty(GRID.x, GRID.y, false, Image.FORMAT_L8)
		cloth.fill(Color.BLACK)
		app.audio.say("kit_dig", .18)
	mask = ImageTexture.create_from_image(cloth)
	panel(start + SLAB * .5, SLAB + Vector2.ONE * 27, Color("ecdfc4"), 20, 5)
	panel(q + Vector2(396, 38), Vector2(382, 506), PAPER, 22, 6)
	_page()


func _page():
	if sheet:
		sheet.hide()
		sheet.queue_free()
	sheet = put(Control.new(), q, size)
	var right := q + Vector2(396, 38)
	var source := specimen(zone)
	if phase != Phase.ARRANGE:
		picture(source, start + SLAB * .5, SLAB, sheet, 6.)
	match phase:
		Phase.BRUSH:
			var cover := TextureRect.new()
			cover.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			cover.texture = mask
			cover.mouse_filter = MOUSE_FILTER_IGNORE
			var sand := ShaderMaterial.new()
			sand.shader = preload("res://game/topsoil.gdshader")
			sand.set_shader_parameter("soil", preload("res://art/surfaces.png"))
			cover.material = sand
			put(cover, start + SLAB * .5, SLAB, sheet)
			tool = put(Brush.new(), start, Vector2.ZERO, sheet)
			tool.mouse_filter = MOUSE_FILTER_IGNORE
			tool.hide()
			glyph("ammonite", right + Vector2(0, -166), 88, TEAL, sheet)
			label("Fırçala", right + Vector2(0, -78), 39, INK, 0, sheet)
			paragraph("Toprağı parmağınla sil. Altında ne var?", right + Vector2(0, 18), Vector2(330, 129), 27, sheet)
			percent = label("", Vector2.ZERO, 28, TEAL, 0, sheet)
			percent.size = Vector2(200, 50)
			percent.position = right + Vector2(-100, 102)
			panel(right + Vector2(0, 175), Vector2(292, 32), Color("c6beaa"), 16, 0, sheet)
			bar = panel(right + Vector2(0, 175), Vector2(292, 32), TEAL, 16, 0, sheet)
			_progress()
		Phase.UNCOVERED:
			glyph("check", right + Vector2(0, -153), 88, TEAL, sheet)
			label("İşte fosil!", right + Vector2(0, -55), 38, INK, 0, sheet)
			paragraph(
				"Resme dikkatle bak. Parçaları tekrar birleştirebilir misin?",
				right + Vector2(0, 50),
				Vector2(325, 148),
				25,
				sheet
			)
			pill("Birleştir", "next", right + Vector2(0, 176), Vector2(301, 83), _scatter, HONEY, 29, sheet)
		Phase.ARRANGE:
			_tiles(source)
			picture(source, right + Vector2(0, -116), Vector2(320, 211), sheet)
			label("Parçaları eşle", right + Vector2(0, 33), 32, INK, 0, sheet)
			paragraph(
				"İki parçanın yerini değiştirmek için sırayla ikisine dokun.",
				right + Vector2(0, 114),
				Vector2(339, 116),
				24,
				sheet
			)
			var n := 0
			for i in parts.size():
				n += int(parts[i] == i)
			dots_for_puzzle(n, right + Vector2(0, 200))
		Phase.MUSEUM:
			glyph("star", right + Vector2(0, -191), 69, HONEY, sheet)
			label(FOSSILS[zone], right + Vector2(0, -115), 37, TEAL, 0, sheet)
			paragraph(DESCRIPTIONS[zone], right + Vector2(0, 8), Vector2(330, 183), 24, sheet)
			pill(
				"Müzem",
				"ammonite",
				right + Vector2(0, 167),
				Vector2(303, 84),
				app.go.bind("museum", zone),
				HONEY,
				30,
				sheet
			)


func dots_for_puzzle(done: int, at: Vector2):
	for j in parts.size():
		var offset := Vector2((j - (parts.size() - 1) * .5) * 45., 0)
		panel(at + offset, Vector2.ONE * 36, TEAL if j < done else Color("dfd5bd"), 18, 0, sheet)
		if j < done:
			glyph("check", at + offset, 23, PAPER, sheet)


func _progress():
	var ratio := clampf(float(count) / goal, 0., 1.)
	percent.text = "%%%d" % floori(ratio * 100.)
	bar.size.x = maxf(1., 292. * ratio)
	bar.position.x = q.x + 250.


func _input(event: InputEvent):
	if phase != Phase.BRUSH or app.screen != self or event.device == InputEvent.DEVICE_ID_EMULATION:
		return
	if event is InputEventScreenTouch:
		_touch(event.index, event.position, event.pressed and not event.canceled)
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		_touch(-1, event.position, event.pressed)
	elif event is InputEventScreenDrag and pointer == event.index:
		_paint(event.position)
	elif event is InputEventMouseMotion and pointer == -1:
		_paint(event.position)


func _touch(id: int, p: Vector2, down: bool):
	if down and pointer == NONE and Rect2(start, SLAB).has_point(p):
		pointer = id
		last = (p - start) / SLAB * Vector2(GRID)
		_paint(p)
	elif not down and id == pointer:
		pointer = NONE
		if is_instance_valid(tool):
			tool.hide()


func _paint(p: Vector2):
	var at := ((p - start) / SLAB * Vector2(GRID)).clamp(Vector2.ZERO, Vector2(GRID))
	var r: float = [16., 13., 10.6][w.route.level]
	var box := Rect2(last, Vector2.ZERO).expand(at).grow(r + 2.)
	var before := count
	# Distance to the whole swipe prevents dotted trails on slower tablets.
	for y in range(maxi(0, int(box.position.y)), mini(GRID.y, ceili(box.end.y))):
		for x in range(maxi(0, int(box.position.x)), mini(GRID.x, ceili(box.end.x))):
			var dot := Vector2(x + .5, y + .5)
			var nearest := last if last.is_equal_approx(at) else Geometry2D.get_closest_point_to_segment(dot, last, at)
			var alpha := 1. - smoothstep(r * .62, r, dot.distance_to(nearest))
			var old := cloth.get_pixel(x, y).r
			if alpha > old:
				if old < .5 and alpha >= .5:
					count += 1
				cloth.set_pixel(x, y, Color(alpha, alpha, alpha))
	last = at
	tool.position = start + at / Vector2(GRID) * SLAB
	tool.show()
	if count == before:
		return
	mask.update(cloth)
	if Time.get_ticks_msec() >= sound_time:
		app.audio.effect("sweep")
		sound_time = Time.get_ticks_msec() + 225.
	_progress()
	if count >= goal:
		pointer = NONE
		phase = Phase.UNCOVERED
		app.audio.note(5)
		_page()


func _scatter():
	if phase != Phase.UNCOVERED:
		return
	phase = Phase.ARRANGE
	parts.assign(range(dims.x * dims.y))
	# One cycle. No tile starts locked, and every shuffle is solvable.
	for j in range(parts.size() - 1, 0, -1):
		var other := randi_range(0, j - 1)
		var temp := parts[other]
		parts[other] = parts[j]
		parts[j] = temp
	app.audio.say("kit_build")
	_page()


func _tiles(source: AtlasTexture):
	var unit := SLAB / Vector2(dims)
	for i in parts.size():
		var id := parts[i]
		var center := start + unit * (Vector2(i % dims.x, i / dims.x) + Vector2(.5, .5))
		var tint := HONEY if selected == i else (TEAL if id == i else Color("897154"))
		var tile := button(center, unit - Vector2.ONE * 4, _swap.bind(i), tint, false, sheet)
		tile.name = "Parça%d" % i
		tile.disabled = id == i
		var piece := AtlasTexture.new()
		piece.atlas = source.atlas
		var cell := source.region.size / Vector2(dims)
		piece.region = Rect2(source.region.position + Vector2(id % dims.x, id / dims.x) * cell, cell)
		picture(piece, tile.size * .5, tile.size - Vector2.ONE * (21 if selected == i else 9), tile, 10)
		if id == i or selected == i:
			panel(Vector2(30, 30), Vector2.ONE * 40, tint, 20, 0, tile)
			glyph("check" if id == i else "next", Vector2(30, 30), 28, PAPER if id == i else TEAL, tile)


func _swap(index: int):
	if phase != Phase.ARRANGE or parts[index] == index:
		return
	if selected == -1:
		selected = index
		app.audio.note(1)
	else:
		var prev := parts[selected]
		parts[selected] = parts[index]
		parts[index] = prev
		app.audio.note(4 if index == prev or parts[selected] == selected else 2)
		selected = -1
		if parts == range(parts.size()):
			phase = Phase.MUSEUM
			book.fossils |= 1 << zone
			app.profile.save()
			app.audio.note(6)
			app.audio.say("dig%d" % zone, .32)
	_page()
