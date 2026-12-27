extends "res://game/ui.gd"

const Route = preload("res://game/route.gd")
const Book = preload("res://game/catalog.gd")
const NONE := -99
const MOUSE := -1
const TRAVEL := 67.0
var app
var game
var stick_center: Vector2
var jump_center: Vector2
var star_center: Vector2
var stick_id := NONE
var action_id := NONE
var stick: Panel
var action_button: Control
var star: Control
var counter: Label
var banner: Button
var arrow: Control
var tip: Label
var timer := 0.0
var camera_finger := NONE
var gesture_origin: Vector2
var last_touch: Vector2
var dragging := false
var compass: Control
var needle: Control
var sign_base: Panel
var sign_icon: Control
var sign_height: Control
var marks := {}
var hint_panel: Panel
var hint_label: Label
var charge: Panel
var guide_countdown: Label
var patience: Panel
var calm_bar: Panel
var caption := ""
const INSTRUCTIONS := {
	"stepup": "Oka dokun ve yukarı uzan",
	"soar": "Yükselmek için oka basılı tut",
	"dive": "Dalmak için oka basılı tut",
	"relax": "Oku bırak",
	"look": "Simgelere tekrar bak",
	"observe": "Yakınında dur, sana alışsın",
	"trail": "Kütüğü aşmak için oka dokun"
}


func display(controller):
	process_priority = 1
	app = controller
	game = app.world
	size = get_viewport_rect().size
	mouse_filter = MOUSE_FILTER_IGNORE
	var route = game.route
	var task: Array = route.task_info()
	circle("pause", Vector2(71, 67), app.pause)
	circle("sound" if app.profile.sound else "mute", Vector2(size.x - 71, 67), app.toggle_audio)
	var width := 474.0 if route.count > 0 else 370.0
	banner = button(Vector2(137 + width / 2, 67), Vector2(width, 74), _prompt, PAPER)
	var tint: Color = Book.GEMS[route.zone] if task[1] == "gem" else TEAL
	if task[1] == "flower":
		tint = PINK
	glyph(task[1], Vector2(47, 37), 45, tint, banner)
	var task_width := FontBlack.get_string_size(task[0], HORIZONTAL_ALIGNMENT_CENTER, -1, 29).x
	var font_size := mini(29, floori(29.0 * 275.0 / maxf(1.0, task_width)))
	label(task[0], Vector2(width / 2 - 17 if route.count else width / 2 + 24, 36), font_size, INK, 0, banner)
	if route.count > 0:
		panel(Vector2(width - 58, 37), Vector2(95, 55), TEAL, 27, 0, banner)
		counter = label("", Vector2(width - 58, 37), 27, Color.WHITE, 0, banner)
		if route.searching():
			_clue()
		progress()
	else:
		if route.zone == Book.Island.FESTIVAL:
			pill("Dans et", "music", Vector2(size.x / 2, 149), Vector2(224, 71), app.dance, HONEY, 28)
	compass = circle("", Vector2(size.x - 171, 67), game.recenter, PAPER, 77)
	needle = glyph("compass", Vector2.ONE * 38.5, 59, TEAL, compass)
	stick_center = Vector2(156, size.y - 153)
	jump_center = size - Vector2(125, 132)
	star_center = size - Vector2(263, 95)
	_pad(stick_center, 206, Color(0.01, 0.16, 0.16, 0.34))
	for i in 4:
		var dir := Vector2.from_angle(i * PI / 2)
		var mark = glyph("play", stick_center + dir * 77, 19, Color(1, 1, 1, 0.81))
		mark.rotation = i * PI / 2
	stick = _pad(stick_center, 93, Color("f2fffb"))
	panel(Vector2(46.5, 46.5), Vector2.ONE * 57, Color("97d9d9"), 29, 0, stick)
	action_button = _pad(jump_center, 133, BLUE if route.habitat != Book.Habitat.LAND else MINT)
	glyph("down" if route.habitat == Book.Habitat.SEA else "up", Vector2.ONE * 66.5, 73, Color.WHITE, action_button)
	star = _pad(star_center, 101, HONEY)
	glyph("star", Vector2.ONE * 50.5, 59, INK, star)
	arrow = _pad(size / 2, 68, HONEY)
	glyph("next", Vector2.ONE * 34, 43, INK, arrow)
	arrow.hide()
	charge = panel(star_center + Vector2(0, 62), Vector2(90, 8), HONEY, 4)
	charge.hide()
	guide_countdown = label("", star_center, 34, Color.WHITE, 5)
	guide_countdown.hide()
	tip = label(Book.NAMES[route.zone], Vector2(size.x / 2, size.y - 95), 36, Color.WHITE, 9)
	tip.visible = route.phase == 0 and route.found.is_empty()
	hint_panel = panel(Vector2(size.x * 0.5, size.y - 55), Vector2(533, 54), Color("112f34df"), 27, 0)
	hint_label = label("", Vector2.ZERO, 25, Color.WHITE, 0, hint_panel)
	hint_label.size = hint_panel.size
	hint_label.position = Vector2.ZERO
	hint_panel.hide()
	patience = panel(Vector2(size.x * 0.5, size.y - 97), Vector2(282, 15), Color("123845dd"), 8)
	calm_bar = panel(Vector2(4, 7.5), Vector2(1, 9), MINT, 5, 0, patience)
	calm_bar.position.x = 4
	patience.hide()
	_process(0.0)


