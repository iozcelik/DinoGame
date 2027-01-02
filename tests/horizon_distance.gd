extends "res://tests/horizon.gd"

# Optional endurance run. Unlike the story tests, the compass stays fixed
# on one distant landmark for the whole crossing. No teleports or shortcuts.
var crossings := 0
var peak_tiles := 0
var peak_rigs := 0
var bounds := Vector2i.ZERO
var walked := .0


func _cross(id: int, goal: Vector2i):
	app.profile.economy = true
	app.profile.life_for(id).nickname = "Poyraz"
	app.begin_wild(id)
	await _ready_to_play()
	var w = app.world
	w.navigate(goal)
	var initial: float = w.tracking_point.distance_to(w.at)
	var last := initial
	var stuck := 0
	var low := 0
	var high := 0
	for i in 86000:
		var from: Vector2i = w.land.origin
		var p: Vector2 = w.at
		_step(w, .082)
		if from != w.land.origin:
			crossings += 1
			var delta: Vector2 = w.at - p + Vector2(w.land.origin - from) * Map.SIDE
			check(delta.length() < 3., "Continuous movement")
			check(w.at.is_finite() and Map.shift(w.at) == Vector2i.ZERO, "Player position")
			check(w.camera.position.is_finite() and w.camera.position.length() < 120., "Camera position")
			peak_tiles = maxi(peak_tiles, w.land.tiles.size())
			peak_rigs = maxi(peak_rigs, w.land.wildlife.size())
			check(peak_tiles <= 25 and peak_rigs <= 48, "Terrain and animal budgets")
			check(w.practice.targets.size() == 9, "Target budget")
			check(w.land.herds.families.size() <= 16, "Only nearby herds")
			check(w.land.tiles.size() + w.land.pending.size() == 25, "Each tile accounted for")
			check(w.tracking_point.distance_to(Map.landmark(goal, w.land.origin)) < .01, "Compass stays fixed")
			if crossings % 64 == 0:
				print("CROSSING ", id, " ", w.land.origin, " · ", roundi(w.life.meters), " m · ", get_node_count(), " nodes")
		if i % 26 == 0:
			await process_frame
			var remaining: float = w.at.distance_to(Map.landmark(goal, w.land.origin))
			stuck = stuck + 1 if remaining > last - .15 else 0
			last = remaining
			if i > 40:
				var nodes := get_node_count()
				low = nodes if low == 0 else mini(low, nodes)
				high = maxi(high, nodes)
			if remaining < 3. or stuck > 14:
				break
	w.rest()
	check(last < 3., "Reach distant waypoint %s, remaining %.2f m at %s %s" % [goal, last, w.land.origin, w.at])
	check(absf(w.life.meters - initial) < initial * .18, "Distance within walking range")
	var snapshot: Dictionary = w.here()
	var total: float = w.life.meters
	walked += total
	bounds = Vector2i(maxi(bounds.x, high), maxi(bounds.y, low))
	app.go("home")
	await process_frame
	app.profile = Profile.new(path)
	app.audio.profile = app.profile
	var data = app.profile.life_for(id)
	check(data.position.cell == snapshot.cell and data.position.at.distance_to(snapshot.at) < .001, "Saved position after long walk")
	check(absf(total - data.meters) < .01, "Distance saved")
	print("DISTANCE ", id, " ", roundi(total), "m · peak ", high, " nodes · saved ", FileAccess.get_file_as_bytes(path).size(), " bytes")


func _run():
	root.size = Vector2i(1920, 1200)
	root.content_scale_size = Vector2i(1280, 720)
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND
	app = Main.new()
	app.profile = Profile.new(path)
	app.profile.sound = false
	root.add_child(app)
	await process_frame
	await _cross(Book.S.TYRANNOSAURUS, Vector2i(-6, -100))
	await _cross(Book.S.PTERANODON, Vector2i(100, 31))
	await _cross(Book.S.PLESIOSAURUS, Vector2i(-77, 68))
	DirAccess.remove_absolute(path)
	if failures == 0:
		print("PASS horizon_distance ", checks, " checks ", roundi(walked), "m ", crossings,
			" crossings · max ", peak_tiles, " tiles · ", peak_rigs, " wild animals · ", bounds.x, " nodes")
	quit(int(failures > 0))
