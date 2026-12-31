extends "res://game/ui.gd"

const Duel = preload("res://game/duel.gd")
const Wilds = preload("res://game/wilds.gd")
const STRIKE := Color("f2a358")
const GUARD := Color("81d6dd")
const EMPTY := Color("526859")

var app
var game
var rivals: Label
var stars := []
var lobby: Control
var choices: Control
var result: Control
var outcome: Label
var prompt: Label
var sign_attack: Control
var sign_guard: Control
var rail: Panel
var bar: Panel
var attack: Button
var defend: Button
var pause: Button


func display(controller):
	app = controller
	game = app.match_game
	size = get_viewport_rect().size
	circle("close", Vector2(69, 68), app.leave_duel, GLASS, 78, PAPER).name = "Exit"
	pause = circle("pause", Vector2(size.x - 69, 68), app.pause, GLASS, 78, PAPER)
	for i in 2:
		var center := Vector2(303 if i == 0 else size.x - 303, 74)
		var card := panel(center, Vector2(350, 100), GLASS, 26, 3)
		var nameplate := label("", Vector2.ZERO, 26, PAPER, 0, card)
		nameplate.size = Vector2(346, 45)
		nameplate.position = Vector2(2, 2)
		if i == 0:
			nameplate.text = "Sen  ·  " + Wilds.NAMES[game.actors[0].kind]
			nameplate.add_theme_color_override("font_color", HONEY)
		else:
			rivals = nameplate
		var row := []
		for j in 3:
			row.append(glyph("star", Vector2(117 + j * 58, 71), 43, Color.WHITE, card))
		stars.append(row)
	var center := Vector2(size.x * .5, 72)
	var heading := panel(center, Vector2(285, 84), GLASS, 23)
	label("Yıldız Düellosu", Vector2(142, 26), 31, HONEY, 0, heading, Display)
	label(app.profile.LEVELS[game.world.route.level], Vector2(142, 61), 21, PAPER, 0, heading)
	var bottom := Vector2(size.x * .5, size.y - 89)
	lobby = _group()
	choices = _group()
	result = _group()
	var hint := panel(bottom - Vector2(0, 82), Vector2(590, 56), GLASS, 24, 0, lobby)
	label("İşarete bak, aynı tuşa bas. Üç yıldız topla!", Vector2(295, 28), 24, PAPER, 0, hint)
	var offset := 156. if game.rivals.size() > 1 else 0.
	if offset > 0.:
		pill("Rakip değiştir", "duel", bottom - Vector2(offset, 0), Vector2(288, 85), game.change, MINT, 26, lobby).name = "Change"
	pill("Başla", "play", bottom + Vector2(offset, 0), Vector2(288, 85), game.begin, HONEY, 32, lobby).name = "Begin"
	attack = pill(
		"Saldır",
		"attack",
		Vector2(size.x - 214, bottom.y),
		Vector2(310, 108),
		game.answer.bind(Duel.ATTACK),
		STRIKE,
		37,
		choices
	)
	defend = pill(
		"Koru", "shield", Vector2(214, bottom.y), Vector2(310, 108), game.answer.bind(Duel.GUARD), GUARD, 37, choices
	)
	for b in [attack, defend]:
		b.action_mode = BaseButton.ACTION_MODE_BUTTON_PRESS
	var sign := panel(bottom, Vector2(442, 119), GLASS, 32, 0, choices)
	prompt = label("", Vector2.ZERO, 34, PAPER, 0, sign)
	prompt.size = Vector2(424, 77)
	sign_attack = glyph("attack", Vector2(103, 43), 57, STRIKE, sign)
	sign_guard = glyph("shield", Vector2(103, 43), 57, GUARD, sign)
	rail = panel(Vector2(221, 91), Vector2(354, 15), Color("4c6661"), 8, 0, sign)
	bar = panel(Vector2(0, 7.5), Vector2(1, 15), HONEY, 8, 0, rail)
	bar.position.x = 0.
	var finish := panel(bottom - Vector2(0, 86), Vector2(534, 69), GLASS, 25, 0, result)
	outcome = label("", Vector2.ZERO, 32, HONEY, 0, finish)
	outcome.position = Vector2.ZERO
	outcome.size = finish.size
	pill("Keşfe dön", "map", bottom - Vector2(150, 0), Vector2(272, 82), app.leave_duel, MINT, 28, result).name = "Return"
	pill("Tekrar oyna", "play", bottom + Vector2(150, 0), Vector2(281, 82), game.begin, HONEY, 27, result).name = "Replay"
	_process(0.)


func _group() -> Control:
	var group := Control.new()
	group.mouse_filter = MOUSE_FILTER_IGNORE
	put(group, size * .5, size)
	return group


func _process(_dt):
	if app.page != "duel":
		return
	rivals.text = Wilds.NAMES[game.actors[1].kind]
	for i in 2:
		for j in 3:
			stars[i][j].modulate = HONEY if j < game.score[i] else EMPTY
	lobby.visible = game.phase == Duel.Phase.READY
	result.visible = game.phase == Duel.Phase.FINISHED
	choices.visible = not lobby.visible and not result.visible
	if result.visible:
		outcome.text = "Üç yıldız senin!" if game.score[0] == Duel.GOAL else "İyi oyundu! Bir tur daha?"
	if not choices.visible:
		return
	var signal_on: bool = game.phase == Duel.Phase.SIGNAL
	var striking: bool = game.cue == Duel.ATTACK
	sign_attack.visible = signal_on and striking
	sign_guard.visible = signal_on and not striking
	var color := STRIKE if striking else GUARD
	prompt.add_theme_color_override("font_color", color if signal_on else PAPER)
	prompt.position = Vector2(41, 4) if signal_on else Vector2(9, 4)
	attack.modulate = Color.WHITE if signal_on else Color("c9bfab")
	defend.modulate = Color.WHITE if signal_on else Color("b0bdbd")
	bar.get_theme_stylebox("panel").bg_color = color if signal_on else MINT
	var fraction: float = clampf(game.timer / maxf(.001, game.duration), 0., 1.)
	bar.size.x = maxf(1., 354. * (1. - fraction if signal_on else fraction))
	match game.phase:
		Duel.Phase.PREPARE:
			prompt.text = "Hazır ol…"
		Duel.Phase.SIGNAL:
			prompt.text = "Saldır!" if striking else "Koru!"
		Duel.Phase.EXCHANGE:
			prompt.text = ("Tam isabet!" if striking else "Korudun!") if game.success else "Yıldız rakibin"


func _unhandled_key_input(event):
	if not event is InputEventKey or event.echo or not event.pressed:
		return
	match event.keycode:
		KEY_ENTER:
			game.begin()
		KEY_F:
			game.answer(Duel.ATTACK)
		KEY_SPACE:
			game.answer(Duel.GUARD)
		_:
			return
	get_viewport().set_input_as_handled()
