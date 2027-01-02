extends "res://game/ui.gd"

# The guide can be opened without starting a trip. When opened from the
# field bag it uses the paused world and can lead to a living family.
const Library = preload("res://game/library.gd")
const Guide = preload("res://game/bestiary.gd")
const Book = preload("res://game/catalog.gd")
const Studio = preload("res://game/specimen.gd")
const COVER = preload("res://art/valley.png")
const DARK := Color("10322f")
const FERN := Color("20483e")
const PEARL := Color("fff9ea")
const GAP := 16.
var app
var profile
var index: Library
var mid: Vector2
var left: float
var span: float
var results: Control
var search: LineEdit
var view: Studio
var info: Panel
var sound_button: Button
var speaking := ""
var favorite: Button


func display(controller):
	app = controller
	profile = app.profile
	index = app.library
	size = get_viewport_rect().size
	mid = size * .5
	span = minf(size.x - 92., 1440.)
	left = mid.x - span * .5
	cover(COVER)
	dim(.754)
	match app.page:
		"diopedia":
			_shelf()
		"entry":
			_entry(app.tab)
		"guess":
			_quiz()
		"fossils":
			_notes()
	if not profile.saved:
		label("Kayıt yapılamadı", Vector2(mid.x, size.y - 17), 19, PAPER, 4)


func _shelf():
	circle("back", Vector2(left + 35, 59), app.back, FERN, 72, PAPER)
	label("Diopedia", Vector2(left + 207, 54), 60, PAPER, 0, self, Display)
	if index.origin != "passport":
		var seen: int = profile.collection.count(profile.read_pages)
		var center := Vector2(left + 425, 53)
		label("%d / %d kart" % [seen, Book.COUNT], center, 25, PEARL)
		panel(center + Vector2(0, 22), Vector2(147, 6), Color("f3eed839"), 3)
		if seen:
			var width := 147. * seen / Book.COUNT
			panel(center + Vector2((width - 147.) * .5, 22), Vector2(width, 6), HONEY, 3)
	var right := left + span
	search = LineEdit.new()
	search.name = "Search"
	search.text = index.query
	search.placeholder_text = "Tür veya hamle ara"
	search.clear_button_enabled = true
	search.max_length = 44
	search.add_theme_font_override("font", FontBold)
	search.add_theme_font_size_override("font_size", 25)
	search.add_theme_color_override("font_color", PAPER)
	search.add_theme_color_override("font_placeholder_color", Color("d7e3cd"))
	search.add_theme_color_override("caret_color", HONEY)
	for state in ["normal", "focus"]:
		var style := box(Color("0d2a25d6"), 32, HONEY if state == "focus" else Color("b6cab480"), 2)
		style.content_margin_left = 25.
		style.content_margin_right = 18.
		search.add_theme_stylebox_override(state, style)
	put(search, Vector2(right - 411, 59), Vector2(325, 64))
	search.text_changed.connect(_search)
	search.text_submitted.connect(func(_term): search.release_focus())
	pill("Hangisi?", "eye", Vector2(right - 115, 59), Vector2(230, 67), _ask, HONEY, 26).name = "Guess"
	_refresh()


func _search(term: String):
	index.query = term
	index.page = 0
	index.refresh(profile)
	_refresh()


func _filter(selected: int):
	search.release_focus()
	index.filter = selected
	if selected == Library.Filter.ALL:
		search.text = ""
	_search(search.text)


func _page(i: int):
	search.release_focus()
	index.page = posmod(i, index.pages())
	_refresh()


