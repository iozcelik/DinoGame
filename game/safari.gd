extends "res://game/fieldbook.gd"

# This is a view of the island. No device camera, public storage or network.
const PER_PAGE := 9
var subjects: Array[Node3D] = []
var original := {}
var cursor := 0
var caption: Label
var shutter: Button
var status: Label
var yaw := 0.
var pitch := .179
var zoom := 1.
var center: Vector3
var corners := PackedVector3Array()
var capturing := false
var confirm := false
var active := false


func display(controller):
	prepare(controller)
	if w.endless:
		zone = book.OUTSIDE
	match app.page:
		"photo":
			_camera()
		"album":
			_album()
		"portrait":
			_portrait(app.tab)


func _camera():
	active = true
	var candidates := {}
	var limit := 42. if w.ground.submerged else 57.
	for animal in w.ground.wildlife:
		var distance: float = animal.position.distance_to(w.actor.position)
		if not animal.visible or distance > limit or animal.kind == w.actor.kind:
			continue
		if not candidates.has(animal.kind) or distance < candidates[animal.kind].position.distance_to(w.actor.position):
			candidates[animal.kind] = animal
	subjects.assign(candidates.values())
	subjects.sort_custom(
		func(a, b):
			return a.position.distance_squared_to(w.actor.position) < b.position.distance_squared_to(w.actor.position)
	)
	if kit.nest.child and kit.nest.visible:
		subjects.append(kit.nest.child)
	subjects.append(w.actor)
	for node in w.get_children():
		if node is Node3D and node not in [w.ground, w.camera, kit]:
			original[node] = node.visible
			node.hide()
	for node in [kit.trip, kit.nest, kit.sign]:
		original[node] = node.visible
		node.hide()
	var finder := Control.new()
	finder.gui_input.connect(_move)
	put(finder, q, size)
	circle("back", Vector2(69, 68), app.back)
	pill("Albüm", "book", Vector2(size.x - 143, 68), Vector2(218, 74), app.go.bind("album"), PAPER, 27)
	panel(Vector2(q.x, 66), Vector2(458, 70), GLASS, 35)
	caption = label("", Vector2.ZERO, 29, PAPER)
	caption.position = Vector2(q.x - 226, 31)
	caption.size = Vector2(452, 70)
	var baseline := size.y - 86.
	if subjects.size() > 1:
		for step in [-1, 1]:
			var node := circle(
				"back" if step == -1 else "next",
				Vector2(q.x + step * 177, baseline),
				_select.bind(step),
				GLASS,
				88,
				PAPER
			)
			node.name = "Önceki" if step == -1 else "Sonraki"
	for step in [-1, 1]:
		var item := button(Vector2(size.x - 72, q.y - step * 51), Vector2(80, 80), _zoom.bind(step), GLASS)
		item.name = "Uzaklaş" if step == -1 else "Yaklaş"
		label("−" if step == -1 else "+", item.size * .5, 45, PAPER, 0, item)
	panel(Vector2(q.x, baseline), Vector2.ONE * 124, GLASS, 62)
	shutter = circle("lens", Vector2(q.x, baseline), _take, Color.WHITE, 102, INK)
	shutter.name = "Çek"
	status = label("", Vector2.ZERO, 23, PAPER, 3)
	status.size = Vector2(372, 66)
	status.position = Vector2(26, baseline - 33)
	_select(0)


func restore():
	if not active:
		return
	active = false
	for node in original:
		if is_instance_valid(node):
			node.visible = original[node]
	original.clear()
	if is_instance_valid(w) and not w.is_queued_for_deletion():
		w._camera(true)


