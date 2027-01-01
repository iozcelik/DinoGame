extends SceneTree

const Scene = preload("res://main.tscn")
const Profile = preload("res://game/profile.gd")
const Route = preload("res://game/route.gd")
const Book = preload("res://game/catalog.gd")
const Instinct = preload("res://game/instinct.gd")
const Wilds = preload("res://game/wilds.gd")
const Atlas = preload("res://game/atlas.gd")
const Kind = Book.Friend
var app
var checks := 0
var failed := false


func _initialize():
	call_deferred("_run")


func verify(ok: bool, detail: String):
	checks += 1
	if not ok:
		failed = true
		printerr("FAILED ", detail)


func _old_save():
	var path := "user://old_dino_%d.cfg" % OS.get_process_id()
	var old := Profile.new(path)
	old.friend = Kind.BONCUK
	old.gems[1] = true
	old.hats[3] = 1
	old.checkpoints[0] = {"phase": 0, "at": Vector2(2, 7), "found": [0, 4, 1], "seed": 9893}
	old.checkpoints[1] = {"step": "rainbow", "at": Vector2(-9, -5), "found": [], "puzzle": {"round": 2}}
	old.save()
	var current := Profile.new(path)
	var quest := Route.new(current)
	verify(current.friend == Kind.BONCUK and current.gems[1] and current.hats[3] == 1, "old identity and unlocks")
	verify(quest.found == [0, 4, 1] and quest.target() not in quest.found, "pre-atlas clue order")
	verify(quest.at == Atlas.SPAWN, "pre-atlas position")
	quest.at = Vector2(35, 2)
	quest.save()
	current.discover(0, 3)
	current.camps[0] = Vector2(13, 22)
	current.trial_save(0, 2)
	current.trial_save(2, 3)
	current.save()
	var loaded := Profile.new(path)
	var again := Route.new(loaded)
	verify(again.sequence == quest.sequence and again.at == quest.at, "new position and sequence")
	verify(loaded.visited(0) == 1 and loaded.camps[0] == Vector2(13, 22), "locations persisted")
	verify(
		loaded.trial_progress(0) == 2 and loaded.trial_progress(2) == 3, "species badge and partial outing persisted"
	)
	loaded.friend = Kind.KOPUK
	verify(loaded.trial_progress(0) == 0 and loaded.trial_progress(2) == 0, "outings independent by species")
	verify(loaded.visited(0) == 0, "marine survey independent")
	loaded.friend = Kind.KANAT
	verify(loaded.visited(0) == 1, "land and air survey shared")
	loaded.island = 1
	var puzzle := Route.new(loaded)
	verify(puzzle.step == "rainbow" and puzzle.puzzle == {"round": 2}, "old puzzle state")
	DirAccess.remove_absolute(path)


func _outing_save():
	var path := "user://safari_%d.cfg" % OS.get_process_id()
	var profile := Profile.new(path)
	profile.friend = Kind.BONCUK
	profile.island = 0
	# Real 0.3 step names take precedence over their old numeric indices.
	profile.checkpoints[0] = {"layout": 3, "phase": 1, "step": "pals", "at": Vector2(38, 40), "found": [1], "seed": 853}
	var legacy := Route.new(profile)
	verify(legacy.step == "pals" and legacy.found == [1] and legacy.at == Vector2(38, 40), "0.3 resume")
	profile.checkpoints.clear()
	var story := Route.new(profile)
	for key in ["flowers", "tracks", "watch", "escort"]:
		verify(story.step == key, "new chapter order")
		var first := story.target()
		story.at = story.points[first]
		story.take(first)
		story.save()
		profile.discover(0, Atlas.TOTAL - 1)
		var reopened := Profile.new(path)
		reopened.friend = Kind.KANAT
		var switched := Route.new(reopened)
		verify(reopened.seen(0, Atlas.TOTAL - 1), "last family saved for land and air")
		verify(
			switched.points == story.points and switched.found == [first] and switched.at == story.at,
			"species switch retains " + key
		)
		reopened.friend = Kind.KOPUK
		var sea := Route.new(reopened)
		verify(
			sea.points == story.points and sea.found == story.found and sea.itinerary == story.itinerary,
			"underwater switch retains " + key
		)
		verify(not reopened.seen(0, Atlas.TOTAL - 1), "separate marine families")
		while not story.complete_step():
			story.at = story.points[story.target()]
			story.take(story.target())
		story.advance()
	verify(story.step == "pals", "original story resumes after reunion")
	verify(not Wilds.valid([0, 1, 2, 2, 4, 8, 9, 10]), "duplicate route rejected")
	for n in range(6, 29):
		verify(Wilds.valid(Wilds._itinerary(n)), "valid itinerary size " + str(n))
	DirAccess.remove_absolute(path)


