extends Node
const Profile = preload("res://game/profile.gd")
const Sound = preload("res://game/sound.gd")
const Menus = preload("res://game/menus.gd")
const Book = preload("res://game/catalog.gd")
const Friend = preload("res://game/friend.gd")
const HUD = preload("res://game/hud.gd")
const Nap = preload("res://game/nap.gd")
const Duel = preload("res://game/duel.gd")
const DuelHUD = preload("res://game/duel_hud.gd")
const FieldMap = preload("res://game/field_map.gd")
const Diopedia = preload("res://game/diopedia.gd")
const Safari = preload("res://game/safari.gd")
const Excavation = preload("res://game/excavation.gd")
const Activity = preload("res://game/activity.gd")
const Expedition = preload("res://game/expedition.gd")
const Voyage = preload("res://game/horizon/voyage.gd")
var wild_choice := false
var hatch_count := 0
var draft_name := ""
var suggested := 0
var profile = Profile.new()
var audio := Sound.new()
var layer := CanvasLayer.new()
var screen: Control
var world
var match_game
var page := "home"
var tab := 0
var journal_from := "home"
var selection := Book.Friend.BONCUK
var level_from := "home"
var greeted := false
var departure_id := 0
var bag_intro := false
var library := preload("res://game/library.gd").new()
var album_page := 0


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
		if page in ["play", "puzzle", "survey", "nap", "duel"]:
			pause()
		profile.save()


func _unhandled_key_input(event):
	if event.is_action_pressed("ui_cancel"):
		back()


func _redraw():
	var dig_state = screen if screen is Excavation and page == "dig" else null
	# On tablets cap only the 3D pass. Lettering and touch hit boxes
	# continue to use the window's native resolution.
	var pixels := get_window().size.x * get_window().size.y
	var budget := 1105920. if profile.economy else 2073600.
	var render_scale := sqrt(budget / maxi(1, pixels)) if OS.has_feature("mobile") or profile.economy else 1.
	get_viewport().scaling_3d_scale = clampf(render_scale, .4, 1.)
	get_viewport().msaa_3d = Viewport.MSAA_DISABLED if profile.economy else Viewport.MSAA_2X
	if is_instance_valid(world) and world.endless:
		world.land.economy = profile.economy
	if is_instance_valid(screen):
		if screen is HUD and is_instance_valid(world):
			screen.reset()
		if screen is Safari:
			screen.restore()
		screen.hide()
		screen.queue_free()
	match page:
		"birth", "name", "wild_loading":
			screen = preload("res://game/horizon/birth.gd").new()
		"passport", "wild_map", "quest":
			screen = preload("res://game/horizon/notebook.gd").new()
		"measure":
			screen = preload("res://game/ruler.gd").new()
		"diopedia", "entry", "guess", "fossils":
			screen = Diopedia.new()
		"pack", "weather", "nursery", "start_trip", "museum":
			screen = preload("res://game/backpack.gd").new()
		"album", "portrait", "photo":
			screen = Safari.new()
		"dig":
			screen = Excavation.new()
		"duel":
			screen = DuelHUD.new()
		"nap":
			screen = Nap.new()
		"play":
			screen = HUD.new()
		"survey":
			screen = FieldMap.new()
		"dance", "puzzle":
			screen = Activity.new()
		_:
			screen = Menus.new()
	layer.add_child(screen)
	if screen is Menus:
		screen.display(self, page, tab)
	elif screen is Excavation:
		screen.display(self, dig_state)
	else:
		screen.display(self)


func go(key: String, option := -1):
	if option < 0:
		option = Book.Friend.BONCUK if key == "choose" else 0
	if key == "choose":
		selection = option
	if key in ["map", "home"]:
		wild_choice = false
	if key == "level" and page != "level":
		level_from = page
	if key == "journal" and page != "journal":
		journal_from = page
	if is_instance_valid(world) and world.kit:
		world.kit.sky.listen(false)
		if world.endless and world.land.spring:
			world.land.spring.listen(false)
	if is_instance_valid(world) and key in ["home", "map", "choose"]:
		if world.endless:
			world.save_position()
		match_game = null
		world.ground.reset_colors()
		world.queue_free()
		world = null
		audio.stage = -1
	if is_instance_valid(world):
		world.process_mode = (
			Node.PROCESS_MODE_INHERIT if key in ["play", "dance", "nap", "duel"] else Node.PROCESS_MODE_DISABLED
		)
	audio.quiet = key == "puzzle"
	var changed := key != page
	page = key
	tab = option
	if page == "play":
		world.prepare_kit()
	audio.stop_voice()
	audio.note(1, -15)
	_redraw()
	if page == "species":
		audio.say(("species%d" if tab < Book.ABILITIES.size() else "bilgi%d") % tab, .23)
	elif changed and page in ["choose", "map", "closed"]:
		audio.say("wild_choose" if wild_choice and page == "choose" else page, 0.18)


