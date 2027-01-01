extends SceneTree
# End-to-end deterministic traversal. The player is steered with the same
# movement and action code as the HUD. Never teleport or award a pickup.
const Book = preload("res://game/catalog.gd")
const Game = preload("res://main.tscn")
const Profile = preload("res://game/profile.gd")
const Route = preload("res://game/route.gd")
const Wilds = preload("res://game/wilds.gd")
const River = preload("res://game/river.gd")
var game
var total := 0
var checks := 0
var height_gates := 0
var tasks := 0
var failed := false
var trace := ""
var travel_seconds := 0.
var travel_metres := 0.
var timed_runs := [[], [], []]
var trail_taps := 0


func _initialize():
	call_deferred("_run")


func expect(ok: bool, message: String):
	checks += 1
	if ok:
		return
	failed = true
	printerr("FAILED ", trace, " ", message)
	quit(1)


func _test_books():
	var path := "user://test_dino_%s.cfg" % OS.get_process_id()
	var local := Profile.new(path)
	expect(local.difficulty == 1, "default explorer")
	for tier in [1, 0, 2]:
		local.set_difficulty(tier)
		local.island = tier
		var trip := Route.new(local)
		trip.take(trip.target())
		trip.yaw = 0.67
		trip.save()
		local.gems[tier] = true
		local.hats[0] = tier
		local.save()
	var loaded := Profile.new(path)
	for tier in 3:
		loaded.set_difficulty(tier)
		var saved := Route.new(loaded)
		expect(loaded.island == tier and loaded.gems[tier] and loaded.gems.count(true) == 1, "tier progress")
		expect(loaded.unlocked(1) and loaded.unlocked(0) and loaded.unlocked(2), "shared cosmetics")
		expect(saved.found.size() == 1 and is_equal_approx(saved.yaw, 0.67), "checkpoint recovery")
		expect(saved.points == Route.new(loaded).points, "saved scatter")
		expect(not loaded.festival_open(), "festival locked")
	DirAccess.remove_absolute(path)


func _test_boards():
	for tier in 3:
		for n in 220:
			var test := River.new(tier, n)
			expect(not test.complete, "already solved")
			expect(test.valid_state(test.cells), "river state")
			var resumed := River.new(tier, n, test.cells)
			expect(resumed.cells == test.cells and resumed.solution == test.solution, "board reload")
			for i in test.cells.size():
				for r in 3:
					if test.complete or test.cells[i] == test.solution[i]:
						break
					test.turn(i)
			expect(test.complete, "river unreachable")


func _run():
	var run_seed := OS.get_environment("DINO_SEED")
	seed(run_seed.to_int() if run_seed.is_valid_int() else 513391)
	var screen_size := OS.get_environment("DINO_SIZE").split("x")
	root.size = (Vector2i(int(screen_size[0]), int(screen_size[1])) if screen_size.size() == 2 else Vector2i(1280, 720))
	root.content_scale_size = Vector2i(1280, 720)
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND
	_test_books()
	_test_boards()
	game = Game.instantiate()
	game.profile = Profile.new("")
	game.profile.sound = false
	root.add_child(game)
	await process_frame
	print("DISPLAY ", root.size, " logical ", root.get_visible_rect().size)
	expect(root.get_visible_rect().size.x >= 1279 and root.get_visible_rect().size.y >= 719, "viewport")
	game.start(4)
	expect(game.page == "closed", "festival gate")
	game.back()
	game.go("level")
	game.choose_level(2)
	expect(game.page == "map" and game.profile.difficulty == 2, "mode picker")
	game.go("home")
	var count := Book.COUNT if OS.get_environment("DINO_ALL") == "1" else Book.ABILITIES.size()
	for tier in [1, 2, 0]:
		for id in count:
			var data := Profile.new("")
			data.sound = false
			data.set_difficulty(tier)
			data.reduced_motion = id == 4 and tier == 1
			game.profile = data
			game.audio.profile = data
			game.choose(id)
			for zone in 5:
				trace = "tier=%d,friend=%d,zone=%d" % [tier, id, zone]
				travel_seconds = 0.
				travel_metres = 0.
				game.start(zone)
				expect(game.page == "play", "entry")
				var world = game.world
				world.set_process(false)
				for phase in Route.STEPS[zone].size():
					trace = "tier=%d,friend=%d,zone=%d,step=%s" % [tier, id, zone, world.route.step]
					expect(world.route.phase == phase, "unexpected phase")
					expect(
						ResourceLoader.exists("res://art/voice/" + world.route.task_voice() + ".ogg"),
						"missing narration"
					)
					if world.route.step in Route.PUZZLES:
						puzzle()
					else:
						travel(world)
					if failed:
						return
					tasks += 1
				# Only actual travel, including the few seconds spent observing
				# the animals, contributes. Puzzles and menus never run the clock.
				timed_runs[tier].append(travel_seconds)
				print("PACE ", tier, " ", id, " ", zone, " ", roundi(travel_seconds), " ", roundi(travel_metres))
				expect(travel_metres > 1130., "too little exploration")
				expect(travel_seconds >= 235. and travel_seconds <= 372., "unexpected duration")
				expect(game.page == "won" and data.gems[zone] and not data.checkpoints.has(zone), "finish + badge")
				if zone == 4:
					game.dance()
					expect(game.page == "dance" and world.followers.size() == 4, "ensemble")
					world.dance_note(3)
				game.roam()
				expect(game.page == "play" and world.route.step == "roam", "free roam")
				game.pause()
				game.back()
				expect(game.page == "play", "resume")
				game.go("map")
				await process_frame
				total += 1
			expect(data.gems.count(true) == 5 and data.festival_open(), "campaign")
			print("RUN ", tier, " / ", id, " complete ", total)
	expect(total == count * 15 and height_gates > 200, "matrix")
	for tier in 3:
		var samples: Array = timed_runs[tier]
		var mean: float = samples.reduce(func(a, b): return a + b) / samples.size()
		expect(samples.size() == count * 5 and mean >= 266. and mean <= 334., "five-minute walks")
		print(
			"PASS pace ",
			tier,
			" / ",
			roundi(samples.min()),
			"–",
			roundi(samples.max()),
			" s, mean ",
			roundi(mean),
			" s"
		)
	print("PASS ", trail_taps, " trail waypoints via HUD")
	game.queue_free()
	await process_frame
	await process_frame
	print(
		"PASS ",
		total,
		" islands, ",
		tasks,
		" stages, ",
		height_gates,
		" height gates, ",
		checks,
		" assertions ",
		root.size
	)
	quit(1 if failed else 0)


