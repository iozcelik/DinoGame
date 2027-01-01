extends "res://tests/interaction.gd"

# Drive real menu buttons. Keep the test album, guide and progress isolated
# from the player's save. All sizes exercise the same code as the APK.
const Book = preload("res://game/catalog.gd")
const Guide = Book.Guide
const Library = preload("res://game/library.gd")
const Studio = preload("res://game/specimen.gd")
const Rig = preload("res://game/rig.gd")
const Friend = preload("res://game/friend.gd")
const Care = preload("res://game/care.gd")
const Key = preload("res://game/outings.gd")
var area: Rect2
var index: Library


func _run():
	var dims := OS.get_environment("DINO_SIZE").split("x")
	root.size = Vector2i(int(dims[0]), int(dims[1])) if dims.size() == 2 else Vector2i(1280, 720)
	root.content_scale_size = Vector2i(1280, 720)
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND
	screen_size = root.get_visible_rect().size
	area = Rect2(Vector2.ZERO, screen_size).grow(1.)
	seed(70054)
	game = Scene.instantiate()
	game.profile = Profile.new("")
	game.profile.reduced_motion = true
	game.profile.narration = false
	root.add_child(game)
	index = game.library
	await process_frame
	_catalog()
	_narration()
	_records()
	if failed:
		return
	await _browse()
	if failed:
		return
	await _questions()
	# Let the audio thread drain any short quiz calls before shutdown.
	game.profile.sound = false
	await process_frame
	await _selector()
	if failed:
		return
	await _islands()
	game.queue_free()
	await process_frame
	await process_frame
	if not failed:
		print("PASS diopedia ", Book.COUNT, " species, ", assertions, " checks ", root.size)
	quit(1 if failed else 0)


func _catalog():
	var unique := {}
	var roster := {}
	var wild := {}
	var dinos := 0
	var extra := 0
	for id in Book.MENU:
		roster[id] = true
	for zone in 5:
		var land := {}
		for i in Wilds.FAMILIES:
			var kind := Wilds.species(zone, false, i)
			land[kind] = true
			wild[kind] = true
			wild[Wilds.species(zone, true, i)] = true
		check(land.size() == Wilds.FAMILIES, "no duplicate land families on island %d" % zone)
	check(roster.size() == Book.COUNT and Book.MENU.size() == Book.COUNT, "permutation of all cards")
	check(Guide.PAGES.size() == Book.COUNT and Book.HUES.size() == Book.COUNT, "complete catalog")
	for id in Book.COUNT:
		var info: Dictionary = Book.FRIENDS[id]
		var page: Dictionary = Guide.PAGES[id]
		check(not unique.has(page.genus) and roster.has(id), "distinct genus %d" % id)
		unique[page.genus] = true
		if page.group != Guide.Group.OTHER:
			dinos += 1
			if id > Wilds.TURTLE:
				extra += 1
		check(info.mode == Book.Habitat.AIR or wild.has(id), "wild family for " + info.title)
		check(not Library.island(id).is_empty(), "field tip " + info.title)
		check(info.speed > 0. and info.duration > 0. and info.recovery > info.duration, "play stats " + info.title)
		check(page.mya >= 66 and page.mya < 240 and page.meters > 0., "age and length " + info.title)
		for key in ["genus", "epithet", "period", "spoken", "place", "food", "clue", "note"]:
			check(not page[key].is_empty(), "card %s %s" % [info.title, key])
		var paths := [
			"art/voice/bilgi%d.ogg" % id,
			"art/voice/animal%d.ogg" % id,
			"art/field/reply%d.ogg" % id,
			"art/voice/skill%d.ogg" % id,
			"art/voice/hamle%d.ogg" % id,
			"art/voice/trial%d.ogg" % info.style
		]
		for path in paths:
			var voice := load("res://" + path) as AudioStream
			check(voice and voice.get_length() > .1, "playable clip " + path)
		var img := load("res://art/guide/%d.webp" % id) as Texture2D
		check(img and img.get_size() == Vector2(560, 280), "portrait %d" % id)
		check(game.audio.actions.has("reply%d" % id), "field sound registered")
	check(dinos == 50 and extra == 45, "45 newcomers, 50 dinosaurs and 4 other reptiles")
	var options := Library.new()
	options.begin("home", 0, game.profile)
	for i in Library.TABS.size():
		options.filter = i
		options.refresh(game.profile)
		if i == Library.Filter.DINOSAURS:
			check(options.shown.size() == dinos, "exclude non-dinosaurs")
		elif i == Library.Filter.SEA:
			check(options.shown.size() == 3 and Book.S.ARCHELON in options.shown, "sea list")
		elif i == Library.Filter.AIR:
			check(options.shown.size() == 2 and Book.S.MICRORAPTOR in options.shown, "two gliders")
		elif i == Library.Filter.FAVORITES:
			check(options.shown.is_empty(), "empty favourites")
		else:
			check(options.shown.size() > 5, "filter %d" % i)
	options.filter = Library.Filter.ALL
	for id in Book.COUNT:
		for term in [Guide.PAGES[id].spoken, Guide.PAGES[id].genus.to_upper(), Guide.scientific(id),
				Book.FRIENDS[id].skill, Book.FRIENDS[id].attack]:
			options.query = term
			options.refresh(game.profile)
			check(id in options.shown, "lookup " + term)


