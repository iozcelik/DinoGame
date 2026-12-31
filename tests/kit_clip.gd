extends "res://tests/field_clip.gd"


# Capture a tour with --fixed-fps 24 --write-movie. The profile is disposable.
# Jump cuts go between real activities. No external footage, audio or overlays.
func _run():
	seed(64021)
	game = Game.instantiate()
	game.profile = Profile.new("")
	game.profile.narration = false
	game.profile.friend = Book.Friend.BONCUK
	root.add_child(game)
	game.explore(0)
	var w = game.world
	await _frames(26)
	game.open_pack()
	await _frames(60)
	print("CALL ", frame)
	game.screen._pick(3)
	await _frames(94)
	game.open_pack()
	game.screen._pick(4)
	await _frames(54)
	game.open_pack()
	game.screen._pick(1)
	game.screen._change(0, 2)
	await _frames(29)
	game.screen._change(1, 2)
	await _frames(14)
	game.go("play")
	w.kit.toggle_eyes()
	await _frames(43)
	print("TRAIL ", frame)
	w.kit.sky.set_sky(1)
	game.open_pack()
	game.start_trip("record")
	var aim: Vector2 = game.screen.stick_center + Vector2(50, -61)
	_touch(1, aim, true)
	await _frames(59)
	_touch(1, aim, false)
	game.screen.field.trip_button.pressed.emit()
	await _frames(43)
	for i in 3:
		if w.kit.trip.going():
			w.kit.trip.travel()
			await _frames(16)
	w.kit.trip.stop()
	w.travel_to(-1)
	w.kit.sky.set_time(1)
	print("CAMERA ", frame)
	game.open_pack()
	game.screen._pick(5)
	var cam = game.screen
	for i in [0, 1, cam.subjects.size() - 1]:
		cam._select(i - cam.cursor)
		for j in 17:
			cam.yaw -= .007
			cam._frame()
			await _frames(1)
		cam.shutter.pressed.emit()
		await _frames(13)
	game.go("album")
	await _frames(42)
	game.go("pack")
	game.screen._pick(7)
	await _frames(11)
	print("DIG ", frame)
	await _restore_stone()
	# Resume at the egg, with three supplies already collected.
	game.profile.collection.supplies[game.profile.friend] = 3
	game.go("nursery")
	await _frames(12)
	for i in 3:
		game.screen.get_node("Yumurta").pressed.emit()
		await _frames(13)
	print("NEST ", frame)
	await _frames(38)
	_touch(1, aim, true)
	await _frames(31)
	_touch(1, aim, false)
	game.go("map")
	game.profile.friend = Book.Friend.MAVIS
	game.explore(2)
	game.open_pack()
	await _frames(32)
	print("NIGHT ", frame)
	game.start_trip("night")
	await _frames(18)
	game.world.kit.trip.travel()
	await _frames(63)
	game.go("map")
	game.profile.friend = Book.Friend.KANAT
	game.explore(1)
	game.open_pack()
	game.start_trip("course")
	var race = game.world.kit.trip
	print("RACE ", frame)
	await _frames(13)
	race.travel()
	for i in 108:
		if race.index == 1:
			if game.world.destination != race.path[1]:
				race.travel()
			if not game.world.rising and game.world.at.distance_to(race.path[1]) < 9.:
				_touch(1, game.screen.jump_center, true)
		if race.index == 2:
			_touch(1, game.screen.jump_center, false)
			print("GATE ", frame)
			break
		await _frames(1)
	await _frames(16)
	game.go("map")
	game.profile.friend = Book.Friend.BONCUK
	game.explore(0)
	game.challenge(Book.Friend.POFUDUK, true)
	var duel = game.match_game
	duel.rng.seed = 623
	print("PAIR ", frame)
	await _frames(33)
	game.profile.narration = true
	duel.begin()
	for turn in 3:
		while duel.phase != Duel.Phase.SIGNAL:
			await _frames(1)
		await _frames(17)
		for side in 2:
			var pad = game.screen.pair_buttons[side * 2 + duel.cue]
			var p: Vector2 = pad.get_global_rect().get_center()
			_touch(5 + side, p, true)
			_touch(5 + side, p, false)
		while duel.phase == Duel.Phase.EXCHANGE:
			await _frames(1)
	await _frames(76)
	for i in range(1, 10):
		AudioServer.set_bus_volume_db(0, linear_to_db(1. - float(i) / 10.))
		await _frames(1)
	game.profile.sound = false
	await _frames(5)
	print("END ", frame, " Score ", duel.score)
	quit(0 if duel.score == [3, 3] else 1)


func _restore_stone():
	var dig = game.screen
	var start: Vector2 = dig.start + Vector2(47, 52)
	_touch(0, start, true)
	var prev := start
	for j in 6:
		var a := Vector2(623 if j % 2 == 0 else 0, 75 * j)
		for i in 12:
			if dig.phase != dig.Phase.BRUSH:
				break
			var p := start + (a + Vector2((1 if j % 2 == 0 else -1) * (i - 11) * 49, 3. * sin(i * .3)))
			var drag := InputEventScreenDrag.new()
			drag.index = 0
			drag.position = p
			drag.relative = p - prev
			root.push_input(drag, true)
			prev = p
			await _frames(1)
	_touch(0, prev, false)
	await _frames(16)
	dig._scatter()
	await _frames(15)
	for i in dig.parts.size():
		if dig.parts[i] != i:
			dig._swap(i)
			await _frames(8)
			dig._swap(dig.parts.find(i))
			await _frames(8)
	await _frames(30)
