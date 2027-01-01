extends SceneTree

const Game = preload("res://main.tscn")
const Profile = preload("res://game/profile.gd")
const Book = preload("res://game/catalog.gd")
const Route = preload("res://game/route.gd")
var app
var plays := 0
var checks := 0
var failed := false


func _initialize():
	call_deferred("_run")


func check(ok: bool, trace: String):
	checks += 1
	if not ok:
		printerr("FAILED ", trace)
		failed = true


func _run():
	seed(718292)
	app = Game.instantiate()
	app.profile = Profile.new("")
	app.profile.sound = false
	root.add_child(app)
	for tier in [1, 0, 2]:
		app.profile = Profile.new("")
		app.profile.sound = false
		app.audio.profile = app.profile
		app.profile.set_difficulty(tier)
		app.profile.gems = [true, true, true, true, false]
		await journey()
		if failed:
			return
	app.queue_free()
	await process_frame
	print("PASS trials ", plays, " outings, ", checks, " checks")
	quit(1 if failed else 0)


func journey():
	var count := Book.COUNT if OS.get_environment("DINO_ALL") == "1" else Book.ABILITIES.size()
	for kind in count:
		var style: int = Book.FRIENDS[kind].style
		app.profile.friend = kind
		for zone in 5:
			var label := (
				"%s %s %s" % [Book.FRIENDS[kind].title, Book.NAMES[zone], Profile.LEVELS[app.profile.difficulty]]
			)
			app.profile.island = zone
			var trip := Route.new(app.profile)
			trip.take(trip.target())
			trip.save()
			var checkpoint: Dictionary = app.profile.checkpoints[zone].duplicate(true)
			app.start(zone, true, true)
			var world = app.world
			world.set_process(false)
			check(world.route.step == "trial" and world.route.found == [], label + " new")
			check(ResourceLoader.exists("res://art/voice/" + world.route.task_voice() + ".ogg"), label + " narration")
			for index in 3:
				check(world.hint == index, label + " target")
				var target: Vector2 = world.goal_at(index)
				world.tap_goal(index)
				# The player may arrive before the skill is charged. A star
				# is for orientation only, never completion of a species task.
				if index == 0:
					world.scan_path()
					check(not world.at_height(), label + " no free completion")
					if style == Book.Friend.BONCUK:
						world._animate_goals()
						check(not world.goals[index].get_node("Goal").visible, label + " clue without scent")
					if style == Book.Friend.MAVIS:
						world.at = target
						world.walking = false
						world.velocity = Vector2.ZERO
				for tick in 1300:
					if app.page == "earned" or world.route.found.size() > index:
						break
					var distance: float = world.at.distance_to(target)
					if distance < 16. and world.skill.recharge <= 0.:
						world.ability()
					if world.blocked and style != Book.Friend.POFUDUK:
						world.action(true)
					if tick % 15 == 0 and not world.blocked and distance > 1.:
						world.tap_goal(index)
					world._process(.05)
				check(
					app.profile.trial_progress(zone) == index + 1,
					label + " step " + str(index) + " at " + str(world.at) + " target " + str(target)
				)
				check(app.profile.checkpoints[zone] == checkpoint, label + " story saved")
				if failed:
					quit(1)
					return
				if index == 0 and zone == 0:
					app.pause()
					app.go("map")
					await process_frame
					app.start(zone, true, true)
					world = app.world
					world.set_process(false)
					check(world.route.found == [0], label + " resume")
			check(app.page == "earned" and not app.profile.gems[4], label + " badge, not festival gem")
			app.roam()
			check(app.page == "play" and world.route.step == "roam", label + " continue")
			app.go("map")
			await process_frame
			plays += 1
		print("RUN skills ", plays)