func _refresh():
	if is_instance_valid(results):
		remove_child(results)
		results.queue_free()
	results = Control.new()
	results.name = "Cards"
	results.mouse_filter = MOUSE_FILTER_IGNORE
	put(results, mid, size)
	if index.origin == "passport":
		var count: int = profile.collection.count(profile.observations())
		var on: bool = index.filter == Library.Filter.OBSERVED
		var toggle := Library.Filter.ALL if on else Library.Filter.OBSERVED
		pill("Gördüklerim · %d" % count, "eye", Vector2(left + 463, 59), Vector2(258, 67),
			_filter.bind(toggle), HONEY if on else FERN, 22, results).name = "Observed"
	var factor := (span - 6. * 9.) / 1134.
	var cursor := left
	for i in Library.TABS.size():
		var width: float = [136, 209, 161, 186, 140, 119, 183][i] * factor
		var selected := i == index.filter
		var tab := pill(
			Library.TABS[i],
			Library.SYMBOLS[i],
			Vector2(cursor + width * .5, 141),
			Vector2(width, 59),
			_filter.bind(i),
			HONEY if selected else FERN,
			22,
			results
		)
		tab.name = "Filter%d" % i
		cursor += width + 9.
	var bottom := size.y - 99.
	var height := (bottom - 190. - GAP) * .5
	var width := (span - 2. * GAP) / 3.
	for n in Library.PER_PAGE:
		var pos := index.page * Library.PER_PAGE + n
		if pos >= index.shown.size():
			break
		var id: int = index.shown[pos]
		var p := Vector2(left + width * .5 + (width + GAP) * (n % 3), 190. + height * .5 + (height + GAP) * (n / 3))
		_tile(id, p, Vector2(width, height))
	if index.shown.is_empty():
		var empty := index.filter == Library.Filter.FAVORITES and not index.query
		glyph("star" if empty else "book", mid + Vector2(0, -56), 80, HONEY, results)
		var tip := "Bir kart açıp yıldıza dokun." if empty else "Kısa adını ya da bir hamlesini ara."
		if index.filter == Library.Filter.OBSERVED and index.query.is_empty():
			tip = "Gezide yakındaki bir hayvana dokun. Kartı burada görünsün!"
		label(tip, mid + Vector2(0, 23), 32, PAPER, 0, results)
		pill("Hepsini göster", "book", mid + Vector2(0, 113), Vector2(317, 72), _filter.bind(0), HONEY, 26, results)
	_footer()


func _paper(id: int) -> Color:
	match Book.FRIENDS[id].mode:
		Book.Habitat.AIR:
			return Color("dfe9df")
		Book.Habitat.SEA:
			return Color("d3e7e7")
	if Guide.PAGES[id].group in [Guide.Group.HUNTER, Guide.Group.RUNNER]:
		return Color("faebd4")
	return Color("ebefdd")


func _open_entry(id: int):
	index.moves = index.move_labels.has(id)
	app.read_card(id)


func _tile(id: int, at: Vector2, extent: Vector2):
	var tile := button(at, extent, _open_entry.bind(id), _paper(id), false, results)
	tile.name = "Entry%d" % id
	for state in ["normal", "hover", "pressed"]:
		tile.get_theme_stylebox(state).set_corner_radius_all(24)
	var w := extent.x
	var h := extent.y
	var mode: int = Book.FRIENDS[id].mode
	var tint := BLUE if mode == Book.Habitat.SEA else TEAL
	glyph(["land", "air", "sea"][mode], Vector2(32, 29), 32, tint, tile)
	if index.move_labels.has(id):
		var move: String = index.move_labels[id]
		var badge := panel(Vector2(w - 120, 25), Vector2(211, 36), HONEY, 18, 0, tile)
		badge.name = "Match"
		label(move, Vector2(105, 18), fit_size(move, 189., 21, FontBold), INK, 0, badge, FontBold).name = "Move"
	else:
		label(Guide.length_text(id), Vector2(w - 54, 29), 21, tint, 0, tile, FontBold)
	var margin := 91 if mode == Book.Habitat.AIR or Guide.PAGES[id].group == Guide.Group.NECK else 69
	portrait(id, Vector2(w * .5, h * .5 - 8), Vector2(w - margin, h - 63), tile)
	var name := Guide.title(id)
	var pt := fit_size(name, w - 94, 31, Display)
	label(name, Vector2(w * .5, h - 30), pt, DARK, 0, tile, Display)
	if profile.favorites & (1 << id):
		glyph("star", Vector2(34, h - 30), 32, Color("b06410"), tile)
	if profile.read_pages & (1 << id):
		panel(Vector2(w - 32, h - 30), Vector2(29, 29), TEAL, 15, 0, tile)
		glyph("check", Vector2(w - 32, h - 30), 19, PEARL, tile)