func _clue():
	var route = game.route
	var frame := panel(Vector2(763, 67), Vector2(262, 74), Color("103c40ee"), 37, 4)
	label("Sıradaki", Vector2(75, 36), 25, Color.WHITE, 0, frame)
	sign_base = panel(Vector2(176, 37), Vector2.ONE * 59, PAPER, 30, 0, frame)
	sign_height = glyph("down" if route.habitat == Book.Habitat.SEA else "up", Vector2(231, 37), 36, HONEY, frame)
	for id in game.goals:
		var stamp := panel(Vector2.ZERO, Vector2.ONE * 56, route.sign_color(id), 28, 0)
		stamp.add_theme_stylebox_override(
			"panel", box(route.sign_color(id), 28, Color("183837dc"), 3, Color("102f3740"), 4)
		)
		glyph(route.sign_for(id), Vector2(28, 28), 37, INK, stamp)
		marks[id] = stamp


func _project_marks():
	var width := 8.9 if game.route.expert else 14.5
	var placed := []
	for id in marks:
		var mark: Control = marks[id]
		mark.hide()
		if not game.goals.has(id):
			continue
		var d: float = game.at.distance_to(game.goal_at(id))
		if d > width and not (game.show_path() and id == game.hint):
			continue
		var world_point: Vector3 = game.goal_center(id)
		if game.camera.is_position_behind(world_point):
			continue
		var height: float = (
			{
				"flowers": 1.61,
				"pals": 1.52,
				"invite": 1.52,
				"stones": 0.27,
				"shells": 0.411,
				"shrooms": 1.496,
				"party": 0.296
			}
			. get(game.route.step, 0.147)
		)
		if game.route.habitat == Book.Habitat.AIR and game.route.step in ["stones", "flowers", "shrooms"]:
			height = 1.56 if game.route.step == "stones" else 0.561
		var pos: Vector2 = game.camera.unproject_position(world_point + Vector3.UP * height)
		pos.y -= 34.0
		# A tall feather can still be on screen while its label would be
		# hidden beneath the notebook. Place the label next to it instead.
		if pos.y < 148.0:
			var base: Vector2 = game.camera.unproject_position(world_point)
			if base.y < 41.0:
				continue
			pos = Vector2(base.x + (45.0 if base.x < size.x / 2 else -45.0), maxf(149.0, base.y))
		if not Rect2(Vector2(36, 144), size - Vector2(72, 190)).has_point(pos):
			continue
		if (
			pos.distance_to(stick_center) < 142
			or pos.distance_to(star_center) < 92
			or pos.distance_to(jump_center) < 110
		):
			continue
		for prev in placed:
			if pos.distance_to(prev) < 57:
				pos.y += 59
		if pos.y > size.y - 50:
			continue
		placed.append(pos)
		mark.position = pos - mark.size * 0.5
		mark.show()


