extends "res://tests/interaction.gd"

# Tap menu buttons and send real finger strokes to the viewport. Exercise all
# activities in one session to catch stale cameras, hidden controls and timers.
var w
var kit
var book
var usable: Rect2


func _run():
	seed(6041)
	var dims := OS.get_environment("DINO_SIZE").split("x")
	root.size = Vector2i(int(dims[0]), int(dims[1])) if dims.size() == 2 else Vector2i(1280, 800)
	root.content_scale_size = Vector2i(1280, 720)
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND
	screen_size = root.get_visible_rect().size
	usable = Rect2(Vector2.ZERO, screen_size)
	game = Scene.instantiate()
	_storage()
	game.profile = Profile.new("")
	game.profile.sound = false
	book = game.profile.collection
	root.add_child(game)
	await process_frame
	game.start(0)
	check(game.world.kit == null and not game.screen.has_node("Backpack"), "story isolated")
	game.go("map")
	await process_frame
	for i in 5:
		game.profile.set_difficulty([1, 2, 0, 1, 2][i])
		game.profile.gems = [true, true, true, true, false]
		game.profile.friend = [3, 1, 5, 4, 2][i]
		game.profile.reduced_motion = i == 3
		game.explore(i)
		w = game.world
		w.set_process(false)
		kit = w.kit
		await process_frame
		await _tap("Backpack")
		check(game.page == "pack" and w.process_mode == Node.PROCESS_MODE_DISABLED, "paused in bag")
		var boxes: Array[Rect2] = []
		for key in game.screen.TITLES:
			var tile: Rect2 = game.screen.get_node(key).get_global_rect()
			check(usable.encloses(tile) and tile.size.y >= 180., "inside " + key)
			for area in boxes:
				check(not tile.intersects(area), "no overlap " + key)
			boxes.append(tile)
		await _dig(i)
		if i < 3:
			await _weather(i)
			await _voice()
			await _camera()
			await _tracks()
			await _eggs()
			await _race()
		if i == 4:
			check(book.photos.is_empty(), "no generated photos headless")
			await _photo_layout()
		game.go("map")
		await process_frame
	check(book.fossils == 31, "all five fossils")
	game.queue_free()
	await process_frame
	await process_frame
	if not failed:
		print("PASS outdoors %d checks %s" % [assertions, root.size])
	quit(1 if failed else 0)


func _photo_layout():
	# A saved photo may have a different aspect ratio than today's window.
	# Use the longest animal and island names and reopen through the album.
	for dims in [Vector2i(416, 260), Vector2i(320, 240), Vector2i(480, 216)]:
		var sample := Image.create_empty(dims.x, dims.y, false, Image.FORMAT_RGB8)
		check(book.capture(7, 1, sample), "album fixture")
		await _tap("Albüm")
		await _tap("Tür7")
		var frames: Array[Node] = game.screen.find_children("*", "Panel", false, false)
		check(game.page == "portrait" and frames.size() == 1, "open framed photo")
		var frame: Rect2 = frames[0].get_global_rect()
		check(usable.encloses(frame), "frame inside viewport")
		var photo_size := frame.size - Vector2(20, 20)
		check(is_equal_approx(photo_size.aspect(), Vector2(dims).aspect()), "original photo proportions")
		for control in game.screen.get_children():
			if control is Label or control is Button:
				var area: Rect2 = control.get_global_rect()
				check(usable.encloses(area) and area.end.y + 12. <= frame.position.y, "clear photo header")
		await _tap("Back")
		await _tap("Back")


func _tap(key: String):
	var item: Control = game.screen.get_node_or_null(NodePath(key))
	if not item and game.page == "dig":
		item = game.screen.sheet.get_node_or_null(NodePath(key))
	if not item:
		check(false, "missing control " + key)
		return
	check(item.is_visible_in_tree() and usable.encloses(item.get_global_rect()), "reachable " + key)
	tap_button(item)
	await process_frame


func _drag(id: int, at: Vector2, delta: Vector2):
	var event := InputEventScreenDrag.new()
	event.index = id
	event.position = at
	event.relative = delta
	root.push_input(event, true)


