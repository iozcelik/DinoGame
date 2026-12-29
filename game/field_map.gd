extends "res://game/ui.gd"

const Atlas = preload("res://game/atlas.gd")
const Wilds = preload("res://game/wilds.gd")
const Relief = preload("res://game/relief.gd")
const Book = preload("res://game/catalog.gd")
const WIDTH := 701.
const HIGH := 547.
const WATER := Color("22494d")
const DARK := Color("102a2b")
var app
var world
var zone: int
var current := -1
var origin: Vector2
var area: Rect2
var panel_info: Control
var pins := []
var surface: ImageTexture


func display(controller):
	app = controller
	world = app.world
	zone = world.route.zone
	size = get_viewport_rect().size
	area = Rect2(size * .5 - Vector2(607, 338), Vector2(1214, 676))
	origin = area.position + Vector2(373, 373)
	mouse_filter = Control.MOUSE_FILTER_STOP
	# Opening the chart pauses locomotion. All information comes from the
	# active survey, including this island's ground elevation and waterline.
	_make_chart()
	circle("back", area.position + Vector2(47, 45), app.back, GLASS, 77, PAPER)
	var heading := label(Book.NAMES[zone], area.position + Vector2(0, 45), 51, PAPER, 0, self, Display)
	heading.position.x = area.position.x + 106
	var tally := area.position + Vector2(628, 45)
	panel(tally, Vector2(186, 59), DARK, 16)
	glyph("pin", tally - Vector2(57, 0), 36, HONEY)
	label("%d / %d" % [app.profile.visited(zone), Atlas.TOTAL], tally + Vector2(17, 0), 28, PAPER)
	var nearest: float = INF
	for i in Atlas.TOTAL:
		var place: Array = world.site(i)
		var pos := project(place[0])
		var visited: bool = app.profile.seen(zone, i)
		var animal := i >= Atlas.SIGHTS
		var icon := "binoculars" if animal else ("check" if visited else "")
		var pin := circle(icon, pos, select.bind(i), JADE if visited else PAPER, 52 if animal else 59, INK)
		pin.name = "Discovery%d" % i
		if not visited and not animal:
			label(str(i + 1), Vector2.ONE * 29.5, 30, INK, 0, pin)
		pins.append(pin)
		var d: float = world.at.distance_to(place[0])
		if d < nearest:
			nearest = d
			current = i
	if world.route.on_trail() and world.hint >= 0:
		var key: int = world.route.stations[world.hint]
		if key % 2 == 0:
			current = Atlas.SIGHTS + key / 2
	if world.tracked >= 0:
		current = world.tracked
	elif world.site_id >= 0 and world.site_time > 0.:
		current = world.site_id
	select(current)
	if world.route.on_trail():
		var theme: String = Wilds.THEMES[zone][Wilds.CHAPTERS.find(world.route.step)]
		var road := pill(theme, "play", area.position + Vector2(155, 638), Vector2(276, 58), _continue_trail, HONEY, 22)
		road.name = "FollowTrail"
	else:
		_plot_goals()
	var you := project(world.at)
	var marker := panel(you, Vector2.ONE * 32, HONEY, 16)
	marker.add_theme_stylebox_override("panel", box(HONEY, 16, INK, 3))
	var scan: Control = glyph("play", you, 21, INK)
	scan.rotation = PI / 2. - world.actor.rotation.y
	var compass := area.position + Vector2(58, 140)
	glyph("compass", compass, 48, PAPER)
	label("K", compass - Vector2(0, 32), 17, PAPER, 1)
	queue_redraw()


# Map markers sit beside landmark buttons, so a sample at a waterfall
# is visible even with a destination selected. A star requires an active clue.
func _plot_goals():
	if world.hint < 0:
		return
	var hunting: bool = world.route.searching()
	var tracking: bool = world.show_path()
	if not hunting and not tracking:
		return
	for id in world.goals:
		var highlighted: bool = tracking and world.hint == id
		if not hunting and not highlighted:
			continue
		var mark := project(world.goal_at(id))
		for pin in pins:
			var center: Vector2 = pin.position + pin.size * .5
			var offset := mark - center
			if offset.length() < 43.:
				mark = (center + (offset.normalized() if offset.length() > .1 else Vector2.RIGHT) * 39.)
				break
		if highlighted:
			var badge := panel(mark, Vector2.ONE * 35, INK, 18)
			glyph("star", Vector2.ONE * 17.5, 27, HONEY, badge)
		else:
			var sample := panel(mark, Vector2.ONE * 19, DARK, 10)
			sample.add_theme_stylebox_override("panel", box(DARK, 10, PAPER, 4))
	if hunting:
		var key := area.position + Vector2(104, 614)
		var dot := panel(key, Vector2.ONE * 19, DARK, 10)
		dot.add_theme_stylebox_override("panel", box(DARK, 10, PAPER, 4))
		label("Arama alanı", key + Vector2(0, 29), 19, PAPER, 2)


func _continue_trail():
	world.cancel_track()
	app.back()
	world.tap_goal(world.hint)