func _instruction():
	var text: String = INSTRUCTIONS.get(game.cue, "")
	patience.visible = game.cue == "observe"
	if patience.visible:
		calm_bar.size.x = maxf(1, 274 * game.trust)
	if text.is_empty() and not game.route.guided and game.route.step != "roam":
		if game.scan > 0:
			text = "İzleri takip et"
		elif game.idle > 7.0 and game.cooldown <= 0.0:
			text = "İpucu için yıldıza dokun"
		elif game.tutorial and timer > 2.9 and timer < 7.0:
			text = "Aynı simgeyi bul"
		elif game.route.phase == 0 and timer > 7.0 and timer < 11.0 and absf(game.route.yaw) < 0.01:
			text = "Etrafa bakmak için ekranı kaydır"
	hint_panel.visible = not text.is_empty()
	if text != caption:
		caption = text
		hint_label.text = text
		var w := FontBlack.get_string_size(text, HORIZONTAL_ALIGNMENT_CENTER, -1, 25).x + 64.0
		hint_panel.size.x = w
		hint_panel.position.x = (size.x - w) / 2
		hint_label.size.x = w
	if hint_panel.visible:
		tip.hide()
	if game.cue in ["stepup", "soar", "dive", "trail"] and not app.profile.reduced_motion:
		action_button.scale *= 1.07 + 0.055 * sin(timer * 7)


func _pad(at: Vector2, d: int, color: Color) -> Panel:
	var item := panel(at, Vector2.ONE * d, color, d / 2)
	item.add_theme_stylebox_override(
		"panel", box(color, d / 2, Color(1, 1, 1, 0.94), 5, Color(0.01, 0.16, 0.24, 0.27), 6)
	)
	return item


func progress():
	var route = game.route
	if route.searching() and route.target() >= 0:
		var id: int = route.target()
		sign_base.get_theme_stylebox("panel").bg_color = route.sign_color(id)
		if is_instance_valid(sign_icon):
			sign_icon.hide()
			sign_icon.queue_free()
		sign_icon = glyph(route.sign_for(id), Vector2.ONE * 29.5, 37, INK, sign_base)
		sign_height.visible = route.elevated(id)
	counter.text = "%d / %d" % [route.found.size(), route.count]
	counter.size = Vector2(95, 55)
	counter.position = Vector2(banner.size.x - 105.5, 9.5)
	if not app.profile.reduced_motion:
		animate_in(banner)


func _prompt():
	if not game.cue.is_empty():
		app.audio.say(game.cue)
	elif game.observing():
		app.audio.say("meet")
	elif game.route.searching():
		app.audio.say(game.route.task_voice(), 0.0, "seek")
	else:
		app.audio.say(game.route.task_voice())
	if game.route.guided and game.hint >= 0:
		game.idle = 6.0


func _process(dt):
	timer += dt
	if tip.visible and timer > 2.1:
		tip.modulate.a = clampf((2.91 - timer) * 1.24, 0, 1)
		if timer > 2.96:
			tip.hide()
	star.scale = Vector2.ONE * (0.84 if game.power > 0.486 else 1.0)
	action_button.scale = Vector2.ONE * (0.91 if game.rising else 1.0)
	arrow.hide()
	needle.rotation = game.route.yaw
	_project_marks()
	_instruction()
	charge.visible = game.cooldown > 0
	guide_countdown.visible = game.cooldown > 0.0 and game.scan <= 0.0
	star.modulate = Color("78938b") if guide_countdown.visible else Color.WHITE
	if charge.visible:
		charge.size.x = maxf(1.0, 90.0 * (1.0 - game.cooldown / (12.0 if game.route.expert else 8.0)))
		guide_countdown.text = str(ceili(game.cooldown))
	if game.hint < 0 or not game.show_path():
		return
	var stage: Vector2 = game.goal_on_screen(game.hint)
	var safe := Rect2(Vector2(85, 149), size - Vector2(170, 285))

	var covered := (
		stage.distance_to(stick_center) < 178
		or stage.distance_to(star_center) < 114
		or stage.distance_to(jump_center) < 130
	)
	if not safe.has_point(stage) or covered:
		var direction := (stage - safe.get_center()).normalized()
		var rad := (safe.size / 2) / (direction.abs() + Vector2.ONE * 0.0001)
		var pos := safe.get_center() + direction * minf(rad.x, rad.y)
		if pos.y > size.y - 338 and (pos.x < 339 or pos.x > size.x - 387):
			pos.y = size.y - 338
		arrow.position = pos - arrow.size / 2
		arrow.rotation = direction.angle()
		arrow.show()


