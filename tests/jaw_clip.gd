extends SceneTree

# A close view of the same breathing, call and meal poses seen in the field.
# Record at 24 fps with a temporary profile, the HUD and practice discs hidden.
const Game = preload("res://main.tscn")
const Profile = preload("res://game/profile.gd")
const Book = preload("res://game/catalog.gd")
const Care = preload("res://game/care.gd")
const FPS := 24.
const CALL := 42


func _initialize():
	call_deferred("_run")


func _run():
	seed(50743)
	var game = Game.instantiate()
	game.profile = Profile.new("")
	game.profile.narration = false
	game.profile.friend = Book.Friend.BONCUK
	root.add_child(game)
	game.explore(Book.Island.VALLEY)
	game.screen.hide()
	game.audio.quiet = true
	var w = game.world
	var rex = w.actor
	w.set_process(false)
	w.practice.hide()
	rex.set_process(false)
	rex.rotation.y = 1.31
	w.camera.fov = 30.
	var focus: Vector3
	for frame in 240:
		match frame:
			CALL:
				game.audio.effect("call", rex.kind)
			82:
				w.care.begin(w, Care.FOOD)
			148:
				w.care.begin(w, Care.WATER)
		w.care.tick(w, 1. / FPS)
		rex.gesture.attack(maxf(0., (frame - CALL) / FPS))
		rex._process(1. / FPS)
		var meal := smoothstep(59., 87., frame) * (1. - smoothstep(189., 227., frame))
		var orbit := .44 - .56 * smoothstep(0., 72., frame) + .35 * smoothstep(126., 231., frame)
		var distance := 3.53 + 1.28 * meal
		var center: Vector3 = rex.head.to_global(Vector3(0., -.06 - meal * .11, .335 + meal * .118))
		focus = center if frame == 0 else focus.lerp(center, .235)
		w.camera.look_at_from_position(focus + Vector3(sin(orbit), .05, cos(orbit)) * distance, focus)
		if frame == 233:
			game.profile.sound = false
		elif frame >= 218 and frame < 233:
			AudioServer.set_bus_volume_db(0, linear_to_db((233. - frame) / 15.))
		await process_frame
	print("PASS jaw clip")
	quit()
