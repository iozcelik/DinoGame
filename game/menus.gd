extends "res://game/ui.gd"
const Book = preload("res://game/catalog.gd")
const Friend = preload("res://game/friend.gd")
const Logo = preload("res://game/logo.gd")
const COVER = preload("res://art/valley.png")
const ISLANDS = preload("res://art/islands.png")
const SWATCH := [Color("d8f7a2"), Color("ffdfa1"), Color("acefff")]
const SIGN := [Color("278749"), Color("d46125"), Color("1473b8")]
const MAP_SPOTS := [
	Vector2(0.166, 0.758), Vector2(0.319, 0.397), Vector2(0.5, 0.831), Vector2(0.679, 0.397), Vector2(0.837, 0.758)
]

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
		"pause":
			_pause()
		"won":
			_won()
	if not profile.saved:
		label("Kayıt yapılamadı", Vector2(size.x / 2, size.y - 25), 23, Color.WHITE, 6)


func _to(key: String, option := 0):
	app.go(key, option)


func _audio_button():
	circle("sound" if profile.sound else "mute", Vector2(size.x - 70, 67), app.toggle_audio)


func _back():
	circle("back", Vector2(70, 67), app.back)


func _home():
	cover(COVER)
	var logo = put(Logo.new(), Vector2(size.x / 2, size.y * 0.253), Vector2(584, 276))
	logo.mouse_filter = MOUSE_FILTER_IGNORE
	floaters.append(logo)
	var tag := panel(Vector2(size.x / 2, size.y * 0.253 + 164), Vector2(294, 47), Color("143e3e"), 22, 3)
	label("DOĞANIN İZİNDE", Vector2(147, 23), 24, Color("ffe9ad"), 0, tag)
	circle("gear", Vector2(70, 67), _to.bind("settings"))
	_audio_button()
	_level_button(Vector2(171, size.y - 65))
	var play := pill(
		"Oyna",
		"play",
		Vector2(size.x / 2, size.y * 0.804),
		Vector2(294, 106),
		_to.bind("choose", profile.friend / 3),
		HONEY,
		51
	)
	var gleam := panel(Vector2(109, 11), Vector2(91, 5), Color(1, 1, 1, 0.58), 3, 0, play)
	gleam.mouse_filter = MOUSE_FILTER_IGNORE

	pill(
		"Kaşif defteri",
		"book",
		Vector2(size.x - 161, size.y - 65),
		Vector2(255, 74),
		_to.bind("journal", profile.friend),
		PAPER,
		26
	)


func _choose():
	cover(COVER)
	dim(0.58)
	_back()
	_audio_button()
	title("Arkadaşını seç", Vector2(size.x / 2, 77))
	var center := size / 2
	var h := minf(488, size.y - 285)
	for i in 3:
		var id := tab * 3 + i
		var info: Dictionary = Book.FRIENDS[id]
		var m: int = info.mode
		var at := center + Vector2((i - 1) * 377, -2)
		var card := button(at, Vector2(347, h), app.choose.bind(id), PAPER)
		card.name = info.name
		for state in ["normal", "hover", "pressed"]:
			card.get_theme_stylebox(state).set_corner_radius_all(49)
		var bg := panel(Vector2(173.5, (h - 98) / 2 + 10), Vector2(327, h - 98), SWATCH[m], 40, 0, card)
		glyph("twinkle", Vector2(41, 89), 34, Color(1, 1, 1, 0.88), bg)
		glyph("twinkle", Vector2(276, 142), 19, Color(1, 1, 1, 0.81), bg)
		label(info.name, Vector2(173.5, 51), 42, SIGN[m], 0, card)
		_preview(id, Vector2(173.5, (h - 21) * 0.5), Vector2(333, h - 147), card)
		glyph(["land", "air", "sea"][m], Vector2(66, h - 48), 39, SIGN[m], card)
		label(Book.HABITATS[m], Vector2(139, h - 48), 32, INK, 0, card)
		panel(Vector2(294, h - 48), Vector2.ONE * 54, SIGN[m], 28, 0, card)
		glyph("next", Vector2(294, h - 48), 32, Color.WHITE, card)
		if not profile.reduced_motion:
			animate_in(card)
	pill(
		"Diğer arkadaşlar",
		"next",
		Vector2(center.x, size.y - 75),
		Vector2(365, 81),
		_to.bind("choose", 1 - tab),
		HONEY,
		30
	)