func _narration():
	var lines: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://tools/narration.tr.json"))
	var keys := lines.keys()
	for id in Book.COUNT:
		for prefix in ["animal", "bilgi", "skill", "hamle"]:
			keys.append(prefix + str(id))
	var digests := {}
	for key in keys:
		var path := "res://art/voice/%s.ogg" % key
		var speech := load(path) as AudioStreamOggVorbis
		check(speech and not speech.loop and speech.get_length() > .2, "single spoken line " + key)
		if not speech:
			return
		var hash := FileAccess.get_sha256(path)
		check(not hash.is_empty() and not digests.has(hash), "unique recording " + key)
		digests[hash] = key
		if key in ["attack", "defense"]:
			check(speech.get_length() < 1., "prompt fits the fastest duel " + key)
	var files := Array(DirAccess.get_files_at("res://art/voice")).filter(func(f): return f.ends_with(".ogg"))
	check(files.size() == keys.size(), "all narration clips accounted for")


func _records():
	var path := "user://guide%d_%d.cfg" % [OS.get_process_id(), Time.get_ticks_usec()]
	var data := ConfigFile.new()
	data.set_value("play", "friend", 5)
	data.set_value("prefs", "difficulty", 1)
	data.set_value("route1", "0", true)
	data.set_value("outdoors", "course89", 51247)
	data.set_value("outdoors", "calls", 511)
	data.set_value("outdoors", "nest3", 3)
	data.set_value("outdoors", "egg3", 3)
	data.set_value("paint", "5", 4)
	data.set_value("hats", "5", 0)
	data.set_value("talents", "29", 3)
	data.set_value("diopedia", "stars", -1)
	data.set_value("diopedia", "read", "corrupt")
	check(data.save(path) == OK, "old profile")
	var p := Profile.new(path)
	check(p.gems[0] and p.friend == 5 and p.hats[5] == 0 and p.paints[5] == 4, "kept old outfit")
	check(p.trial_progress(4) == 3 and p.collection.cracks[3] == 3, "old badge and nest")
	check(p.read_pages == 0 and p.favorites == 0, "ignore malformed bookmarks")
	var trip := Key.new()
	trip.w = {"actor": {"kind": 0}, "route": {"level": 0, "zone": 0}}
	var keys := {}
	for id in Book.COUNT:
		trip.w.actor.kind = id
		for tier in 3:
			trip.w.route.level = tier
			for zone in 5:
				trip.w.route.zone = zone
				var key := trip.key()
				check(not keys.has(key) and key >= 0 and key < p.collection.COURSES, "unique course %d" % key)
				keys[key] = true
				if id < 6:
					check(key == (tier * 6 + id) * 5 + zone, "kept old race numbers")
	trip.free()
	var last := Book.COUNT - 1
	p.friend = last
	p.paints[last] = 2
	p.hats[last] = 0
	p.collection.supplies[last] = 3
	p.collection.cracks[last] = 3
	p.collection.care[last] = 5
	p.collection.named[last] = 2
	p.collection.stay[last] = true
	p.collection.records[809] = 29200
	p.collection.echoes |= 1 << last
	var sample := Image.create_empty(256, 144, false, Image.FORMAT_RGB8)
	sample.fill(Color("599353"))
	check(p.collection.capture(last, 4, sample), "last photograph")
	p.trial_save(4, 2)
	p.open_card(last)
	p.star(0)
	p.star(last)
	var saved := Profile.new(path)
	check(saved.friend == last and saved.trial_progress(4) == 2, "last character saved")
	check(saved.paints[last] == 2 and saved.hats[last] == 0 and saved.hats[5] == 0, "outfits after restart")
	check(saved.collection.records == {89: 51247, 809: 29200}, "both generations of records")
	check(saved.favorites == 1 + (1 << last) and saved.read_pages == 1 << last, "saved high flags")
	check(saved.collection.echoes == 511 + (1 << last) and saved.collection.stay[last], "sound and nest")
	check(saved.collection.named[last] == 2 and saved.collection.care[last] == 5, "companion")
	check(saved.collection.photos.get(last) == 4 and saved.collection.load_photo(last) != null, "high photo id")
	DirAccess.remove_absolute(saved.collection._path(last))
	DirAccess.remove_absolute(saved.collection._directory)
	DirAccess.remove_absolute(path)


