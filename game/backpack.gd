extends "res://game/fieldbook.gd"

const Friend = preload("res://game/friend.gd")
const TITLES := [
	"Gece keşfi", "Hava", "İz bırak", "Seslen", "Dino gözü", "Fotoğraf", "Yuvam", "Fosil kazısı", "Parkur", "İki kişi"
]
const TRIPS := {0: "night", 2: "record", 8: "course"}
const SYMBOLS := ["moon", "weather", "track", "call", "eye", "lens", "egg", "ammonite", "race", "duel"]


func display(controller):
	prepare(controller)
	dim(.28 if app.page == "weather" else .68)
	match app.page:
		"pack":
			_cards()
		"weather":
			_weather()
		"nursery":
			_nest()
		"start_trip":
			_intro(app.tab)
		"museum":
			_museum(app.tab)


func _cards():
	header("Keşif çantası", "bag")
	pill("Albüm", "lens", q + Vector2(246, -278), Vector2(218, 72), app.go.bind("album"), PAPER, 28)
	pill("Müze", "ammonite", q + Vector2(477, -278), Vector2(218, 72), app.go.bind("museum", zone), PAPER, 28)
	var nest = kit.nest
	var sky = kit.sky
	var status := [
		"%d/5 ada" % book.count(book.nights),
		sky.conditions()[sky.sky_choice],
		"%d m" % book.longest if book.longest else "İzini takip et",
		"%d/9 ses" % book.count(book.echoes),
		"Dışarıdan bak" if kit.eyes else "İçeriden bak",
		"%d/9 tür" % book.photos.size(),
		(
			nest.nickname()
			if nest.hatched()
			else ("Yumurtayı aç" if book.supplies[nest.id] == 3 else "%d/3 malzeme" % book.supplies[nest.id])
		),
		"%d/5 fosil" % book.count(book.fossils),
		kit.trip.record_text(),
		"Aynı ekranda"
	]
	for i in 10:
		var face := illustration(i)
		var chosen: bool = (
			(
				kit.trip.active()
				and (
					TRIPS.get(i) == kit.trip.mode
					or (i == 2 and kit.trip.mode == "return")
					or (i == 6 and kit.trip.mode == "nest")
				)
			)
			or (i == 4 and kit.eyes)
		)
		var center := q + Vector2((i % 5 - 2) * 238, -101 + (i / 5) * 252)
		var tile := button(center, Vector2(220, 231), _pick.bind(i), HONEY if chosen else PAPER)
		tile.name = TITLES[i]
		picture(face, Vector2(110, 77), Vector2(204, 138), tile)
		fit("Akıntı" if w.ground.submerged and i == 1 else TITLES[i], Vector2(110, 170), 206, 29, INK, tile)
		fit(status[i], Vector2(110, 204), 204, 21, TEAL, tile)
		if chosen:
			panel(Vector2(188, 31), Vector2.ONE * 35, TEAL, 18, 0, tile)
			glyph("check", Vector2(188, 31), 25, PAPER, tile)
	var footer: String = (
		Book.NAMES[zone] + "   ·   " + Wilds.NAMES[w.actor.kind] + "   ·   " + app.profile.LEVELS[w.route.level]
	)
	if kit.trip.active():
		footer = "Devam eden macera   ·   " + kit.trip.button_text()
	label(footer, q + Vector2(0, 306), 23, PAPER, 2)


func _pick(index: int):
	if app.page != "pack":
		return
	match index:
		0, 2, 8:
			app.go("start_trip", index)
		1:
			app.go("weather")
			app.audio.say("kit_flow" if w.ground.submerged else "kit_weather", .1)
		3:
			app.go("play")
			kit.sing()
		4:
			app.go("play")
			kit.toggle_eyes()
		5:
			app.go("photo")
			app.audio.say("kit_camera", .12)
		6:
			app.go("nursery")
		7:
			app.go("dig")
		9:
			app.go("play")
			app.challenge(-1, true)


