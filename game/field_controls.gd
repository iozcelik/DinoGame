extends "res://game/ui.gd"

# Field actions use the same multitouch routing as the stick. A second
# finger can attack or toggle a run without taking over the camera.
const Book = preload("res://game/catalog.gd")
const Wilds = preload("res://game/wilds.gd")
const FOOD_ICON := ["leaf", "fish_print", "fish_print", "meal", "leaf", "fish_print"]
const METER := [Color("b5da85"), Color("7edaf0"), Color("f7d080")]
const ORANGE := Color("ed9a57")
var world
var care_buttons: Array[Panel] = []
var bars: Array[Panel] = []
var attack_center: Vector2
var attack_pad: Panel
var attack_label: Label
var run_center: Vector2
var run_pad: Panel
var run_label: Label
var counter: Label
var pulse: Panel
var duel: Button
var invite: Button
var jump_tag: Label
var run_icon: Control
var trip_button: Button
var trip_label: Label
var stop_button: Button
var lift_hint := false


func display(hud):
	world = hud.game
	size = hud.size
	mouse_filter = MOUSE_FILTER_IGNORE
	var land: bool = world.route.habitat == Book.Habitat.LAND
	for i in 3:
		var center := Vector2(83., size.y - 552. + i * 109.)
		var card := panel(center, Vector2(103, 96), GLASS, 23)
		card.add_theme_stylebox_override("panel", box(GLASS, 23, Color("eee8ce90"), 2, Color("0b241d47"), 3))
		card.name = ["Eat", "Drink", "Sleep"][i]
		var key: String = [FOOD_ICON[world.actor.kind], "drop", "moon"][i]
		glyph(key, Vector2(51.5, 28), 39, METER[i], card)
		label(["Yemek", "Su", "Uyku"][i], Vector2(51.5, 60), 21, PAPER, 0, card)
		var rail := panel(Vector2(51.5, 82), Vector2(72, 6), Color("55716b"), 3, 0, card)
		bars.append(panel(Vector2(36, 3), Vector2(72, 6), METER[i], 3, 0, rail))
		care_buttons.append(card)
	attack_center = size - Vector2(257, 293)
	attack_pad = hud._pad(attack_center, 114, ORANGE)
	attack_pad.name = "Attack"
	glyph("attack", Vector2(57, 42), 52, INK, attack_pad)
	attack_label = label("Saldır", Vector2(57, 81), 23, INK, 0, attack_pad)
	pulse = panel(attack_center + Vector2(0, 66), Vector2(91, 7), ORANGE, 4)
	pulse.position.x = attack_center.x - 45.5
	var what: String = ["Zıpla", "Yüksel", "Dal"][world.route.habitat]
	if land and world.actor.kind != Book.Friend.BONCUK:
		what = "Aş"
	jump_tag = _tag(hud.jump_center + Vector2(0, 81), what)
	if land:
		run_center = Vector2(328, size.y - 136)
		run_pad = hud._pad(run_center, 100, GLASS)
		run_pad.name = "Run"
		run_icon = glyph("rush", Vector2(50, 50), 52, HONEY, run_pad)
		run_label = _tag(run_center + Vector2(0, 69), "")
	if world.route.step == "roam":
		duel = pill("Düello", "duel", Vector2(624, 67), Vector2(192, 74), hud.app.challenge, HONEY, 27)
		var count_box := button(Vector2(808, 67), Vector2(138, 74), world.practice.find_next.bind(world), GLASS)
		count_box.name = "NextTarget"
		glyph("target", Vector2(33, 37), 41, HONEY, count_box)
		counter = label("0/3", Vector2(90, 36), 26, PAPER, 0, count_box)
		trip_button = button(Vector2(702, 67), Vector2(349, 74), _travel, HONEY)
		trip_button.name = "NextStop"
		glyph("next", Vector2(35, 37), 35, TEAL, trip_button)
		trip_label = label("", Vector2.ZERO, 24, INK, 0, trip_button)
		trip_label.position = Vector2(55, 2)
		trip_label.size = Vector2(280, 70)
		stop_button = pill("Bitir", "close", Vector2(size.x - 308, 67), Vector2(147, 74), _stop, GLASS, 24)
		trip_button.hide()
		stop_button.hide()
	invite = pill("Düello", "duel", Vector2(size.x * .5 + 450, 166), Vector2(198, 76), _invite, HONEY, 26)
	invite.name = "Invite"
	invite.hide()