func _tap(path: String):
	var item: Button = game.screen.get_node_or_null(path)
	check(is_instance_valid(item) and item.is_visible_in_tree() and area.encloses(item.get_global_rect()), path)
	if not failed:
		tap_button(item)
	await process_frame


func _visible():
	for node in game.screen.find_children("*", "Label", true, false):
		if not node.is_visible_in_tree():
			continue
		check(
			area.encloses(node.get_global_rect()),
			"screen %s, label %s at %s" % [game.tab, node.text, node.get_global_rect()]
		)
		if node.autowrap_mode != TextServer.AUTOWRAP_OFF:
			check(
				node.get_visible_line_count() >= node.get_line_count(), "full paragraph %d %s" % [game.tab, node.text]
			)
	var controls := []
	for node in game.screen.find_children("*", "Button", true, false):
		if not node.is_visible_in_tree() or node.is_queued_for_deletion():
			continue
		var rect: Rect2 = node.get_global_rect()
		check(area.encloses(rect), "on screen " + node.name)
		for old in controls:
			check(not rect.intersects(old), "separate buttons " + node.name)
		controls.append(rect)


func _browse():
	await _tap("Diopedia")
	check(game.page == "diopedia" and index.pages() == 9, "shelf from home")
	_visible()
	await _tap("Cards/Filter6")
	check(index.shown.is_empty(), "empty favourite shelf")
	await _tap("Cards/Filter0")
	await _tap("Cards/Next")
	check(index.page == 1, "next row")
	await _tap("Cards/Previous")
	game.screen.search.text = "T.REX"
	game.screen.search.text_changed.emit("T.REX")
	await process_frame
	check(index.shown == [Book.S.TYRANNOSAURUS], "punctuation and case")
	game.screen.search.text = "GUR KUKREME"
	game.screen.search.text_changed.emit(game.screen.search.text)
	await process_frame
	check(index.shown == [Book.S.TYRANNOSAURUS], "unaccented attack search")
	var badge = game.screen.get_node("Cards/Entry3/Match/Move")
	check(badge.text == "Gür kükreme", "show why a species matched")
	_visible()
	await _tap("Cards/Entry3")
	check(index.moves and game.screen.has_node("Guide/Strike"), "move search opens the matching section")
	await _tap("Back")
	await _tap("Cards/Filter0")
	var all := {}
	for n in index.pages():
		await _tap("Cards/Page%d" % n)
		check(index.page == n, "direct page")
		_visible()
		for j in 6:
			var id: int = index.shown[n * 6 + j]
			await _tap("Cards/Entry%d" % id)
			check(game.page == "entry" and game.tab == id, "detail %d" % id)
			_visible()
			var view: Studio = game.screen.view
			var model = view.animal
			var habitat: int = Book.FRIENDS[id].mode
			check(model.kind == id and model.mode == habitat, "same playable model")
			check(model.legs.size() == (0 if habitat else (2 if model.biped else 4)), "feet %d" % id)
			if habitat == Book.Habitat.AIR:
				check(model.tips.size() == 2, "wing joints")
			var yaw := view.angle
			var drag := InputEventScreenDrag.new()
			drag.relative = Vector2(71, 0)
			view.get_parent().gui_input.emit(drag)
			check(absf(view.angle - yaw) > .37, "turn the model")
			for i in 8:
				view.turn(PI * .25)
				var frame: Vector3 = view.frame.size
				check(
					frame.x <= view.camera.size * Vector2(view.size).aspect() and frame.y <= view.camera.size,
					"whole body fits %d" % id
				)
			var copy := Friend.new(id, 0, 4)
			check(copy.torso != model.torso and copy.jaw != model.jaw, "separate skeletons")
			copy.speed = .82
			copy.tread(.47, Vector3.UP)
			copy._process(.18)
			check(copy.head.transform.is_finite() and copy.jaw.transform.is_finite(), "animation %d" % id)
			if id != Book.S.PTERANODON and id != Book.S.ARCHELON:
				check(copy.tail and copy.tail.transform.is_finite(), "articulated tail %d" % id)
			check(copy.snout == model.snout and copy.legs.size() == model.legs.size(), "joints restored")
			copy.free()
			check(Rig.cache.size() <= Rig.MAX_TEMPLATES, "bounded geometry cache")
			all[id] = true
			await _tap("Guide/Moves")
			_visible()
			var card: Dictionary = Book.FRIENDS[id]
			if id == 53:
				await _tap("Listen")
				check(game.audio.played == "hamle53" and game.screen.speaking == "hamle53", "read both moves")
			for section in ["Talent", "Strike"]:
				var panel := game.screen.get_node("Guide/" + section) as Panel
				var ability: bool = section == "Talent"
				check(panel.get_node("Title").text == (card.skill if ability else card.attack), section + " name")
				check(panel.get_node("Description").text == (card.use if ability else card.how), section + " text")
				await _tap("Guide/" + section + "/Try")
				check(view.demo.active and view.demo.striking != ability, "book demo %d" % id)
				check(not view.demo.trail.visible and not view.demo.cue.visible, "reduced motion static demo")
			check(game.tab == id and game.world == null, "card rehearsals do not start games")
			if id == 53:
				check(game.screen.speaking == "hamle53", "demonstrations respect the reader")
				await _tap("Call")
				check(not view.demo.active and not game.audio.voice.playing, "call cancels narration and demo")
				await _tap("Listen")
			await _tap("Guide/Facts")
			check(not game.audio.voice.playing and not game.audio.pending, "no narration across sections")
			check(not view.demo.active and not index.moves, "demo stops on page change")
			if id == 53:
				await _tap("Star")
				await _tap("Listen")
				check(
					game.audio.played == "bilgi53" and game.screen.speaking == "bilgi53",
					"manual read while auto voice is off"
				)
				await _tap("Listen")
				check(not game.audio.voice.playing and game.audio.pending.is_empty(), "stop on request")
				await _tap("Call")
				check(game.profile.favorites == 1 << id, "star on last card")
			game.back()
			await process_frame
			check(game.page == "diopedia" and index.page == n, "remember page")
			if failed:
				return
	check(all.size() == Book.COUNT and game.profile.read_pages == (1 << Book.COUNT) - 1, "all cards visited")
	await _tap("Cards/Filter6")
	check(index.shown == [53], "star filter")
	await _tap("Cards/Entry53")
	await _tap("Star")
	game.back()
	await process_frame
	check(index.shown.is_empty(), "unstar on favourites")
	await _tap("Cards/Filter4")
	await _tap("Cards/Entry20")
	await _tap("Next")
	check(game.page == "entry" and game.tab == 1, "cycle in filtered set")
	game.back()
	await process_frame
	game.go("fossils")
	await process_frame
	_visible()
	game.back()
	await process_frame