func _preview(id: int, at: Vector2, extent: Vector2, parent: Node):
	var frame := SubViewportContainer.new()
	frame.mouse_filter = MOUSE_FILTER_IGNORE
	frame.stretch = true
	put(frame, at, extent, parent)
	var view := SubViewport.new()
	view.own_world_3d = true
	view.transparent_bg = true
	view.msaa_3d = Viewport.MSAA_2X
	frame.add_child(view)
	var model := Friend.new(id, profile.paints[id], profile.hats[id])
	view.add_child(model)
	var camera := Camera3D.new()
	view.add_child(camera)
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	var heights := [4.47, 3.65, 3.31, 3.414, 3.24, 3.14]
	var widths := [6.05, 6.97, 5.73, 6.12, 5.24, 6.07]
	camera.size = maxf(heights[id], widths[id] * extent.y / extent.x)
	var focus := Vector3([-0.46, 0.0, -0.261, -0.469, -0.144, 0.498][id], heights[id] * 0.389, 0.0)
	camera.look_at_from_position(focus + Vector3(0, 2.6, 10), focus)
	previews.append(model)
	model.rotation.y = -0.92 if id % 3 == 2 else (0.724 if id == 1 else 0.91)
	if profile.reduced_motion:
		model.set_process(false)
		view.render_target_update_mode = SubViewport.UPDATE_ONCE


func _map():
	var bg := TextureRect.new()
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.texture = ISLANDS
	put(bg, size / 2, size)
	_back()
	_level_button(Vector2(size.x / 2, 67))
	pill(
		Book.FRIENDS[profile.friend].name,
		"paint",
		Vector2(251, 69),
		Vector2(238, 76),
		_to.bind("journal", profile.friend),
		PAPER,
		30
	)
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
			tint = Color("caffba")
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
	label(info.name, q + Vector2(-297, -182), 48)
	_preview(tab, q - Vector2(294, 17), Vector2(389, 278), self)
	label(info.species, q + Vector2(-298, 178), 30)
	circle("sound", q + Vector2(-135, -183), app.fact.bind(tab), PAPER, 64)

	circle("back", q - Vector2(553, 0), _to.bind("journal", posmod(tab - 1, 6)))
	circle("next", q + Vector2(553, 0), _to.bind("journal", (tab + 1) % 6))
	paragraph(info.fact, q + Vector2(224, -145), Vector2(534, 158), 27)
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
	_dialog(Book.NAMES[tab], 466)
	var again: bool = profile.checkpoints.has(tab)
	pill(
		"Devam et" if again else "Tekrar oyna", "play", size / 2 - Vector2(0, 55), Vector2(393, 84), app.start.bind(tab)
	)
	pill("Serbest gez", "land", size / 2 + Vector2(0, 49), Vector2(393, 84), app.explore.bind(tab), MINT)
	if tab == Book.Island.FESTIVAL:
		pill(
			"Dans et",
			"music",
			size / 2 + Vector2(0, 153),
			Vector2(393, 84),
			app.explore.bind(tab, true),
			Color("a2e4ff")
		)
	else:
		pill("Haritaya dön", "back", size / 2 + Vector2(0, 153), Vector2(393, 84), app.back, Color("a2e4ff"))
	circle("close", size / 2 + Vector2(324, -194), app.back, PAPER, 74)


func _level_button(point: Vector2):
	pill(
		"Zorluk · " + profile.LEVELS[profile.difficulty], "level", point, Vector2(276, 74), _to.bind("level"), PAPER, 26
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
		["Daha az hareket", "reduced_motion"]
	]
	for i in options.size():
		var y := q.y - 135 + i * 93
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
		"Parmağını kaydırarak etrafına bakabilirsin.\nİlerleme bu cihazda otomatik kaydedilir.",
		q + Vector2(0, 234),
		Vector2(666, 90),
		24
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
	var info: String = ["Zıpla ve uzan", "Basılı tut ve yüksel", "Basılı tut ve dal"][mode]
	var helper := button(size / 2 - Vector2(0, 161), Vector2(562, 67), app.help, Color("dfefe1"), false)
	glyph(["jump", "up", "down"][mode], Vector2(44, 33), 42, TEAL, helper)
	label(info, Vector2(184, 33), 23, TEAL, 0, helper)
	glyph("star", Vector2(343, 33), 39, Color("ee9125"), helper)
	label("Özel güç" if profile.guide else "İpucu", Vector2(446, 33), 23, TEAL, 0, helper)
	pill("Devam et", "play", size / 2 + Vector2(0, -61), Vector2(401, 80), app.resume)
	pill("Ada haritası", "map", size / 2 + Vector2(0, 37), Vector2(401, 80), _to.bind("map"), MINT)
	pill(
		"Arkadaş değiştir",
		"land",
		size / 2 + Vector2(0, 135),
		Vector2(401, 80),
		_to.bind("choose", profile.friend / 3),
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
		previews[i].rotation.y += cos(elapsed * 1.83 + i) * dt * 0.173