func select(id: int):
	current = id
	if is_instance_valid(panel_info):
		panel_info.hide()
		panel_info.queue_free()
	var place: Array = world.site(id)
	var found: bool = app.profile.seen(zone, id)
	var distance: int = roundi(world.at.distance_to(place[0]))
	for i in pins.size():
		var item: Button = pins[i]
		for state in ["normal", "hover", "pressed"]:
			var style := item.get_theme_stylebox(state) as StyleBoxFlat
			style.bg_color = HONEY if i == id else (JADE if app.profile.seen(zone, i) else PAPER)
			style.set_border_width_all(4 if i == id else 2)
			style.border_color = Color.WHITE if i == id else INK
	var pos := area.position + Vector2(986, 337)
	panel_info = panel(pos, Vector2(439, 633), PAPER, 28, 5)
	var p := panel_info
	var animal := id >= Atlas.SIGHTS
	var heading := "GÖZLEM ALANI   %02d" % (id + 1 - Atlas.SIGHTS) if animal else "KEŞİF NOKTASI   %02d" % (id + 1)
	label(heading, Vector2(219, 51), 20, TEAL, 0, p, FontBold)
	var title_size := mini(
		44, floori(44. * 386. / Display.get_string_size(place[2], HORIZONTAL_ALIGNMENT_CENTER, -1, 44).x)
	)
	label(place[2], Vector2(219, 110), title_size, INK, 0, p, Display)
	label("Keşfedildi" if found else "%d m uzakta" % distance, Vector2(219, 161), 24, TEAL, 0, p)
	panel(Vector2(219, 198), Vector2(350, 2), Color("bdc9b8"), 1, 0, p)
	var note := "Buraya yaklaştığında yeni bir bilgi öğreneceksin."
	if animal:
		var kind := Wilds.species(zone, world.ground.submerged, id - Atlas.SIGHTS)
		note = (Wilds.DETAILS[kind] if found else "Burada bir aile yaşıyor. Yaklaş, dur ve onları izle.")
	elif found:
		note = Atlas.NOTES[place[1]]
	paragraph(note, Vector2(219, 276), Vector2(376, 139), 24, p)
	if found:
		var clip: String = place[1] if animal else "site_" + place[1]
		circle("sound", Vector2(390, 49), app.audio.say.bind(clip), TEAL, 56, PAPER, p)
		pill("Hemen dön", "pin", Vector2(219, 397), Vector2(367, 77), app.return_to.bind(id), HONEY, 29, p)
	else:
		pill("Yola çık", "pin", Vector2(219, 397), Vector2(367, 77), app.course.bind(id), HONEY, 29, p)
	var action: Callable = app.course.bind(id) if found else _compass.bind(id)
	var button_text: String = (
		"Yürüyerek git"
		if found and world.route.habitat == Book.Habitat.LAND
		else ("Yola çık" if found else "Yönü göster")
	)
	pill(button_text, "compass", Vector2(219, 486), Vector2(367, 73), action, TEAL, 27, p)
	pill("Başlangıca dön", "home", Vector2(219, 570), Vector2(367, 68), app.return_to.bind(-1), Color("c8dac6"), 25, p)
	queue_redraw()


func _compass(id: int):
	world.track(id, false)
	world._update_guide()
	app.back()


func project(p: Vector2) -> Vector2:
	return origin + p / Atlas.BOUNDS * Vector2(WIDTH, HIGH) * .5


func _make_chart():
	var relief = world.ground.survey
	var map := Image.create_empty(Relief.WIDTH, Relief.DEPTH, false, Image.FORMAT_RGB8)
	var sea: bool = world.route.habitat == Book.Habitat.SEA
	var low := Color("5b9c96") if sea else Color("818f58")
	var high := Color("235c65") if sea else Color("365c42")
	for y in Relief.DEPTH:
		for x in Relief.WIDTH:
			var i := x + y * Relief.WIDTH
			var p := Vector2(x, y) * Relief.STEP - Relief.ORIGIN
			var h: float = relief.heights[i]
			var edge: float = (p / Atlas.BOUNDS).length()
			var col := WATER
			if edge <= .985:
				if h < Relief.WATER:
					col = Color("4b9a9f") if not sea else Color("82bab1")
				else:
					var shade := low.lerp(high, clampf(h * .148 + .47 * relief.growth[i], 0., 1.))
					var slope: float = h - relief.heights[i - Relief.WIDTH - 1]
					col = (
						shade.lightened(minf(.317, absf(slope) * .211))
						if slope > 0.
						else shade.darkened(minf(.347, -slope * .211))
					)
					if not sea and h < .342:
						col = col.lerp(Color("d4bf8c"), .44)
				if edge > .967:
					col = col.lerp(PAPER, .52)
			map.set_pixel(x, y, col)
	surface = ImageTexture.create_from_image(map)


func _draw():
	if not surface:
		return
	draw_rect(Rect2(Vector2.ZERO, size), Color("061614dd"))
	# The image includes the apron of the terrain mesh around the island.
	var extent := Vector2(WIDTH, HIGH) * Relief.ORIGIN / Atlas.BOUNDS
	draw_texture_rect(surface, Rect2(origin - extent * .5, extent), false)
	for road in Atlas.paths(zone):
		var poly := PackedVector2Array()
		for point in road:
			poly.append(project(point))
		draw_polyline(poly, Color("f7e5b695"), 2.28, true)
	draw_circle(project(Atlas.SPAWN), 11, INK)
	draw_circle(project(Atlas.SPAWN), 6, PAPER)
	if world.route.on_trail() and world.hint >= 0:
		var prev := project(world.at)
		var stops: Array = world.route.points
		for i in range(world.hint, stops.size()):
			var target: Vector2 = project(stops[i])
			var tint := HONEY if i == world.hint else Color("fcf9d69f")
			if prev.distance_to(target) > 4.:
				draw_dashed_line(prev, target, tint, 4.5, 8.)
			if world.route.stations[i] % 2:
				draw_circle(target, 10, DARK)
				draw_circle(target, 7, tint)
			if i == world.hint:
				draw_arc(target, 34., 0, TAU, 48, HONEY, 5.5, true)
			prev = target
	if current >= 0 and (not world.route.on_trail() or world.tracked >= 0):
		var here := project(world.at)
		var there := project(world.site(current)[0])
		if here.distance_to(there) > 4.:
			draw_dashed_line(here, there, HONEY, 3.4, 10.)
