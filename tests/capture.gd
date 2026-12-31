extends SceneTree
const Game = preload("res://main.tscn")
const Profile = preload("res://game/profile.gd")
var game
var output = OS.get_environment("SHOTS")


func _initialize():
	if output.is_empty():
		output = ProjectSettings.globalize_path("user://captures")
	call_deferred("_run")


func snap(tag, frames = 5):
	for i in frames:
		await RenderingServer.frame_post_draw
	var photo = root.get_texture().get_image()
	var dest: String = output.path_join(str(tag))
	var err: int = (
		photo.save_jpg(dest + ".jpg", 0.91) if OS.get_environment("DINO_JPEG") == "1" else photo.save_png(dest + ".png")
	)
	if err != OK:
		push_error("Capture failed for " + dest)
		quit(1)
	print(
		"PHOTO ",
		tag,
		" ",
		photo.get_size(),
		" primitives ",
		Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME),
		" draws ",
		Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)
	)


func _field_photos():
	const Book = preload("res://game/catalog.gd")
	game.profile.friend = Book.Friend.BONCUK
	game.explore(Book.Island.VALLEY)
	await snap("kontroller", 3)
	game.challenge()
	await snap("duello", 3)
	game.leave_duel()
	# Same lens and lighting for the resting jaw and the peak of a call.
	var world = game.world
	var rex = world.actor
	world.set_process(false)
	world.practice.hide()
	rex.set_process(false)
	rex.rotation.y = 1.28
	game.screen.hide()
	world.camera.fov = 30.
	for calling in [false, true]:
		rex.gesture.attack(.29 if calling else 0.)
		rex._pose(.04)
		var focus: Vector3 = rex.head.global_position + Vector3(.385, -.066 if calling else 0., 0.)
		world.camera.look_at_from_position(focus + Vector3(0., .17, 3.275), focus)
		await snap("kukreme" if calling else "nefes", 3)


func _run():
	seed(514001)
	DirAccess.make_dir_recursive_absolute(output)
	game = Game.instantiate()
	game.profile = Profile.new("")
	game.profile.sound = false
	root.add_child(game)
	await snap("home")
	game.go("choose")
	await snap("choose")
	game.go("species", 3)
	await snap("species")
	game.go("lengths", 3)
	await snap("compare")
	game.go("choose", 1)
	await snap("chooseB")
	game.go("map")
	await snap("map")
	game.visit(0)
	await snap("visit")
	game.start(0, true, true)
	await snap("tracks")
	game.world.ability()
	await snap("scent")
	game.go("map")
	await process_frame
	game.start(0)
	await snap("trex")
	game.open_survey()
	await snap("chart")
	game.go("map")
	await process_frame
	for i in 6:
		game.profile.friend = i
		game.profile.gems.fill(true)
		game.start([0, 1, 2, 3, 4, 0][i])
		await snap(i)
		game.go("home")
		await process_frame
	await _field_photos()
	game.queue_free()
	await process_frame
	quit()
