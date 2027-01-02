extends SceneTree
# Run under an OpenGL display with SHOTS pointing to a temporary directory.
const Main = preload("res://game/main.gd")
const Profile = preload("res://game/profile.gd")
const Map = preload("res://game/horizon/geography.gd")
var app
var out := OS.get_environment("SHOTS")


func _initialize():
	call_deferred("_run")


func shoot(key: String):
	for i in 2:
		await process_frame
	await RenderingServer.frame_post_draw
	var shot := root.get_texture().get_image()
	var path := out.path_join(key + ".png")
	if shot.save_png(path) != OK:
		quit(1)
	if OS.get_environment("DINO_GALLERY") == "1":
		if shot.save_webp(out.path_join(key + ".webp"), false, .9) != OK:
			quit(1)
	print("SHOT ", key, " ", app.page, " ", Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),
		" ", Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))


func _run():
	if out.is_empty():
		quit(1)
		return
	root.content_scale_size = Vector2i(1280, 720)
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND
	app = Main.new()
	app.profile = Profile.new("")
	app.profile.friend = 3
	app.profile.economy = true
	app.profile.sound = false
	app.profile.reduced_motion = true
	root.add_child(app)
	var only := OS.get_environment("DINO_SHOTS")
	if only.is_empty() or only == "birth":
		await shoot("home")
		app.choose_wild()
		await shoot("choice")
		app.choose(3)
		await shoot("egg")
		app.screen._tap()
		app.screen._tap()
		await shoot("crack")
		app.screen._tap()
		await shoot("name")
		app.screen._keyboard()
		await shoot("keys")
		app.screen._close_keys()
		app.name_animal()
		await process_frame
		await process_frame
		await process_frame
		if only == "birth":
			quit()
			return
	else:
		app.profile.life_for(3).nickname = "Çınar"
		app.launch_wild()
		for i in 4:
			await process_frame
	app.profile.reduced_motion = false
	var w = app.world
	w.ground.set_calm(false)
	if only.is_empty() or only == "game" or only == "pages":
		await shoot("entry")
		app.open_pack()
		await shoot("passport")
		app.open_book()
		await shoot("book")
		app.back()
		app.open_quest()
		await shoot("adventure")
		app.back()
		app.screen._option(0)
		app.screen._pin(0)
		await shoot("survey")
		if only == "pages":
			quit()
			return
		app.back()
		w.land.weather.set_time(3)
		for i in 70:
			w.land._process(.05)
			for animal in w.land.wildlife:
				animal._process(.05)
		await shoot("night")
		w.land.weather.set_time(1)
		app.pause()
		app.go("map")
		await shoot("islands")
	if only.is_empty() or only == "places":
		if not is_instance_valid(app.world):
			app.wild_choice = true
			app.launch_wild()
			for i in 4:
				await process_frame
		w = app.world
		var i := 0
		for id in [Vector2i.UP, Vector2i.LEFT, Vector2i.RIGHT, Vector2i.DOWN, Vector2i(1, -1)]:
			var cell: Vector2i = id * 2
			var p := Map.landmark(id, cell) + Vector2(0., 14.)
			var shift := Map.shift(p)
			w.life.pins[0] = {"cell": cell + shift, "at": p - Vector2(shift) * Map.SIDE, "yaw": 0.}
			w.warp(0)
			w.camera_pitch = .087
			w._camera(true)
			w.land.weather.set_time(1)
			w.care.notice = .0
			app.screen.tip.hide()
			i += 1
			await shoot("place%d" % i)
	if only == "story":
		w.kit.sky.set_time(1)
		w.kit.sky.set_sky(1)
		app.open_quest()
		w.trek.resume()
		await shoot("route")
		# Frame the restored spring for the gallery. The traversal and
		# restoration itself are covered separately by horizon_trek.
		while not w.trek.final_stop():
			w.trek._advance()
		var id: Vector2i = w.trek.path.back()
		var cell := id * 2
		var pool := Map.landmark(id, cell) + Map.POOL
		w.life.pins[0] = {"cell": cell, "at": pool + Vector2(0., 4.4), "yaw": 0.}
		w.warp(0)
		w.trek._advance()
		for i in 67:
			w._process(.06)
			w.land._process(.06)
		w.camera_pitch = .12
		w._camera(true)
		w.footfall.contact(w._surface(w.at), 1., 0.)
		w.footfall.tick(.17, .0)
		await shoot("spring")
	if only.is_empty() or only == "other":
		for kind in [2,1,5,20,0,36]:
			app.go("home")
			await process_frame
			app.profile.reduced_motion = true
			app.begin_wild(kind)
			if kind == 2:
				await shoot("swim")
			for _tap in 3:
				app.screen._tap()
			app.name_animal()
			for i in 4:
				await process_frame
			app.profile.reduced_motion = false
			app.world.ground.set_calm(false)
			await shoot("species%d" % kind)
	quit()