func _dig(zone: int):
	await _tap("Fosil kazısı")
	var dig = game.screen
	check(game.page == "dig" and dig.phase == dig.Phase.BRUSH, "dig begins")
	var p: Vector2 = dig.start + Vector2(20, 23)
	finger(3, p, true)
	var before: int = dig.count
	_drag(5, p + Vector2(630, 330), Vector2(630, 330))
	check(before > 0 and dig.count == before, "ignore other finger")
	_drag(3, p + Vector2(655, 415), Vector2(655, 415))
	check(dig.count > before * 3, "fast continuous stroke")
	finger(3, p, false, true)
	before = dig.count
	_drag(3, p, Vector2.ZERO)
	check(dig.count == before, "cancel releases brush")
	game._redraw()
	await process_frame
	dig = game.screen
	check(dig.count == before, "resize preserves cleaning")
	finger(1, p, true)
	for i in 18:
		if dig.phase != dig.Phase.BRUSH:
			break
		var next: Vector2 = dig.start + Vector2(18 + (i % 2) * 684, 20 + i * 27)
		_drag(1, next, next - p)
		p = next
	finger(1, p, false)
	await process_frame
	check(dig.phase == dig.Phase.UNCOVERED and not dig.has_fossil(zone), "clean before award")
	await _tap("Birleştir")
	check(dig.parts.size() == [3, 4, 6][w.route.level], "parts per difficulty")
	for i in dig.parts.size():
		check(dig.parts[i] != i, "none pre-placed")
	await _tap("Parça0")
	check(dig.selected == 0, "piece selected")
	game._redraw()
	await process_frame
	dig = game.screen
	check(dig.selected == 0, "resize preserves assembly")
	await _tap("Parça0")
	check(dig.selected == -1, "deselect")
	for i in dig.parts.size():
		if dig.parts[i] != i:
			await _tap("Parça%d" % i)
			await _tap("Parça%d" % dig.parts.find(i))
	check(dig.phase == dig.Phase.MUSEUM and dig.has_fossil(zone), "fossil collected")
	check(game.audio.played == "dig%d" % zone, "fossil narration")
	await _tap("Müzem")
	check(game.page == "museum" and game.tab == zone, "museum page")
	await _tap("Fosil0")
	check(game.audio.played == "dig0", "replay fossil")
	await _tap("Back")
	check(game.page == "pack", "back from museum")


func _weather(index: int):
	await _tap("Hava")
	var sky = kit.sky
	await _tap("Gün batımı")
	check(sky.sunset == 1., "manual sunset")
	await _tap(sky.conditions()[2])
	check(sky.wet == 1. and sky.drops.visible, "rain or current visible")
	check(sky.pace(Vector2.RIGHT) > 1. if index else sky.pace(Vector2.RIGHT) < 1., "movement response")
	await _tap(sky.conditions()[3])
	check(sky.mist == 1. and not sky.drops.visible, "fog")
	await _tap("Değişken")
	await _tap("Gün döngüsü")
	await _tap("Devam")
	sky.tick(61., true)
	check(sky.wet == 1., "automatic weather")
	sky.tick(62., true)
	check(sky.night == 1. and sky.motes.visible, "automatic night")
	w.ground.set_calm(true)
	var clock: float = sky.clock
	sky.tick(137.)
	check(clock == sky.clock, "reduced motion holds the sky")
	w.ground.set_calm(false)
	sky.set_time(1)
	sky.set_sky(1)
	await _tap("Backpack")
	await _tap("Gece keşfi")
	await _tap("Başla")
	check(kit.trip.mode == "night" and sky.night == 1., "night from bag")
	await _tap("Backpack")
	await _tap("Hava")
	check(game.screen.get_node("Gündüz").disabled, "uninterrupted night")
	await _tap("Devam")
	tap_button(game.screen.field.stop_button)
	await process_frame
	check(not kit.trip.active() and sky.day_choice == 1 and w.practice.visible, "stop night")


func _voice():
	w.travel_to(-1)
	await _tap("Backpack")
	await _tap("Seslen")
	check(game.page == "play" and kit.queue.size() > 0 and kit.queue.size() <= 3, "other animals reply")
	var ids := {}
	for animal in kit.queue:
		check(not ids.has(animal.kind), "one caller per species")
		ids[animal.kind] = true
	var first = kit.queue.front()
	for tick in 24:
		w._process(.061)
	check(kit.speaker == first and kit.sign.visible and first.reply_time > 0., "physical reply")
	for tick in 95:
		w._process(.061)
	for id in ids:
		check((book.echoes & (1 << id)) != 0, "sound discovery")
	check(kit.speaker == null and not kit.sign.visible, "call clears")


