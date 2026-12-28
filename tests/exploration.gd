extends SceneTree

const Scene = preload("res://main.tscn")
const Profile = preload("res://game/profile.gd")
const Route = preload("res://game/route.gd")
const Book = preload("res://game/catalog.gd")
const Instinct = preload("res://game/instinct.gd")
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


func _herd(ground):
	# Visiting a herd should never trigger a chase. The animals slow,
	# watch the visitor, and resume browsing after the visitor leaves.
	var walkers := 0
	for patch in ground.grazers:
		var animal = patch.agent
		var initial: Vector3 = animal.position
		animal.visible = true
		animal.clock = 3.
		ground.observer = initial + Vector3(40, 0, 43)
		for i in 30:
			ground._process(.05)
		if initial.distance_to(animal.position) > .25:
			walkers += 1
		ground.observer = animal.position + Vector3(2, 0, 2)
		for i in 30:
			ground._process(.05)
		verify(is_zero_approx(animal.speed) and animal.attention > .99, "herbivore calms near visitor")
		var resting: Vector3 = animal.position
		ground.set_calm(true)
		ground._process(.05)
		verify(animal.position == resting, "no wildlife motion in calm mode")
		ground.set_calm(false)
	print("RUN herbivores ", walkers, " strolling, ", ground.grazers.size(), " present")
	return walkers


func _run():
	seed(260623)
	_old_save()
	verify(Atlas.BOUNDS.x * Atlas.BOUNDS.y == 25 * 23 * 18, "world area")
	verify(Book.ORDER[0] == Kind.BONCUK, "featured T. rex")
	app = Scene.instantiate()
	app.profile = Profile.new("")
	app.profile.sound = false
	root.add_child(app)
	# The novice route remains age-appropriate. Explorers can use a skill
	# without losing a hint or skipping an entire puzzle.
	var labels := []
	for kind in Book.FRIENDS.size():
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
	var walkers := 0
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
			if kind == Kind.BONCUK:
				walkers += _herd(w.ground)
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
	verify(walkers >= 3, "moving herds across the five islands")
	app.queue_free()
	await process_frame
	print("PASS exploration ", sites, " journeys and ", checks, " checks")
	quit(1 if failed else 0)
