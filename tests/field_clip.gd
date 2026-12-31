extends SceneTree

# Record actual play with --write-movie and --fixed-fps 24. The synthetic
# fingers use the HUD's normal input path. A fresh profile leaves saves alone.
const Game = preload("res://main.tscn")
const Profile = preload("res://game/profile.gd")
const Book = preload("res://game/catalog.gd")
const Duel = preload("res://game/duel.gd")
var game
var frame := 0


func _initialize():
	call_deferred("_run")


func _frames(n: int):
	for i in n:
		await process_frame
		frame += 1


func _touch(id: int, where: Vector2, down: bool):
	var event := InputEventScreenTouch.new()
	event.index = id
	event.position = where
	event.pressed = down
	root.push_input(event, true)


func _tap(point: Vector2):
	_touch(3, point, true)
	_touch(3, point, false)


func _run():
	seed(50743)
	game = Game.instantiate()
	game.profile = Profile.new("")
	game.profile.narration = false
	game.profile.friend = Book.Friend.BONCUK
	root.add_child(game)
	game.explore(Book.Island.VALLEY)
	await _frames(18)
	print("FIELD ", frame)
	_tap(game.screen.field.attack_center)
	await _frames(42)
	for i in 3:
		_tap(game.screen.field.care_buttons[i].get_global_rect().get_center())
		print("CARE ", i, " ", frame)
		await _frames(49 if i < 2 else 56)
	game.wake_up()
	await _frames(12)
	var hud = game.screen
	_tap(hud.field.run_center)
	var steering: Vector2 = hud.stick_center + Vector2(55, -36)
	_touch(1, steering, true)
	await _frames(9)
	_tap(hud.jump_center)
	print("JUMP ", frame)
	await _frames(19)
	_touch(1, steering, false)
	await _frames(16)
	game.challenge()
	var duel = game.match_game
	duel.rng.seed = 512
	await _frames(35)
	game.profile.narration = true
	duel.begin()
	for i in 3:
		while duel.phase != Duel.Phase.SIGNAL:
			await _frames(1)
		print("TURN ", i, " ", frame)
		await _frames(19)
		var choice: Button = game.screen.attack if duel.cue == Duel.ATTACK else game.screen.defend
		choice.pressed.emit()
		while duel.phase == Duel.Phase.EXCHANGE:
			await _frames(1)
	# Let the full four-second victory line play before fading out. Keep
	# the result on screen while Movie Maker drains the last audio buffers.
	await _frames(106)
	for i in range(1, 9):
		AudioServer.set_bus_volume_db(0, linear_to_db(1. - float(i) / 9.))
		await _frames(1)
	game.profile.sound = false
	await _frames(7)
	print("FRAMES ", frame, " score ", duel.score)
	quit()