func _camera():
	await _tap("Backpack")
	await _tap("Dino gözü")
	check(kit.eyes and not w.actor.visible and w.camera.fov > 60., "from the eyes")
	var eye: Transform3D = w.camera.transform
	var mid := screen_size * .5
	finger(6, mid, true)
	_drag(6, mid + Vector2(137, -64), Vector2(137, -64))
	finger(6, mid, false)
	check(not w.camera.transform.basis.is_equal_approx(eye.basis), "turn by swiping")
	var yaw: float = w.route.yaw
	await _tap("Backpack")
	await _tap("Fotoğraf")
	var lens = game.screen
	check(game.page == "photo" and not w.practice.visible, "hide field controls")
	var count: int = lens.subjects.size()
	check(count >= 1 and lens.subjects.back() == w.actor, "self portrait")
	if count > 1:
		await _tap("Sonraki")
		check(lens.cursor == 1, "next animal")
		await _tap("Önceki")
	await _tap("Yaklaş")
	check(lens.zoom > 1., "portrait zoom")
	# Resize while hidden to exercise restoration across two camera screens.
	game._redraw()
	await process_frame
	await _tap("Albüm")
	for id in 9:
		if book.echoes & (1 << id):
			await _tap("Ses%d" % id)
			check(game.audio.played == "animal%d" % id, "hear collected sound again")
			break
	check(
		w.practice.visible and not w.actor.visible and is_equal_approx(yaw, w.route.yaw) and w.camera.fov > 60.,
		"restore first person"
	)
	await _tap("Back")
	await _tap("İki kişi")
	check(game.page == "duel" and game.match_game.local, "two players from bag")
	game.leave_duel()
	await process_frame
	check(kit.visible and kit.eyes and not w.actor.visible, "camera restored after duel")
	await _tap("Backpack")
	await _tap("Dino gözü")
	check(not kit.eyes and w.actor.visible and w.shadow.visible, "third person")
	w.recenter()


func _tracks():
	var origin: Vector2 = w.at
	await _tap("Backpack")
	await _tap("İz bırak")
	await _tap("Başla")
	var trip = kit.trip
	check(trip.mode == "record" and not w.tracking(), "record start")
	tap_button(game.screen.field.trip_button)
	check(trip.mode == "record" and trip.path.size() == 1, "no empty return")
	var p: Vector2 = game.screen.stick_center + Vector2(58, -56)
	finger(1, p, true)
	for i in 65:
		w._process(.056)
	finger(1, p, false)
	check(trip.path.size() >= 3 and trip.path.size() == trip.marks.size(), "trail drawn")
	var length := roundi(trip.length)
	tap_button(game.screen.field.trip_button)
	await process_frame
	check(trip.mode == "return" and not w.walking, "turn back")
	for tick in 46:
		w._process(.06)
	var direction: Vector2 = w.at.direction_to(w.tracking_point)
	check(direction.dot(Vector2.UP.rotated(-w.route.yaw)) > .95, "look back toward the short trail")
	await _follow()
	check(not trip.active() and w.at.distance_to(origin) < 2.39 and book.longest >= length, "back at first mark")


func _follow():
	while kit.trip.going():
		game.screen._process(0.)
		var id: int = kit.trip.index
		tap_button(game.screen.field.trip_button)
		for i in 370:
			if not kit.trip.going() or kit.trip.index != id:
				break
			if w.blocked and w.lift == 0.:
				w.action(true)
			w._process(.06)
		if kit.trip.going() and kit.trip.index == id:
			check(false, "stuck at " + str(w.at) + " on " + kit.trip.mode)
			return
		await process_frame


func _eggs():
	var id: int = w.actor.kind
	await _tap("Backpack")
	await _tap("Yuvam")
	await _tap("Başla")
	await _follow()
	check(game.page == "nursery" and book.supplies[id] == 3, "egg available")
	await _tap("Yumurta")
	await _tap("Back")
	await _tap("Yuvam")
	await _tap("Yumurta")
	check(not kit.nest.hatched() and book.cracks[id] == 2, "hatching retained")
	await _tap("Dokun")
	var child = kit.nest.child
	check(game.page == "play" and child != null and child.visible, "new friend")
	check(child.kind == (8 if w.ground.submerged else id), "appropriate hatchling")
	var before: Vector3 = child.position
	var tiny: float = child.scale.x
	w.axis = Vector2(1, .26)
	for i in 58:
		w._process(.059)
	w.stop_moving()
	check(
		child.position.distance_to(before) > 3. and child.position.distance_to(w.actor.position) < 10., "follows parent"
	)
	await _tap("Backpack")
	await _tap("Yuvam")
	await _tap("Sonraki ad")
	check(kit.nest.nickname() == "Benek", "nickname")
	await _tap("Yuvada kal")
	check(not kit.nest.visible and book.stay[id], "hide companion")
	await _tap("Backpack")
	await _tap("Yuvam")
	await _tap("Yanıma gel")
	check(kit.nest.visible, "return companion")
	for j in 3:
		var p: Vector2 = game.screen.field.care_buttons[j].get_global_rect().get_center()
		finger(4, p, true)
		finger(4, p, false)
		await process_frame
		check(w.care.state == j, "care from field control")
		for tick in 87:
			w._process(.061)
		if j == 2:
			await _tap("Wake")
		check((book.care[id] & (1 << j)) != 0, "care reported to nest")
	for i in 50:
		w._process(.06)
	check(book.care[id] == 7 and child.scale.x > tiny + .2, "lasting growth")
	await _tap("Backpack")
	await _tap("Yuvam")
	await _tap("Su")
	check(game.page == "play" and w.care.state == w.care.WATER, "drink from the nursery")
	w.care.finish(w)