func _families(ground):
	var locations := {}
	verify(ground.reserve.groups.size() == Wilds.FAMILIES, "family sites on every island")
	for i in Wilds.FAMILIES:
		var group: Dictionary = ground.reserve.groups[i]
		var p: Vector2 = group.center
		var record := Atlas.site(ground.zone, ground.submerged, i + Atlas.SIGHTS)
		verify(not locations.has(p) and record[0] == p, "unique map location")
		locations[p] = true
		verify((p / Atlas.BOUNDS).length() < .96 and ground.trails.clear(p, 1.6), "reachable clearing")
		verify(group.animals.size() >= 2, "family with offspring")
		var adult = group.animals[0]
		var young = group.animals[1]
		verify(young.scale.x < adult.scale.x and adult.kind == young.kind, "smaller young")
		verify(
			young.head != adult.head and young.head.get_child(1).mesh == adult.head.get_child(1).mesh,
			"independent joints with shared geometry"
		)
		verify(
			young.jaw != adult.jaw and young.jaw.get_child(0).mesh == adult.jaw.get_child(0).mesh,
			"independent jaw movement with shared geometry"
		)
		verify(
			record[2] == Wilds.NAMES[adult.kind] and ResourceLoader.exists("res://art/voice/" + record[1] + ".ogg"),
			"species identity and narration"
		)
		for animal in group.animals:
			var q := Vector2(animal.position.x, animal.position.z)
			verify(ground.ground_trails.clear(q, .63), "no solid in animal position")
			if not ground.submerged:
				verify(ground.rise(q) > .1 and absf(ground.floor_at(q) - animal.position.y) < .05, "feet grounded")
		# Stand inside the old 13 m stop zone. Require horizontal travel from
		# each adult and youngster, not just bobbing or turning in place.
		var view: Vector3 = ground.xyz(p + Vector2(0, 9))
		ground.visibility_from(view, view)
		var starts := {}
		for member in group.animals:
			starts[member] = Vector2(member.position.x, member.position.z)
		for tick in 100:
			ground._process(.05)
		for member in group.animals:
			var end := Vector2(member.position.x, member.position.z)
			verify(member.visible and member.is_processing(), "active near visitor")
			verify(starts[member].distance_to(end) > 1.5, "family keeps travelling during observation")
			verify(end.distance_to(p) < 6. and member.attention > .99, "family stays by its observation site")
	var group: Dictionary = ground.reserve.groups[0]
	var animal = group.animals[0]
	var observer: Vector3 = ground.xyz(group.center)
	ground.visibility_from(observer, observer)
	ground._process(.05)
	verify(animal.visible and animal.attention > 0., "close family notices the player")
	var at: Vector3 = animal.position
	ground.set_calm(true)
	ground._process(.05)
	verify(animal.position == at, "reserve honours reduced motion")
	ground.set_calm(false)
	ground.visibility_from(Vector3.ZERO, Vector3.ZERO)
	verify(not animal.visible and not animal.is_processing(), "distant actors culled")