func compare(id: int):
	library.compare_with = Book.S.SPINOSAURUS if id == Book.S.TYRANNOSAURUS else Book.S.TYRANNOSAURUS
	library.comparison_page = Book.MENU.find(library.compare_with) / library.PER_PAGE
	go("measure",id)


func open_book(id := -1, moves := false):
	var focus := (tab if page == "choose" else -1) if id < 0 else id
	library.begin(page,tab,profile,focus)
	library.moves = moves
	if id < 0:
		go("diopedia")
		audio.say("diopedia",.28)
	else:
		read_card(id)


func read_card(id: int):
	profile.open_card(id)
	if id in library.shown:
		library.page = library.shown.find(id) / library.PER_PAGE
	go("entry",id)


func back():
	match page:
		"birth", "name", "wild_loading":
			if page == "name" and screen.board and screen.board.visible:
				screen._close_keys()
				return
			if is_instance_valid(world):
				go("passport")
			else:
				go("choose", profile.friend)
		"quest":
			go("passport" if tab == 1 else "play")
		"wild_map", "passport":
			if is_instance_valid(screen.prompt):
				screen.prompt.queue_free()
			else:
				go("play")
		"weather":
			go("passport" if world.endless else "pack")
		"measure":
			go("entry",tab)
		"entry":
			if library.return_to_quiz:
				library.return_to_quiz = false
				go("guess")
			else:
				library.refresh(profile)
				go("diopedia")
		"guess", "fossils":
			library.refresh(profile)
			go("diopedia")
		"diopedia":
			go(library.origin, library.origin_tab)
		"pack":
			go("play")
		"portrait":
			go("album")
		"album", "photo", "dig", "museum", "nursery", "start_trip":
			go("passport" if world.endless else "pack")
		"nap":
			wake_up()
		"home":
			get_tree().quit()
		"choose":
			go("home")
		"species":
			go("choose", tab)
		"lengths":
			go("species", tab)
		"map":
			go("choose", profile.friend)
		"closed", "won", "visit", "earned":
			go("map")
		"journal":
			go(journal_from)
		"level":
			go(level_from)
		"loading":
			go("visit", tab)
		"survey":
			go("play")
		"play", "puzzle", "duel":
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
	audio.say(("fact%d" if id < Book.ABILITIES.size() else "bilgi%d") % id)


func help():
	audio.say(("hint%d" if profile.guide else "help%d") % profile.mode())


func choose_wild():
	wild_choice = true
	go("choose", profile.friend)


func begin_wild(id: int):
	if is_instance_valid(world) or page in ["birth", "name", "wild_loading"]:
		return
	wild_choice = true
	profile.friend = id
	profile.save()
	var life = profile.life_for(id)
	if life.nickname.is_empty():
		hatch_count = 0
		suggested = id % life.NAMES.size()
		draft_name = life.NAMES[suggested]
		go("birth", id)
		audio.say("wild_birthsea" if live_birth() else "wild_birth", .14)
	else:
		launch_wild()


func live_birth() -> bool:
	return profile.friend in [Book.S.MOSASAURUS, Book.S.PLESIOSAURUS]


func name_animal():
	if page != "name":
		return
	var life = profile.life_for(profile.friend)
	life.nickname = life.valid_name(draft_name)
	if life.nickname.is_empty():
		life.nickname = life.NAMES[suggested]
	profile.save()
	if is_instance_valid(world):
		go("passport")
	else:
		launch_wild()


func launch_wild():
	if page == "wild_loading" or is_instance_valid(world):
		return
	departure_id += 1
	var current := departure_id
	go("wild_loading")
	await get_tree().process_frame
	await get_tree().process_frame
	if page != "wild_loading" or current != departure_id:
		return
	audio.stage = 0
	audio.habitat = profile.mode()
	world = Voyage.new()
	add_child(world)
	world.setup(self)
	go("play")
	audio.say("wild_first" if world.hello else "wild_more", .38)


