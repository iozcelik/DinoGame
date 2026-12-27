extends "res://game/ui.gd"

const River = preload("res://game/river.gd")
const ICONS := ["ammonite", "track", "frond", "dragonfly", "scallop", "fish_print"]
const NAMES := ["Ammonit", "Dinozor ayak izi", "Eğrelti otu", "Yusufçuk", "Deniz tarağı", "Balık"]
const PALETTE := ["bae585", "ffad86", "98d8f8", "ffd46b", "84e1cb", "ffafd2"]

var route
var game
var host
var level: int
var tiles := []
var deck := []
var pairs := []
var revealed := -1
var river
var tip: Label
var locked := false
var last_pair := -1


class WaterTile:
	extends Control
	var ports := 0
	var wet := false

	func _draw():
		var mid := size * 0.5
		var outside := Color("327f94") if wet else Color("898b73")
		var water := Color("7aeaff") if wet else Color("e1cea7")
		for pass_id in 2:
			var w := 33 if pass_id == 0 else 21
			var tone := outside if pass_id == 0 else water
			for i in 4:
				if (ports & (1 << i)) != 0:
					var dir := Vector2(River.DELTA[i])
					draw_line(mid, mid + dir * (mid.x + 2.65), tone, w, true)
			draw_circle(mid, w * 0.5, tone, true, -1, true)
		if wet:
			draw_circle(mid + Vector2(-3, -3), 3.6, Color.WHITE, true, -1, true)
			draw_circle(mid + Vector2(5, 3), 2, Color.WHITE, true, -1, true)


func display(owner_ui):
	host = owner_ui
	game = host.app
	route = game.world.route
	level = route.level
	size = host.size
	mouse_filter = MOUSE_FILTER_IGNORE
	var fossils: bool = route.step == "fossils"
	var mid := size / 2
	panel(mid, Vector2(932, 631), PAPER, 51, 10)
	label("Fosil eşlerini bul" if fossils else "Ağaca su götür", mid - Vector2(0, 248), 48, TEAL)
	tip = label("", mid + Vector2(0, 242), 26, TEAL)
	tip.size = Vector2(852, 60)
	tip.position = mid + Vector2(-426, 212)
	if fossils:
		_deal()
	else:
		_channel()


func _deal():
	var count: int = [3, 4, 6][level]
	var cols := 3 if level == 0 else 4
	var rows := count * 2 / cols
	var state: Dictionary = route.puzzle
	for i in count:
		deck.append(i)
		deck.append(i)
	var rng := RandomNumberGenerator.new()
	rng.seed = route.expedition_seed * 511 + 23
	route._shuffle(deck, rng)
	if state.get("key") == "fossils" and state.get("pairs") is Array:
		for match_id in state.pairs:
			if match_id is int and match_id >= 0 and match_id < count and match_id not in pairs:
				pairs.append(match_id)
		revealed = clampi(state.get("revealed", -1), -1, deck.size() - 1)
		if revealed >= 0 and deck[revealed] in pairs:
			revealed = -1
	var extent := 118 if rows > 2 else 158
	for i in deck.size():
		var at := (
			size / 2
			+ Vector2((i % cols - (cols - 1) / 2.0) * (extent + 22), (i / cols - (rows - 1) / 2.0) * (extent + 13))
		)
		var b := button(at, Vector2.ONE * extent, flip.bind(i), TEAL, false)
		b.name = "Fosil%d" % i
		tiles.append(b)
		for name in ["normal", "hover", "pressed"]:
			b.get_theme_stylebox(name).set_corner_radius_all(22)
	_refresh()
	if pairs.size() == count:
		finish()


