extends "res://tests/capture.gd"

# Recreate observation and escort scenes with real actors in a temporary save.
const Wilds = preload("res://game/wilds.gd")
const Atlas = preload("res://game/atlas.gd")
const Book = preload("res://game/catalog.gd")


func _trip(zone: int, kind: int, family: int, step := "watch"):
	game.profile.friend = kind
	var route := Wilds._itinerary(14)
	var first: int = Wilds.segment(route, "watch")[0]
	for i in route.size():
		route[i] = posmod(route[i] + family * 2 - first, Wilds.PLACES)
	game.profile.checkpoints[zone] = {
		"step": step,
		"at": Atlas.SPAWN,
		"layout": 3,
		"seed": 4871,
		"itinerary": route,
	}
	game.start(zone)
	var world = game.world
	world.set_process(false)
	world.ground.set_process(false)
	return world


func _step(world, frames: int):
	for i in frames:
		world._process(.04)
		world.actor._process(.04)
	world._camera(true)
	game.screen.timer = 10.
	game.screen._process(.12)


func _watch(world, angle: float, distance: float):
	var goal: Vector2 = world.goal_at(world.hint)
	world.at = goal + Vector2.from_angle(angle) * distance
	world.route.yaw = PI * .5 - angle
	world.camera_pitch = 0.
	world.actor.rotation.y = atan2(goal.x - world.at.x, goal.y - world.at.y)
	world.elapsed = 7.32
	world.tap_goal(world.hint)
	world._position_actor()
	world._camera(true)
	_step(world, 20)


func _leave():
	game.go("map")
	await process_frame


func _run():
	seed(721988)
	DirAccess.make_dir_recursive_absolute(output)
	game = Game.instantiate()
	game.profile = Profile.new("")
	game.profile.sound = false
	game.profile.gems.fill(true)
	root.add_child(game)
	var world = _trip(Book.Island.VALLEY, Book.Friend.BONCUK, 0)
	_watch(world, PI * .825, 9.47)
	await snap("suru")
	_step(world, 17)
	await snap("gozlem")
	game.open_survey()
	await snap("durak")
	await _leave()

	world = _trip(Book.Island.VALLEY, Book.Friend.BONCUK, 3)
	_watch(world, PI * 1.108, 8.95)
	await snap("ibik")
	await _leave()

	world = _trip(Book.Island.REEF, Book.Friend.KOPUK, 0)
	_watch(world, PI * .75, 8.34)
	await snap("archelon")
	await _leave()

	world = _trip(Book.Island.VALLEY, Book.Friend.BONCUK, 0, "escort")
	var angle := PI * 1.25
	world.at = world.goal_at(world.hint) + Vector2.from_angle(angle) * 13.7
	world.route.yaw = PI * .5 - angle - .266
	world.actor.rotation.y = atan2(-cos(angle), -sin(angle))
	world.camera_pitch = .095
	world.elapsed = 1.775
	world._position_actor()
	world._camera(true)
	world._update_guide()
	world._animate_goals()
	world.journey.place_beside(world)
	world.journey.youngster.rotation.y = world.actor.rotation.y
	game.screen.timer = 6.
	game.screen._process(0.)
	await snap("yavru")
	game.queue_free()
	await process_frame
	await process_frame
	quit()
