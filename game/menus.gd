extends "res://game/ui.gd"
const Book = preload("res://game/catalog.gd")
const Studio = preload("res://game/specimen.gd")
const Showcase = preload("res://game/showcase.gd")
const Logo = preload("res://game/logo.gd")
const COVER = preload("res://art/valley.png")
const ISLANDS = preload("res://art/islands.png")
const SWATCH := [Color("bbcab0"), Color("d9c6a5"), Color("a5c7cc")]
const MAP_SPOTS := [Vector2(.166, .779), Vector2(.28, .36), Vector2(.5, .782), Vector2(.705, .358), Vector2(.837, .78)]

var app
var profile
var page: String
var tab: int
var floaters := []
var previews := []
var elapsed := 0.0


func display(controller, key: String, option: int):
	app = controller
	profile = app.profile
	page = key
	tab = option
	size = get_viewport_rect().size
	match key:
		"home":
			_home()
		"choose":
			_choose()
		"species":
			_species()
		"lengths":
			_lengths()
		"map":
			_map()
		"journal":
			_journal()
		"settings":
			_settings()
		"level":
			_level()
		"closed":
			_closed()
		"visit":
			_visit()
		"loading":
			_loading()
		"pause":
			_pause()
		"won":
			_won()
		"earned":
			_earned()
	if not profile.saved:
		label("Kayıt yapılamadı", Vector2(size.x / 2, size.y - 25), 23, Color.WHITE, 6)


func _to(key: String, option := 0):
	app.go(key, option)


func _audio_button():
	circle("sound" if profile.sound else "mute", Vector2(size.x - 70, 67), app.toggle_audio, GLASS, 76, PAPER)


func _back():
	circle("back", Vector2(70, 67), app.back, GLASS, 76, PAPER)


func _shade(side: float):
	var gradient := Gradient.new()
	gradient.offsets = PackedFloat32Array([0., side * .48, side, .95])
	gradient.colors = PackedColorArray([Color("071915fa"), Color("0d211eff"), Color("0d211e12"), Color("0d211e00")])
	var image := GradientTexture2D.new()
	image.width = 256
	image.height = 2
	image.gradient = gradient
	var veil := TextureRect.new()
	veil.texture = image
	veil.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	veil.mouse_filter = MOUSE_FILTER_IGNORE
	put(veil, size / 2, size)


func _home():
	cover(COVER)
	_shade(.49)
	var left := maxf(76., size.x * .082)
	var logo_height := minf(298., size.y * .391)
	var logo_extent := Vector2(476, 282) * (logo_height / 282.)
	var start := size.y * .48 - logo_height * .739 - 51.
	var logo = put(Logo.new(), Vector2(left, start) + logo_extent * .5, logo_extent)
	logo.mouse_filter = MOUSE_FILTER_IGNORE
	var go := pill(
		"Oyna",
		"play",
		Vector2(left + 135, start + logo_height + 83),
		Vector2(278, 88),
		_to.bind("choose", Book.Friend.BONCUK),
		HONEY,
		40
	)
	go.name = "Play"
	pill("Diopedia", "book", Vector2(left + 421, start + logo_height + 83), Vector2(248, 86),
		app.open_book, PAPER, 32)
	var wild := pill("Sonsuz Dünya", "infinity", Vector2(left + 270, start + logo_height + 184),
		Vector2(548, 82), app.choose_wild, Color("9bdebd"), 33)
	wild.name = "Endless"
	_level_button(Vector2(171, size.y - 65))
	pill(
		"Kaşif defteri",
		"book",
		Vector2(size.x - 180, size.y - 65),
		Vector2(285, 74),
		_to.bind("journal", profile.friend),
		GLASS,
		27
	)
	circle("gear", Vector2(size.x - 169, 67), _to.bind("settings"), GLASS, 76, PAPER)
	_audio_button()


