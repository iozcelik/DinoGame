extends SceneTree

const Main = preload("res://game/main.gd")
const Profile = preload("res://game/profile.gd")
const Map = preload("res://game/horizon/geography.gd")
const Book = preload("res://game/catalog.gd")
var app
var checks := 0
var failures := 0
var path := "user://trek-check-%d.cfg" % OS.get_process_id()
var visits := 0
var previous := []
var farthest := .0
var total_m := .0
var verbose := false


func _initialize():
	call_deferred("_run")


func check(ok: bool, label: String):
	checks += 1
	if not ok:
		failures += 1
		if failures < 22:
			printerr("FAILED ", label)


func _load(id: int):
	app.profile = Profile.new(path)
	app.profile.sound = false
	app.profile.economy = true
	app.audio.profile = app.profile
	app.begin_wild(id)
	for i in 5:
		await process_frame
		if app.page == "play":
			break
	var w = app.world
	check(w != null and app.page == "play", "Ready to play")
	w.process_mode = Node.PROCESS_MODE_DISABLED
	return w


func _drive(w):
	var story = w.trek
	var initial: int = story.current()
	var goal: Vector2i = story.path[initial]
	var code: String = story.action()
	var saved: float = w.life.meters
	var task: int = story.story
	var age: int = w.life.tours
	if verbose:
		print("Begin ",task, " ", initial, " ", code, " ", goal, " ", story.point(), " actor ", w.actor.kind)
	check(w.tracking() and story.guiding, "Follow active route")
	w.scan_path()
	var nearest := INF
	var still := 0
	var last: Vector2 = story.point() - w.at
	for tick in 2330:
		if story.near():
			match code:
				"wait":
					if w.at.distance_to(story.point()) < 1.8:
						w.stop_moving()
				"lift":
					w.action(true)
				"sing":
					w.scan_path()
				"skill":
					w.ability()
				"hit":
					if w.at.distance_to(story.point()) < 2.2:
						w.practice.strike(w)
		w._process(.08)
		w.ground._process(.08)
		w.actor._process(.08)
		if not story.active() or story.current() != initial:
			break
		var now: Vector2 = story.point() - w.at
		nearest = minf(nearest, now.length())
		if tick % 13 == 0:
			check(w.land.tiles.size() <= 25 and w.practice.targets.size() <= 10, "Bounded active objects")
			if now.distance_to(last) < .19:
				still += 1
			else:
				still = 0
			last = now
			if still > 17:
				break
			await process_frame
	w.action(false)
	if w.life.tours == age and story.current() == initial:
		check(false, "Stalled %s %s (%d/%d) at %s local %s d=%.2f walk=%s angle=%s" % [
			w.actor.kind, code, task, initial, w.land.origin, w.at, nearest, w.walking, w.route.yaw])
		return false
	check(w.life.meters - saved > 4. or initial == 0, "Travel needed")
	check(w.life.meters - saved < 1420., "Leg within reach")
	farthest = maxf(farthest, w.life.meters - saved)
	visits += 1
	return true