func _select(step: int):
	if capturing:
		return
	cursor = posmod(cursor + step, subjects.size())
	var target = subjects[cursor]
	w.actor.visible = target == w.actor
	w.shadow.visible = w.actor.visible
	kit.nest.visible = target == kit.nest.child
	# The previous angle may have culled this animal in the foreground.
	target.show()
	var name_tag: String = kit.nest.nickname() if kit.nest.visible else Wilds.NAMES[target.kind]
	caption.text = "%s     %d/%d" % [name_tag, cursor + 1, subjects.size()]
	caption.add_theme_font_size_override("font_size",fit_size(caption.text,439,29))
	confirm = false
	status.text = "Albümde var" if book.photos.has(target.kind) else "Kaydır ve kadrajı seç"
	# Measure the posed model, including the wings and tail, rather than
	# assuming the portrait fits the same frame for every animal.
	var bounds := AABB(target.torso.global_position, Vector3.ZERO)
	for mesh in target.find_children("*", "MeshInstance3D", true, false):
		if mesh.is_visible_in_tree() and mesh.mesh:
			bounds = bounds.merge(mesh.global_transform * mesh.get_aabb())
	center = bounds.get_center()
	corners.clear()
	for i in 8:
		corners.append(bounds.get_endpoint(i))
	yaw = target.rotation.y - 1.176
	pitch = .347 if target.mode == Book.Habitat.AIR else .164
	zoom = 1.
	_frame()


func _move(event: InputEvent):
	if capturing or event.device == InputEvent.DEVICE_ID_EMULATION:
		return
	if (
		event is InputEventScreenDrag
		or (event is InputEventMouseMotion and (event.button_mask & MOUSE_BUTTON_MASK_LEFT))
	):
		yaw -= event.relative.x * .007
		pitch = clampf(pitch + event.relative.y * .005, -.237, 1.175)
		_frame()


func _zoom(step: int):
	if not capturing:
		zoom = clampf(zoom + .208 * step, .75, 2.65)
		_frame()


func _frame():
	var target = subjects[cursor]
	var eye := Vector3.BACK.rotated(Vector3.RIGHT, -pitch).rotated(Vector3.UP, yaw)
	var side := Vector3.UP.cross(eye).normalized()
	var up := eye.cross(side)
	w.camera.fov = 39.
	var k := tan(deg_to_rad(39.) / 2.)
	var distance := 2.
	for point in corners:
		var d := point - center
		distance = maxf(
			distance, d.dot(eye) + maxf(absf(d.dot(side)) / (size.aspect() * .81), absf(d.dot(up)) / .71) / k
		)
	var origin: Vector3 = center + eye * distance / zoom
	if w.endless:
		origin = w._clear_camera(origin, center)
	origin.y = maxf(origin.y, w.ground.floor_at(Vector2(origin.x, origin.z)) + .61)
	w.camera.look_at_from_position(origin, center)
	w.ground.visibility_from(origin, target.position)
	# Keep the animals in the distance, with a clear line to the subject.
	for animal in w.ground.wildlife:
		if animal == target or not animal.visible:
			continue
		# A tall animal can stick its head between the lens and the
		# subject even when its feet and body are outside the frame.
		for node in [animal.torso, animal.head, animal.end_tail]:
			if not node:
				continue
			var p: Vector3 = node.global_position
			var near := Geometry3D.get_closest_point_to_segment(p, origin, center)
			if near.distance_squared_to(p) < pow(3.78 * animal.scale.x, 2.) or (p - center).dot(eye) > 0.:
				animal.hide()
				break


func _take():
	if not active or capturing or app.page != "photo":
		return
	var kind: int = subjects[cursor].kind
	if book.photos.has(kind) and not confirm:
		confirm = true
		status.text = "Değiştirmek için tekrar çek"
		return
	if DisplayServer.get_name() == "headless":
		status.text = "Görüntü alınamadı"
		return
	capturing = true
	app.audio.effect("camera")
	hide()
	await RenderingServer.frame_post_draw
	# A resize or Android Back may have retired this camera mid-frame.
	if not is_inside_tree() or not active or app.screen != self:
		return
	var image := get_viewport().get_texture().get_image()
	show()
	capturing = false
	confirm = false
	if not book.capture(kind, zone, image):
		status.text = "Kaydedilemedi"
		return
	app.album_page = kind / PER_PAGE
	app.profile.save()
	status.text = "Albüme eklendi  ·  %d/%d" % [book.photos.size(),Book.COUNT] if app.profile.saved else "Kayıt alanını kontrol et"
	app.audio.note(5, -14)


