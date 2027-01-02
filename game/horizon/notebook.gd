extends "res://game/fieldbook.gd"

const Map = preload("res://game/horizon/geography.gd")
const Life = preload("res://game/horizon/life.gd")
const Studio = preload("res://game/specimen.gd")
const PIN_COLORS := [Color("df8a68"), Color("67a1ad"), Color("aa91bb")]
const GROUND := [Color("83a26d"), Color("bc8451"), Color("739e83"), Color("4b8365"), Color("98916e"), Color("ac9e5a")]
const OCEAN := [Color("4e9caa"), Color("406f89"), Color("79acac"), Color("408075"), Color("425f83"), Color("79a6a0")]
const EXTENT := Vector2(610, 444)
const SCALE := 1.38
var life: Life
var selected := Vector2i.ZERO
var maps := {}
var heading: Label
var caption: Label
var route: Button
var center := Vector2.ZERO
var prompt: Panel
var line: Line2D


func display(controller):
	prepare(controller)
	life = w.life
	dim(.67)
	if app.page == "quest":
		_adventure()
	elif app.page == "wild_map":
		_survey()
	else:
		_passport()


func _passport():
	header("Dinozorum", "egg")
	pill("Diopedia", "book", q + Vector2(-60, -278), Vector2(215, 76), app.open_book, PAPER, 25).name = "FieldBook"
	pill("Macera", "track", q + Vector2(198, -278), Vector2(238, 76), app.open_quest, JADE, 28).name = "Adventure"
	pill("Devam", "play", q + Vector2(470, -278), Vector2(240, 76), app.back, HONEY, 29)
	var mid := q + Vector2(-300, -16)
	panel(mid, Vector2(574, 432), PAPER, 28)
	panel(mid - Vector2(0, 68), Vector2(546, 266), Color("d7e0c9"), 21)
	var frame := SubViewportContainer.new()
	frame.mouse_filter = MOUSE_FILTER_IGNORE
	frame.stretch = true
	put(frame, mid - Vector2(0, 55), Vector2(491, 224))
	var studio := Studio.new()
	frame.add_child(studio)
	var id: int = app.profile.friend
	studio.display(id, app.profile.reduced_motion, app.profile.paints[id], app.profile.hats[id])
	studio.animal.develop(.936, 1. - life.stage * .5)
	studio.turn(0.)
	var animal: String = Book.FRIENDS[id].title
	label(animal, mid + Vector2(0, -179), fit_size(animal, 440., 23), TEAL)
	var name_card := pill(life.nickname, "paint", mid + Vector2(-89, 108), Vector2(318, 65),
		_rename, TEAL, fit_size(life.nickname, 248., 30))
	name_card.name = "Rename"
	label(Life.STAGES[life.stage], mid + Vector2(166, 108), 27, TEAL)
	panel(mid + Vector2(0, 173), Vector2(500, 17), Color("dfd4bd"), 9)
	var growth := panel(mid + Vector2(0, 173), Vector2(maxf(13., 500. * life.growth()), 17), Color("4f9779"), 9)
	growth.position.x = mid.x - 250.
	var right := q + Vector2(301, -16)
	panel(right, Vector2(572, 432), PAPER, 28)
	var progress := "Büyümek için" if life.stage < 2 else "Yetişkin oldun"
	label(progress, right - Vector2(0, 174), 30, TEAL)
	for i in 3:
		var on := bool(life.cared & (1 << i))
		var point := right + Vector2(170. * (i - 1), -103)
		var action := button(point, Vector2(158, 72), _care.bind(i), JADE if on else Color("ebdfc4"), false)
		action.name = "Care%d" % i
		glyph(["meal", "drop", "moon"][i], Vector2(28, 36), 34, INK, action)
		label(["Yemek", "Su", "Uyku"][i], Vector2(96, 35), 22, INK, 0, action)
		if on:
			panel(Vector2(143, 7), Vector2.ONE * 30, TEAL, 15, 0, action)
			glyph("check", Vector2(143, 7), 22, PAPER, action)
	var walks := Life.distance(life.meters)
	var stamps := "%d / 6 damga" % life.count()
	if life.stage < 2:
		walks = "%d / %d m" % [mini(floori(life.meters), Life.GOALS[life.stage]), Life.GOALS[life.stage]]
		stamps = "%d / %d damga" % [mini(life.count(), Life.FINDS[life.stage]), Life.FINDS[life.stage]]
	glyph("track", right + Vector2(-229, -21), 42, TEAL)
	label(walks, right + Vector2(-110, -22), fit_size(walks, 182., 24), TEAL)
	glyph("pin", right + Vector2(49, -21), 40, TEAL)
	label(stamps, right + Vector2(166, -22), 24, TEAL)
	var note := life.tip()
	if life.stage == 1:
		note = "Gücün daha hızlı dolar   ·   " + note
	label(note, right + Vector2(0, 27), fit_size(note, 510., 23), TEAL, 0, self, FontBold)
	for i in Life.STAMPS:
		var on := bool(life.stamps & (1 << i))
		var stamp := circle(Map.SYMBOLS[i], right + Vector2((i - 2.5) * 84., 102),
			_find.bind(i), HONEY if on else Color("c8d9d3"), 73, INK if on else TEAL)
		stamp.name = "Stamp%d" % i
	label("Bir damga seç ve oraya git", right + Vector2(0, 176), 22, TEAL, 0, self, FontBold)
	for i in 5:
		var point := q + Vector2((i - 2.) * 239, 264)
		var key: String = ["map", "call", "eye", "weather", "lens"][i]
		var description: String = ["Harita", "Seslen", "Dışarıdan" if kit.eyes else "Dino gözü",
			"Deniz ve saat" if w.land.submerged else "Hava ve saat", "Fotoğraf"][i]
		pill(description, key, point, Vector2(222, 83), _option.bind(i), JADE if i == 0 else PAPER,
			fit_size(description, 147., 25)).name = "Option%d" % i