func _race():
	await _tap("Backpack")
	await _tap("Parkur")
	await _tap("Başla")
	check(kit.trip.mode == "course" and not game.screen.map_button.visible, "race instead of map")
	tap_button(game.screen.field.trip_button)
	for j in 23:
		w._process(.05)
	await _tap("Backpack")
	var before: float = kit.trip.time
	check(before > 0. and not w.walking, "race waits in bag")
	await _tap("Parkur")
	await _tap("Devam et")
	check(kit.trip.time == before, "menu time not counted")
	await _tap("Backpack")
	await _tap("İki kişi")
	await process_frame
	check(kit.trip.time == before and not kit.visible, "race frozen during duel")
	game.leave_duel()
	await process_frame
	check(kit.visible and kit.trip.mode == "course", "preserve trip")
	tap_button(game.screen.field.stop_button)
	await process_frame
	check(kit.visible and w.practice.visible and game.screen.map_button.visible, "field restored")


func _storage():
	var path := "user://outdoor_%d_%d.cfg" % [OS.get_process_id(), Time.get_ticks_usec()]
	var data := ConfigFile.new()
	data.set_value("play", "friend", 4)
	data.set_value("prefs", "difficulty", 1)
	data.set_value("route1", "0", true)
	data.set_value("talents", "20", 2)
	data.set_value("outdoors", "egg2", 3)
	data.set_value("outdoors", "growth2", 7)
	data.set_value("outdoors", "name0", -6)
	data.set_value("outdoors", "course4", "broken")
	data.set_value("outdoors", "photo5", 2)
	data.set_value("outdoors", "fossils", 512)
	check(data.save(path) == OK, "fixture")
	var p := Profile.new(path)
	var b = p.collection
	check(p.friend == 4 and p.gems[0] and p.trial_progress(0) == 2, "migrate")
	check(
		(
			b.cracks[2] == 0
			and b.care[2] == 0
			and b.named[0] == 0
			and b.records.is_empty()
			and b.photos.is_empty()
			and b.fossils == 0
		),
		"ignore incomplete data"
	)
	b.fossils = 23
	b.echoes = 511
	b.nights = 29
	b.longest = 189
	b.supplies[4] = 3
	b.cracks[4] = 3
	b.care[4] = 6
	b.stay[4] = true
	b.named[4] = 2
	b.records[89] = 120056
	var sample := Image.create_empty(1920, 1200, false, Image.FORMAT_RGB8)
	sample.fill(Color("3398be"))
	check(not b.capture(Wilds.NAMES.size(), 0, sample) and not b.capture(0, -1, sample), "invalid index")
	check(b.capture(3, 2, sample), "photo storage")
	check(b.capture(3, 4, sample) and b.photos.size() == 1, "replace existing")
	check(not b.capture(3, 0, null) and b.photos[3] == 4, "failed capture retained")
	p.save()
	var again := Profile.new(path)
	var saved = again.collection
	check(again.gems[0] and again.trial_progress(0) == 2, "progress retained")
	check(saved.fossils == 23 and saved.echoes == 511 and saved.nights == 29 and saved.longest == 189, "field totals")
	check(
		(
			saved.supplies[4] == 3
			and saved.cracks[4] == 3
			and saved.named[4] == 2
			and saved.stay[4]
			and saved.care[4] == 6
		),
		"nursery saved"
	)
	check(saved.records[89] == 120056, "records")
	check(
		(
			saved.photos == {3: 4}
			and saved.load_photo(3).get_width() == 1280
			and saved.load_photo(3, true).get_width() == 392
		),
		"reopen bounded JPG"
	)
	DirAccess.remove_absolute(saved._path(3))
	DirAccess.remove_absolute(saved._directory)
	DirAccess.remove_absolute(path)
