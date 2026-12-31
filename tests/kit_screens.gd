extends "res://tests/capture.gd"


# Optional GL smoke test and screenshot tour. Use with a real viewport.
func _run():
	seed(6091)
	DirAccess.make_dir_recursive_absolute(output)
	game = Game.instantiate()
	game.profile = Profile.new("")
	game.profile.sound = false
	root.add_child(game)
	game.explore(0)
	await snap("kesif", 4)
	game.open_pack()
	await snap("canta", 2)
	game.screen._pick(8)
	await snap("parkur", 2)
	game.start_trip("course")
	await snap("kapi", 3)
	game.open_pack()
	game.screen._pick(9)
	await snap("iki", 2)
	game.match_game.begin()
	while game.match_game.phase == game.match_game.Phase.PREPARE:
		game.match_game._process(.06)
	await snap("duello", 3)
	game.leave_duel()
	var w = game.world
	w.kit.trip.stop()
	w.kit.sing()
	for i in 78:
		w._process(.06)
	await snap("ses", 3)
	game.open_pack()
	game.screen._pick(1)
	game.screen._change(0, 2)
	await snap("aksam", 2)
	game.go("play")
	w.kit.sky.set_time(1)
	w.kit.sky.set_sky(2)
	await snap("yagmur", 3)
	w.kit.sky.set_sky(3)
	await snap("sis", 2)
	w.kit.sky.set_sky(1)
	game.open_pack()
	game.start_trip("night")
	await snap("gece", 4)
	w.kit.trip.stop()
	w.kit.toggle_eyes()
	await snap("goz", 3)
	game.open_pack()
	game.screen._pick(5)
	await _photos()
	game.go("album")
	await snap("album", 3)
	game.go("portrait", 3)
	await snap("buyuk", 2)
	game.back()
	game.back()
	game.screen._pick(7)
	await process_frame
	var site = game.screen
	site._touch(0, site.start + Vector2(55, 45), true)
	site._paint(site.start + Vector2(688, 174))
	site._paint(site.start + Vector2(213, 256))
	site._paint(site.start + Vector2(555, 337))
	await snap("kazi", 3)
	for i in 10:
		if site.phase != site.Phase.BRUSH:
			break
		site._paint(site.start + Vector2(35 + 650 * (i % 2), 45 + 45 * i))
	await snap("tas", 2)
	site._scatter()
	await snap("parcalar", 2)
	for i in site.parts.size():
		if site.parts[i] != i:
			site._swap(i)
			site._swap(site.parts.find(i))
	await snap("fosil", 2)
	game.go("museum", 0)
	await snap("muze", 2)
	game.go("nursery")
	await snap("yuva", 2)
	game.profile.collection.supplies[3] = 3
	game._redraw()
	game.screen._tap_egg()
	game.screen._tap_egg()
	await snap("yumurta", 2)
	game.screen._tap_egg()
	await snap("dost", 5)
	game.open_pack()
	game.go("nursery")
	await snap("yavru", 3)
	game.go("map")
	await process_frame
	game.profile.friend = 5
	game.explore(2)
	game.open_pack()
	await snap("canta-su", 2)
	game.start_trip("night")
	await snap("su", 3)
	game.open_pack()
	game.go("photo")
	await _photos()
	game.go("pack")
	game.go("nursery")
	game.profile.collection.supplies[5] = 3
	game._redraw()
	await snap("yumurta-su", 2)
	for i in 3:
		game.screen._tap_egg()
	await snap("kaplumbaga", 3)
	game.open_pack()
	game.go("nursery")
	await snap("yavru-su", 3)
	for id in [0, 1, 4]:
		game.go("map")
		await process_frame
		game.profile.friend = id
		game.profile.collection.supplies[id] = 3
		game.profile.collection.cracks[id] = 3
		game.profile.collection.care[id] = 7
		game.explore(1)
		game.open_pack()
		if id == 1:
			await snap("canta-gok", 2)
		game.go("nursery")
		await snap("yavru%d" % id, 2)
	game.queue_free()
	await process_frame
	await process_frame
	print("PASS kit_screens")
	quit()


func _photos():
	for i in game.screen.subjects.size():
		game.screen._select(0 if i == 0 else 1)
		var id: int = game.screen.subjects[game.screen.cursor].kind
		await snap("kamera%d" % id, 2)
		game.screen._take()
		await RenderingServer.frame_post_draw
		await process_frame
		if not game.profile.collection.photos.has(id):
			push_error("Missing photo %d" % id)