func _weather():
	header("Deniz ve zaman" if w.ground.submerged else "Hava ve zaman", "weather")
	var sky = kit.sky
	var fixed: bool = kit.trip.mode == "night"
	var selected := [sky.day_choice, sky.sky_choice]
	var icons := [
		["compass", "sun", "leaf", "moon"],
		["compass", "sea", "dive", "drop"] if w.ground.submerged else ["compass", "sun", "drop", "weather"]
	]
	# Keep the middle of the viewport open for a full-size live preview.
	for row in 2:
		var list: Array = sky.TIMES if row == 0 else sky.conditions()
		for j in 4:
			var active: bool = selected[row] == j
			var at := q + Vector2((j - 1.5) * 286, 139 + row * 91)
			var tile := pill(
				list[j],
				"check" if active else icons[row][j],
				at,
				Vector2(266, 76),
				_change.bind(row, j),
				HONEY if active else PAPER,
				26
			)
			if fixed and row == 0 and not active:
				tile.disabled = true
				tile.modulate = Color(.81, .82, .79, .91)
	if fixed:
		label("Gece izi bitince saat yeniden değişir", q + Vector2(0, 68), 25, PAPER, 3)
	pill("Devam", "play", q + Vector2(472, -278), Vector2(228, 75), app.go.bind("play"), HONEY, 29)


func _change(row: int, index: int):
	if row == 0:
		kit.sky.set_time(index)
	else:
		kit.sky.set_sky(index)
	app.audio.note(3, -13)
	app._redraw()


func _intro(index: int):
	var mode: String = TRIPS[index]
	var tier: int = w.route.level
	var info: String
	var headline: String
	match mode:
		"night":
			headline = "%d ışığı bul" % (4 + tier)
			info = (
				"Parlayan denizanalarını takip et. Her birine yaklaşınca yeni bir ışık göreceksin."
				if w.ground.submerged
				else "Ateş böceklerinin aydınlattığı yolu bul. Her ışığa yaklaştığında bir yenisi parlayacak."
			)
		"record":
			headline = ["Ayak izleri", "Tüyler", "Baloncuklar"][w.route.habitat]
			info = "Biraz ilerle ve üstteki Geri dön düğmesine dokun. Bıraktığın işaretleri izleyerek başladığın yere dön."
		"course":
			headline = "%d kapı   ·   %s" % [[5, 7, 9][tier], kit.trip.record_text()]
			info = "Süre ilk hareketinle başlar. "
			if w.route.guided:
				info += "Sırayla büyük halkalardan geç. Üstteki oka dokunarak yaklaşabilirsin."
			else:
				info += [
					"Yüksek kapıda zıpla veya engeli aş.",
					"Yüksek kapıda Yüksel tuşuna basılı tut.",
					"Derindeki kapıda Dal tuşuna basılı tut."
				][w.route.habitat]
	header(TITLES[index], SYMBOLS[index])
	panel(q + Vector2(0, 32), Vector2(1136, 507), PAPER, 31, 7)
	picture(illustration(index), q + Vector2(-272, 32), Vector2(554, 468), self, 22)
	label(Book.NAMES[zone], q + Vector2(275, -154), 24, TEAL)
	fit(headline, q + Vector2(275, -94), 501, 43)
	paragraph(info, q + Vector2(275, 20), Vector2(481, 162), 27)
	_start(mode)


func _start(mode: String):
	var current: String = kit.trip.mode
	var same := current == mode or (mode == "record" and current == "return")
	var text := "Başla"
	if same:
		text = "Devam et"
	elif not current.is_empty():
		text = "Macerayı değiştir"
		label("Şimdiki tur sona erer", q + Vector2(275, 133), 21, TEAL)
	pill(
		text,
		"play",
		q + Vector2(275, 196),
		Vector2(425, 85),
		app.go.bind("play") if same else app.start_trip.bind(mode),
		HONEY,
		30
	)


class Cracks:
	extends Control
	var stage := 0

	func _draw():
		var lines := [
			PackedVector2Array(
				[
					Vector2(-76, -101),
					Vector2(-38, -82),
					Vector2(-58, -60),
					Vector2(-6, -37),
					Vector2(-29, -11),
					Vector2(22, 19)
				]
			),
			PackedVector2Array([Vector2(22, 19), Vector2(6, 55), Vector2(44, 47), Vector2(53, 83), Vector2(95, 104)])
		]
		for i in stage:
			draw_set_transform(size * .5)
			draw_polyline(lines[i], Color("fff7df"), 8., true)
			draw_polyline(lines[i], Color("432e19"), 4., true)


