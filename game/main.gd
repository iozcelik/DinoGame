extends Node
const Profile = preload("res://game/profile.gd")
const Sound = preload("res://game/sound.gd")
const Menus = preload("res://game/menus.gd")
const Book = preload("res://game/catalog.gd")
const Friend = preload("res://game/friend.gd")
const HUD = preload("res://game/hud.gd")
const Activity = preload("res://game/activity.gd")
const Expedition = preload("res://game/expedition.gd")
var profile = Profile.new()
var audio := Sound.new()
var layer := CanvasLayer.new()
var screen: Control
var world
var page := "home"
var tab := 0
var journal_from := "home"
var level_from := "home"
var greeted := false


func _ready():
	audio.profile = profile
	add_child(audio)
	add_child(layer)
	get_viewport().size_changed.connect(_redraw)
	_redraw()


func _notification(what):
	if not is_node_ready():
		return
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		back()
	if what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		if page in ["play", "puzzle"]:
			pause()
		profile.save()


func _unhandled_key_input(event):
	if event.is_action_pressed("ui_cancel"):
		back()


func _redraw():
	if is_instance_valid(screen):
		if screen is HUD and is_instance_valid(world):
			screen.reset()
		screen.hide()
		screen.queue_free()
	match page:
		"play":
			screen = HUD.new()
		"dance", "puzzle":
			screen = Activity.new()
		_:
			screen = Menus.new()
	layer.add_child(screen)
	if screen is Menus:
		screen.display(self, page, tab)
	else:
		screen.display(self)


func go(key: String, option := 0):
	if key == "level" and page != "level":
		level_from = page
	if key == "journal" and page != "journal":
		journal_from = page
	if is_instance_valid(world) and key in ["home", "map", "choose"]:
		world.queue_free()
		world = null
		audio.stage = -1
	if is_instance_valid(world):
		world.process_mode = Node.PROCESS_MODE_INHERIT if key in ["play", "dance"] else Node.PROCESS_MODE_DISABLED
	audio.quiet = key == "puzzle"
	var changed := key != page
	page = key
	tab = option
	audio.stop_voice()
	audio.note(1, -15)
	_redraw()
	if changed and page in ["choose", "map", "closed"]:
		audio.say(page, 0.18)


func back():
	match page:
		"home":
			get_tree().quit()
		"choose":
			go("home")
		"map":
			go("choose", profile.friend / 3)
		"closed", "won", "visit":
			go("map")
		"journal":
			go(journal_from)
		"level":
			go(level_from)
		"play", "puzzle":
			pause()
		"dance":
			go("map")
		"pause":
			resume()
		"settings":
			go("pause" if is_instance_valid(world) else "home")


func toggle_audio():
	toggle("sound")


func choose_level(tier: int):
	if tier == profile.difficulty:
		back()
		return
	profile.set_difficulty(tier)
	# A paused expedition belongs to its original book.
	go("map" if is_instance_valid(world) or level_from == "map" else "home")
	audio.say(["little", "explorer", "expert"][tier], 0.08)


func toggle(key: String):
	profile.set(key, not profile.get(key))
	if key == "narration":
		if profile.narration:
			profile.sound = true
		else:
			audio.stop_voice()
	profile.save()
	audio.note(3)
	_redraw()


func fact(id: int):
	audio.say("fact%d" % id)


func help():
	audio.say(("hint%d" if profile.guide else "help%d") % profile.mode())


func choose(id: int):
	profile.friend = id
	profile.save()
	go("map")
	if not greeted and profile.gems.count(true) == 0 and profile.checkpoints.is_empty():
		audio.say("welcome", 0.1)
		greeted = true


func paint(id: int, index: int):
	profile.paints[id] = index
	profile.save()
	go("journal", id)


func wear(id: int, island: int):
	if profile.unlocked(island):
		profile.hats[id] = -1 if profile.hats[id] == island else island
		profile.save()
		go("journal", id)
	else:
		audio.say("gift")


func visit(island: int):
	if profile.gems[island]:
		go("visit", island)
	else:
		start(island)


func explore(island: int, festival := false):
	start(island, true)
	if festival:
		dance()


func start(island: int, free_play := false):
	if island == Book.Island.FESTIVAL and not profile.festival_open():
		go("closed")
		return
	profile.island = island
	if free_play:
		profile.save()
	audio.stage = island
	audio.habitat = profile.mode()
	world = Expedition.new()
	add_child(world)
	world.setup(self, free_play)
	world.tutorial = not free_play and island == 0 and world.route.phase == 0 and world.route.found.is_empty()
	task()


func task():
	var id: String = world.route.step
	go("puzzle" if id in world.Route.PUZZLES else "play")
	if world.observing():
		audio.say("meet", 0.12)
	elif world.route.searching():
		audio.say(world.route.task_voice(), 0.16, "seek" if world.tutorial else "match")
	elif id == "rainbow" and not world.route.guided:
		audio.say("pattern", 0.16)
	elif id == "pearl" and not world.route.guided:
		audio.say("pearlmath", 0.16)
	elif id == "gem" and world.route.zone == Book.Island.VALLEY:
		audio.say("garden", 0.16)
	else:
		audio.say(world.route.task_voice(), 0.16)


func pause():
	world.rest()
	go("pause")


func resume():
	world.ground.set_calm(profile.reduced_motion)
	task()


func victory():
	var id: int = profile.island
	var first := not bool(profile.gems[id])
	profile.gems[id] = true
	if first:
		profile.hats[profile.friend] = id
		world.actor.wear(id)
	world.route.advance()
	world.spawn_goals()
	go("won", 0 if first else 1)
	audio.say("win" if first else "replay", 0.24)
	audio.note(5)


func roam():
	world.dance_mode = false
	world.actor.dancing = false
	for buddy in world.followers:
		if buddy is Friend:
			buddy.dancing = false
	resume()


func dance():
	world.begin_dance()
	go("dance")
	audio.say("dance")