func _footer():
	var y := size.y - 51.
	pill(
		"Nasıl biliyoruz?",
		"ammonite",
		Vector2(left + 126, y),
		Vector2(252, 61),
		app.go.bind("fossils"),
		FERN,
		21,
		results
	)
	if index.shown.is_empty():
		return
	var count := index.pages()
	if count > 1:
		var distance := 29. * count + 44.
		circle("back", Vector2(mid.x - distance, y), _page.bind(index.page - 1), PAPER, 66, TEAL, results).name = "Previous"
		circle("next", Vector2(mid.x + distance, y), _page.bind(index.page + 1), PAPER, 66, TEAL, results).name = "Next"
		for i in count:
			var p := Vector2(mid.x + (i - (count - 1.) / 2.) * 58., y)
			var tone := HONEY if i == index.page else GLASS
			var item := button(p, Vector2(53, 53), _page.bind(i), tone, false, results)
			item.name = "Page%d" % i
			label(str(i + 1), Vector2(26.5, 26.5), 24, INK if i == index.page else PAPER, 0, item)
	var n := index.page * Library.PER_PAGE
	var counter := "%d–%d  /  %d" % [n + 1, mini(n + Library.PER_PAGE, index.shown.size()), index.shown.size()]
	label(counter, Vector2(left + span - 92, y), 24, PAPER, 0, results)


func _entry(id: int):
	var y := 55.
	pill("Diopedia", "back", Vector2(left + 116, y), Vector2(232, 70), app.back, FERN, 26).name = "Back"
	_star(id)
	if not index.return_to_quiz and index.shown.size() > 1:
		var pos := index.shown.find(id)
		circle("back", Vector2(mid.x - 122, y), _move.bind(-1), PAPER, 66).name = "Previous"
		circle("next", Vector2(mid.x + 122, y), _move.bind(1), PAPER, 66).name = "Next"
		label("%d / %d" % [pos + 1, index.shown.size()], Vector2(mid.x, y), 29, PAPER)
	elif index.return_to_quiz:
		var solved := index.answer in index.guesses
		label("Doğru bildin!" if solved else "Yanıt", Vector2(mid.x, y), 32, HONEY)
	var h := minf(size.y - 220., 642.)
	var w := (span - GAP) * .5
	var holder := panel(Vector2(left + w * .5, mid.y - 4.), Vector2(w, h), _paper(id), 32, 4)
	holder.name = "Diorama"
	_model(id, holder)
	info = panel(Vector2(left + span - w * .5, mid.y - 4.), Vector2(w, h), PEARL, 32, 4)
	info.name = "Guide"
	_contents(id)
	var base := mid.y + h * .5 + 52.
	_listen(_entry_clip(id), Vector2(left + 108, base))
	pill("Sesini duy", "call", Vector2(left + 361, base), Vector2(248, 73), _call.bind(id), FERN, 24).name = "Call"
	if is_instance_valid(app.world):
		var meeting := Library.meeting(app.world, id)
		if meeting >= 0:
			pill("Aileyi bul", "pin", Vector2(left + span - 148, base), Vector2(296, 75), app.course.bind(meeting), HONEY, 27).name = "Track"
		else:
			pill("Geziye dön", "play", Vector2(left + span - 148, base), Vector2(296, 75), app.go.bind("play"), HONEY, 27).name = "Resume"
	else:
		pill("Birlikte oyna", "play", Vector2(left + span - 148, base), Vector2(296, 75), app.choose.bind(id), HONEY, 27).name = "Choose"
	var habitat := Library.island(id)
	var center := (left + 485 + left + span - 296) * .5
	label("Oyunda nerede?", Vector2(center, base - 16.), 19, JADE)
	label(habitat, Vector2(center, base + 13.), fit_size(habitat, span - 821., 23), PAPER)


func _star(id: int):
	if is_instance_valid(favorite):
		remove_child(favorite)
		favorite.queue_free()
	var active: bool = (profile.favorites & (1 << id)) != 0
	var caption := "Yıldızı kaldır" if active else "Yıldız ekle"
	favorite = pill(
		caption,
		"star",
		Vector2(left + span - 127, 55),
		Vector2(254, 70),
		_toggle.bind(id),
		HONEY if active else FERN,
		24
	)
	favorite.name = "Star"


func _toggle(id: int):
	profile.star(id)
	_star(id)
	app.audio.note(4)
	# Keep this card visible if it was just unstarred in the favourites tab.
	# Move to the next remaining one on navigation, refresh the shelf on back.