func _questions():
	await _tap("Guess")
	_visible()
	var id := index.answer
	for choice in index.quiz:
		if id != choice:
			await _tap("Pick%d" % choice)
			break
	check(game.page == "guess" and index.guesses.size() == 1 and index.answer == id, "retry without penalty")
	await _tap("Pick%d" % id)
	check(id in index.guesses, "answered")
	await _tap("Kartı aç")
	check(game.page == "entry" and game.tab == id, "quiz to card")
	game.back()
	await process_frame
	check(game.page == "guess" and id in index.guesses, "same question on back")
	var seen := {id: true}
	for i in Book.COUNT - 1:
		index.question()
		check(not seen.has(index.answer) and index.quiz.count(index.answer) == 1, "one correct, no repeat")
		seen[index.answer] = true
	check(seen.size() == Book.COUNT, "whole roster in quiz")
	game.back()
	await process_frame
	game.back()
	await process_frame
	check(game.page == "home", "back to origin")


func _selector():
	await _tap("Play")
	for page in 9:
		check(game.page == "choose" and game.tab == Book.MENU[6 * page], "select page %d" % page)
		for j in 6:
			var id: int = Book.MENU[page * 6 + j]
			var tile := game.screen.find_child("Select%d" % id, true, false) as Button
			check(tile != null, "selectable " + Guide.title(id))
			if game.tab != id:
				tap_button(tile)
				await process_frame
			check(game.tab == id, "choose " + Guide.title(id))
			_visible()
			if failed:
				return
		if page < 8:
			await _tap("NextSet")
	check(game.tab == 53, "last thumbnail")
	await _tap("MoveCard")
	check(game.page == "entry" and game.tab == 53 and index.moves, "move shortcut")
	await _tap("Next")
	check(game.tab == Book.MENU.front() and game.screen.has_node("Guide/Strike"), "browse moves")
	await _tap("Back")
	game.back()
	await process_frame
	check(game.page == "choose" and game.tab == 53, "return to selected species")
	await _tap("SpeciesCard")
	await _tap("Compare")
	check(game.screen.has_node("Row53"), "longest name in comparison")
	await _tap("Row53")
	await _tap("Diopedia")
	check(game.page == "entry" and game.tab == 53 and not index.moves, "facts shortcut")
	await _tap("Diorama/Ruler")
	check(game.page == "measure" and index.compare_with == Book.S.TYRANNOSAURUS, "same-scale comparison")
	_visible()
	await _tap("Options/Next")
	await _tap("Options/Measure20")
	check(game.screen.views.size() == 2 and index.compare_with == 20, "compare with glider")
	for s in game.screen.views:
		var pixels: float = s.frame.size.x * s.size.y / s.camera.size
		check(is_equal_approx(pixels / Book.MEASURES[s.animal.kind], game.screen.scale_m), "same scale in both rows")
	await _tap("Back")
	check(game.page == "entry" and game.tab == 53, "return to card after comparison")
	await _tap("Choose")
	check(game.page == "map" and game.profile.friend == 53, "choose from book")