func reset():
	stick_id = NONE
	action_id = NONE
	camera_finger = NONE
	dragging = false
	game.axis = Vector2.ZERO
	game.action(false)
	stick.position = stick_center - stick.size / 2


func _stick(pos: Vector2):
	var delta := (pos - stick_center).limit_length(TRAVEL)
	game.axis = delta / TRAVEL if delta.length() > 8 else Vector2.ZERO
	stick.position = stick_center + delta - stick.size / 2


func _drag(id: int, pos: Vector2) -> bool:
	if id == stick_id:
		_stick(pos)
		return true
	if id != camera_finger:
		return false
	if not dragging and gesture_origin.distance_to(pos) > 17.0:
		dragging = true
	if dragging:
		game.orbit(pos - last_touch)
	last_touch = pos
	return true


func _pointer(id: int, pos: Vector2, down: bool, canceled := false) -> bool:
	if not down:
		if id == stick_id:
			stick_id = NONE
			_stick(stick_center)
			return true
		if id == action_id:
			action_id = NONE
			game.action(false)
			return true
		if id == camera_finger:
			camera_finger = NONE
			if not canceled and not dragging:
				for key in marks:
					var mark: Control = marks[key]
					if mark.visible and pos.distance_to(mark.position + mark.size * 0.5) < 43:
						game.tap_goal(key)
						return true
				game.tap(pos)
			return true
		return false
	if pos.distance_to(stick_center) < 136:
		if stick_id == NONE:
			stick_id = id
			game.walking = false
			_stick(pos)
	elif pos.distance_to(jump_center) < 80:
		if action_id == NONE:
			action_id = id
			game.action(true)
	elif pos.distance_to(star_center) < 64:
		game.ability()
	elif arrow.visible and pos.distance_to(arrow.position + arrow.size / 2) < 53 and game.hint >= 0:
		if game.route.guided:
			game.walk_to(game.goal_at(game.hint))
		else:
			game.last_call = ""
			app.audio.say("scan")
	elif pos.y < 120 or (game.route.step == "roam" and pos.y < 198):
		return false
	elif camera_finger == NONE:
		gesture_origin = pos
		last_touch = pos
		camera_finger = id
		dragging = false
	return true


func _input(event):
	if not is_visible_in_tree() or app.page != "play":
		return
	var used := false
	if event is InputEventScreenTouch:
		used = _pointer(event.index, event.position, event.pressed and not event.canceled, event.canceled)
	elif event is InputEventScreenDrag:
		used = _drag(event.index, event.position)
	elif event is InputEventMouse and event.device != InputEvent.DEVICE_ID_EMULATION:
		if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
			used = _pointer(MOUSE, event.position, event.pressed)
		elif event is InputEventMouseMotion:
			used = _drag(MOUSE, event.position)
	elif event is InputEventKey and not event.echo:
		if event.keycode == KEY_SPACE:
			game.action(event.pressed)
			used = true
		elif event.keycode == KEY_E and event.pressed:
			game.ability()
			used = true
		elif event.keycode == KEY_C and event.pressed:
			game.recenter()
			used = true
	if used:
		get_viewport().set_input_as_handled()