func _herd(ground):
	# Visit every grazer, including ones near trees, logs and riverbanks.
	# The player need not leave for a grazer to finish its greeting.
	var walkers := 0
	for patch in ground.grazers:
		var animal = patch.agent
		var initial: Vector3 = animal.position
		verify(not is_zero_approx(patch.radius), "every grazer has a route")
		for j in 96:
			var p: Vector2 = patch.center + Vector2.from_angle(j * TAU / 96.) * patch.radius
			verify(ground.ground_trails.clear(p, .63) and ground.rise(p) > .1, "dry, unobstructed loop")
			verify(ground.slope_at(p).y > .8 and ground.obstruction(p).is_zero_approx(), "walkable slope and logs")
		animal.clock = 3.
		ground.visibility_from(initial, initial + Vector3(40, 0, 43))
		for i in 30:
			ground._process(.05)
		verify(initial.distance_to(animal.position) > .25, "walk before approach")
		ground.observer = animal.position + Vector3(2, 0, 2)
		for i in 30:
			ground._process(.05)
		verify(is_zero_approx(animal.speed) and animal.attention > .99, "herbivore calms near visitor")
		var resting: Vector3 = animal.position
		var stride: float = animal.stride
		for tick in 80:
			ground._process(.05)
			animal._process(.05)
		if resting.distance_to(animal.position) > 1.5 and animal.motion > .1 and animal.stride != stride:
			walkers += 1
		var walking: Vector3 = animal.position
		ground.set_calm(true)
		ground._process(.05)
		verify(animal.position == walking and not animal.is_processing(), "freeze mid-stride in calm mode")
		ground.set_calm(false)
		ground._process(.05)
		verify(animal.position != walking and animal.is_processing(), "resume after calm mode")
	verify(walkers == ground.grazers.size() and walkers > 0, "all grazers walk while the visitor stays")
	print("RUN herbivores ", walkers, " strolling, ", ground.grazers.size(), " present")


func _companions(w):
	var player_start: Vector2 = w.at
	verify(not w.followers.is_empty(), "friends restored in free exploration")
	for tick in 100:
		w._process(.05)
	var starts := {}
	for pal in w.followers:
		starts[pal] = Vector2(pal.position.x, pal.position.z)
	for tick in 60:
		w._process(.05)
	verify(w.at.distance_to(player_start) < .01, "stationary player %s to %s" % [player_start, w.at])
	for pal in w.followers:
		var p := Vector2(pal.position.x, pal.position.z)
		verify(starts[pal].distance_to(p) > .9 and p.distance_to(w.at) < 6., "friends explore nearby")


# On the way between two shoal goals, the old path simplifier cut a
# corner through two overlapping rocks. Check both the approach and a
# restart from the edge of the smaller rock, without a second tap.
func _reef_passage():
	app.profile.friend = Kind.MINNOS
	app.explore(Book.Island.REEF)
	var world = app.world
	world.set_process(false)
	var target := Vector2(-47.47105, 40.29724)
	for origin in [Vector2(19.05205, -19.41736), Vector2(13.90235, -7.746173)]:
		for dt in [.05, .084, 1. / 60.]:
			world.at = origin
			world.velocity = Vector2.ZERO
			world.walking = false
			world.hop = 0.
			world.lift = 0.
			world.blocked = false
			world.detour_time = 0.
			world.walk_to(target)
			for tick in ceili(27. / dt):
				if world.at.distance_to(target) < 1.8:
					break
				world.action(world.blocked)
				world._move(dt)
			verify(world.at.distance_to(target) < 1.8, "reef passage from %s with time step %.3f" % [origin, dt])
	app.go("map")


