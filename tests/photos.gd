extends "res://tests/interaction.gd"


# Run with GL rendering enabled. Check the actual viewport and the JPEGs that
# an Android player will reopen, using a fresh profile under the test directory.
func _run():
	if DisplayServer.get_name() == "headless":
		printerr("Use a real viewport for this test.")
		quit(2)
		return
	for endless in [false, true]:
		await _tour(endless)
		if failed:
			return
	print("PASS photos %d checks %s" % [assertions, root.size])
	quit(0)


func _tour(endless: bool):
	var path := "user://safari_%d_%d.cfg" % [OS.get_process_id(), Time.get_ticks_usec()]
	seed(602)
	game = Scene.instantiate()
	game.profile = Profile.new(path)
	game.profile.sound = false
	root.add_child(game)
	if endless:
		game.profile.life_for(3).nickname = "Çınar"
		game.begin_wild(3)
		for i in 4:
			await process_frame
	else:
		game.explore(0)
	check(game.page == "play" and game.world.endless == endless, "in the expected habitat")
	var photo_button := "Option4" if endless else "Fotoğraf"
	var menu := "passport" if endless else "pack"
	var w = game.world
	var book = game.profile.collection
	var location: int = book.OUTSIDE if endless else 0
	await process_frame
	game.open_pack()
	tap_button(game.screen.get_node(photo_button))
	await RenderingServer.frame_post_draw
	var cam = game.screen
	check(cam.subjects.size() >= (2 if endless else 3) and cam.visible and not w.practice.visible, "live wildlife selection")
	var initial: float = cam.yaw
	var mid: Vector2 = cam.size * .5
	finger(4, mid, true)
	var drag := InputEventScreenDrag.new()
	drag.index = 4
	drag.position = mid + Vector2(83, 36)
	drag.relative = Vector2(83, 36)
	root.push_input(drag, true)
	finger(4, drag.position, false)
	check(not is_equal_approx(cam.yaw, initial), "finger orbit")
	var count: int = cam.subjects.size()
	for i in count:
		if i > 0:
			tap_button(cam.get_node("Sonraki"))
		var id: int = cam.subjects[cam.cursor].kind
		check(cam.subjects[cam.cursor].is_visible_in_tree(), "visible subject")
		await RenderingServer.frame_post_draw
		tap_button(cam.shutter)
		check(cam.capturing and not cam.visible, "controls removed before readback")
		await RenderingServer.frame_post_draw
		await process_frame
		check(cam.visible and not cam.capturing, "capture unlocks")
		check(book.photos.get(id) == location and book.load_photo(id) != null, "picture for " + str(id))
	check(book.photos.size() == count, "one JPEG per species")
	var prev = FileAccess.get_sha256(book._path(3))
	tap_button(cam.get_node("Yaklaş"))
	tap_button(cam.shutter)
	check(
		not cam.capturing and cam.confirm and FileAccess.get_sha256(book._path(3)) == prev, "confirm before replacing"
	)
	tap_button(cam.shutter)
	await RenderingServer.frame_post_draw
	await process_frame
	check(prev != FileAccess.get_sha256(book._path(3)) and book.photos.size() == count, "intentional replacement")
	tap_button(cam.get_node("Albüm"))
	await RenderingServer.frame_post_draw
	tap_button(game.screen.get_node("Tür3"))
	check(game.page == "portrait" and game.tab == 3, "enlarge")
	if endless:
		check(game.screen._place_name(3) == "Sonsuz Dünya", "portrait location")
	game.back()
	game.back()
	tap_button(game.screen.get_node(photo_button))
	await RenderingServer.frame_post_draw
	var subject: int = game.screen.subjects[0].kind
	prev = FileAccess.get_sha256(book._path(subject))
	game.screen._take()
	game.screen._take()
	game.back()
	await RenderingServer.frame_post_draw
	check(game.page == menu and w.actor.visible and w.practice.visible, "restore on back")
	check(FileAccess.get_sha256(book._path(subject)) == prev, "cancel pending capture")
	game.go("home" if endless else "map")
	await process_frame
	var saved := Profile.new(path)
	check(saved.collection.photos == book.photos, "album restored")
	for id in saved.collection.photos:
		var jpg: Texture2D = saved.collection.load_photo(id)
		check(jpg.get_width() == mini(1280, root.size.x) and jpg.get_height() > 310, "nonempty JPEG")
		DirAccess.remove_absolute(saved.collection._path(id))
	DirAccess.remove_absolute(saved.collection._directory)
	DirAccess.remove_absolute(path)
	game.queue_free()
	await process_frame
	await process_frame
	print("PHOTO ", menu, " ", count, " pictures checked")