func _adventure():
	var story = w.trek
	header("Sonsuz maceralar", story.ICONS[story.story])
	if life.tours > 0:
		label("%d macera tamamlandı" % life.tours, q + Vector2(405, -278), 27, PAPER)
	panel(q + Vector2(0, 34), Vector2(1156, 519), PAPER, 32, 6)
	var left := q + Vector2(-286, 34)
	picture(illustration([1, 3, 8, 0][story.story]), left, Vector2(544, 482), self, 23)
	var right := q + Vector2(286, 0)
	fit(story.title(), right - Vector2(0, 163), 516, 43)
	paragraph(story.summary(), right - Vector2(0, 66), Vector2(494, 127), 26)
	dots(story.current(), story.total(), right + Vector2(0, 26))
	var text: String = story.goal_text() if story.has_route() else "%d durak   ·   Süre sınırı yok" % story.total()
	label(text, right + Vector2(0, 81), 25, TEAL)
	var description := "İze dön" if story.has_route() else "Başla"
	if story.far_away():
		description = "Son durağa geri dön"
	var go := pill(description, "play", right + Vector2(0, 158), Vector2(428, 78), story.resume, HONEY, 29)
	go.name = "Follow"
	if story.active():
		pill("Ara ver", "pause", right + Vector2(0, 244), Vector2(337, 64), story.pause, TEAL, 24).name = "Suspend"
	else:
		label("Sarı ok seni ilk durağa götürür." if not story.has_route() else "Kaldığın duraktan devam edebilirsin.",
			right + Vector2(0, 239), 22, TEAL, 0, self, FontBold)


func _option(i: int):
	match i:
		0:
			app.go("wild_map")
			app.audio.say("wild_map", .1)
		1:
			app.go("play")
			w.call_family()
		2:
			app.go("play")
			kit.toggle_eyes()
		3:
			app.go("weather")
			app.audio.say("kit_flow" if w.land.submerged else "kit_weather", .12)
		4:
			app.go("photo")
			app.audio.say("kit_camera", .12)


func _care(i: int):
	app.go("play")
	w.take_break(i)


func _rename():
	app.draft_name = life.nickname
	app.suggested = maxi(0, Life.NAMES.find(life.nickname))
	app.go("name", w.actor.kind)


func _find(kind: int):
	var best := INF
	var target: Vector2i = w.location
	# Search outward until even a corner of the next ring is further
	# away than the best landmark already found.
	for ring in 12:
		for j in range(-ring, ring + 1):
			for i in range(-ring, ring + 1):
				if maxi(absi(i), absi(j)) != ring:
					continue
				var id: Vector2i = w.location + Vector2i(i, j)
				if Map.biome(id) == kind:
					var d: float = Map.landmark(id, w.land.origin).distance_to(w.at)
					if d < best:
						best = d
						target = id
		if best < ring * Map.REGION - 92.:
			break
	app.go("play")
	if best < INF:
		w.navigate(target)
	else:
		w.select_nearest()