func _nest():
	var nest = kit.nest
	var id: int = nest.id
	var sea: bool = w.ground.submerged
	header("Yuvam", "egg")
	panel(q + Vector2(0, 32), Vector2(1136, 507), PAPER, 31, 7)
	var center := q + Vector2(-270, 32)
	var kind: String = Wilds.NAMES[nest.species]
	var other := 275.
	if not nest.hatched():
		var ready: bool = book.supplies[id] == 3
		var spot := Vector2(552, 468)
		if ready:
			var egg := button(center, spot, _tap_egg, HONEY)
			egg.name = "Yumurta"
			picture(illustration(6), spot * .5, spot - Vector2.ONE * 16, egg, 19)
			var fractures := Cracks.new()
			fractures.stage = book.cracks[id]
			fractures.mouse_filter = MOUSE_FILTER_IGNORE
			put(fractures, spot * .5, spot, egg)
		else:
			picture(illustration(6), center, spot, self, 21)
		label(kind, q + Vector2(other, -149), 25, TEAL)
		if not ready:
			var recipe: String = [
				"Dal, yaprak ve ot ara. İşaretleri izle ve her birinin yanına git.",
				"Yaprak, dal ve tüy ara. İşaretleri izle ve her birinin yanına uç.",
				"Kumsalda bir kaplumbağa yuvası var! Yuvanın yerini göstermek için denizden üç kabuk getir."
			][w.route.habitat]
			label("Yuvayı hazırla", q + Vector2(other, -94), 41)
			paragraph(recipe, q + Vector2(other, -1), Vector2(484, 130), 26)
			dots(book.supplies[id], 3, q + Vector2(other, 90))
			_start("nest")
		else:
			label("Yavru geliyor!", q + Vector2(other, -72), 42)
			paragraph(
				"Kumsaldaki yumurtaya üç kez dokun." if sea else "Yumurtaya üç kez dokun.",
				q + Vector2(other, 19),
				Vector2(450, 95),
				31
			)
			dots(book.cracks[id], 3, q + Vector2(other, 121))
			pill("Dokun", "egg", q + Vector2(other, 206), Vector2(316, 70), _tap_egg, HONEY, 29)
	else:
		panel(center, Vector2(548, 465), Color("d2dfc6"), 25)
		_youngster(center, nest.species)
		label(kind, center + Vector2(0, -188), 29, TEAL)
		var progress: int = book.care[id]
		label("Birlikte büyüdük!" if progress == 7 else "Birlikte büyüyoruz", center + Vector2(0, 182), 27, TEAL)
		label("Adım", q + Vector2(other, -165), 23, TEAL)
		label(nest.nickname(), q + Vector2(other, -100), 49)
		for j in [-1, 1]:
			circle("back" if j == -1 else "next", q + Vector2(other + 190 * j, -100), _name.bind(j), MINT, 70).name = (
				"Önceki ad" if j == -1 else "Sonraki ad"
			)
		for j in 3:
			var done: bool = (progress & (1 << j)) != 0
			var at := q + Vector2(other + (j - 1) * 143, 22)
			var choice := button(
				at + Vector2(0, 20), Vector2(125, 125), _share.bind(j), TEAL if done else Color("e0d7bf")
			)
			choice.name = ["Yemek", "Su", "Uyku"][j]
			glyph(["meal", "drop", "moon"][j], Vector2(62.5, 42), 49, PAPER if done else TEAL, choice)
			if done:
				panel(Vector2(99, 29), Vector2.ONE * 34, HONEY, 17, 0, choice)
				glyph("check", Vector2(99, 29), 22, TEAL, choice)
			label(choice.name, Vector2(62.5, 90), 22, PAPER if done else INK, 0, choice)
		pill(
			"Yanıma gel" if book.stay[id] else "Yuvada kal",
			"family" if book.stay[id] else "home",
			q + Vector2(other, 187),
			Vector2(407, 83),
			_stay,
			HONEY,
			30
		)
		pill("Devam", "play", q + Vector2(472, -278), Vector2(228, 75), app.go.bind("play"), HONEY, 29)


