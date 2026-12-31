extends "res://tests/interaction.gd"

# The two hands share a touchscreen but not a mouse cursor.
const Duel = preload("res://game/duel.gd")


func _run():
	var dims := OS.get_environment("DINO_SIZE").split("x")
	root.size = Vector2i(int(dims[0]), int(dims[1])) if dims.size() == 2 else Vector2i(1280, 800)
	screen_size = root.get_visible_rect().size
	game = Scene.instantiate()
	game.profile = Profile.new("")
	game.profile.sound = false
	root.add_child(game)
	for id in [3, 1, 5]:
		game.profile.friend = id
		game.profile.set_difficulty(id % 3)
		game.explore(0)
		game.challenge()
		var duel = game.match_game
		duel.set_process(false)
		await process_frame
		tap_button(game.screen.lobby.get_node("Mode"))
		await process_frame
		var hud = game.screen
		check(duel.local and hud.pair_buttons.size() == 4, "two pairs of controls")
		for i in 4:
			var a: Rect2 = hud.pair_buttons[i].get_global_rect()
			check(Rect2(Vector2.ZERO, screen_size).encloses(a), "inside screen")
			for j in i:
				check(not a.intersects(hud.pair_buttons[j].get_global_rect()), "distinct targets")
		tap_button(hud.lobby.get_node("Begin"))
		await process_frame
		_press(0, 0, true)
		check(duel.answers == [-1, -1], "no early star")
		_press(0, 0, false)
		_next(duel)
		_press(0, duel.cue, true)
		_press(1, duel.cue, true)
		_press(0, duel.cue, false)
		_press(1, duel.cue, false)
		_next(duel)
		check(duel.score == [1, 1], "simultaneous taps")
		check(duel.cue == Duel.GUARD and duel.rounds == 1, "a shared star still leads to the second sign")
		_press(0, 1 - duel.cue, true)
		_press(0, 1 - duel.cue, false)
		_press(0, duel.cue, true)
		_press(0, duel.cue, false)
		_press(1, duel.cue, true)
		_press(1, duel.cue, false)
		_next(duel)
		check(duel.score == [1, 2], "first answer per player")
		_press(0, duel.cue, true)
		_press(0, duel.cue, false)
		duel._process(.073)
		game.pause()
		await process_frame
		check(game.page == "pause" and duel.score == [1, 2], "pause freezes shared window")
		game.resume()
		await process_frame
		duel._process(.073)
		_press(1, duel.cue, true)
		_press(1, duel.cue, false)
		_next(duel)
		check(duel.score == [2, 2], "late answer")
		duel._process(.01)
		duel.timer = duel.duration
		duel._process(.03)
		_next(duel)
		check(duel.score == [2, 2], "neither player tapped")
		_press(1, duel.cue, true)
		duel._process(.052)
		_press(0, duel.cue, true)
		_press(0, duel.cue, false)
		_press(1, duel.cue, false)
		_next(duel)
		check(duel.score == [3, 3] and duel.phase == Duel.Phase.FINISHED, "joint win")
		tap_button(game.screen.result.get_node("Replay"))
		_next(duel)
		for turn in 3:
			_press(1, duel.cue, true)
			_press(1, duel.cue, false)
			_next(duel)
		check(duel.score == [0, 3] and game.screen.outcome.text == "Sağ kazandı!", "second player win")
		game.back()
		game.resume()
		await process_frame
		tap_button(game.screen.result.get_node("Return"))
		await process_frame
		check(game.page == "play" and game.world.camera.current, "back to the island")
		game.go("map")
		await process_frame
	game.queue_free()
	await process_frame
	await process_frame
	print("PASS partners %d checks %s" % [assertions, root.size])
	quit(1 if failed else 0)


func _press(side: int, move: int, pressed: bool):
	var p: Vector2 = game.screen.pair_buttons[side * 2 + move].get_global_rect().get_center()
	finger(2 + side, p, pressed)


func _next(d):
	for i in 140:
		if d.phase == Duel.Phase.FINISHED or (d.phase == Duel.Phase.SIGNAL and d.first < 0.):
			break
		d._process(.06)
	game.screen._process(0.)