func _move(direction: int):
	var pos := index.shown.find(app.tab)
	for step in range(1, index.shown.size() + 1):
		var id: int = index.shown[posmod(pos + direction * step, index.shown.size())]
		if index.filter != Library.Filter.FAVORITES or profile.favorites & (1 << id):
			app.read_card(id)
			return
	app.back()


func _model(id: int, holder: Panel):
	var w := holder.size.x
	var h := holder.size.y
	var big := Guide.title(id)
	var sub := Guide.scientific(id)
	label(big, Vector2(w * .5, 50), fit_size(big, w - 55, 60, Display), INK, 0, holder, Display)
	label(sub, Vector2(w * .5, 99), fit_size(sub, w - 40, 24, FontBold), TEAL, 0, holder, FontBold)
	var frame := SubViewportContainer.new()
	frame.name = "Model"
	frame.mouse_filter = MOUSE_FILTER_STOP
	frame.stretch = true
	put(frame, Vector2(w * .5, h * .5 + 13.), Vector2(w - 22, h - 207.), holder)
	view = Studio.new()
	frame.add_child(view)
	view.display(id, profile.reduced_motion)
	if profile.reduced_motion:
		view.render_target_update_mode = SubViewport.UPDATE_ONCE
	frame.gui_input.connect(_turn)
	var tagline := Guide.classified(id)
	var x := (w - 236.) * .5
	label(tagline, Vector2(x, h - 66), fit_size(tagline, w - 271, 24), TEAL, 0, holder)
	label("Parmağınla çevir", Vector2(x, h - 32.), 20, INK, 0, holder, FontBold)
	pill("Boy cetveli", "ruler", Vector2(w - 130, h - 50), Vector2(222, 65), app.compare.bind(id), TEAL, 23, holder).name = "Ruler"


func _turn(event: InputEvent):
	if event is InputEventScreenDrag or (event is InputEventMouseMotion and event.button_mask & MOUSE_BUTTON_MASK_LEFT):
		view.cancel_demo()
		view.turn(event.relative.x * .011)
		if profile.reduced_motion:
			view.render_target_update_mode = SubViewport.UPDATE_ONCE


func _contents(id: int):
	for child in info.get_children():
		info.remove_child(child)
		child.queue_free()
	var w := info.size.x
	var intro := (w - 44.) * .36
	var play := w - 44. - intro
	var moves: bool = index.moves
	pill("Bilgiler", "book", Vector2(17 + intro * .5, 47), Vector2(intro, 60), _section.bind(false),
		PAPER if moves else FERN, 23, info).name = "Facts"
	pill("Yetenek ve saldırı", "attack", Vector2(w - 17 - play * .5, 47), Vector2(play, 60), _section.bind(true),
		FERN if moves else Color("f8dc9f"), 24, info).name = "Moves"
	if moves:
		_moves(id, info)
	else:
		_story(id, info)


func _entry_clip(id: int) -> String:
	return ("hamle%d" if index.moves else "bilgi%d") % id


func _section(moves: bool):
	if moves == index.moves:
		return
	app.audio.stop_voice()
	speaking = ""
	index.moves = moves
	view.cancel_demo()
	_contents(app.tab)
	_listen(_entry_clip(app.tab), sound_button.position + sound_button.size * .5)


func _moves(id: int, holder: Panel):
	var row: Dictionary = Book.FRIENDS[id]
	var width := holder.size.x - 36.
	var height := (holder.size.y - 144.) * .5
	var span_y := height + 13.
	for i in 2:
		var special := i == 0
		var ink := TEAL if special else Color("84491e")
		var paper := Color("e1eddd") if special else Color("f9e6c9")
		var box_at := Vector2(holder.size.x * .5, 92. + height * .5 + span_y * i)
		var tile := panel(box_at, Vector2(width, height), paper, 21, 0, holder)
		tile.name = "Talent" if special else "Strike"
		var tint := MINT if special else HONEY
		var y := height * .284
		var pad := panel(Vector2(53, y), Vector2.ONE * 72, tint, 36, 0, tile)
		glyph(row.icon if special else "attack", Vector2(36, 36), 47, INK, pad)
		var seconds := str(snappedf(row.duration, .1)).trim_suffix(".0").replace(".", ",")
		var tag := "YETENEK  ·  %s sn" % seconds if special else "SALDIRI  ·  Saldır tuşu"
		var heading := label(tag, Vector2(0, y - 21), 18, ink, 0, tile, FontBold)
		heading.position.x = 103
		var caption: String = row.skill if special else row.attack
		var title_label := label(caption, Vector2(0, y + 11), fit_size(caption, width - 267., 36, Display), DARK, 0, tile, Display)
		title_label.position.x = 102
		title_label.name = "Title"
		pill("Dene", "play", Vector2(width - 83, y), Vector2(137, 64), _demo.bind(not special), FERN if special else HONEY, 23, tile).name = "Try"
		var explanation: String = row.use if special else row.how
		var details := paragraph(explanation, Vector2(width * .5, height * .74),
			Vector2(width - 35., height * .473), 27 if height > 224 else 24, tile)
		details.name = "Description"
		details.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	var footer := "Oyunda hedef kır, dostunla yıldız topla!"
	label(footer, Vector2(holder.size.x * .5, holder.size.y - 21), fit_size(footer, width, 21), TEAL, 0, holder)