func _youngster(at: Vector2, species: int):
	var frame := SubViewportContainer.new()
	frame.mouse_filter = MOUSE_FILTER_IGNORE
	frame.stretch = true
	put(frame, at, Vector2(530, 313))
	var view := SubViewport.new()
	view.own_world_3d = true
	view.transparent_bg = true
	frame.add_child(view)
	var child := Friend.new(species)
	view.add_child(child)
	child.head.scale *= 1.132
	child.rotation.y = .39 if species == 1 else 1.17
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-42, -31, 0)
	view.add_child(sun)
	var camera := Camera3D.new()
	view.add_child(camera)
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = 5.73 if species == 0 else (4.28 if species == Wilds.TURTLE else 4.83)
	var focus := Vector3(-.35 if species in [0, 3] else 0., child.base_y + (.982 if species == 0 else .083), 0.)
	camera.look_at_from_position(focus + Vector3(0, 4.97 if species in [1, Wilds.TURTLE] else 1.91, 10), focus)
	if app.profile.reduced_motion:
		child.set_process(false)
		view.render_target_update_mode = SubViewport.UPDATE_ONCE


func _tap_egg():
	if app.page != "nursery" or kit.nest.hatched():
		return
	kit.nest.hatch()
	if kit.nest.hatched():
		app.go("play")
		kit.eyes = false
		w._camera(true)
		w._burst(kit.nest.child.torso.global_position, 17)
		w.care.say("Hoş geldin, %s!" % kit.nest.nickname(), 3.)
		app.audio.note(6)
		app.audio.say("kit_hatch", .37)
	else:
		app.audio.note(2 + book.cracks[kit.nest.id])
		app._redraw()


func _name(step: int):
	var i: int = kit.nest.id
	book.named[i] = posmod(book.named[i] + step, kit.nest.NAMES.size())
	app.profile.save()
	app.audio.note(3)
	app._redraw()


func _share(action: int):
	if book.stay[kit.nest.id]:
		_stay()
	else:
		app.go("play")
	w.take_break(action)


func _stay():
	var i: int = kit.nest.id
	book.stay[i] = not book.stay[i]
	kit.nest.visible = not book.stay[i]
	kit.nest.place()
	app.profile.save()
	app.go("play")
	w.care.say(kit.nest.nickname() + (" yuvada dinleniyor" if book.stay[i] else " sana katıldı!"))


func _museum(focus: int):
	header("Fosil müzem", "ammonite")
	pill("Kazı yap", "track", q + Vector2(458, -278), Vector2(260, 74), app.go.bind("dig"), HONEY, 28)
	for id in 5:
		var unlocked := has_fossil(id)
		var tile := button(
			q + Vector2((id - 2) * 238, -118), Vector2(220, 201), _focus.bind(id), HONEY if id == focus else PAPER
		)
		tile.name = "Fosil%d" % id
		if unlocked:
			picture(specimen(id), Vector2(110, 77), Vector2(204, 138), tile)
		else:
			panel(Vector2(110, 77), Vector2(204, 138), Color("254c42"), 13, 0, tile)
			glyph("lock", Vector2(110, 77), 55, Color("dfd4ad"), tile)
		fit(Book.NAMES[id], Vector2(110, 171), 202, 22, INK, tile)
	panel(q + Vector2(0, 151), Vector2(1169, 285), PAPER, 25)
	if has_fossil(focus):
		picture(specimen(focus), q + Vector2(-377, 151), Vector2(386, 258))
		label(FOSSILS[focus], q + Vector2(151, 72), 38, TEAL)
		paragraph(DESCRIPTIONS[focus], q + Vector2(154, 178), Vector2(591, 149), 26)
		circle("sound", q + Vector2(500, 151), _fact.bind(focus), HONEY, 90)
	else:
		glyph(ICONS[focus], q + Vector2(-370, 151), 167, TEAL)
		label("%d / 5 fosil" % book.count(book.fossils), q + Vector2(120, 88), 40)
		paragraph(
			(
				"Bu adada kazı yap. Fosili birleştirince müzene eklenecek."
				if focus == zone
				else "Bu fosili bulmak için %s adasında kazı yap." % Book.NAMES[focus]
			),
			q + Vector2(120, 189),
			Vector2(704, 145),
			28
		)


func _focus(index: int):
	app.go("museum", index)
	if has_fossil(index):
		_fact(index)


func _fact(index: int):
	app.audio.say("dig%d" % index)