func _run():
	seed(260623)
	_old_save()
	_outing_save()
	verify(Atlas.BOUNDS.x * Atlas.BOUNDS.y >= 4 * 115 * 90, "world area")
	verify(Book.ORDER[0] == Kind.BONCUK, "featured T. rex")
	app = Scene.instantiate()
	app.profile = Profile.new("")
	app.profile.sound = false
	root.add_child(app)
	_reef_passage()
	await process_frame
	# The novice route remains age-appropriate. Explorers can use a skill
	# without losing a hint or skipping an entire puzzle.
	var labels := []
	# Test the shared movement rules once each. All variants run in trials.gd.
	for kind in Book.ABILITIES.size():
		app.profile.friend = kind
		app.start(0)
		var w = app.world
		w.set_process(false)
		verify(w.skill.info.skill not in labels, "different labels")
		labels.append(w.skill.info.skill)
		verify(ResourceLoader.exists("res://art/voice/skill%d.ogg" % kind), "spoken talent")
		w.ability()
		var timer: float = w.skill.recharge
		w._process(.05)
		w.ability()
		verify(w.skill.remaining > 0 and w.skill.recharge < timer and w.cooldown == 0., "independent skill cooldown")
		match kind:
			Kind.MINNOS:
				verify(w.collection_radius() > 4.5, "neck reach")
				w.tap_goal(w.hint)
				for i in 47:
					w._process(.05)
					if w.route.found.size() > 0:
						break
				verify(w.route.found.size() == 1 and w.at.distance_to(w.route.points[0]) > 3., "long-range pickup")
			Kind.BONCUK:
				verify(w.show_path() and w.scent.size() >= 10 and w.scent[1].visible, "scent trail")
				w.axis = Vector2.RIGHT
				for i in 13:
					w._process(.05)
				verify(w.velocity.length() > w.TRAVEL_SPEED[kind], "T. rex sprint")
			Kind.KANAT:
				for i in 25:
					w._process(.05)
				verify(w.lift > 5. and w.show_path(), "thermal and viewpoint")
				w.action(true)
				w.action(false)
				for i in 45:
					w._process(.05)
				verify(is_zero_approx(w.lift), "return to glide height")
			Kind.POFUDUK:
				var before: int = w.ground.logs.size()
				var log_segment: Array = w.ground.logs[0]
				var mid: Vector2 = (log_segment[0] + log_segment[1]) * .5
				w.walk_to(mid)
				for i in 83:
					w._process(.05)
					if w.ground.logs.size() < before:
						break
				verify(w.ground.logs.size() == before - 1 and not w.blocked, "move real obstacle")
			Kind.KOPUK:
				for i in 10:
					w._process(.05)
				verify(w.lift <= -1.4 and w.skill.acceleration() > 3., "flipper dive")
			Kind.MAVIS:
				verify(w.skill.drift(1., w.at).is_zero_approx(), "swim against current")
				for i in 7:
					w._process(.05)
				verify(w.skill.speed() > 1.7, "tail burst")
		w.skill.tick(30.)
		verify(w.skill.remaining == 0. and w.skill.recharge == 0. and w.skill.speed() == 1., "temporary skill")
		app.go("map")
		await process_frame
	if failed:
		quit(1)
		return
	var sites := 0
	for kind in [Kind.BONCUK, Kind.KANAT, Kind.KOPUK]:
		app.profile = Profile.new("")
		app.profile.sound = false
		app.audio.profile = app.profile
		app.profile.friend = kind
		app.profile.gems = [true, true, true, true, false]
		for island in 5:
			app.profile.island = island
			var route := Route.new(app.profile)
			route.take(route.target())
			route.save()
			var checkpoint: Dictionary = app.profile.checkpoints[island].duplicate(true)
			app.explore(island)
			var w = app.world
			w.set_process(false)
			_families(w.ground)
			if not w.ground.submerged:
				_herd(w.ground)
			if island == Book.Island.VALLEY:
				_companions(w)
			verify(w.route.step == "roam", "free discovery before winning")
			verify(not w.travel_to(1), "unknown site requires exploration")
			for i in 6:
				var data: Array = w.site(i)
				var target: Vector2 = data[0]
				var title: String = "%s / %s" % [kind, data[2]]
				verify(
					Atlas.NOTES.has(data[1]) and ResourceLoader.exists("res://art/voice/site_%s.ogg" % data[1]),
					title + " note"
				)
				w.track(i)
				for tick in 1360:
					if not w.walking and w.at.distance_to(target) < 1.61:
						break
					if w.blocked:
						w.action(true)
					w._process(.05)
					if app.profile.seen(island, i) and not w.tracking():
						break
				verify(app.profile.seen(island, i), title + " navigation " + str(w.at) + " to " + str(target))
				if failed:
					break
				sites += 1
			verify(app.profile.visited(island) == 6, "six sites")
			verify(w.travel_to(0) and w.at.distance_to(w.site(0)[0]) < 1.6, "return to known site")
			verify(w.travel_to(-1) and w.at == Atlas.SPAWN, "home route")
			w.rest()
			verify(app.profile.checkpoints[island] == checkpoint, "roaming did not overwrite mission")
			app.go("map")
			await process_frame
			if failed:
				quit(1)
				return
	app.queue_free()
	await process_frame
	print("PASS exploration ", sites, " journeys and ", checks, " checks")
	quit(1 if failed else 0)
