extends SceneTree

# A real trip through the menus, growth, landscape seams, a save and a
# restart. The child's own configuration and album are never touched.
const Main = preload("res://game/main.gd")
const Profile = preload("res://game/profile.gd")
const Map = preload("res://game/horizon/geography.gd")
const Book = preload("res://game/catalog.gd")
const Life = preload("res://game/horizon/life.gd")
const SPOTS := [Vector2i.ZERO, Vector2i.UP, Vector2i.LEFT, Vector2i.RIGHT, Vector2i.DOWN, Vector2i(1, -1)]
var app
var checks := 0
var failures := 0
var path := "user://horizon-check-%d.cfg" % OS.get_process_id()
var frames := 0


func _initialize():
	call_deferred("_run")


func check(ok: bool, label: String):
	checks += 1
	if not ok:
		failures += 1
		if failures < 20:
			printerr("FAILED ", label, "   ", app.page)


func click(point: Vector2):
	var hover := InputEventMouseMotion.new()
	hover.position = point
	hover.global_position = point
	root.push_input(hover, true)
	for down in [true, false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.position = point
		event.global_position = point
		event.pressed = down
		root.push_input(event, true)


func tap(key: String):
	var button: Control = app.screen.find_child(key, true, false)
	check(is_instance_valid(button) and button.is_visible_in_tree(), "Visible control " + key)
	if button:
		var bounds := button.get_global_rect()
		check(root.get_visible_rect().encloses(bounds), "Tap inside display " + key)
		click(bounds.get_center())
	await process_frame


func _ready_to_play():
	for i in 9:
		await process_frame
		if app.page == "play":
			break
	check(app.page == "play", "Arrival")
	if app.page != "play":
		quit(1)
		return
	app.profile.reduced_motion = false
	app.world.ground.set_calm(false)
	app.world.process_mode = Node.PROCESS_MODE_DISABLED
	check(app.world.kit != null and app.world.endless and app.world.route.count == 0, "Field kit")
	var land = app.world.land
	check(land.tiles.size() >= 9 and land.tiles.size() + land.pending.size() == 25, "Terrain around spawn")
	for i in 48:
		if land.pending.is_empty():
			break
		land.stream()
		if land.job != -1:
			while not WorkerThreadPool.is_task_completed(land.job):
				OS.delay_msec(1)
	check(land.tiles.size() == 25, "Full view streams in")


func _step(w, dt := .074):
	w._process(dt)
	w.land._process(dt)
	w.actor._process(dt)
	frames += 1


func _drive(w, id: Vector2i):
	w.navigate(id)
	var before: float = w.life.meters
	var previous := Vector2.ZERO
	var closest := INF
	for i in 2000:
		var before_cell: Vector2i = w.land.origin
		var before_at: Vector2 = w.at
		var old_delta: Vector2 = w.destination - before_at
		var old_view: Vector3 = w.camera.position - w.actor.position
		_step(w)
		var p := Map.landmark(id, w.land.origin)
		var d: float = p.distance_to(w.at)
		closest = minf(closest, d)
		if before_cell != w.land.origin:
			var change: Vector2 = w.at + Vector2(w.land.origin - before_cell) * Map.SIDE - before_at
			check(change.length() < 3.3, "Small step across seam")
			check(old_view.distance_to(w.camera.position - w.actor.position) < 9., "Continuous camera")
			if w.tracking():
				check(w.tracking_point.is_equal_approx(p), "Waypoint moved with frame")
				if old_delta.length() > 3.:
					check((w.destination - w.at + change).distance_to(old_delta) < .002, "Preserve destination")
			check(w.land.tiles.size() <= w.land.MAX_TILES, "Tile budget")
			check(w.land.wildlife.size() < 41, "Herd budget")
			check(w.practice.targets.size() == 9, "Recycled targets")
		if d < 5.3:
			w.stop_moving()
			w.cancel_track()
			break
		if i % 12 == 0:
			await process_frame
		if i % 50 == 0:
			if i > 0 and previous.distance_to(w.at) < .07 and w.land.origin == before_cell:
				break
			previous = w.at
	check(closest <= 5.4, "Navigate " + str(id) + "  closest " + str(closest) + " cell " + str(w.land.origin) + " at " + str(w.at))
	check(w.life.meters >= before, "Forward progress")


func _care(w):
	for i in 3:
		w.take_break(i)
		for step in 78 if i == 2 else 29:
			_step(w)
		if i == 2:
			check(app.page == "nap" and w.care.rested, "Completed nap")
			app.wake_up()
			w.process_mode = Node.PROCESS_MODE_DISABLED
		check(w.care.state == -1, "Care completes")
	_step(w)


func _all_stamps(w):
	for id in SPOTS:
		var kind := Map.biome(id)
		await _drive(w, id)
		if w.location != id:
			continue
		match kind:
			1:
				w.ability()
			2:
				if w.route.habitat == Book.Habitat.LAND:
					w.take_break(1)
				else:
					w.action(true)
			4:
				w.action(true)
			5:
				w.scan_path()
		for j in 42:
			_step(w)
		w.action(false)
		check(bool(w.life.stamps & (1 << kind)), "Earned stamp %d for species %d" % [kind, w.actor.kind])
		if kind == 0:
			_care(w)
		if w.life.stage == 1 and w.life.cared == 0:
			_care(w)
		await process_frame
	check(w.life.count() == 6, "Six regional discoveries")
	check(w.life.stage >= 1, "Young stage")


func _family(w):
	var g = w.land
	var family = g.herds.families[Vector2i.ZERO]
	var leader = family.members[0]
	var calf = family.members[1]
	var screen: Vector2 = w.camera.unproject_position(leader.torso.global_position)
	check(w.journey.inspect_animal(w, screen), "Observe a wild animal")
	check(w.life.seen == 1 << leader.kind, "Sightings recorded")
	var start: Vector3 = leader.position
	var baby: Vector3 = calf.position
	var seen := {}
	var distance := 0.
	w.kit.sky.set_time(1)
	for i in 1190:
		g._process(.074)
		seen[leader.activity] = true
		distance = maxf(distance, start.distance_to(leader.position))
	check(seen.has("Su içiyor") and seen.has("Besleniyor") and seen.has("Göç ediyor"), "Herd schedule " + str(seen.keys()))
	check(distance > 12. and baby.distance_to(calf.position) > 3., "Parents and calves walk")
	w.kit.sky.set_time(3)
	for i in 38:
		g._process(.074)
	check(leader.gesture.sleep > .91 and leader.activity == "Uyuyor", "Night rest")
	w.kit.sky.set_time(1)
	for i in 39:
		g._process(.074)
	check(leader.gesture.sleep == .0, "Morning wake")
	w.kit.sky.set_time(0)


func _run():
	var dims := OS.get_environment("DINO_SIZE").split("x")
	root.size = Vector2i(int(dims[0]), int(dims[1])) if dims.size() == 2 else Vector2i(1280, 720)
	root.content_scale_size = Vector2i(1280, 720)
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND
	var old := ConfigFile.new()
	old.set_value("play", "friend", 3)
	old.set_value("prefs", "difficulty", 1)
	old.set_value("route1", "island", 3)
	old.set_value("route1", "0", true)
	old.set_value("route1", "checkpoints", {3: {"found":[1], "at":Vector2(3.3, 8.1)}})
	old.set_value("camp", "0", Vector2(1, 2))
	old.set_value("diopedia", "read", 65536)
	old.set_value("horizon", "5", {"nickname": 14, "meters": NAN, "position": {"cell": INF}})
	old.save(path)
	app = Main.new()
	app.profile = Profile.new(path)
	app.profile.sound = false
	app.profile.economy = true
	app.profile.reduced_motion = true
	root.add_child(app)
	await process_frame
	await process_frame
	check(app.profile.lives.is_empty() and app.profile.friend == 3, "Migration")
	check(app.profile.gems[0] and app.profile.island == 3 and app.profile.checkpoints.has(3), "Initial story")
	await tap("Endless")
	check(app.page == "choose" and app.wild_choice, "Choose for endless mode")
	await tap("Continue")
	check(app.page == "birth" and not app.live_birth(), "Egg")
	await tap("Hatch")
	await tap("Touch")
	await tap("Hatch")
	check(app.page == "name", "Hatched")
	await tap("CustomName")
	await tap("KeyÇ")
	await tap("KeyI")
	await tap("KeyN")
	await tap("KeyA")
	await tap("KeyR")
	await tap("Tamam")
	check(app.draft_name == "Çınar", "Local Turkish name")
	await tap("StartJourney")
	await _ready_to_play()
	var w = app.world
	check(w.life.nickname == "Çınar" and w.life.stage == 0, "Identified baby")
	check(w.actor.scale.x < .7 and w.actor.head.scale.x > w.actor.mature_head.x, "Young proportions")
	check(app.screen.arrow.visible and w.tracking(), "Visible opening arrow")
	click(app.screen.arrow.get_global_rect().get_center())
	check(w.walking, "Follow the first arrow")
	w.stop_moving()
	_family(w)
	await tap("Backpack")
	check(app.page == "passport", "Growth menu")
	await tap("FieldBook")
	await tap("Observed")
	check(app.library.shown == [w.journey.sighting], "Only animals already seen")
	await tap("Entry%d" % w.journey.sighting)
	check(app.page == "entry" and app.screen.has_node("Resume"), "A card is safe to open in the wild")
	app.back()
	app.back()
	await process_frame
	check(app.world == w and app.page == "passport", "Return from Diopedia")
	await tap("Option4")
	check(app.page == "photo" and app.screen.zone == app.profile.collection.OUTSIDE, "Photograph an encounter")
	app.back()
	await process_frame
	check(app.page == "passport" and w.actor.visible, "Close camera")
	await tap("Option0")
	check(app.page == "wild_map" and not app.screen.maps.is_empty(), "Map")
	await tap("Slot0")
	check(not w.life.pins[0].is_empty(), "Remember start")
	await tap("SetCourse")
	check(w.walking and w.tracking(), "Map sets a course")
	w.process_mode = Node.PROCESS_MODE_DISABLED
	await _all_stamps(w)
	print("LAND ", w.life.meters, "m; ", w.life.stage, "  ", w.life.stamps)
	if w.life.stage == 1 and w.life.cared != 7:
		_care(w)
	await _drive(w, Vector2i(3,-4))
	await _drive(w, Vector2i(4,1))
	for i in 33:
		_step(w)
	check(w.life.stage == 2 and w.actor.scale.x > 1., "Adult proportions")
	check(w.actor.head.scale.is_equal_approx(w.actor.mature_head), "Adult head")
	w.skill.recharge = 0.
	w.ability()
	check(w.skill.remaining > w.skill.info.duration, "Adult skill duration")
	w.route.yaw = -.732
	w.pin(2)
	var snapshot: Dictionary = w.life.position.duplicate()
	var total: float = w.life.meters
	check(w.warp(-1) and w.land.origin == Vector2i.ZERO and w.at.distance_to(Vector2.ZERO) < .1, "Return home")
	check(not w.warp(1) and w.warp(2), "Only saved pins")
	check(w.at.distance_to(snapshot.at) < .02 and w.land.origin == snapshot.cell, "Exact location")
	check(w.life.meters == total, "Warp gives no progress")
	w.kit.sky.set_sky(2)
	app.pause()
	app.go("home")
	await process_frame
	app.profile = Profile.new(path)
	app.audio.profile = app.profile
	check(app.profile.island == 3 and app.profile.gems[0] and app.profile.checkpoints[3].found == [1], "Keep story")
	check(app.profile.camps[0] == Vector2(1, 2) and app.profile.read_pages == (65536 | app.profile.observations()), "Keep camp and book")
	app.begin_wild(3)
	await _ready_to_play()
	w = app.world
	check(w.life.nickname == "Çınar" and w.life.stage == 2 and w.life.stamps == 63, "Persist after restart")
	check(w.land.origin == snapshot.cell and w.at.distance_to(snapshot.at) < .02, "Continue from last region")
	check(absf(w.route.yaw - snapshot.yaw) < .01 and w.kit.sky.sky_choice == 2, "Yaw and weather")
	check(w.life.pins[2].cell == snapshot.cell, "Keep distant pin")
	app.challenge()
	check(app.page == "duel" and w.land.match_active and not w.land.wildlife[0].visible, "Friendly duel")
	app.leave_duel()
	check(app.page == "play" and app.world == w and not w.land.match_active, "Return from duel")
	for id in [1, 2]:
		app.go("home")
		await process_frame
		app.profile.reduced_motion = true
		app.begin_wild(id)
		check(app.page == "birth" and app.live_birth() == (id == 2), "Species birth " + str(id))
		for i in 3:
			app.screen._tap()
		app.name_animal()
		await _ready_to_play()
		w = app.world
		check(w.life.meters == 0. and w.life.pins[0].is_empty(), "Independent progress")
		await _all_stamps(w)
		print("HABITAT ", id, " ", w.life.meters, "m; ", w.life.stage, "  ", w.life.stamps)
	app.go("home")
	await process_frame
	app.profile = Profile.new(path)
	check(app.profile.lives.size() == 3, "Independent lives in save")
	check(app.profile.life_for(3).stage == 2, "Adult survives switching")
	check(app.profile.observations() > 0, "Shared sightings survive switching")
	DirAccess.remove_absolute(path)
	if failures == 0:
		print("PASS horizon ", checks, " checks ", frames, " steps ", root.size)
	quit(int(failures > 0))
