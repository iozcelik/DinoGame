extends "res://tests/herds.gd"

# A reproducible silent gameplay sample. Use --fixed-fps 24. Each cut starts
# at an observation or escort checkpoint, then the normal game loop takes over.
var frame := 0


func _clip(zone: int, kind: int, family: int, step: String, angle: float, distance: float, frames: int):
	var world = _trip(zone, kind, family, step)
	var goal: Vector2 = world.goal_at(world.hint)
	world.at = goal + Vector2.from_angle(angle) * distance
	world.route.yaw = PI * .5 - angle
	world.actor.rotation.y = atan2(goal.x - world.at.x, goal.y - world.at.y)
	world.elapsed = 7.32
	world.camera_pitch = .035
	world._position_actor()
	if step == "escort":
		world.journey.place_beside(world)
		world.journey.youngster.rotation.y = world.actor.rotation.y
		world.camera_pitch = .129
	world._camera(true)
	game.screen.timer = 10.
	world.tap_goal(world.hint)
	world.set_process(true)
	world.ground.set_process(true)
	for j in frames:
		await RenderingServer.frame_post_draw
		var image := root.get_texture().get_image()
		if image.save_jpg(output.path_join("%05d.jpg" % frame), .961) != OK:
			push_error("Cannot save frame %d" % frame)
			quit(1)
			return
		if j % 24 == 0:
			print("FRAME ", frame, " ", step, " ", world.at, " ", world.route.found)
		frame += 1
	await _leave()


func _run():
	seed(721988)
	DirAccess.make_dir_recursive_absolute(output)
	game = Game.instantiate()
	game.profile = Profile.new("")
	game.profile.sound = false
	game.profile.gems.fill(true)
	root.add_child(game)
	await _clip(Book.Island.VALLEY, Book.Friend.BONCUK, 0, "watch", PI * .825, 19.7, 120)
	await _clip(Book.Island.MOUNTAINS, Book.Friend.KANAT, 3, "watch", PI * 1.85, 23.3, 78)
	await _clip(Book.Island.REEF, Book.Friend.KOPUK, 0, "watch", PI * .75, 18.45, 114)
	await _clip(Book.Island.VALLEY, Book.Friend.BONCUK, 0, "escort", PI * 1.25, 25.63, 48)
	game.queue_free()
	await process_frame
	await process_frame
	print("CLIP FRAMES ", frame)
	quit()
