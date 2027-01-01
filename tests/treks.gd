extends "res://tests/interaction.gd"

# Drive the same walk, flight, dive and jump commands as the touch controls.
# No teleporting from gate to gate. Log every stuck route with both points.
const Book = preload("res://game/catalog.gd")
var rounds := 0
var course_keys := {}
var kind := 0
var zone := 0
var tier := 0
var w
var trip


func _run():
	seed(9382)
	game = Scene.instantiate()
	game.profile = Profile.new("")
	game.profile.sound = false
	root.add_child(game)
	var actors := Book.MENU if OS.get_environment("DINO_ALL") == "1" else Book.ORDER
	var expected := actors.size() * 15
	for level in [1, 2, 0]:
		tier = level
		game.profile.set_difficulty(level)
		game.profile.gems = [true, true, true, true, false]
		for actor in actors:
			kind = actor
			game.profile.friend = kind
			for island in 5:
				zone = island
				game.profile.camps.clear()
				game.explore(zone)
				w = game.world
				w.set_process(false)
				trip = w.kit.trip
				if not _course():
					quit(1)
					return
				if not _night():
					quit(1)
					return
				if not _nest():
					quit(1)
					return
				rounds += 1
				game.go("map")
				await process_frame
			print("TREKS %d/%d" % [rounds,expected])
	check(course_keys.size() == expected and game.profile.collection.records.size() == expected, "per-course records")
	check(game.profile.collection.nights == 31, "lights on all five islands")
	game.queue_free()
	await process_frame
	await process_frame
	if not failed:
		print(
			"PASS treks %d courses, %d light trails, %d nest journeys, %d checks" % [rounds, rounds, rounds, assertions]
		)
	quit(1 if failed else 0)


func _course() -> bool:
	trip.start("course")
	check(not course_keys.has(trip.key()), "unique course key")
	course_keys[trip.key()] = true
	check(trip.path.size() == [5, 7, 9][tier], "course length")
	check(w.tracked == -2 and not w.practice.visible, "no conflicting targets")
	for j in 12:
		w._process(.06)
	check(not trip.started and trip.time == 0., "clock waits")
	if not _follow():
		return false
	check(trip.saved_time > 1800 and trip.best and not trip.active(), "finish time")
	check(w.practice.visible and not w.tracking(), "guide returned")
	check(game.profile.collection.records[trip.key()] == trip.saved_time, "personal record")
	return true


func _night() -> bool:
	w.kit.sky.set_time(2)
	trip.start("night")
	check(trip.path.size() == 4 + tier and w.kit.sky.night == 1., "night path")
	if not _follow():
		return false
	check(w.kit.sky.day_choice == 2 and w.kit.sky.sunset == 1., "sunset restored")
	return true


func _nest() -> bool:
	game.profile.collection.supplies[kind] = 0
	trip.start("nest")
	check(trip.path.size() == 3, "nest supplies")
	if not _follow():
		return false
	check(game.page == "nursery" and game.profile.collection.supplies[kind] == 3, "gather all three")
	return true


func _follow() -> bool:
	while trip.going():
		var idx: int = trip.index
		var target: Vector2 = trip.path[idx]
		trip.travel()
		for tick in 620:
			if not trip.going() or idx != trip.index:
				break
			var dist: float = w.at.distance_to(target)
			if w.route.habitat == 0:
				if w.lift == 0 and (w.blocked or (trip.needs_lift() and dist < 3.86)):
					w.action(true)
			elif not w.rising and trip.needs_lift() and dist < 8.:
				w.action(true)
			if not w.walking and dist > 2.7:
				trip.travel()
			w._process(.0625)
		w.action(false)
		if idx == trip.index and trip.going():
			printerr(
				"FAILED ",
				trip.mode,
				" kind ",
				kind,
				" zone ",
				zone,
				" tier ",
				tier,
				" point ",
				idx,
				" at ",
				w.at,
				" goal ",
				target,
				" dist ",
				target.distance_to(w.at),
				" lift ",
				w.lift,
				" blocked ",
				w.blocked
			)
			return false
	return true