# Render actual terrain colours, water and slopes from loaded tiles.
# This small, transient texture is discarded with the local map.
func _relief() -> ImageTexture:
	var span := Vector2i(EXTENT / 3.)
	var image := Image.create_empty(span.x, span.y, false, Image.FORMAT_RGB8)
	var water: bool = w.land.submerged
	var extra := {}
	var palette: Array = OCEAN if water else GROUND
	var shade: Color = Color("548d97") if water else Color("94a96e")
	var previous := PackedFloat32Array()
	previous.resize(span.x)
	for j in span.y:
		var left := 0.
		for i in span.x:
			var p := Vector2(i, j) * (3. / SCALE) - EXTENT * .5 / SCALE
			var shift := Map.shift(p)
			var tile = w.land.tiles.get(w.land.origin + shift)
			var local := p - Vector2(shift) * Map.SIDE
			var h: float
			if tile:
				h = tile.sample(local)
			else:
				if not extra.has(shift):
					extra[shift] = Map.new(w.land.origin + shift, water)
				h = extra[shift].probe(local)
			var slope := .0 if i == 0 or j == 0 else previous[i] + left - 2. * h
			previous[i] = h
			left = h
			var id := Map.district(w.land.origin, p)
			var kind := Map.biome(id)
			var grain := float(hash(Vector2i(i,j)) % 7) * .009
			var local_center := p - Map.landmark(id, w.land.origin)
			var amount := 1. - smoothstep(21., 63., local_center.length() + 4.3 * sin(.079 * p.y + h))
			var color: Color = shade.lerp(palette[kind], amount)
			if h < .14 and not water:
				color = Color("519eb3").lightened(grain)
			elif h < .54 and not water:
				color = Color("e2c487")
			else:
				var layer := floorf(h / 2.7)
				var edge := .13 if h > 2. and fposmod(h, 2.7) < .33 else 0.
				color = color.lerp(Color("efcca1") if not water else Color("9cdbbc"), clampf(layer * .121, 0., .81))
				color = color.lightened(clampf(-.097 * slope + grain - edge, -.23, .25))
			image.set_pixel(i, j, color)
	return ImageTexture.create_from_image(image)


