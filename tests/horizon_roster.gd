extends SceneTree
# Exercise every body plan, hatch state, rig, skill and attack in the same
# process. Each departure must also let the previous landscape be freed.
const Main = preload("res://game/main.gd")
const Profile = preload("res://game/profile.gd")
const Book = preload("res://game/catalog.gd")
const Map = preload("res://game/horizon/geography.gd")
var checks := 0
var failures := 0
var kind := -1
var path := "user://roster-check-%d.cfg" % OS.get_process_id()
var app
var peak := 0
var initial := 0
var cells := 0


func _initialize():
	call_deferred("_run")


func check(ok: bool, label: String):
	checks += 1
	if ok:
		return
	failures += 1
	if failures < 24:
		printerr("FAILED ", label, " · species ", kind)


func _start(id: int):
	app.profile.reduced_motion = true
	app.begin_wild(id)
	check(app.page == "birth", "Species arrival")
	for i in 3:
		app.screen._tap()
	check(app.page == "name", "After three taps")
	app.name_animal()
	for i in 8:
		await process_frame
		if app.page == "play":
			break
	var w = app.world
	check(w != null and app.page == "play", "Play")
	w.process_mode = Node.PROCESS_MODE_DISABLED
	app.profile.reduced_motion = false
	w.land.set_calm(false)
	return w


func _drive(w):
	check(w.endless and w.actor.kind == kind and w.life.stage == 0, "Baby of chosen species")
	check(w.land.tiles.size() >= 9 and w.land.tiles.size() + w.land.pending.size() == 25 and w.land.origin == Vector2i.ZERO, "Spawn tiles")
	check(w.land.mode == Book.FRIENDS[kind].mode, "Chosen habitat")
	var c := w.land.origin as Vector2i
	w.ability()
	check(w.skill.remaining > .0, "Signature talent")
	check(w.practice.strike(w), "Signature action")
	w.axis = Vector2.UP
	for i in 190:
		if i % 40 == 1:
			w.action(true)
		if i % 40 == 13:
			w.action(false)
		w._process(.077)
		w.land._process(.077)
		w.actor._process(.077)
		if w.land.origin != c:
			cells += 1
			c = w.land.origin
		if i % 10 == 0:
			check(w.actor.position.is_finite() and w.camera.position.is_finite(), "Finite coordinates")
			check(Map.shift(w.at) == Vector2i.ZERO, "Floating origin")
			check(w.land.tiles.size() <= 25 and w.land.tiles.size() >= 9, "Bounded streaming")
			check(w.practice.targets.size() == 9, "Bounded targets")
			check(w.land.wildlife.size() <= 48, "Bounded herds")
	w.rest()
	check(w.life.meters > 12., "Movement")
	w.pin(0)
	var earned: float = w.life.meters
	var remote := Vector2i(-73250000 + kind * 713, 125230714 - kind * 319)
	w.life.pins[2] = {"cell": remote, "at": Vector2.ZERO, "yaw": -.75}
	check(w.warp(2) and w.land.origin == remote, "Visit faraway location")
	check(w.actor.position.is_finite() and w.actor.position.length() < 88., "Remote precision")
	check(w.warp(0) and w.life.meters == earned, "Return without distance credit")
	check(w.land.tiles.size() >= 9 and w.land.tiles.size() + w.land.pending.size() == 25 and w.land.job == -1, "No old job after fast travel")
	w.save_position()


func _run():
	root.size = Vector2i(1920, 1200)
	root.content_scale_size = Vector2i(1280, 720)
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND
	app = Main.new()
	app.profile = Profile.new(path)
	app.profile.sound = false
	app.profile.economy = true
	root.add_child(app)
	await process_frame
	for id in Book.COUNT:
		kind = id
		var w = await _start(id)
		_drive(w)
		app.go("home")
		await process_frame
		await process_frame
		check(not is_instance_valid(w), "Previous world released")
		var live := get_node_count()
		if id == 0:
			initial = live
		peak = maxi(peak, live)
		check(live < initial + 20, "No accumulating terrain")
		if (id + 1) % 6 == 0:
			print("ROSTER ", id + 1, " · nodes ", live, " · crossings ", cells)
	var saved := Profile.new(path)
	check(saved.lives.size() == Book.COUNT, "All lives in one save")
	for id in Book.COUNT:
		var data = saved.life_for(id)
		check(not data.nickname.is_empty() and data.meters > 12., "Resumable life")
		check(data.position.cell == data.pins[0].cell and data.pins[2].cell.x < -73000000, "Independent pins")
	DirAccess.remove_absolute(path)
	if failures == 0:
		print("PASS horizon_roster ", Book.COUNT, " species ", checks, " checks ", cells, " crossings ", peak, " nodes at home")
	quit(int(failures > 0))