func puzzle():
	var screen = game.screen
	var route = game.world.route
	expect(game.page == "puzzle", "puzzle transition")
	if route.step == "river":
		var board = screen.board
		board.turn(0)
		var partial = board.river.cells.duplicate()
		game.pause()
		game.resume()
		board = game.screen.board
		expect(board.river.cells == partial, "channel persistence")
		for i in board.tiles.size():
			for t in 3:
				if board.locked or board.river.cells[i] == board.river.solution[i]:
					break
				board.turn(i)
		expect(board.river.complete and board.locked, "channel puzzle")
	elif route.step == "fossils":
		var board = screen.board
		board.flip(0)
		var other := 1
		while board.deck[0] == board.deck[other]:
			other += 1
		board.flip(other)
		expect(board.locked and board.pairs.is_empty(), "wrong pair")
		game.pause()
		game.resume()
		board = game.screen.board
		expect(board.revealed == -1, "wrong pair on resume")
		for id in board.deck.size() / 2:
			board.flip(board.deck.find(id))
			board.flip(board.deck.rfind(id))
			if id == 0:
				game.pause()
				game.resume()
				board = game.screen.board
				expect(board.pairs.size() == 1, "pair persistence")
		expect(board.locked and board.pairs.size() * 2 == board.deck.size(), "card puzzle")
	else:
		if route.step == "listen":
			screen._your_turn()
		var wrong_index: int = (screen.choices.find(screen.answers[0]) + 1) % screen.choices.size()
		screen.pick(wrong_index)
		expect(screen.index == 0, "wrong answer not accepted")
		game.pause()
		game.resume()
		screen = game.screen
		if route.step == "listen":
			screen._your_turn()
		for i in screen.answers.size():
			var solution: int = screen.answers[i]
			expect(screen.choices.has(solution), "missing answer")
			screen.pick(screen.choices.find(solution))
			expect(screen.index == i + 1, "puzzle progression")
			if i == 0:
				var seq = screen.answers.duplicate()
				game.pause()
				game.resume()
				screen = game.screen
				if route.step == "listen":
					screen._your_turn()
				expect(screen.answers == seq and screen.index == 1, "puzzle persistence")
		expect(screen.locked, "puzzle complete")
	# Fast-forward the celebration once the actual buttons have solved the puzzle.
	game.world.next_task()


func _trail_tap(position: Vector2):
	for down in [true, false]:
		var event := InputEventScreenTouch.new()
		event.index = 9
		event.position = position
		event.pressed = down
		root.push_input(event, true)