func _tag(at: Vector2, text: String) -> Label:
	var tile := panel(at, Vector2(111., 39.), GLASS, 15)
	var item := label(text, Vector2.ZERO, 22, PAPER, 0, tile)
	item.size = tile.size
	item.position = Vector2.ZERO
	return item


func _invite():
	world.app.challenge(world.journey.sighting)


func update(wildlife: bool):
	for i in 3:
		bars[i].size.x = maxf(1., 72. * world.care.meters[i])
		care_buttons[i].scale = Vector2.ONE * (.935 if world.care.state == i else 1.)
	if run_pad:
		run_label.text = "Yürü" if world.running else ("Hızlan" if world.actor.kind == Book.Friend.MINNOS else "Koş")
		run_pad.get_theme_stylebox("panel").bg_color = JADE if world.running else GLASS
		run_icon.modulate = Color("283633") if world.running else Color.WHITE
	var playing: bool = world.practice.time >= 0.
	pulse.visible = playing
	if playing:
		pulse.size.x = maxf(1., 91. * world.practice.time / world.practice.RECOVERY)
	attack_pad.scale = Vector2.ONE * (.931 if playing else 1.)
	attack_pad.modulate = Color("c9b599") if playing else Color.WHITE
	if counter:
		counter.text = "%d/3" % (3 if world.practice.reward > 0. else world.practice.hits % 3)
	var kind: int = world.journey.sighting
	var habitat: int = (
		Book.FRIENDS[kind].mode
		if kind >= 0 and kind < Book.FRIENDS.size()
		else (Book.Habitat.SEA if kind == Wilds.TURTLE else Book.Habitat.LAND)
	)
	invite.visible = wildlife and habitat == world.route.habitat
	if duel:
		var trip = world.kit.trip
		var busy: bool = trip.active()
		duel.visible = not invite.visible and not busy
		counter.get_parent().visible = not busy
		invite.visible = invite.visible and not busy
		attack_pad.visible = not busy
		trip_button.visible = busy
		stop_button.visible = busy
		var lift: bool = busy and trip.needs_lift() and world.at.distance_to(world.tracking_point) < 10.
		if lift_hint != lift:
			lift_hint = lift
			jump_tag.get_parent().get_theme_stylebox("panel").bg_color = HONEY if lift else GLASS
			jump_tag.add_theme_color_override("font_color", INK if lift else PAPER)
		if busy:
			trip_label.text = trip.button_text()


func _travel():
	var trip = world.kit.trip
	if trip.mode == "record":
		trip.turn_back()
	else:
		trip.travel()


func _stop():
	world.kit.trip.stop()
	world.care.say("Serbest keşif")


func covers(point: Vector2, margin := 0.) -> bool:
	if attack_pad.visible and point.distance_to(attack_center) < 69. + margin:
		return true
	if run_pad and point.distance_to(run_center) < 80. + margin:
		return true
	for card in care_buttons:
		if card.get_rect().grow(5. + margin).has_point(point):
			return true
	return false


func press(pos: Vector2) -> bool:
	if attack_pad.visible and pos.distance_to(attack_center) < 70.:
		world.practice.strike(world)
		return true
	if run_pad and (pos.distance_to(run_center) < 62. or run_label.get_global_rect().has_point(pos)):
		world.toggle_run()
		return true
	for i in 3:
		if care_buttons[i].get_rect().grow(4.).has_point(pos):
			world.take_break(i)
			return true
	return false