func _plot(id: int, tier: int, trips: int):
	app.go("home")
	await process_frame
	app.profile = Profile.new(path)
	app.profile.set_difficulty(tier)
	app.profile.life_for(id).nickname = "Mavi"
	app.profile.save()
	var w = await _load(id)
	var start: float = w.life.meters
	var memory := {}
	for episode in trips:
		app.open_pack()
		app.screen.get_node("Adventure").pressed.emit()
		check(app.page == "quest", "Offer optional journey")
		app.screen.get_node("Follow").pressed.emit()
		w.process_mode = Node.PROCESS_MODE_DISABLED
		var trek = w.trek
		check(trek.current() == 0 and trek.active() and trek.total() == 4 + tier, "Adaptive length")
		check(trek.path.size() == trek.total() and trek.path != previous, "New directions")
		previous = trek.path.duplicate()
		if episode == 0:
			check(Map.biome(trek.path.back()) == 2, "A real spring")
		for stop in trek.total():
			if not await _drive(w):
				app.go("home")
				return
			if stop == 0:
				if episode == 1:
					check(is_instance_valid(trek.little) and w.followers.has(trek.little), "Joined by baby")
				app.open_quest()
				app.screen.get_node("Suspend").pressed.emit()
				check(not trek.active() and trek.has_route() and trek.current() == 1, "Temporary detour")
				check(w.followers.is_empty(), "Companion waits")
				var saved: Dictionary = w.here()
				var original_distance: float = w.life.meters
				w.life.pins[2] = {"cell": Vector2i(-1132, 1462), "at": Vector2.ZERO, "yaw": 0.}
				check(w.warp(2) and trek.far_away(), "Remote detour")
				if episode == 0:
					app.pause()
					app.go("home")
					await process_frame
					w = await _load(id)
					trek = w.trek
					check(trek.has_route() and not trek.active(), "Pause saved")
					check(trek.path == previous and trek.current() == 1, "Rebuild exact route")
				app.open_quest()
				app.screen.get_node("Follow").pressed.emit()
				w.process_mode = Node.PROCESS_MODE_DISABLED
				check(trek.active() and trek.current() == 1, "Resume story")
				check(w.land.origin == saved.cell and w.at.distance_to(saved.at) < .02, "Return to last stop")
				check(is_equal_approx(w.life.meters, original_distance), "No teleport credit")
				if episode == 1:
					check(is_instance_valid(trek.little), "Companion rejoins")
			if episode == 0 and stop == 1:
				app.go("home")
				await process_frame
				w = await _load(id)
				trek = w.trek
				check(trek.active() and trek.guiding and trek.current() == 2, "Direct resume")
		check(w.life.tours == episode + 1 and not trek.has_route(), "Earned a complete trip")
		check(w.practice.targets.size() == 9 and w.followers.is_empty(), "Clean finish")
		if episode == 1:
			var reunion = trek.family
			check(is_instance_valid(reunion.adult) and is_instance_valid(reunion.calf), "Both family members in view")
			var arrived: Vector3 = reunion.adult.position
			for i in 111:
				w._process(.08)
			check(reunion.greeted and reunion.adult.position.distance_to(arrived) > 1., "Family leaves together")
			check(reunion.adult.position.distance_to(reunion.calf.position) < 5.5, "Family stays together")
		if episode == 0:
			check(w.land.spring != null and w.land.spring.open and not w.life.spring.is_empty(), "River restored")
			for i in 42:
				w.land._process(.08)
			check(not w.land.spring.opening and w.land.spring.gate.is_empty() and not w.land.spring.school.is_empty(), "Flow animation")
			if not w.land.submerged:
				check(w.land.spring.sheet.visible, "Waterfall is visible")
			memory = w.life.spring.duplicate()
			w.pin(1)
			app.go("home")
			await process_frame
			w = await _load(id)
			check(memory == w.life.spring and w.land.spring.open, "River after restart")
		print("TOUR ", id, " #", w.life.tours, " level ",tier, " at ",w.land.origin)
		await process_frame
	if not memory.is_empty():
		check(w.warp(1) and w.land.spring.open and w.life.spring == memory, "Return to restored spring")
	total_m += w.life.meters - start
	app.go("home")
	await process_frame


func _run():
	root.size = Vector2i(1920, 1200)
	root.content_scale_size = Vector2i(1280,720)
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND
	app = Main.new()
	app.profile = Profile.new("")
	app.profile.sound = false
	root.add_child(app)
	await process_frame
	verbose = OS.get_environment("DINO_TRACE") == "1"
	var full := OS.get_environment("DINO_LONG") == "1"
	var trials := [[3, 1, 5], [1, 0, 2], [2, 2, 2], [4, 1, 1]]
	if full:
		trials.append_array([[0, 0, 4], [18, 2, 4], [5, 1, 4], [20, 2, 4], [36, 2, 4]])
	for row in trials:
		await _plot(row[0], row[1], row[2])
	DirAccess.remove_absolute(path)
	if failures == 0:
		print("PASS horizon_trek ",checks," checks ", visits, " stops ", roundi(total_m),"m  longest leg ",roundi(farthest),"m")
	quit(int(failures > 0))