func _choose():
	var info: Dictionary = Book.FRIENDS[tab]
	var mode: int = info.mode
	var main_area := size.y - 166
	var stage_extent := Vector2(size.x * .743, main_area + 18.)
	var frame := SubViewportContainer.new()
	frame.stretch = true
	frame.mouse_filter = Control.MOUSE_FILTER_STOP
	panel(size * .5, size, Color("0d211e"), 0)
	put(frame, Vector2(size.x - stage_extent.x * .5, stage_extent.y * .5), stage_extent)
	var view := SubViewport.new()
	view.own_world_3d = true
	view.msaa_3d = Viewport.MSAA_2X
	frame.add_child(view)
	var terrain := Showcase.new()
	view.add_child(terrain)
	terrain.display(profile, tab, stage_extent.aspect())
	frame.gui_input.connect(_spin.bind(terrain, view))
	if profile.reduced_motion:
		view.render_target_update_mode = SubViewport.UPDATE_ONCE
	_shade(.504)
	_back()
	_audio_button()
	var card_link := pill(
		"Özellikler", "book", Vector2(size.x - 244, 67), Vector2(226, 74), _to.bind("species", tab), GLASS, 26
	)
	card_link.name = "SpeciesCard"
	pill("Diopedia", "book", Vector2(size.x - 485,67),Vector2(225,74),app.open_book,PAPER,26)
	var x := maxf(56., size.x * .052)
	var heading := label("Sonsuz Dünya  ·  Türünü seç" if app.wild_choice else "Türünü seç", Vector2(0, 63), 32, PAPER, 0, self, FontBold)
	heading.position.x = 135
	var base := maxf(132., main_area * .246)
	var band := label(
		Book.HABITATS[mode] + "   /   " + Book.Guide.classified(tab),
		Vector2(0, base),
		20,
		JADE,
		0,
		self,
		FontBold
	)
	band.position.x = x
	var name_size := fit_size(info.title, 418., 81 if tab == Book.Friend.BONCUK else 66,Display)
	var species := label(info.title, Vector2(0, base + 57), name_size, PAPER, 0, self, Display)
	species.position.x = x - 2
	var class_y := base + 125.
	glyph(info.icon, Vector2(x + 20, class_y), 45, HONEY)
	var caption := label(info.skill, Vector2(0, class_y), 32, HONEY)
	caption.position.x = x + 54
	var details := paragraph(info.use, Vector2(x + 207, class_y + 64), Vector2(414, 79), 23)
	details.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	details.add_theme_color_override("font_color", PAPER)
	var button_y := main_area - 64.
	var action_y := minf(button_y - 91., class_y + 148.)
	var move := button(Vector2(x + 184, action_y), Vector2(368, 64), app.open_book.bind(tab, true), GLASS)
	move.name = "MoveCard"
	glyph("attack", Vector2(35, 32), 37, HONEY, move)
	var nameplate := label(info.attack, Vector2(0, 31), fit_size(info.attack, 244., 25), PAPER, 0, move)
	nameplate.position.x = 65.
	glyph("next", Vector2(334, 32), 28, HONEY, move)
	var onward := "Ada seç"
	if app.wild_choice:
		onward = "Başla" if profile.life_for(tab).nickname.is_empty() else "Devam et"
	var next := pill(onward, "next", Vector2(x + 135, button_y), Vector2(270, 83), app.choose.bind(tab), HONEY, 33)
	next.name = "Continue"
	circle("sound", Vector2(x + 331, button_y), app.audio.read_aloud.bind("hamle%d" % tab), GLASS, 75, PAPER)
	var rotate_hint := panel(Vector2(size.x - 159., main_area - 49.), Vector2(246, 50), GLASS, 24)
	label("Parmağınla çevir", Vector2(123, 25), 22, PAPER, 0, rotate_hint)
	var number := Book.MENU.find(tab) / 6
	var total := ceili(Book.COUNT / 6.)
	var scroll_y := main_area - 55.
	var middle := size.x * .552
	var paging := panel(Vector2(middle,scroll_y),Vector2(254,63),GLASS,32)
	label("%d / %d" % [number + 1,total], Vector2(127,31), 25, PAPER,0,paging)
	circle("back",Vector2(middle - 108,scroll_y),_to.bind("choose",Book.MENU[posmod(number - 1,total) * 6]),PAPER,72).name = "PrevSet"
	circle("next",Vector2(middle + 108,scroll_y),_to.bind("choose",Book.MENU[((number + 1) % total) * 6]),PAPER,72).name = "NextSet"
	var row := panel(Vector2(size.x * .5, size.y - 87.), Vector2(size.x, 180), Color("0b1c1cef"), 0)
	var step := minf(246., (size.x - 64.) / 6.)
	for index in 6:
		var offset := number * 6 + index
		if offset >= Book.COUNT:
			break
		var id: int = Book.MENU[offset]
		var selected := id == tab
		var center := Vector2(size.x / 2. + (index - 2.5) * step, 90)
		var tile := Vector2(step - 11., 142.)
		var card := button(
			center, tile, _to.bind("choose", id), Color("dbc9a3") if selected else Color("9dac9e"), false, row
		)
		card.name = "Select%d" % id
		for state in ["normal", "hover", "pressed"]:
			var style := card.get_theme_stylebox(state) as StyleBoxFlat
			style.set_corner_radius_all(16)
			style.bg_color = Color("e9d3a4") if selected else Color("96a79e")
			style.set_border_width_all(4 if selected else 1)
			style.border_color = HONEY if selected else Color("dae2c980")
		_preview(id, Vector2(tile.x * .5, 51), Vector2(step - 22, 91), card, true)
		var title_text: String = Book.FRIENDS[id].title
		label(title_text, Vector2(tile.x * .5, 116), fit_size(title_text, tile.x - 13,25,Display), INK, 0, card,Display)
		if selected:
			panel(Vector2(18, 17), Vector2(26, 26), INK, 13, 0, card)
			glyph("check", Vector2(18, 17), 18, HONEY, card)