func _follow_trail(w, id: int):
	var hud = game.screen
	hud._process(.05)
	expect(hud.arrow.visible or hud.trail_pin.visible, "a visible trail cue")
	if failed:
		return
	var mark: Control = hud.trail_pin if hud.trail_pin.visible else hud.arrow
	var point := mark.get_global_rect().get_center()
	expect(root.get_visible_rect().has_point(point), "trail cue inside screen")
	_trail_tap(point)
	expect(w.walking and w.destination.distance_to(w.goal_at(id)) < 11., "touch follows trail")
	trail_taps += 1


func travel(w):
	var r = w.route
	var phase: int = r.phase
	var step: String = r.step
	var total_targets: int = r.count
	if r.on_trail():
		expect(Wilds.valid(r.itinerary), "non-repeating route")
		expect(not w.followers.size(), "no premature story rewards")
		if step == "escort":
			expect(w.journey.youngster != null, "a young travelling companion")
		if step == "watch":
			for i in r.count:
				var group: Dictionary = w.ground.reserve.groups[r.family(i)]
				expect(group.center.distance_to(r.points[i]) < .01 and group.animals.size() >= 2, "family at goal")
				expect(r.family_species(i) == group.animals[0].kind, "correct family")
	if r.searching():
		var other := (int(r.target()) + 1) % total_targets
		var size: int = r.found.size()
		expect(not r.take(other) and size == r.found.size(), "wrong sign accepted")
		w.scan_path()
		expect(w.show_path() and w.cooldown > 0, "scan")
	if phase == 0:
		var overlay = game.screen
		var origin := Vector2(624, 361)
		overlay._pointer(4, origin, true)
		overlay._drag(4, origin + Vector2(61, 24))
		overlay._pointer(4, origin, false)
		expect(absf(r.yaw) > 0.2 and not w.walking, "swipe camera")
		w.recenter()
		overlay._pointer(1, overlay.stick_center + Vector2.RIGHT * 39, true)
		overlay._pointer(2, overlay.jump_center, true)
		expect(w.axis.x > 0.5 and w.rising, "multitouch")
		overlay._pointer(1, overlay.stick_center, false)
		overlay._pointer(2, overlay.jump_center, false)
		expect(w.axis.length() == 0 and not w.rising, "release")
		game.pause()
		game.resume()
	for index in total_targets:
		if failed:
			return
		var id: int = r.nearest(w.at)
		expect(id >= 0 and w.goals.has(id), "reachable goal")
		if id < 0:
			return
		if r.elevated(id):
			height_gates += 1
			expect(not r.correct_height(id, 0.0), "height enforced")
		if r.on_trail():
			_follow_trail(w, id)
			if failed:
				return
		else:
			w.tap_goal(id)
		var start: Vector2 = w.goal_at(id)
		var ticks := 0
		var limit := 1460  # Allows one full island crossing at walking speed, including detours.
		while phase == r.phase and r.step == step and r.found.size() == index and ticks < limit:
			var dist: float = w.at.distance_to(w.goal_at(id))
			if w.blocked or (r.elevated(id) and dist < w.collection_radius() + 0.66):
				if not w.rising or r.habitat == 0:
					w.action(true)
			else:
				w.action(false)
			if step in Route.FOLLOW:
				# A single tap must reach the clearing while its occupant moves.
				if ticks == 40:
					var pos: Vector2 = w.goal_at(id)
					var moved := pos.distance_to(start)
					expect(moved < .01 if game.profile.reduced_motion else moved > 1., "waiting friend motion")
					expect(w.goals[id].position.distance_to(w._v3(pos, w.goal_height(id))) < .01, "moving target")
			elif not r.on_trail() and ticks % 9 == 0 and dist > w.collection_radius() and not w.blocked:
				w.tap_goal(id)
			var before: Vector2 = w.at
			w._process(0.05)
			travel_seconds += .05
			travel_metres += w.at.distance_to(before)
			ticks += 1
		if ticks >= limit:
			printerr(
				"unreached ",
				w.at,
				" to ",
				w.goal_at(id),
				" id=",
				id,
				" elevation=",
				r.elevated(id),
				" lift=",
				w.lift,
				" blocked=",
				w.blocked,
				" cue=",
				w.cue,
				" velocity=",
				w.velocity,
				" step=",
				w.ground.trails.next(w.at, w.destination),
				" route=",
				w.ground.trails.bends,
				" obstacles=",
				w.ground.trails.obstacles.get(Vector2i((w.at / 8.).floor()), [])
			)
			expect(false, "movement stalled")
			return
		w.action(false)
		if r.phase == phase and index == 0:
			var prior := Route.new(game.profile)
			expect(
				prior.found == r.found and prior.points == r.points and prior.sequence == r.sequence, "recover progress"
			)
	expect(r.phase != phase or r.step == "roam", "transition")