func choose(id: int):
	if wild_choice:
		begin_wild(id)
		return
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
	if island == Book.Island.FESTIVAL and not profile.festival_open():
		go("closed")
	else:
		go("visit", island)


func open_survey():
	if page == "play" and world.endless:
		world.rest()
		go("wild_map")
		audio.say("wild_map", .14)
		return
	if page == "play":
		if world.kit and world.kit.trip.active():
			open_pack()
			return
		world.rest()
		go("survey")
		audio.say("local_map", .12)


func course(id: int):
	go("play")
	world.track(id)
	world._update_guide()


func return_to(id: int):
	if world.travel_to(id):
		go("play")


# Present the chosen island before the 3D scene and local navigation
# grid are built. Double taps can't start a second expedition.
func depart(island: int, activity: String):
	if page != "visit":
		return
	go("loading", island)
	departure_id += 1
	var current := departure_id
	await get_tree().process_frame
	await get_tree().process_frame
	if page != "loading" or departure_id != current:
		return
	if activity == "dance":
		explore(island, true)
	else:
		start(island, activity != "story", activity == "trial")
		if activity == "duel":
			challenge()


func challenge(guest := -1, local := false):
	if page != "play" or is_instance_valid(match_game):
		return
	world.stop_moving()
	world.practice.reset(world)
	world.care.finish(world)
	match_game = Duel.new()
	match_game.local = local
	world.add_child(match_game)
	match_game.setup(self, guest)
	go("duel")
	audio.say("pair" if local else "duel", .14)


func leave_duel():
	if not is_instance_valid(match_game):
		return
	match_game.close()
	match_game = null
	go("play")


func explore(island: int, festival := false):
	start(island, true)
	if festival:
		dance()


func start(island: int, free_play := false, outing := false):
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
	world.setup(self, free_play, outing)
	world.tutorial = (not free_play and island == 0 and world.route.phase == 0 and world.route.found.is_empty())
	task()


func task(reunited := false):
	if world.endless:
		go("play")
		return
	var id: String = world.route.step
	go("puzzle" if id in world.Route.PUZZLES else "play")
	if id == "roam" and not bag_intro:
		bag_intro = true
		audio.say("bag_first", .38)
		return
	if reunited:
		audio.say("reunion", .12, "meet" if world.observing() else world.route.task_voice())
	elif world.route.on_trail():
		audio.say(world.route.task_voice(), .12)
	elif world.observing():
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


func open_quest():
	if page not in ["play", "passport"] or not world.endless:
		return
	var from_book := page == "passport"
	world.rest()
	world.care.finish(world)
	world.practice.reset(world)
	go("quest", int(from_book))
	audio.say(world.trek.sound(), .16)


func open_pack():
	if page != "play" or not world.kit:
		return
	world.rest()
	world.practice.reset(world)
	world.care.finish(world)
	world._camera(true)
	if world.endless:
		go("passport")
		audio.say("wild_life" if world.life.stage < 2 else "wild_more", .13)
		return
	go("pack")
	audio.say("bag", .13)


func start_trip(mode: String):
	if page not in ["start_trip", "nursery", "pack", "weather"]:
		return
	go("play")
	world.kit.trip.start(mode)
	world._camera(true)


func resume():
	world.ground.set_calm(profile.reduced_motion)
	if is_instance_valid(match_game):
		go("duel")
		return
	if world.care.sleeping():
		go("nap")
		return
	task()


func wake_up():
	if page == "nap":
		world.care.wake(world)
		go("play")


func earned():
	world.route.save()
	world.route.roam()
	world.spawn_goals()
	go("earned")
	audio.note(6)
	audio.say("badge", .16)


func victory():
	var id: int = profile.island
	var first := not bool(profile.gems[id])
	profile.gems[id] = true
	# Earning an accessory only unlocks it. Dressing is always a choice.
	world.route.advance()
	world.spawn_goals()
	go("won", 0 if first else 1)
	audio.say("win" if first else "replay", 0.24)
	audio.note(5)


func roam():
	world.dance_mode = false
	world.practice.show()
	world.actor.dancing = false
	for buddy in world.followers:
		if buddy is Friend:
			buddy.dancing = false
	resume()


func dance():
	while world.followers.size() < 4:
		world._add_follower(world.followers.size())
	world.begin_dance()
	go("dance")
	audio.say("dance")