func _spin(event: InputEvent, stage, view: SubViewport):
	if event is InputEventScreenDrag or (event is InputEventMouseMotion and event.button_mask & MOUSE_BUTTON_MASK_LEFT):
		stage.rotate_animal(event.relative.x)
		if profile.reduced_motion:
			view.render_target_update_mode = SubViewport.UPDATE_ONCE


func _preview(id: int, at: Vector2, extent: Vector2, parent: Node, thumbnail := false):
	if thumbnail:
		portrait(id,at,extent,parent)
		return
	var frame := SubViewportContainer.new()
	frame.mouse_filter = MOUSE_FILTER_IGNORE
	frame.stretch = true
	put(frame, at, extent, parent)
	var view := Studio.new()
	frame.add_child(view)
	view.display(id, profile.reduced_motion, profile.paints[id], profile.hats[id])
	if profile.reduced_motion:
		view.render_target_update_mode = SubViewport.UPDATE_ONCE
	else:
		previews.append(view)


func _map():
	var bg := TextureRect.new()
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.texture = ISLANDS
	put(bg, size / 2, size)
	_back()
	_level_button(Vector2(size.x / 2, 67))
	pill(
		Book.FRIENDS[profile.friend].title,
		"paint",
		Vector2(286, 69),
		Vector2(304, 76),
		_to.bind("journal", profile.friend),
		GLASS,
		fit_size(Book.FRIENDS[profile.friend].title,227,26)
	)
	pill("Sonsuz Dünya", "infinity", Vector2(size.x - 346, 67), Vector2(267, 74),
		app.begin_wild.bind(profile.friend), Color("9bdebd"), 25).name = "Endless"
	var count := Vector2(size.x - 115, 66)
	panel(count, Vector2(162, 74), PAPER, 37, 5)
	glyph("gem", count - Vector2(43, 0), 52, Color("12c998"))
	label("%d / 5" % profile.gems.count(true), count + Vector2(29, 0), 32)
	for i in 5:
		var point: Vector2 = size * MAP_SPOTS[i]
		var locked: bool = i == 4 and not profile.festival_open()
		var action: Callable = _to.bind("closed") if locked else app.visit.bind(i)
		var tint := PAPER
		if profile.gems[i]:
			tint = JADE
		elif i == profile.island and not locked:
			tint = HONEY
		var title_width := FontBlack.get_string_size(Book.NAMES[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 27).x
		var extent := Vector2(title_width + 61, 70)
		var hit := Button.new()
		hit.flat = true
		hit.focus_mode = FOCUS_NONE
		hit.mouse_default_cursor_shape = CURSOR_POINTING_HAND
		hit.pressed.connect(action)

		var height := minf(216, point.y - 124)
		put(hit, point - Vector2(0, 8 + height / 2), Vector2(maxf(extent.x, 245), height))
		var tag := button(point, extent, action, tint)
		label(Book.NAMES[i], extent / 2, 27, INK, 0, tag)
		var badge = circle(
			"lock" if locked else "check" if profile.gems[i] else "",
			point - Vector2(0, 69),
			action,
			Color("668595") if locked else Color("138963") if profile.gems[i] else TEAL,
			78,
			Color.WHITE
		)
		if not locked and not profile.gems[i]:
			label(str(i + 1), Vector2(39, 39), 40, Color.WHITE, 0, badge)
			if i == profile.island:
				floaters.append(badge)
		if profile.gems[i]:
			glyph("gem", Vector2(extent.x - 6, 5), 48, Book.GEMS[i], tag)


func _journal():
	cover(COVER)
	dim()
	_back()
	title("Kaşif defteri", Vector2(size.x / 2, 74))
	var q := size / 2 + Vector2(0, 6)
	var info: Dictionary = Book.FRIENDS[tab]
	panel(q, Vector2(1066, 499), PAPER, 53, 10)
	panel(q + Vector2(-294, 0), Vector2(447, 471), SWATCH[info.mode], 42)
	label(info.title, q + Vector2(-332, -182), fit_size(info.title,310,41,Display), INK, 0, self, Display)
	_preview(tab, q - Vector2(294, 17), Vector2(389, 278), self)
	var caption: String = info.species if tab >= Book.ABILITIES.size() or tab == Book.Friend.BONCUK else info.name
	label(caption,q + Vector2(-298, 178),fit_size(caption,395,27))
	circle("sound", q + Vector2(-135, -183), app.fact.bind(tab), PAPER, 64)

	circle("back", q - Vector2(553, 0), _to.bind("journal", posmod(tab - 1, Book.COUNT)))
	circle("next", q + Vector2(553, 0), _to.bind("journal", (tab + 1) % Book.COUNT))
	paragraph(info.fact, q + Vector2(224, -145), Vector2(534, 158), 22 if tab >= Book.ABILITIES.size() else 27)
	pill("Diopedia","book",Vector2(size.x - 168,69), Vector2(237,70),app.open_book.bind(tab),PAPER,26)
	label("Rengini seç", q + Vector2(223, -39), 28, TEAL)
	for i in 5:
		var p := q + Vector2(223 + (i - 2) * 93, 28)
		var tint: Color = Book.palette(tab, i)[0]
		var item := button(p, Vector2.ONE * 72, app.paint.bind(tab, i), tint)
		if profile.paints[tab] == i:
			glyph("check", Vector2(36, 36), 40, INK, item)
	var worn: int = profile.hats[tab]
	var tip: String = Book.GIFTS[worn] if worn >= 0 else "Kristal hediyeleri"
	label(tip, q + Vector2(223, 114), 26, TEAL)
	for i in 5:
		var p := q + Vector2(223 + (i - 2) * 93, 176)
		var unlocked: bool = profile.unlocked(i)
		var active: bool = i == worn
		var tone := HONEY if active else Color("cae9e5") if unlocked else Color("dae4e4")
		var item := button(p, Vector2.ONE * 72, app.wear.bind(tab, i), tone)
		if unlocked:
			glyph("gem", Vector2(36, 36), 49, Book.GEMS[i], item)
		else:
			glyph("lock", Vector2(36, 36), 37, Color("829ba5"), item)
	pill("Birlikte oyna", "play", Vector2(q.x, size.y - 56), Vector2(322, 80), app.choose.bind(tab), HONEY, 32)


func _visit():
	cover(ISLANDS)
	var dance: bool = tab == Book.Island.FESTIVAL and profile.gems[tab]
	_dialog(Book.NAMES[tab], 660 if dance else 582)
	var again: bool = profile.checkpoints.has(tab)
	var here := size / 2 + Vector2(0, -39 if dance else 0)
	var chapter := "Hikâye   ·   Yaklaşık 5 dakika"
	if again:
		var steps = preload("res://game/route.gd").STEPS[tab]
		var index: int = steps.find(profile.checkpoints[tab].get("step", ""))
		chapter = (
			"Hikâye   ·   Aşama %d / %d" % [index + 1, steps.size()] if index >= 0 else "Kaldığın yerden devam et"
		)
	label(chapter, here - Vector2(0, 162), 24, TEAL, 0, self, FontBold)
	pill(
		"Devam et" if again else ("Tekrar oyna" if profile.gems[tab] else "Göreve başla"),
		"play",
		here - Vector2(0, 77),
		Vector2(466, 83),
		app.depart.bind(tab, "story"),
		HONEY,
		32
	)
	var data: Dictionary = Book.FRIENDS[profile.friend]
	var text: String = data.title + " görevi"
	var special := pill(
		text, data.icon, here + Vector2(0, 27), Vector2(466, 83), app.depart.bind(tab, "trial"), TEAL, fit_size(text,342,28)
	)
	special.name = "SpeciesTrial"
	if profile.trial_progress(tab) == 3:
		glyph("check", Vector2(436, 42), 32, HONEY, special)
	pill("Serbest gez", "map", here + Vector2(-111, 132), Vector2(244, 83), app.depart.bind(tab, "roam"), MINT, 26)
	pill(
		"Düello", "duel", here + Vector2(132, 132), Vector2(202, 83), app.depart.bind(tab, "duel"), Color("f4ae6e"), 28
	)
	if dance:
		pill(
			"Dans et", "music", here + Vector2(0, 232), Vector2(466, 81), app.depart.bind(tab, "dance"), Color("c4dad9")
		)
	var help := here + Vector2(0, 328 if dance else 228)
	glyph("bag", help - Vector2(243, 0), 38, TEAL)
	label("Serbest gezide keşif çantanı aç.", help + Vector2(25, 0), 24, TEAL, 0, self, FontBold)
	circle("close", here + Vector2(311, -244), app.back, PAPER, 69)


func _loading():
	cover(ISLANDS)
	dim(.59)
	var info: Dictionary = Book.FRIENDS[profile.friend]
	var q := size * .5
	title(Book.NAMES[tab], q - Vector2(0, 142), 68)
	var medal := panel(q - Vector2(0, 4), Vector2.ONE * 143, GLASS, 72)
	glyph(info.icon, Vector2.ONE * 71.5, 94, HONEY, medal)
	label("Ada hazırlanıyor…", q + Vector2(0, 121), 31, PAPER, 4)
	label(info.title + "   ·   " + info.skill, q + Vector2(0, 175), 24, PAPER, 4)


func _earned():
	_dialog("Görev tamam!", 490)
	var info: Dictionary = Book.FRIENDS[profile.friend]
	var mid := size * .5
	panel(mid - Vector2(0, 43), Vector2.ONE * 148, TEAL, 74)
	glyph(info.icon, mid - Vector2(0, 43), 101, HONEY)
	label(info.title + " rozeti", mid + Vector2(0, 74), 36, INK)
	pill("Serbest gez", "land", mid + Vector2(-153, 164), Vector2(275, 81), app.roam, MINT, 28)
	pill("Harita", "map", mid + Vector2(153, 164), Vector2(275, 81), app.back, HONEY, 31)


func _level_button(point: Vector2):
	pill(
		"Zorluk · " + profile.LEVELS[profile.difficulty], "level", point, Vector2(276, 74), _to.bind("level"), GLASS, 26
	)


func _level():
	if not is_instance_valid(app.world):
		cover(COVER)
	dim(0.61)
	var mid := size * 0.5
	panel(mid, Vector2(880, 610), PAPER, 50, 10)
	circle("back", mid + Vector2(-365, -233), app.back, Color("d9eee4"))
	label("Zorluk seç", mid - Vector2(0, 232), 49, TEAL)
	var details := [
		"Işıklı yolu izle, kısa bulmacaları çöz.",
		"İz sür, doğru simgeyi ve yüksekliği bul.",
		"Hareketli hedefleri yakala, uzun dizileri çöz."
	]
	for i in 3:
		var active: bool = profile.difficulty == i
		var at := mid + Vector2(0, -101 + i * 122)
		var b := button(
			at, Vector2(765, 108), app.choose_level.bind(i), Color("a4e4bd") if active else Color("e2efea"), false
		)
		b.name = profile.LEVELS[i]
		for state in ["normal", "pressed", "hover"]:
			b.get_theme_stylebox(state).set_corner_radius_all(30)
		for j in 3:
			var tone := TEAL if j <= i else Color("b0c9c5")
			panel(Vector2(36 + j * 16, 69 - j * 8), Vector2(12, 19 + 16 * j), tone, 6, 0, b)
		var title_line := label(profile.LEVELS[i], Vector2(150, 33), 33, INK, 0, b)
		title_line.position.x = 98
		var desc := label(details[i], Vector2(360, 75), 24, TEAL, 0, b, FontBold)
		desc.position.x = 98
		glyph("check" if active else "next", Vector2(706, 54), 41, TEAL, b)
	var detail := "Her zorlukta kaldığın yer ayrı kaydedilir."
	if is_instance_valid(app.world):
		detail = "Zorluğu değiştirirsen kaldığın yer kaydedilir ve harita açılır."
	label(detail, mid + Vector2(0, 242), 23, TEAL, 0, self, FontBold)


func _settings():
	cover(COVER)
	dim()
	_back()
	var q := size / 2
	panel(q, Vector2(762, 622), PAPER, 57, 9)
	label("Ayarlar", q - Vector2(0, 245), 54)
	var options := [
		["Sesler", "sound"],
		["Türkçe anlatım", "narration"],
		["Zorluk", "difficulty"],
		["Daha az hareket", "reduced_motion"],
		["Akıcı görüntü", "economy"]
	]
	for i in options.size():
		var y := q.y - 158 + i * 82
		var option: String = options[i][1]
		var line := label(options[i][0], Vector2(q.x - 85, y), 32)
		line.position.x = q.x - 310
		if option == "difficulty":
			pill(
				profile.LEVELS[profile.difficulty],
				"level",
				Vector2(q.x + 218, y),
				Vector2(189, 70),
				_to.bind("level"),
				HONEY,
				26
			)
			continue
		var enabled: bool = profile.get(option)
		pill(
			"Açık" if enabled else "Kapalı",
			"check" if enabled else "close",
			Vector2(q.x + 218, y),
			Vector2(189, 70),
			app.toggle.bind(option),
			MINT if enabled else Color("b8cad7"),
			27
		)
	paragraph(
		"Akıcı görüntü, ayrıntıları azaltıp tableti rahatlatır.\nİlerleme bu cihazda otomatik kaydedilir.",
		q + Vector2(0, 249),
		Vector2(680, 81),
		22
	)


func _dialog(heading: String, height: int):
	dim()
	panel(size / 2, Vector2(708, height), PAPER, 48, 10)
	label(heading, Vector2(size.x / 2, (size.y - height) * 0.5 + 68), 48, TEAL)


func _closed():
	cover(ISLANDS)
	_dialog("Dino Festivali", 418)
	for i in 4:
		glyph("gem", size / 2 + Vector2((i - 1.5) * 89, -58), 64, Book.GEMS[i] if profile.gems[i] else Color("aabaca"))
	paragraph(
		"Festivale katılmak için önce diğer dört adadaki kristalleri bulalım.",
		size / 2 + Vector2(0, 34),
		Vector2(572, 94),
		29
	)
	pill("Haritaya dön", "back", size / 2 + Vector2(0, 132), Vector2(322, 83), app.back)


func _pause():
	_dialog("Biraz mola", 612)
	var mode: int = profile.mode()
	if is_instance_valid(app.match_game):
		pill("Keşfe dön", "map", size / 2 - Vector2(0, 161), Vector2(401, 80), app.leave_duel, MINT)
	else:
		var info: String = ["Engeli aş", "Basılı tut ve yüksel", "Basılı tut ve dal"][mode]
		var helper := button(size / 2 - Vector2(0, 161), Vector2(562, 67), app.help, Color("dfefe1"), false)
		glyph(["jump", "up", "down"][mode], Vector2(44, 33), 42, TEAL, helper)
		label(info, Vector2(184, 33), 23, TEAL, 0, helper)
		glyph("star", Vector2(343, 33), 39, Color("ee9125"), helper)
		label("İpucu", Vector2(446, 33), 23, TEAL, 0, helper)
	pill("Devam et", "play", size / 2 + Vector2(0, -61), Vector2(401, 80), app.resume)
	pill("Ada haritası", "map", size / 2 + Vector2(0, 37), Vector2(401, 80), _to.bind("map"), MINT)
	pill(
		"Tür değiştir",
		"land",
		size / 2 + Vector2(0, 135),
		Vector2(401, 80),
		app.choose_wild if app.world.endless else _to.bind("choose", profile.friend),
		Color("9ee5ff")
	)
	circle("home", size / 2 + Vector2(-99, 239), _to.bind("home"), HONEY, 72)
	circle("sound" if profile.sound else "mute", size / 2 + Vector2(0, 239), app.toggle_audio, Color("acebfb"), 72)
	circle("gear", size / 2 + Vector2(99, 239), _to.bind("settings"), Color("bfe795"), 72)


func _won():
	_dialog("Harikasın!", 520)
	var q := size / 2
	floaters.append(glyph("gem", q - Vector2(0, 62), 145, Book.GEMS[profile.island]))
	for i in [-1, 1]:
		glyph("star", q + Vector2(i * 129, -88), 66, HONEY)
		glyph("twinkle", q + Vector2(i * 173, -20), 38, HONEY)
	label(Book.GIFTS[profile.island] + " senin!" if tab == 0 else "Ada yeniden keşfedildi!", q + Vector2(0, 41), 36)
	pill("Serbest gez", "land", q + Vector2(-154, 164), Vector2(275, 81), app.roam, MINT, 28)
	if profile.island == 4:
		pill("Dans et", "music", q + Vector2(154, 164), Vector2(275, 81), app.dance, HONEY, 30)
	else:
		pill("Harita", "map", q + Vector2(154, 164), Vector2(275, 81), _to.bind("map"), HONEY, 31)


func _process(dt):
	if not profile or profile.reduced_motion:
		return
	elapsed += dt
	for item in floaters:
		item.position.y += sin(elapsed * 2) * dt * 8
	for i in previews.size():
		previews[i].turn(cos(elapsed * 1.83 + i) * dt * .173)


# Keep fossil information separate from the game's temporary abilities.
func _species():
	cover(COVER)
	dim(.654)
	_back()
	_audio_button()
	title("Tür özellikleri", Vector2(size.x * .5, 64), 55)
	pill("Diopedia","book",Vector2(size.x - 259,67),Vector2(229,72),app.open_book.bind(tab),PAPER,26)
	var info: Dictionary = Book.FRIENDS[tab]
	var pos := size * .5 + Vector2(0, -3)
	var sheet := panel(pos, Vector2(1098, 484), PAPER, 35, 7)
	panel(Vector2(251, 242), Vector2(474, 456), SWATCH[info.mode], 27, 0, sheet)
	label(info.species, Vector2(251, 69), fit_size(info.species,433,48,Display), INK, 0, sheet, Display)
	_preview(tab, Vector2(251, 223), Vector2(433, 235), sheet)
	var measure: String = (
		("Kanat açıklığı" if tab == Book.Friend.KANAT else "Uzunluğu") + " yaklaşık " + Book.measure(tab)
	)
	label(measure, Vector2(251, 386), 24, INK, 0, sheet, FontBold)
	var ruler := panel(Vector2(251, 425), Vector2(382, 3), TEAL, 1, 0, sheet)
	var meters: float = Book.MEASURES[tab]
	var ticks := ceili(meters)
	for i in ticks + 1:
		var h := 19 if i % 5 == 0 or i == ticks else 10
		panel(Vector2(1. + 380. * minf(i / meters, 1.), 0), Vector2(3, h), TEAL, 1, 0, ruler)
	circle("back", pos - Vector2(566, 0), _to.bind("species", posmod(tab - 1, Book.COUNT)), PAPER, 77)
	circle("next", pos + Vector2(566, 0), _to.bind("species", (tab + 1) % Book.COUNT), PAPER, 77)
	for i in 2:
		var x := 640 + i * 257
		label(["DÖNEM", "BESİN"][i], Vector2(x, 52), 20, TEAL, 0, sheet, FontBold)
		var value: String = [Book.AGE[tab], Book.FOOD[tab]][i]
		label(value, Vector2(x, 96), fit_size(value,222,35,Display), INK, 0, sheet, Display)
	circle("sound", Vector2(1032, 67), app.audio.read_aloud.bind(("species%d" if tab < Book.ABILITIES.size() else "bilgi%d") % tab), TEAL, 61, PAPER, sheet)
	panel(Vector2(789, 141), Vector2(529, 2), Color("c7cbba"), 1, 0, sheet)
	var skill := panel(Vector2(790, 227), Vector2(524, 139), TEAL, 23, 0, sheet)
	glyph(info.icon, Vector2(58, 68), 73, HONEY, skill)
	var caption := label(info.skill, Vector2(0, 37), 29, HONEY, 0, skill)
	caption.position.x = 111
	var detail := paragraph(info.use, Vector2(308, 89), Vector2(395, 81), 21, skill)
	detail.add_theme_color_override("font_color", PAPER)
	detail.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	label("Ada rozetleri", Vector2(790, 331), 27, INK, 0, sheet)
	for i in 5:
		var progress: int = profile.badges.get(tab * 5 + i, 0)
		var slot := Vector2(790 + (i - 2) * 98, 396)
		var coin := panel(slot, Vector2.ONE * 65, TEAL if progress == 3 else Color("d8e0cd"), 33, 0, sheet)
		if progress == 3:
			glyph("check", Vector2.ONE * 32.5, 41, HONEY, coin)
		else:
			label(str(i + 1), Vector2.ONE * 32.5, 29, INK, 0, coin)
		for j in 3:
			panel(
				slot + Vector2((j - 1) * 16, 44), Vector2(12, 6), TEAL if progress > j else Color("c4ccb9"), 3, 0, sheet
			)
	var low := minf(size.y - 55., pos.y + 303.)
	var compare := pill(
		"Boyları karşılaştır", "book", Vector2(pos.x - 162, low), Vector2(368, 78), _to.bind("lengths", tab), GLASS, 27
	)
	compare.name = "Compare"
	pill("Keşfet" if app.wild_choice else "Ada seç", "next", Vector2(pos.x + 177, low), Vector2(273, 78), app.choose.bind(tab), HONEY, 29)


func _lengths():
	cover(COVER)
	dim(.689)
	_back()
	title("Yaklaşık uzunluklar", Vector2(size.x * .5, 62), 53)
	var center := size * .5
	var page_number := Book.MENU.find(tab) / 6
	var pages := ceili(Book.COUNT / 6.)
	var order: Array = Book.MENU.slice(page_number * 6,page_number * 6 + 6)
	label("%d / %d" % [page_number + 1,pages],Vector2(size.x - 147,62),26,PAPER)
	circle("back",Vector2(size.x - 242,62),_to.bind("lengths",Book.MENU[posmod(page_number - 1,pages) * 6]),PAPER,67).name = "PrevSet"
	circle("next",Vector2(size.x - 53,62),_to.bind("lengths",Book.MENU[((page_number + 1) % pages) * 6]),PAPER,67).name = "NextSet"
	order.sort_custom(func(a, b): return Book.MEASURES[a] > Book.MEASURES[b])
	for i in order.size():
		var id: int = order[i]
		var row := button(
			center + Vector2(0, (i - 2.5) * 87 + 5),
			Vector2(1112, 81),
			_to.bind("species", id),
			HONEY if id == tab else PAPER,
			false
		)
		row.name = "Row%d" % id
		_preview(id, Vector2(76, 41), Vector2(132, 71), row, true)
		var caption: String = Book.FRIENDS[id].title
		var line := label(caption, Vector2(0, 40), fit_size(caption,198,31,Display), INK, 0, row, Display)
		line.position.x = 157
		var scale_m := 528. / float(Book.MEASURES.max())
		var width: float = Book.MEASURES[id] * scale_m
		panel(Vector2(634, 40), Vector2(528, 19), Color("142e2b24"), 10, 0, row)
		panel(Vector2(370 + width / 2., 40), Vector2(width, 19), TEAL, 10, 0, row)
		for tick in ceili(Book.MEASURES.max()) - 1:
			var tint := Color("ffffe899") if tick + 1 < Book.MEASURES[id] else Color("142e2b50")
			panel(Vector2(370 + (tick + 1) * scale_m, 40), Vector2(2, 17 if (tick + 1) % 5 == 0 else 9), tint, 1, 0, row)
		label(Book.measure(id), Vector2(976, 40), 30, INK, 0, row)
		glyph("next", Vector2(1065, 40), 33, TEAL, row)
	label("Pteranodon için iki kanat ucu arasındaki mesafe gösteriliyor.", center + Vector2(0, 306), 23, PAPER, 3)