func _demo(strike: bool):
	if strike:
		app.audio.strike(app.tab)
	elif not speaking:
		app.audio.say("skill%d" % app.tab)
	view.demonstrate(strike, app.profile.reduced_motion)


func _story(id: int, holder: Panel):
	var row: Dictionary = Guide.PAGES[id]
	var w := holder.size.x
	var h := holder.size.y
	var period := "%s   ·   Yaklaşık %d milyon yıl önce" % [row.period, row.mya]
	var x := w * .5
	label(period, Vector2(x, 105.), fit_size(period, w - 52, 22), TEAL, 0, holder, FontBold)
	var body_height := h - 289.
	var lead := paragraph(
		row.clue, Vector2(x, 123. + body_height * .21), Vector2(w - 54., body_height * .42),
		29 if body_height > 257. else 25, holder
	)
	lead.name = "Clue"
	lead.add_theme_font_override("font", FontBlack)
	lead.add_theme_color_override("font_color", TEAL)
	var note := paragraph(
		row.note, Vector2(x, 123. + body_height * .71), Vector2(w - 52., body_height * .58),
		26 if body_height > 257. else 22, holder
	)
	note.name = "Note"
	var terms := [Guide.measurement(id), "Besini", "Fosilin bulunduğu yer", "Okunuşu"]
	var values := [Guide.length_text(id), row.food, row.place, row.spoken]
	for i in 4:
		var p := Vector2((i % 2 + .5) * x, h - 123. + (i / 2) * 71.)
		panel(p - Vector2(0, 39), Vector2(x - 43, 2), Color("dae1cf"), 1, 0, holder)
		label(terms[i], p - Vector2(0, 16), 19, TEAL, 0, holder, FontBold)
		label(values[i], p + Vector2(0, 13), fit_size(values[i], x - 26, 25), DARK, 0, holder)
	label("Ölçüler yaklaşık değerlerdir.", Vector2(x, h - 17), 16, TEAL, 0, holder, FontBold)


func _listen(key: String, at: Vector2):
	if is_instance_valid(sound_button):
		remove_child(sound_button)
		sound_button.queue_free()
	var now := not speaking.is_empty()
	var caption := "Durdur" if now else ("Dinle" if profile.sound else "Sesi aç")
	sound_button = pill(
		caption, "mute" if now else "sound", at, Vector2(216, 73), _say.bind(key, at), PINK if now else PAPER, 26
	)
	sound_button.name = "Listen"


func _enable():
	if not profile.sound:
		profile.sound = true
		profile.save()


func _say(key: String, at: Vector2):
	_enable()
	if speaking:
		app.audio.stop_voice()
		speaking = ""
	else:
		speaking = key
		app.audio.read_aloud(key)
	_listen(key, at)


func _process(dt):
	if view and view.demo:
		view.demo.sample(view, dt)
	if speaking and app.audio.pending.is_empty() and not app.audio.voice.playing:
		var key := speaking
		speaking = ""
		_listen(key, sound_button.position + sound_button.size * .5)


func _call(id: int):
	view.cancel_demo()
	_enable()
	app.audio.stop_voice()
	app.audio.effect("reply%d" % id, id)
	speaking = ""
	if not profile.reduced_motion:
		view.animal.reply_time = 1.14
		view.animal.reply_yaw = -.24
	_listen(_entry_clip(id), sound_button.position + sound_button.size * .5)


func _ask():
	index.moves = false
	index.question()
	app.go("guess")
	app.audio.say("animal%d" % index.answer, .17)