func _survey():
	header("Sonsuz Dünya", "infinity")
	var travel := Life.distance(life.meters)
	glyph("track", q + Vector2(134, -278), 42, HONEY)
	label(travel, q + Vector2(248, -278), fit_size(travel, 156., 28), PAPER)
	pill("Yuvaya dön", "home", q + Vector2(456, -278), Vector2(263, 79), _return.bind(-1), HONEY, 27).name = "ReturnHome"
	panel(q + Vector2(0, 39), Vector2(1180, 535), PAPER, 31)
	center = q + Vector2(-262, 18)
	picture(_relief(), center, EXTENT, self, 21.)
	line = Line2D.new()
	line.width = 5.
	line.default_color = Color("ffe1a6")
	line.begin_cap_mode = Line2D.LINE_CAP_ROUND
	line.end_cap_mode = Line2D.LINE_CAP_ROUND
	line.antialiased = true
	add_child(line)
	var here: Vector2 = center + w.at * SCALE
	var focus := INF
	var extent := Rect2(center - EXTENT * .5, EXTENT).grow(-36.)
	for z in range(-2, 3):
		for x in range(-2, 3):
			var id: Vector2i = w.location + Vector2i(x, z)
			var spot := center + Map.landmark(id, w.land.origin) * SCALE
			if not extent.has_point(spot):
				continue
			var kind := Map.biome(id)
			var marked := bool(life.stamps & (1 << kind))
			var distance := spot.distance_to(here)
			var cost := distance + (500. if marked else .0)
			if cost < focus or (w.tracking() and w.goal == id):
				selected = id
				focus = -1. if w.tracking() and w.goal == id else cost
			var b := circle(Map.SYMBOLS[kind], spot, _select.bind(id), JADE if marked else PAPER, 70)
			b.name = "Site%d" % maps.size()
			if marked:
				panel(Vector2(57, 8), Vector2.ONE * 26, TEAL, 13, 0, b)
				glyph("check", Vector2(57, 8), 19, PAPER, b)
			maps[id] = b
	for i in Life.PINS:
		if life.pins[i].is_empty():
			continue
		var spot: Vector2 = center + (w.land.local(life.pins[i].cell) + life.pins[i].at) * SCALE
		if extent.has_point(spot):
			panel(spot, Vector2.ONE * 37, PIN_COLORS[i], 19)
			label(str(i + 1), spot, 23, INK)
	var hero := panel(here, Vector2.ONE * 41, HONEY, 21)
	hero.add_theme_stylebox_override("panel", box(HONEY, 21, INK, 3))
	var player = glyph("up", Vector2.ONE * 20.5, 29, INK, hero)
	player.rotation = -w.route.yaw
	glyph("pin", q + Vector2(-527, 272), 32, TEAL)
	label("Bir yer seç", q + Vector2(-424, 272), 23, TEAL)
	label(w.place(w.location), q + Vector2(-96, 272), 24, TEAL)
	var right := q + Vector2(315, -155)
	heading = label("", Vector2.ZERO, 33, TEAL)
	heading.position = right - Vector2(246, 44)
	heading.size = Vector2(492, 52)
	caption = label("", Vector2.ZERO, 23, INK, 0, self, FontBold)
	caption.position = right + Vector2(-246, 11)
	caption.size = Vector2(492, 38)
	route = pill("Yola çık", "play", right + Vector2(0, 103), Vector2(466, 74), _start, HONEY, 28)
	route.name = "SetCourse"
	label("İşaretlerim", right + Vector2(0, 175), 26, TEAL)
	for i in Life.PINS:
		var line := right + Vector2(0, 235 + i * 82)
		var empty: bool = life.pins[i].is_empty()
		var width := 463 if empty else 364
		var b := button(line - Vector2(0 if empty else 50, 0), Vector2(width, 71),
			_pin.bind(i) if empty else _return.bind(i), Color("e3e7d5") if empty else JADE, false)
		b.name = "Slot%d" % i
		panel(Vector2(40, 35), Vector2.ONE * 49, PIN_COLORS[i], 24, 0, b)
		label(str(i + 1), Vector2(40, 35), 24, PAPER, 1, b)
		var text := "Burayı işaretle"
		if not empty:
			var saved: Dictionary = life.pins[i]
			text = w.place(Map.district(saved.cell, saved.at))
			circle("pin", line + Vector2(194, 0), _confirm.bind(i), TEAL, 73, PAPER).name = "MovePin%d" % i
		label(text, Vector2(width * .5 + 14, 35), 24, INK, 0, b)
		glyph("pin" if empty else "next", Vector2(width - 29, 35), 29, TEAL, b)
	_select(selected, false)


func _select(id: Vector2i, sound := true):
	selected = id
	for site in maps:
		for key in ["normal", "hover", "pressed"]:
			var style: StyleBoxFlat = maps[site].get_theme_stylebox(key)
			style.bg_color = HONEY if site == id else (JADE if life.stamps & (1 << Map.biome(site)) else PAPER)
	var dest := Map.landmark(id, w.land.origin)
	line.points = [center + w.at * SCALE, center + dest * SCALE]
	var d := dest.distance_to(w.at)
	var tag := "Damga sende" if life.stamps & (1 << Map.biome(id)) else "Yeni damga"
	heading.text = w.place(id)
	caption.text = "%s   ·   %d m" % [tag, roundi(d)]
	if sound:
		app.audio.note(3, -14)


func _start():
	app.go("play")
	w.navigate(selected)


func _return(slot: int):
	if w.warp(slot):
		app.go("play")


func _pin(slot: int):
	w.pin(slot)
	app._redraw()
	app.audio.say("wild_pin", .08)


func _confirm(slot: int):
	prompt = panel(q, size, Color("061b19e2"), 0)
	prompt.mouse_filter = MOUSE_FILTER_STOP
	panel(q, Vector2(703, 289), PAPER, 33, 0, prompt)
	label("İşareti buraya taşıyalım mı?", q - Vector2(0, 61), 32, TEAL, 0, prompt)
	pill("Vazgeç", "back", q + Vector2(-151, 47), Vector2(260, 81), prompt.queue_free, JADE, 26, prompt)
	pill("Taşı", "pin", q + Vector2(151, 47), Vector2(260, 81), _pin.bind(slot), HONEY, 26, prompt)
