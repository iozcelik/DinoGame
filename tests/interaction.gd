extends SceneTree
# Drive the public UI and let the actual animation callbacks advance each
# mission. Test profiles never touch the child's saved expedition.
const Scene = preload("res://main.tscn")
const Profile = preload("res://game/profile.gd")
const Route = preload("res://game/route.gd")
const Menu = preload("res://game/menus.gd")

var game
var screen_size: Vector2
var assertions := 0
var failed := false


func _initialize():
	call_deferred("_run")


func check(ok: bool, note: String):
	assertions += 1
	if not ok:
		printerr("FAILED ", note, " on ", game.page)
		failed = true
		quit(1)


func click(point: Vector2):
	# Android also supplies an emulated mouse for standard Godot buttons.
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


func tap_button(button: Control):
	click(button.get_global_rect().get_center())


func finger(id: int, point: Vector2, down: bool, canceled := false):
	var event := InputEventScreenTouch.new()
	event.index = id
	event.position = point
	event.pressed = down
	event.canceled = canceled
	root.push_input(event, true)


func _run():
	var dims := OS.get_environment("DINO_SIZE").split("x")
	root.size = Vector2i(int(dims[0]), int(dims[1])) if dims.size() == 2 else Vector2i(1280, 800)
	root.content_scale_size = Vector2i(1280, 720)
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND
	screen_size = root.get_visible_rect().size
	seed(6114)
	game = Scene.instantiate()
	game.profile = Profile.new("")
	game.profile.sound = false
	game.profile.reduced_motion = true
	root.add_child(game)
	await process_frame
	await process_frame
	check(game.page == "home", "home")
	click(Vector2(171, screen_size.y - 65))
	await process_frame
	check(game.page == "level", "level button")
	click(screen_size * 0.5 + Vector2(0, 143))
	await process_frame
	check(game.page == "home" and game.profile.difficulty == 2, "expert choice")
	click(Vector2(171, screen_size.y - 65))
	await process_frame
	click(screen_size * 0.5 + Vector2(0, 21))
	await process_frame
	check(game.profile.difficulty == 1, "explorer choice")
	click(screen_size * Vector2(0.5, 0.804))
	await process_frame
	check(game.page == "choose", "play button")
	click(screen_size * 0.5 - Vector2(377, 2))
	await process_frame
	check(game.page == "map" and game.profile.friend == 0, "friend selection")
	click(screen_size * Menu.MAP_SPOTS[4])
	await process_frame
	check(game.page == "closed", "locked island")
	game.back()
	await process_frame
	click(screen_size * Menu.MAP_SPOTS[0])
	await process_frame
	check(game.page == "play", "open first island")
	var world = game.world
	world.set_process(false)
	var hud = game.screen
	hud._process(0.03)
	var first: int = world.route.target()
	var mark: Control = hud.marks[first]
	check(mark.visible, "first sign readable")
	finger(2, hud.stick_center + Vector2.UP * 49, true)
	finger(3, hud.jump_center, true)
	check(world.rising and world.axis.y < -0.6, "two touches")
	finger(3, hud.jump_center, false, true)
	finger(2, hud.stick_center, false, true)
	check(not world.rising and world.axis.is_zero_approx(), "touch cancellation")
	var on_sign := mark.get_global_rect().get_center()
	finger(0, on_sign, true)
	finger(0, on_sign, false)
	check(world.walking, "touch to walk")
	for tick in 110:
		world._process(1.0 / 30.0)
		world.actor._process(1.0 / 30.0)
		if not world.route.found.is_empty():
			break
	check(world.route.found == [first], "first pickup")
	var start_yaw: float = world.route.yaw
	var center := screen_size * 0.5
	finger(2, center, true)
	var motion := InputEventScreenDrag.new()
	motion.index = 2
	motion.position = center + Vector2(109, 48)
	motion.relative = Vector2(109, 48)
	root.push_input(motion, true)
	finger(2, motion.position, false)
	check(absf(world.route.yaw - start_yaw) > 0.4, "orbit")
	click(screen_size * Vector2(1, 0) + Vector2(-171, 67))
	check(is_zero_approx(world.route.yaw), "compass")
	click(Vector2(71, 67))
	await process_frame
	check(game.page == "pause", "pause")
	click(center + Vector2(0, -61))
	await process_frame
	check(game.page == "play" and world.route.found == [first], "resume")
	game._notification(Node.NOTIFICATION_APPLICATION_PAUSED)
	await process_frame
	check(game.page == "pause", "background pause")
	game.back()
	await process_frame
	check(game.page == "play", "return")
	game.go("map")
	await process_frame
	check(game.profile.checkpoints[0].found == [first], "progress kept")
	game.profile.set_difficulty(2)
	game.profile.gems.fill(true)
	for island in 5:
		await puzzle(island)
		if failed:
			return
	game.queue_free()
	await process_frame
	await process_frame
	print("PASS interaction ", assertions, " checks ", root.size)
	quit(1 if failed else 0)


func puzzle(zone: int):
	game.profile.checkpoints[zone] = {
		"phase": Route.STEPS[zone].size() - 2, "at": Route.SPAWN, "found": [], "seed": 413
	}
	game.start(zone)
	await process_frame
	check(game.page == "puzzle", "puzzle")
	var activity = game.screen
	match zone:
		0:
			var board = activity.board
			tap_button(board.tiles[0])
			var other := 1
			while board.deck[other] == board.deck[0]:
				other += 1
			tap_button(board.tiles[other])
			check(board.locked and board.pairs.is_empty(), "not a match")
			await create_timer(1.03).timeout
			check(not board.locked and board.revealed == -1, "cards reset")
			for id in 6:
				var file := "res://art/voice/fossil%d.ogg" % id
				check(ResourceLoader.exists(file), "fossil name")
				tap_button(board.tiles[board.deck.find(id)])
				tap_button(board.tiles[board.deck.rfind(id)])
				await process_frame
				check(board.pairs.has(id), "matching fossil")
		1, 2, 3:
			if zone == 3:
				for i in 600:
					if not activity.locked:
						break
					await process_frame
				check(not activity.locked, "wait for mushroom demonstration")
			for j in activity.answers.size():
				var answer: int = activity.answers[j]
				var target: int = activity.choices.find(answer)
				check(target >= 0, "choice")
				tap_button(activity.buttons[target])
				await process_frame
				check(activity.index == j + 1, "accepted selection")
		4:
			var board = activity.board
			for i in board.tiles.size():
				for j in 3:
					if board.locked or board.river.cells[i] == board.river.solution[i]:
						break
					tap_button(board.tiles[i].get_parent())
					await process_frame
			check(board.river.complete, "connected water")
	for i in 180:
		if game.page != "puzzle":
			break
		await process_frame
	check(game.page == "play", "automatic transition")
	check(game.world.route.step == ("tree" if zone == 4 else "gem"), "reward appears")
	game.go("map")
	await process_frame
