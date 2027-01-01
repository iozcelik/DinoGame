extends SceneTree
# Optional longer check. Depart from camp and from every previously visited
# pin, then follow a single tap to each other pin without changing course.
# DINO_ALL adds all camp-to-pin routes for the other 48 playable species.
const Scene = preload("res://main.tscn")
const Profile = preload("res://game/profile.gd")
const Atlas = preload("res://game/atlas.gd")
const Book = preload("res://game/catalog.gd")

var attempts := 0
var failures := 0


func _initialize():
	call_deferred("_run")


func _cross(world, origin: int, goal: int):
	var target: Vector2 = world.site(goal)[0]
	# Use the same arrival offset and safety checks as the map's return button.
	if not world.travel_to(origin):
		failures += 1
		printerr("FAILED starting pin ", origin)
		return
	world.blocked = false
	world.detour_time = 0.
	world.track(goal)
	var dt: float = [.084, .05, 1. / 30.][attempts % 3]
	var direct: float = world.at.distance_to(target) / Book.TRAVEL_SPEED[world.actor.kind]
	var reach := 10. if goal >= Atlas.SIGHTS else Atlas.DISCOVERY_RADIUS
	attempts += 1
	for i in ceili((direct * 1.8 + 12.) / dt):
		if world.at.distance_to(target) < reach:
			return
		if world.blocked:
			world.action(true)
		world.elapsed += dt
		world._move(dt)
	failures += 1
	printerr(
		"FAILED species %d island %d from %d to %d at %s" % [world.actor.kind, world.route.zone, origin, goal, world.at]
	)


func _run():
	seed(820237)
	var app = Scene.instantiate()
	app.profile = Profile.new("")
	app.profile.sound = false
	app.profile.reduced_motion = true
	app.profile.gems.fill(true)
	root.add_child(app)
	var roster := Book.MENU if OS.get_environment("DINO_ALL") == "1" else Book.ORDER
	for kind in roster:
		app.profile.friend = kind
		for island in Book.NAMES.size():
			for pin in Atlas.TOTAL:
				app.profile.discover(island, pin)
			app.explore(island)
			var world = app.world
			world.set_process(false)
			world.ground.set_process(false)
			var origins := Atlas.TOTAL if kind in Book.ORDER else 0
			for origin in range(-1, origins):
				for goal in Atlas.TOTAL:
					if origin != goal:
						_cross(world, origin, goal)
			print("RUN ", Book.FRIENDS[kind].title, " / ", island, " / ", attempts, " routes")
			app.go("map")
			await process_frame
	app.queue_free()
	await process_frame
	var extra := roster.size() - Book.ORDER.size()
	var expected := Book.NAMES.size() * Atlas.TOTAL * (Book.ORDER.size() * Atlas.TOTAL + extra)
	if attempts != expected or failures:
		printerr("FAILED navigation ", failures, " failures in ", attempts, " attempts")
		quit(1)
		return
	print("PASS navigation ", attempts, " routes")
	quit()