func _quiz():
	circle("back", Vector2(left + 38, 63), app.back, FERN, 76, PAPER)
	var id := index.answer
	var solved := id in index.guesses
	var caption := "Hangisi " + Guide.title(id) + "?"
	label(caption, Vector2(mid.x, 62), fit_size(caption, span - 525, 49, Display), PAPER, 0, self, Display)
	_listen("animal%d" % id, Vector2(left + span - 108, 64))
	var hint := paragraph(Guide.PAGES[id].clue, Vector2(mid.x, 147), Vector2(span - 134, 91), 29)
	hint.add_theme_color_override("font_color", HONEY)
	var width := (span - 2. * GAP) / 3.
	var height := minf(395., size.y - 421.)
	for i in 3:
		var choice: int = index.quiz[i]
		var visible_name := choice in index.guesses or solved
		var tint := HONEY if solved and choice == id else _paper(choice)
		var center := Vector2(left + width * .5 + (width + GAP) * i, mid.y - 1)
		var tile := button(center, Vector2(width, height), _pick.bind(choice), tint, false)
		tile.name = "Pick%d" % choice
		portrait(choice, Vector2(width * .5, height * .5 - 14), Vector2(width - 15, height - 66), tile)
		var tag := Guide.title(choice) if visible_name else str(i + 1)
		label(tag, Vector2(width * .5, height - 43), fit_size(tag, width - 58, 32, Display), INK, 0, tile, Display)
		if solved and choice == id:
			glyph("check", Vector2(40, 38), 51, TEAL, tile)
	var message := "Bir resme dokun."
	if solved:
		message = "Buldun!"
	elif not index.guesses.is_empty():
		message = "Bu " + Guide.title(index.guesses.back()) + ". Bir daha dene!"
	label(message, Vector2(mid.x, mid.y + height * .5 + 45), 31, PAPER)
	var y := size.y - 65.
	pill("Kartı aç", "book", Vector2(mid.x - 159, y), Vector2(272, 74), _reveal, PAPER, 26)
	pill("Yeni soru", "next", Vector2(mid.x + 159, y), Vector2(272, 74), _ask, HONEY, 26).name = "New"


func _pick(id: int):
	if index.answer in index.guesses or id in index.guesses:
		return
	index.guesses.append(id)
	app.go("guess")
	if id == index.answer:
		app.audio.note(7)
		app.audio.effect("reply%d" % id, id)


func _reveal():
	index.return_to_quiz = true
	app.read_card(index.answer)


func _notes():
	circle("back", Vector2(left + 38, 63), app.back, FERN, 76, PAPER)
	title("Nasıl biliyoruz?", Vector2(mid.x, 65), 53)
	var heads := ["Fosiller anlatır", "Ölçüler değişebilir", "Dinozor mu?", "Hayal gücümüz"]
	var icons := ["ammonite", "track", "air", "paint"]
	var notes := [
		"Kemikler, dişler ve ayak izleri bize ipucu verir. Karttaki yer, o canlının fosilinin bulunduğu yerlerden biridir.",
		"Bir türün bütün üyeleri aynı boyda olmaz. Boylar ve tarihler yaklaşık. Pteranodon için iki kanat ucu arasını ölçtük.",
		"50 dinozorla tanışabilirsin. Pteranodon, Plesiosaurus, Mosasaurus ve Archelon ise dinozorlarla aynı çağda yaşayan başka sürüngenler.",
		"Gerçek seslerini duymadık. Renklerin çoğunu da bilmiyoruz. Sesleri, renkleri ve oyun güçlerini biz hayal ettik."
	]
	var extent := Vector2((span - GAP) * .5, minf(301., (size.y - 202.) * .5))
	for i in 4:
		var p := mid + Vector2((i % 2 - .5) * (extent.x + GAP), 34. + (i / 2 - .5) * (extent.y + GAP))
		var tile := panel(p, extent, PEARL, 29, 5)
		glyph(icons[i], Vector2(55, 54), 54, TEAL, tile)
		label(heads[i], Vector2(extent.x * .5 + 17, 54), 32, TEAL, 0, tile)
		paragraph(
			notes[i], Vector2(extent.x * .5, extent.y * .5 + 32.), Vector2(extent.x - 52, extent.y - 94.), 24, tile
		)