func _islands():
	for id in [53, 20, 8, 32, 36]:
		game.profile.friend = id
		game.explore(1 if id == 53 else 0)
		await process_frame
		var w = game.world
		check(w.actor.kind == id and w.route.habitat == Book.FRIENDS[id].mode, "spawn %d" % id)
		check(w.ground.reserve.groups.size() == 16, "healthy wildlife")
		for action in [Care.FOOD, Care.WATER, Care.SLEEP]:
			w.care.begin(w, action)
			for tick in 18:
				w.care.tick(w, .04)
				w.actor._process(.04)
			check(w.care.state == action, "care %d for %d" % [action, id])
			w.care.finish(w)
		if id == 53:
			var photo := Image.create_empty(320, 180, false, Image.FORMAT_RGB8)
			photo.fill(Color("1c7378"))
			var album = game.profile.collection
			check(album.capture(id, 1, photo), "photo fixture")
			album.echoes |= 1 << id
			game.open_pack()
			await process_frame
			await _tap("Albüm")
			await _tap("Previous")
			check(game.album_page == 5, "last album page")
			await _tap("Ses53")
			check(game.audio.played == "animal53", "collected sound")
			await _tap("Tür53")
			await _tap("Diopedia")
			check(
				game.page == "entry" and game.tab == 53 and w.process_mode == Node.PROCESS_MODE_DISABLED,
				"photo to card"
			)
			game.back()
			await process_frame
			game.back()
			await process_frame
			check(game.page == "portrait" and game.tab == id, "restore album")
			game.back()
			await process_frame
			check(game.screen.has_node("Tür53"), "album remembers last page")
			game.back()
			await process_frame
			await _tap("Diopedia")
			await _tap("Cards/Page8")
			await _tap("Cards/Entry53")
			var site := Library.meeting(w, id)
			check(site >= Atlas.SIGHTS and site < Atlas.TOTAL, "locate the animal")
			await _tap("Track")
			check(game.world == w and game.page == "play" and w.tracked == site, "resume and follow")
			game.challenge(10)
			check(game.match_game.actors[1].kind == 10, "new duel partner")
			game.leave_duel()
			await process_frame
		game.go("map")
		await process_frame
		if failed:
			return
