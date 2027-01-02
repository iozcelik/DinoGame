extends "res://game/ui.gd"

const Route = preload("res://game/route.gd")
const Atlas = preload("res://game/atlas.gd")
const Wilds = preload("res://game/wilds.gd")
const Book = preload("res://game/catalog.gd")
const NONE := -99
const MOUSE := -1
const TRAVEL := 67.0
var app
var game
var stick_center: Vector2
var jump_center: Vector2
var star_center: Vector2
var skill_center: Vector2
var skill_button: Panel
var skill_icon: Control
var skill_clock: Label
var energy: Panel
var site_text: Label
var site_notice: Button
var map_count: Label
var navigation: Button
var destination: Label
var skill_label: Label
var arrow_distance: Label
var stick_id := NONE
var action_id := NONE
var stick: Panel
var action_button: Control
var star: Control
var counter: Label
var banner: Button
var wild_title: Label
var wild_detail: Label
var quest_button: Button
var quest_title: Label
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
var trial_pin: Panel
var trail_pin: Panel
var wildlife_card: Button
var animal_name: Label
var animal_fact: Label
var last_seen := -1
var hint_panel: Panel
var hint_label: Label
var charge: Panel
var guide_countdown: Label
var patience: Panel
var calm_bar: Panel
var caption := ""
var field := preload("res://game/field_controls.gd").new()
var map_button: Button
var dance_button: Button
const INSTRUCTIONS := {
	"stepup": "Oka dokun ve yukarı uzan",
	"soar": "Yükselmek için oka basılı tut",
	"dive": "Dalmak için oka basılı tut",
	"relax": "Oku bırak",
	"look": "Simgelere tekrar bak",
	"observe": "Yakınında dur, sana alışsın",
	"gather": "Ailesi burada! Yanlarında dur",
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
	circle("pause", Vector2(71, 67), app.pause, GLASS, 76, PAPER)
	circle("sound" if app.profile.sound else "mute", Vector2(size.x - 71, 67), app.toggle_audio, GLASS, 76, PAPER)
	var width := 474.0 if route.count > 0 else 370.0
	banner = button(Vector2(137 + width / 2, 67), Vector2(width, 74), _prompt, GLASS)
	if route.step == "roam":
		banner.name = "Backpack"
	if game.endless:
		task = ["", "egg"]
		wild_title = label("", Vector2.ZERO, 25, PAPER, 0, banner)
		wild_title.position = Vector2(76, 4)
		wild_title.size = Vector2(279, 34)
		wild_detail = label("", Vector2.ZERO, 20, HONEY, 0, banner, FontBold)
		wild_detail.position = Vector2(76, 37)
		wild_detail.size = Vector2(279, 32)
	var tint: Color = Book.GEMS[route.zone] if task[1] == "gem" else HONEY
	if task[1] == "flower":
		tint = PINK
	glyph(task[1], Vector2(47, 37), 45, tint, banner)
	var task_width := FontBlack.get_string_size(task[0], HORIZONTAL_ALIGNMENT_CENTER, -1, 29).x
	var font_size := mini(29, floori(29.0 * 275.0 / maxf(1.0, task_width)))
	label(task[0], Vector2(width / 2 - 17 if route.count else width / 2 + 24, 36), font_size, PAPER, 0, banner)
	if route.count > 0:
		panel(Vector2(width - 58, 37), Vector2(95, 55), TEAL, 13, 0, banner)
		counter = label("", Vector2(width - 58, 37), 27, Color.WHITE, 0, banner)
		if route.searching():
			_clue()
		elif route.on_trail():
			_trail(task)
		elif game.trial:
			var symbol: String = ["leaf", "air", "scallop", "track", "push", "sea"][game.actor.style]
			trial_pin = _pad(Vector2.ZERO, 66, INK)
			glyph(symbol, Vector2.ONE * 33, 43, HONEY, trial_pin)
			glyph("down", Vector2(33, 79), 31, HONEY, trial_pin)
			trial_pin.hide()
		progress()
	else:
		if route.zone == Book.Island.FESTIVAL:
			dance_button = pill("Dans et", "music", Vector2(size.x / 2, 149), Vector2(224, 71), app.dance, HONEY, 28)
	map_button = button(Vector2(size.x - 308, 67), Vector2(147, 74), app.open_survey, GLASS)
	map_button.name = "FieldMap"
	glyph("map", Vector2(35, 37), 43, HONEY, map_button)
	map_count = label("0/22", Vector2(98, 37), 25, PAPER, 0, map_button)
	compass = circle("", Vector2(size.x - 171, 67), game.recenter, GLASS, 77)
	needle = glyph("compass", Vector2.ONE * 38.5, 58, PAPER, compass)
	stick_center = Vector2(156, size.y - 153)
	jump_center = size - Vector2(125, 132)
	star_center = size - Vector2(98, 281)
	skill_center = size - Vector2(278, 121)
	_pad(stick_center, 206, Color("0e211f88"))
	for i in 4:
		var dir := Vector2.from_angle(i * PI / 2)
		var mark = glyph("play", stick_center + dir * 77, 19, Color(1, 1, 1, 0.81))
		mark.rotation = i * PI / 2
	stick = _pad(stick_center, 93, Color("e1e5d5d4"))
	panel(Vector2(46.5, 46.5), Vector2.ONE * 57, Color("52746d"), 29, 0, stick)
	action_button = _pad(jump_center, 128, Color("244c45e8"))
	glyph("down" if route.habitat == Book.Habitat.SEA else "up", Vector2.ONE * 64, 65, PAPER, action_button)
	star = _pad(star_center, 85, GLASS)
	glyph("star", Vector2.ONE * 42.5, 47, HONEY, star)
	var info: Dictionary = Book.FRIENDS[game.actor.kind]
	skill_button = _pad(skill_center, 118, Color("eabe70f8"))
	skill_icon = glyph(info.icon, Vector2.ONE * 59., 73, INK, skill_button)
	skill_clock = label("", skill_center, 39, PAPER, 2)
	var plate := panel(skill_center + Vector2(0, 81), Vector2(173, 42), GLASS, 16)
	skill_label = label(info.skill, Vector2(86.5, 20), fit_size(info.skill, 159, 22), PAPER, 0, plate)
	energy = panel(skill_center + Vector2(-69, 102), Vector2(1, 6), HONEY, 3)
	energy.position.x = skill_center.x - 69
	arrow = _pad(size / 2, 68, HONEY)
	glyph("next", Vector2.ONE * 34, 43, INK, arrow)
	arrow.hide()
	arrow_distance = label("", Vector2(34, 85), 21, PAPER, 5, arrow)
	charge = panel(star_center + Vector2(0, 51), Vector2(82, 7), HONEY, 4)
	charge.hide()
	guide_countdown = label("", star_center, 34, Color.WHITE, 5)
	guide_countdown.hide()
	var heading: String = Book.NAMES[route.zone]
	if route.on_trail():
		heading = Wilds.THEMES[route.zone][Wilds.CHAPTERS.find(route.step)]
	tip = label(heading, Vector2(size.x * .5, size.y - 83), 43, PAPER, 4, self, Display)
	tip.visible = not game.endless and (route.phase == 0 or route.on_trail()) and route.found.is_empty()
	hint_panel = panel(Vector2(size.x * 0.5, size.y - 55), Vector2(533, 54), Color("112f34df"), 27, 0)
	hint_label = label("", Vector2.ZERO, 25, Color.WHITE, 0, hint_panel)
	hint_label.size = hint_panel.size
	hint_label.position = Vector2.ZERO
	hint_panel.hide()
	patience = panel(Vector2(size.x * 0.5, size.y - 97), Vector2(282, 15), Color("123845dd"), 8)
	calm_bar = panel(Vector2(4, 7.5), Vector2(1, 9), MINT, 5, 0, patience)
	calm_bar.position.x = 4
	patience.hide()
	navigation = button(Vector2(size.x * .5, 155), Vector2(460, 63), _stop_tracking, GLASS)
	destination = label("", Vector2(205, 31), 24, PAPER, 0, navigation)
	glyph("close", Vector2(420, 31), 31, HONEY, navigation)
	navigation.hide()
	site_notice = button(Vector2(size.x * .5, 157), Vector2(557, 74), app.open_survey, GLASS)
	glyph("pin", Vector2(45, 37), 43, HONEY, site_notice)
	site_text = label("", Vector2(285, 37), 25, PAPER, 0, site_notice)
	site_notice.hide()
	wildlife_card = button(Vector2(size.x * .5, 166), Vector2(664, 100), _hear_fact, GLASS)
	wildlife_card.name = "Wildlife"
	glyph("sound", Vector2(46, 50), 42, HONEY, wildlife_card)
	animal_name = label("", Vector2.ZERO, 26, HONEY, 0, wildlife_card)
	animal_name.size = Vector2(551, 36)
	animal_name.position = Vector2(74, 7)
	animal_fact = paragraph("", Vector2(350, 67), Vector2(558, 55), 20, wildlife_card)
	animal_fact.add_theme_color_override("font_color", PAPER)
	wildlife_card.hide()
	if game.endless:
		quest_button = button(Vector2(size.x * .5, 154), Vector2(365, 65), app.open_quest, GLASS)
		quest_button.name = "Adventure"
		glyph("track", Vector2(42, 32), 38, HONEY, quest_button)
		quest_title = label("", Vector2.ZERO, 24, PAPER, 0, quest_button)
		quest_title.position = Vector2(68, 2)
		quest_title.size = Vector2(279, 61)
		quest_button.hide()
	add_child(field)
	field.display(self)
	_process(0.0)


func _hear_fact():
	game.journey.identify(game, last_seen)


func _trail(task: Array):
	var frame := panel(Vector2(763, 67), Vector2(262, 74), GLASS, 19, 3)
	var chapter: int = Wilds.CHAPTERS.find(game.route.step)
	panel(Vector2(131, 37), Vector2(169, 5), Color("829485"), 3, 0, frame)
	for i in 3:
		var current := i == chapter
		var base := panel(
			Vector2(48 + i * 83, 37),
			Vector2.ONE * 56,
			HONEY if current else (JADE if i < chapter else TEAL),
			28,
			0,
			frame
		)
		var key: String = ["track", "binoculars", "family"][i]
		glyph("check" if i < chapter else key, Vector2.ONE * 28, 38, INK if i <= chapter else PAPER, base)
	trail_pin = _pad(Vector2.ZERO, 70, GLASS)
	glyph(task[1], Vector2.ONE * 35, 43, HONEY, trail_pin)
	glyph("down", Vector2(35, 84), 31, HONEY, trail_pin)
	trail_pin.hide()


func _project_trail():
	trail_pin.hide()
	marks.clear()
	var id: int = game.hint
	if id < 0 or not game.goals.has(id) or game.tracking() or game.trust > 0.:
		return
	var distance: float = game.at.distance_to(game.goal_at(id))
	if distance > 26.:
		return
	var point: Vector3 = game.goal_center(id)
	if game.camera.is_position_behind(point):
		return
	var anchor: Vector2 = game.camera.unproject_position(point)
	var top := _top_limit()
	var pos := anchor - Vector2(0, 78)
	if pos.y < top and anchor.y > 59:
		pos.y = top
	if field.covers(pos, 44.) or not Rect2(Vector2(75, top), size - Vector2(150, top + 98)).has_point(pos):
		return
	for center in [jump_center, star_center, skill_center, stick_center]:
		if pos.distance_to(center) < (167. if center == stick_center else 124.):
			return
	trail_pin.position = pos - trail_pin.size * .5
	trail_pin.show()
	marks[id] = trail_pin


func _top_limit() -> float:
	if wildlife_card.visible:
		return 263.
	if quest_button and quest_button.visible:
		return 239.
	if (
		navigation.visible
		or site_notice.visible
		or (game.route.step == "roam" and game.route.zone == Book.Island.FESTIVAL)
	):
		return 239.
	return 149.


func _clue():
	var route = game.route
	var frame := panel(Vector2(763, 67), Vector2(262, 74), GLASS, 19, 3)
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


func _project_trial():
	# A path hint can indicate the direction of a scent. The paw prints
	# themselves become visible and tappable only when the rex sniffs.
	trial_pin.hide()
	marks.clear()
	var id: int = game.hint
	if id < 0 or not game.goals.has(id) or game.tracking():
		return
	if game.actor.style == Book.Friend.BONCUK and game.skill.remaining <= 0.:
		return
	if not game.show_path() or game.at.distance_to(game.goal_at(id)) > 22.:
		return
	var target: Vector3 = game.goal_center(id)
	if game.camera.is_position_behind(target):
		return
	var projected: Vector2 = game.camera.unproject_position(target)
	var pos := projected - Vector2(0, 71)
	var top := _top_limit()
	if pos.y < top and projected.y > top - 68.:
		pos.y = top
	if field.covers(pos, 44.) or not Rect2(Vector2(79, top), size - Vector2(158, top + 127)).has_point(pos):
		return
	for center in [jump_center, star_center, skill_center, stick_center]:
		if pos.distance_to(center) < (168. if center == stick_center else 122.):
			return
	trial_pin.position = pos - trial_pin.size * .5
	trial_pin.show()
	marks[id] = trial_pin


func _project_marks():
	if is_instance_valid(trail_pin):
		_project_trail()
		return
	if is_instance_valid(trial_pin):
		_project_trial()
		return
	var width := 16.71 if game.route.expert else 24.5
	if game.skill.active(Book.Friend.KANAT):
		width = 104.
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
			field.covers(pos, 32.)
			or pos.distance_to(stick_center) < 142
			or pos.distance_to(star_center) < 82
			or pos.distance_to(skill_center) < 88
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
	if game.trial and text.is_empty() and game.skill.remaining <= 0.:
		text = ("Yeteneğin yenileniyor" if game.skill.recharge > 0. else game.skill.info.skill + " düğmesine dokun")
	if game.route.on_trail() and game.hint >= 0 and text.is_empty():
		var d: float = game.at.distance_to(game.goal_at(game.hint))
		if game.route.meeting(game.hint) and d < 29.:
			text = ("Dürbüne yaklaş ve dur" if game.route.step == "watch" else "Ailesinin yanında dur")
		elif game.idle > 3. and d > 26.:
			text = "Yola çıkmak için sarı oka dokun"
		elif game.route.elevated(game.hint) and d < 10.:
			text = ["Yükselmek için oka dokun", "Yükselmek için oka basılı tut", "Dalmak için oka basılı tut"][
				game.route.habitat
			]
	patience.visible = game.cue in ["observe", "gather"]
	if patience.visible:
		calm_bar.size.x = maxf(1, 274 * game.trust)
	if game.push_feedback > 0.:
		text = "Kütük yolundan çekildi!"
	elif text.is_empty() and game.skill.remaining > 0.:
		text = game.skill.info.skill + " etkin"
	elif text.is_empty() and not game.route.guided and game.route.step != "roam":
		if game.scan > 0:
			text = "İzleri takip et"
		elif (
			game.hint >= 0
			and game.idle > 4.
			and not game.route.expert
			and game.at.distance_to(game.goal_at(game.hint)) > 32.
		):
			text = "Yaklaşmak için sarı oka dokun"
		elif game.idle > 7.0 and game.cooldown <= 0.0:
			text = "İpucu için yıldıza dokun"
		elif game.tutorial and timer > 2.9 and timer < 7.0:
			text = "Aynı simgeyi bul"
		elif game.route.phase == 0 and timer > 7.0 and timer < 11.0 and absf(game.route.yaw) < 0.01:
			text = "Etrafa bakmak için ekranı kaydır"
	if game.endless and text.is_empty():
		text = game.instruction()
	var status: String = game.care.cue(game.actor.kind)
	if game.kit and status.is_empty():
		status = game.kit.trip.cue()
	if not status.is_empty():
		text = status
	elif game.practice.time >= 0. and not game.practice.greeter:
		text = game.skill.info.attack
	elif (
		text.is_empty()
		and game.route.step == "roam"
		and not (game.kit and game.kit.trip.active())
		and game.practice.hits == 0
		and timer > 3.1
		and timer < 9.
		and game.practice.closest(game)
	):
		text = "Hedefi kırmak için Saldır tuşuna bas"
		if (
			not game.practice.taught
			and not app.audio.voice.playing
			and not wildlife_card.visible
			and not navigation.visible
			and timer > 4.
		):
			game.practice.taught = app.audio.suggest("targets")
	hint_panel.visible = not text.is_empty()
	if text != caption:
		caption = text
		hint_label.text = text
		var width := FontBlack.get_string_size(text, HORIZONTAL_ALIGNMENT_CENTER, -1, 25).x
		var w := minf(size.x - 790., width + 54.)
		hint_label.add_theme_font_size_override("font_size", mini(25, floori(25. * (w - 30.) / maxf(1., width))))
		hint_panel.size.x = w
		hint_panel.position.x = (size.x - w) / 2
		hint_label.size.x = w
	if hint_panel.visible:
		tip.hide()
	if game.cue in ["stepup", "soar", "dive", "trail"] and not app.profile.reduced_motion:
		action_button.scale *= 1.07 + 0.055 * sin(timer * 7)


func _pad(at: Vector2, d: int, color: Color) -> Panel:
	var item := panel(at, Vector2.ONE * d, color, d / 2)
	item.add_theme_stylebox_override("panel", box(color, d / 2, Color("f7eedcc2"), 3, Color("0b241d47"), 4))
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
	if game.route.step == "roam":
		app.open_pack()
		return
	if not game.cue.is_empty():
		app.audio.say(game.cue)
	elif game.route.on_trail():
		app.audio.say(game.route.task_voice())
	elif game.observing():
		app.audio.say("meet")
	elif game.route.searching():
		app.audio.say(game.route.task_voice(), 0.0, "seek")
	else:
		app.audio.say(game.route.task_voice())
	if game.route.guided and game.hint >= 0:
		game.idle = 6.0


func _stop_tracking():
	game.cancel_track()
	game.journey.looking = false
	game.walking = false


func _badges():
	var state = game.skill
	if game.endless:
		var life = game.life
		map_count.text = "%d/6" % life.count()
		var name_text: String = life.nickname + "  ·  " + life.STAGES[life.stage]
		var detail_text: String = game.place(game.location) + "  ·  " + life.distance(life.meters)
		if wild_title.text != name_text:
			wild_title.text = name_text
			wild_title.add_theme_font_size_override("font_size", fit_size(name_text, 271, 25))
		if wild_detail.text != detail_text:
			wild_detail.text = detail_text
			wild_detail.add_theme_font_size_override("font_size", fit_size(detail_text, 268, 20, FontBold))
	else:
		map_count.text = "%d/%d" % [app.profile.visited(game.route.zone), Atlas.TOTAL]
	skill_clock.visible = state.recharge > 0. and state.remaining <= 0.
	skill_button.modulate = Color("697772") if skill_clock.visible else Color.WHITE
	skill_icon.visible = not skill_clock.visible
	energy.visible = state.recharge > 0. or state.remaining > 0.
	if energy.visible:
		var ratio: float = (
			state.remaining / (state.info.duration + state.extended)
			if state.remaining > 0.
			else (1. - state.recharge / state.info.recovery)
		)
		energy.size.x = maxf(1., 138. * ratio)
		skill_clock.text = str(ceili(state.recharge))
		skill_clock.position = skill_center - skill_clock.size * .5
	skill_button.scale = Vector2.ONE * (.926 if state.remaining > 0. else 1.)
	var sight: int = game.journey.sighting
	wildlife_card.visible = sight >= 0 and game.journey.notice > 0.
	var busy: bool = game.kit != null and game.kit.trip.active()
	map_button.visible = not busy
	if busy:
		wildlife_card.hide()
	if wildlife_card.visible and sight != last_seen:
		last_seen = sight
		animal_name.text = Wilds.NAMES[sight]
		if game.endless and not game.journey.behavior.is_empty():
			animal_name.text += "   ·   " + game.journey.behavior
		animal_fact.text = Wilds.DETAILS[sight]
	site_notice.visible = game.site_time > 0. and not wildlife_card.visible and not busy
	if site_notice.visible:
		site_text.text = ("Yeni damga  ·  " if game.endless else "Yeni keşif  ·  ") + game.site(game.site_id)[2]
		site_text.size = Vector2(457, 68)
		site_text.position = Vector2(67, 2)
	navigation.visible = game.tracking() and not site_notice.visible and not wildlife_card.visible and not busy
	if quest_button:
		var route = game.trek
		var offered: bool = game.life.count() > 0 or route.has_route()
		quest_button.visible = offered and not navigation.visible and not wildlife_card.visible and not site_notice.visible
		if quest_button.visible:
			quest_title.text = route.title() if not route.active() else route.goal_text()
	if dance_button:
		dance_button.visible = (
			not busy and not navigation.visible and not wildlife_card.visible and not site_notice.visible
		)
	if navigation.visible:
		var where: String = game.site(game.tracked)[2] if game.tracked >= 0 else "Başlangıç"
		destination.text = "%s  ·  %d m" % [where, roundi(game.at.distance_to(game.tracking_point))]
		destination.size = Vector2(385, 60)
		destination.position = Vector2(10, 1)


func _process(dt):
	timer += dt
	_badges()
	field.update(wildlife_card.visible)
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
	# Give an approximate bearing on long journeys. Close up, the child
	# still looks for the sign or uses the animal's ability.
	var distant := false
	if game.hint >= 0 and (not game.route.expert or game.trial or game.route.on_trail()):
		distant = game.route.on_trail() or game.at.distance_to(game.goal_at(game.hint)) > 32.
	if is_instance_valid(trail_pin) and (trail_pin.visible or game.trust > 0.):
		return
	if is_instance_valid(trial_pin) and trial_pin.visible:
		return
	if (game.hint < 0 or not (game.show_path() or distant)) and not game.tracking():
		return
	var stage: Vector2
	var point: Vector2
	if game.tracking():
		point = game.tracking_point
		stage = game.camera.unproject_position(game.marker.position)
		if game.camera.is_position_behind(game.marker.position):
			stage = size * .5 + (point - game.at).rotated(game.route.yaw).normalized() * 4096.
	else:
		stage = game.goal_on_screen(game.hint)
		point = game.goal_at(game.hint)
	var distance: float = game.at.distance_to(point)
	arrow_distance.text = "%d m" % roundi(distance)
	arrow_distance.visible = (distance > 8. and (game.show_path() or game.tracking() or game.route.on_trail()))
	arrow_distance.size = Vector2(121, 28)
	arrow_distance.position = Vector2(-26.5, 68.)
	var top := _top_limit()
	var safe := Rect2(Vector2(85, top), size - Vector2(170, top + 136.))

	var covered := (
		field.covers(stage, 45.)
		or stage.distance_to(stick_center) < 178
		or stage.distance_to(star_center) < 114
		or stage.distance_to(skill_center) < 117
		or stage.distance_to(jump_center) < 130
	)
	if (
		not safe.has_point(stage)
		or covered
		or distance > 22.
		or (game.endless and game.tracking() and distance >= 6.)
		or ((game.trial or game.route.on_trail()) and distance > 4. and not game.tracking())
	):
		var direction: Vector2 = (stage - safe.get_center()).normalized()
		if distance > 22. or (game.endless and game.tracking()):
			direction = (point - game.at).rotated(game.route.yaw).normalized()
		var rad := (safe.size / 2) / (direction.abs() + Vector2.ONE * 0.0001)
		var pos := safe.get_center() + direction * minf(rad.x, rad.y)
		if pos.y > size.y - 399 and pos.x > size.x - 387:
			pos.y = size.y - 399
		if pos.x < 435 and pos.y > size.y - 311:
			pos.y = size.y - 311
		if pos.x < 202 and field.covers(pos, 42.):
			pos.x = 202.
		arrow.position = pos - arrow.size / 2
		arrow.get_child(0).rotation = direction.angle()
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
	elif field.press(pos):
		return true
	elif pos.distance_to(jump_center) < 80 or field.jump_tag.get_global_rect().has_point(pos):
		if action_id == NONE:
			action_id = id
			game.action(true)
	elif pos.distance_to(star_center) < 54:
		game.scan_path()
	elif pos.distance_to(skill_center) < 71 or skill_label.get_global_rect().has_point(pos):
		game.ability()
	elif (
		arrow.visible and pos.distance_to(arrow.position + arrow.size / 2) < 53 and (game.hint >= 0 or game.tracking())
	):
		if game.tracking():
			game.walk_to_site()
		elif game.route.guided or game.trial or game.route.on_trail:
			game.tap_goal(game.hint)
		else:
			game.last_call = ""
			app.audio.say("scan")
	elif (
		pos.y < 120
		or (game.route.step == "roam" and pos.y < 198)
		or (navigation.visible and navigation.get_global_rect().has_point(pos))
		or (site_notice.visible and site_notice.get_global_rect().has_point(pos))
		or (wildlife_card.visible and wildlife_card.get_global_rect().has_point(pos))
		or (field.invite.visible and field.invite.get_global_rect().has_point(pos))
	):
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
		elif event.keycode == KEY_F and event.pressed:
			game.practice.strike(game)
			used = true
		elif event.keycode == KEY_SHIFT and event.pressed:
			game.toggle_run()
			used = true
		elif event.keycode in [KEY_1, KEY_2, KEY_3] and event.pressed:
			game.take_break(event.keycode - KEY_1)
			used = true
		elif event.keycode == KEY_M and event.pressed:
			app.open_survey()
			used = true
		elif event.keycode == KEY_Q and event.pressed:
			game.scan_path()
			used = true
		elif event.keycode == KEY_C and event.pressed:
			game.recenter()
			used = true
	if used:
		get_viewport().set_input_as_handled()