func _album():
	dim(.74)
	header("Albümüm", "lens")
	pill("Fotoğraf çek", "lens", q + Vector2(444, -278), Vector2(284, 73), app.go.bind("photo"), HONEY, 26)
	label("%d / %d" % [book.photos.size(),Book.COUNT], q + Vector2(-114, -278), 30, HONEY)
	var pages := ceili(Book.COUNT / float(PER_PAGE))
	label("%d / %d" % [app.album_page + 1,pages], q + Vector2(113,-278),27,PAPER)
	circle("back",q + Vector2(13,-278),_turn_page.bind(-1),PAPER,68).name = "Previous"
	circle("next",q + Vector2(213,-278),_turn_page.bind(1),PAPER,68).name = "Next"
	if book.echoes:
		app.audio.say("kit_hello", .14)
	for cell in PER_PAGE:
		var id: int = app.album_page * PER_PAGE + cell
		if id >= Book.COUNT:
			break
		var at := q + Vector2((cell % 3 - 1) * 388, (cell / 3 - 1) * 178 + 42)
		var texture: Texture2D = book.load_photo(id, true)
		var tile := button(at, Vector2(368, 161), app.go.bind("portrait", id), PAPER if texture else Color("24443f"))
		tile.name = "Tür%d" % id
		if texture:
			picture(texture, Vector2(108, 80), Vector2(200, 145), tile)
			fit(Wilds.NAMES[id], Vector2(286, 62), 149, 22, INK, tile)
			fit(_place_name(id), Vector2(286, 100), 146, 17, TEAL, tile)
		else:
			tile.disabled = true
			var mode := _habitat(id)
			glyph(["land", "air", "sea"][mode], Vector2(184, 52), 55, MINT, tile)
			fit(Wilds.NAMES[id], Vector2(184, 104), 218, 24, PAPER, tile)
			label(Book.HABITATS[mode], Vector2(184, 134), 18, MINT, 0, tile)
		if book.echoes & (1 << id):
			# An animal can answer the call before the child takes its picture.
			circle("sound", at + Vector2(-133, 30), _hear.bind(id), HONEY, 67).name = "Ses%d" % id


func _turn_page(direction: int):
	app.album_page = posmod(app.album_page + direction, ceili(Book.COUNT / float(PER_PAGE)))
	app.go("album")


func _hear(id: int):
	app.audio.stop_voice()
	app.audio.effect("reply%d" % id, id)
	app.audio.say("animal%d" % id, 1.17)


func _place_name(id: int) -> String:
	var origin: int = book.photos[id]
	return "Sonsuz Dünya" if origin == book.OUTSIDE else Book.NAMES[origin]


func _habitat(id: int) -> int:
	return Book.FRIENDS[id].mode


func _portrait(id: int):
	dim(.91)
	var texture: Texture2D = book.load_photo(id)
	# The viewport grows vertically on 16:10 and 4:3 tablets. Anchor the
	# whole header to the top and fit the uncropped photograph below it.
	var header_offset := 82. - q.y
	header(Wilds.NAMES[id], "lens", header_offset)
	if not texture:
		label("Fotoğraf bulunamadı", q, 32, PAPER)
		return
	pill("Diopedia","book",q + Vector2(163,header_offset), Vector2(221,68),app.open_book.bind(id),HONEY,24)
	var island: String = _place_name(id)
	label(island, q + Vector2(438, header_offset), fit_size(island,295,30), PAPER)
	var area := Rect2(54., 155., size.x - 108., size.y - 200.)
	var extent := texture.get_size()
	extent *= minf(area.size.x / extent.x, area.size.y / extent.y)
	panel(area.get_center(), extent + Vector2(20, 20), PAPER, 21)
	picture(texture, area.get_center(), extent)