func _refresh():
	tip.text = "Aynı iki resmi bul.   %d / %d" % [pairs.size(), deck.size() / 2]
	for i in tiles.size():
		var id: int = deck[i]
		var face_up: bool = i == revealed or i == last_pair or id in pairs
		var b: Button = tiles[i]
		for child in b.get_children():
			child.hide()
			child.queue_free()
		var tint := Color(PALETTE[id]) if face_up else Color("236671")
		for name in ["normal", "hover", "pressed"]:
			b.get_theme_stylebox(name).bg_color = tint
		if face_up:
			glyph(ICONS[id], b.size / 2, b.size.x * 0.68, INK, b)
			if id in pairs:
				glyph("check", b.size - Vector2(20, 20), 23, TEAL, b)
		else:
			glyph("land", b.size / 2, b.size.x * 0.41, Color("bce5cd"), b)


func flip(i: int):
	if locked or i < 0 or i >= deck.size() or not is_visible_in_tree() or i == revealed or deck[i] in pairs:
		return
	var matched := false
	game.audio.note(deck[i], -11.0)
	if revealed < 0:
		revealed = i
	elif deck[i] == deck[revealed]:
		pairs.append(deck[i])
		revealed = -1
		matched = true
		game.audio.say("fossil%d" % deck[i])
	else:
		last_pair = i
		locked = true
		var tween := create_tween()
		tween.tween_interval([1.38, 1.03, 0.86][level])
		tween.tween_callback(_close_cards)
	_refresh()
	_save()
	if matched:
		tip.text = "%s   ·   %d / %d" % [NAMES[deck[i]], pairs.size(), deck.size() / 2]
	if pairs.size() * 2 == deck.size():
		finish()


func _close_cards():
	revealed = -1
	last_pair = -1
	locked = false
	_refresh()
	_save()


func _channel():
	river = River.new(level, route.expedition_seed, route.puzzle.get("cells", []))
	var span := 124
	var corner := size / 2 - Vector2((river.width - 1) * span / 2.0, span)
	for i in river.cells.size():
		var at: Vector2 = corner + Vector2(i % river.width, i / river.width) * span
		var b := button(at, Vector2.ONE * (span - 5), turn.bind(i), Color("ebddbf"), false)
		for name in ["normal", "hover", "pressed"]:
			var style := b.get_theme_stylebox(name)
			style.set_corner_radius_all(14)
			style.shadow_offset.y = 2
		var slot := WaterTile.new()
		slot.mouse_filter = MOUSE_FILTER_IGNORE
		put(slot, b.size / 2, b.size, b)
		tiles.append(slot)
	for i in [0, 1]:
		var cell: int = river.inlet if i == 0 else river.outlet
		var direction := -1 if i == 0 else 1
		var p := corner + Vector2(cell % river.width, cell / river.width) * span
		var mark := p + Vector2(direction * 110, 0)
		panel(p + Vector2(direction * 73, 0), Vector2(26, 19), Color("68dbfa") if i == 0 else Color("b2c284"), 4)
		panel(mark, Vector2.ONE * 83, Color("75dcff") if i == 0 else Color("a2dd74"), 43, 3)
		glyph("sea" if i == 0 else "leaf", mark, 52, INK)
	tip.text = "Taşları döndür. Mavi suyu yaprağa ulaştır."
	_flow()


func turn(i: int):
	if locked or not is_visible_in_tree():
		return
	var before: int = river.wet.size()
	river.turn(i)
	game.audio.note(4 if river.wet.size() > before else 1, -11)
	_save()
	_flow()


func _flow():
	for i in tiles.size():
		var tile: WaterTile = tiles[i]
		tile.ports = river.cells[i]
		tile.wet = river.wet.has(i)
		tile.queue_redraw()
	if river.complete:
		finish()


func _save():
	route.puzzle = {"key": route.step}
	if river:
		route.puzzle.cells = river.cells.duplicate()
	else:
		route.puzzle.pairs = pairs.duplicate()
		route.puzzle.revealed = revealed if last_pair < 0 else -1
	route.save()


func finish():
	locked = true
	game.audio.note(7)
	tip.text = "Başardın!" if river or pairs.is_empty() else "Başardın!   ·   " + NAMES[pairs.back()]
	var tween := create_tween()
	tween.tween_interval(0.93 if river else 1.72)
	tween.tween_callback(game.world.next_task)
