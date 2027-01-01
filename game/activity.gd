extends "res://game/ui.gd"

const Props = preload("res://game/props.gd")
const Board = preload("res://game/board.gd")
const SYMBOLS := ["flower", "land", "star", "sea", "music"]
var app
var key := ""
var guided := true
var choices := []
var answers := []
var index := 0
var buttons := []
var slots := []
var feedback: Label
var prompt: Control
var locked := false
var tries := 0
var shape_order := [0, 1, 2, 3, 4]
var board
var clues := []
var level: int


func display(controller):
	app = controller
	size = get_viewport_rect().size
	guided = app.world.route.guided
	level = app.world.route.level
	if app.page == "dance":
		_band()
		return
	key = app.world.route.step
	dim()
	circle("pause", Vector2(71, 67), app.pause)
	if key == "fossils" or key == "river":
		board = Board.new()
		add_child(board)
		board.display(self)
		return
	panel(size / 2, Vector2(968, 579), PAPER, 55, 12)
	var caption: String = {"rainbow": "Renk eşini bul", "listen": "Mantarların şarkısı", "pearl": "Kaç inci var?"}[key]
	if not guided and key == "rainbow":
		caption = "Sırada ne var?"
	if not guided and key == "pearl":
		caption = "İnci hesabı"
	label(caption, size / 2 - Vector2(0, 220), 51, TEAL)
	shape_order.shuffle()
	match key:
		"rainbow":
			if guided:
				answers = shape_order.slice(0, 3)
				choices = answers.duplicate()
				choices.shuffle()
			else:
				_patterns()
		"pearl":
			if guided:
				answers = [3, 5]
				answers.shuffle()
			else:
				_arithmetic()
			choices = [0, 0, 0]
		"listen":
			choices = range(3 + level)
			for i in [3, 5, 7][level]:
				var n := randi_range(0, choices.size() - 1)
				if i > 0 and n == answers[-1]:
					n = (n + 1) % choices.size()
				answers.append(n)
			circle("sound", size / 2 + Vector2(374, -199), replay, Color("b1e7fa"), 74)
	var state: Dictionary = app.world.route.puzzle
	if (
		state.get("key") == key
		and state.get("answers") is Array
		and state.get("choices") is Array
		and state.get("clues") is Array
		and state.clues.size() == clues.size()
	):
		answers = state.answers.duplicate()
		choices = state.choices.duplicate()
		clues = state.clues.duplicate(true)
		index = clampi(state.get("index", 0), 0, answers.size())
	else:
		_save_puzzle()
	for i in answers.size():
		var color := TEAL if i < index else Color("c4dae0")
		slots.append(
			panel(size / 2 + Vector2((i - (answers.size() - 1) * 0.5) * 46, -158), Vector2.ONE * 26, color, 13)
		)
	feedback = label("", size / 2, 30, TEAL)
	feedback.size = Vector2(828, 52)
	feedback.position = size / 2 + Vector2(-414, 187)
	if index == answers.size():
		_finish()
		return
	_question()
	if key == "listen":
		_demo(_after_voice("listen", .54, .16))


func _save_puzzle():
	app.world.route.puzzle = {
		"key": key,
		"answers": answers.duplicate(),
		"choices": choices.duplicate(),
		"index": index,
		"clues": clues.duplicate(true)
	}
	app.world.route.save()


func _patterns():
	# At least two instances of every repeating unit are visible.
	var cycles := [[0, 1], [0, 0, 1], [0, 1, 2]]
	if level == 2:
		cycles = [[0, 1, 0, 2], [0, 1, 2, 1], [0, 1, 1, 2], [0, 1, 2, 3]]
	for pattern in cycles:
		shape_order.shuffle()
		var seq := []
		var length: int = 2 * pattern.size() + randi_range(0, 1)
		for i in length + 1:
			seq.append(shape_order[pattern[i % pattern.size()]])
		answers.append(seq.pop_back())
		clues.append(seq)
	choices = range(5 if level == 2 else 4)


func _arithmetic():
	for i in [0, 3, 4][level]:
		var x := randi_range(4, 6) if level == 1 else randi_range(6, 9)
		var take_away: bool = i % 2 == 1
		var y := randi_range(2, x - 1) if take_away else randi_range(1, 4 if level == 1 else 8)
		clues.append([x, y, take_away])
		answers.append(x - y if take_away else x + y)


func _pattern_row():
	var row: Array = clues[index]
	for i in row.size() + 1:
		var at := Vector2((i - row.size() / 2.0) * 83, -61)
		if i == row.size():
			panel(at, Vector2.ONE * 71, Color("deeddd"), 21, 3, prompt)
			label("?", at, 44, TEAL, 0, prompt)
		else:
			var id: int = row[i]
			panel(at, Vector2.ONE * 71, Props.PETALS[id], 21, 3, prompt)
			glyph(SYMBOLS[id], at, 43, INK, prompt)
	choices = range(5)
	if level == 1:
		for i in 5:
			if i not in row:
				choices.erase(i)
				break
	choices.shuffle()
	feedback.text = "Diziyi tamamlayan şekle dokun."


func _math_row():
	var terms: Array = clues[index]
	for side in 2:
		var n: int = terms[side]
		var cx := -209 if side == 0 else 209
		panel(Vector2(cx, -60), Vector2(312, 128), Color("d4ecea"), 37, 2, prompt)
		for i in n:
			var row := i / 5
			var nr := mini(n - 5 * row, 5)
			var at := Vector2(cx + (i % 5 - (nr - 1) * 0.5) * 54, -60 + (row - 0.5) * 51 if n > 5 else -60)
			panel(at, Vector2.ONE * 45, Color("6faebd"), 23, 0, prompt)
			panel(at - Vector2(1, 3), Vector2.ONE * 39, Color("ebffff"), 20, 0, prompt)
			panel(at - Vector2(6, 9), Vector2.ONE * 13, Color.WHITE, 7, 0, prompt)
	label("−" if terms[2] else "+", Vector2(0, -63), 66, TEAL, 0, prompt)
	var total: int = answers[index]
	choices = [total - 1, total, total + 1]
	if level == 2:
		choices.append(total + (2 if total < 3 else -2))
	choices.shuffle()
	feedback.text = "Sağdaki kadar inci çıkar." if terms[2] else "İki grupta toplam kaç inci var?"


func _finish():
	locked = true
	feedback.text = "Başardın!"
	var tween := create_tween()
	tween.tween_interval(0.63)
	tween.tween_callback(app.world.next_task)


func _question():
	if is_instance_valid(prompt):
		prompt.hide()
		prompt.queue_free()
	prompt = put(Control.new(), size / 2, Vector2.ZERO)
	for node in buttons:
		node.hide()
		node.queue_free()
	buttons.clear()
	if key == "rainbow" and not guided:
		_pattern_row()
	elif key == "pearl" and not guided:
		_math_row()
	else:
		_basic_clue()
	_draw_choices()


func _basic_clue():
	match key:
		"rainbow":
			var color_id: int = answers[index]
			panel(Vector2(0, -61), Vector2.ONE * 123, Props.PETALS[color_id], 35, 5, prompt)
			glyph(SYMBOLS[color_id], Vector2(0, -61), 72, INK, prompt)
			feedback.text = "Aynı renge ve şekle dokun."
		"pearl":
			var total: int = answers[index]
			choices = [total - 1, total, total + 1]
			choices.shuffle()
			for i in total:
				var row := i / 5
				var n := mini(5, total - row * 5)
				var at := Vector2((i % 5 - (n - 1) * 0.5) * 91, -64 + (row - 0.5) * 65 if total > 5 else -64)
				panel(at, Vector2.ONE * 61, Color("85cbf4"), 31, 4, prompt)
				panel(at - Vector2(2, 4), Vector2.ONE * 50, Color("d4f8ff"), 25, 0, prompt)
				panel(at - Vector2(10, 13), Vector2.ONE * 16, Color.WHITE, 8, 0, prompt)
			feedback.text = "İncileri say ve sayıya dokun."
		"listen":
			glyph("music", Vector2(0, -66), 92, TEAL, prompt)


func _draw_choices():
	for i in choices.size():
		var pos := size / 2 + Vector2((i - (choices.size() - 1) * 0.5) * 179, 97)
		var id: int = choices[i]
		var tint: Color = Props.PETALS[i if key == "pearl" else id]
		var b := button(pos, Vector2.ONE * 148, pick.bind(i), tint)
		if key == "rainbow":
			glyph(SYMBOLS[id], Vector2.ONE * 74, 78, INK, b)
		elif key == "pearl":
			label(str(id), Vector2.ONE * 74, 66, INK, 0, b)
		else:
			panel(Vector2(74, 95), Vector2(34, 49), Color("ffefce"), 15, 0, b)
			panel(Vector2(74, 66), Vector2(99, 56), tint.darkened(0.31), 28, 0, b)
			for delta in [Vector2(-20, 6), Vector2(1, -9), Vector2(20, 5)]:
				panel(Vector2(74, 66) + delta, Vector2.ONE * 14, PAPER, 7, 0, b)
		buttons.append(b)


func replay():
	if not locked:
		_demo(0.31)


# Let the last word finish before the first sound in the listening puzzle.
func _after_voice(clip: String, silent: float, delay := .0) -> float:
	if not app.profile.sound or not app.profile.narration:
		return silent
	var stream: AudioStream = load("res://art/voice/%s.ogg" % clip)
	return delay + stream.get_length() + .24


func _demo(wait: float):
	locked = true
	feedback.text = "Önce izle ve dinle…"
	for b in buttons:
		b.modulate = Color("bdb5a4")
	var sequence := create_tween()
	sequence.tween_interval(wait)
	for slot in range(index, answers.size()):
		var item: Button = buttons[answers[slot]]
		sequence.tween_callback(_flash.bind(item, slot))
		sequence.tween_interval([0.615, 0.53, 0.42][level])
		sequence.tween_callback(_unflash.bind(item))
		sequence.tween_interval([0.253, 0.224, 0.178][level])
	sequence.tween_callback(_your_turn)


func _flash(item: Button, slot: int):
	app.audio.note(answers[slot] * 2)
	item.modulate = Color.WHITE
	if not app.profile.reduced_motion:
		item.scale = Vector2.ONE * 1.13
	feedback.text = "%d / %d" % [slot + 1, answers.size()]
	slots[slot].get_theme_stylebox("panel").bg_color = Props.PETALS[answers[slot]]


func _unflash(item: Button):
	item.scale = Vector2.ONE
	item.modulate = Color("bdb5a4")


func _your_turn():
	for b in buttons:
		b.modulate = Color.WHITE
	if not guided:
		for i in range(index, answers.size()):
			slots[i].get_theme_stylebox("panel").bg_color = Color("c4dae0")
	feedback.text = "Sıra sende! Aynı sırayla dokun."
	app.audio.say("ready")
	locked = false


func pick(i: int):
	if locked or i < 0 or i >= buttons.size() or index >= answers.size():
		return
	if key == "listen":
		app.audio.note(i * 2)
	if choices[i] != answers[index]:
		tries += 1
		app.audio.say("again")
		feedback.text = "Birlikte tekrar deneyelim."
		if key == "listen":
			_demo(_after_voice("again", .39))
		elif guided or tries >= 2 + level:
			var hint: Button = buttons[choices.find(answers[index])]
			for node in buttons:
				if node != hint:
					node.modulate = Color("afa99a")
			if not app.profile.reduced_motion:
				animate_in(hint)
		return
	if key != "listen":
		app.audio.note(index + 2)
	app.audio.stop_voice()
	tries = 0
	slots[index].get_theme_stylebox("panel").bg_color = TEAL
	index += 1
	_save_puzzle()
	if index == answers.size():
		_finish()
	elif key != "listen":
		_question()


func _band():
	mouse_filter = MOUSE_FILTER_IGNORE
	circle("map", Vector2(71, 67), app.go.bind("map"))
	pill("Gez", "land", Vector2(size.x - 109, 67), Vector2(174, 77), app.roam, MINT, 28)
	title("Dino Festivali", Vector2(size.x / 2, 68), 51)
	for i in 5:
		var at := Vector2(size.x / 2 + (i - 2) * 176, size.y - 101)
		var b := button(at, Vector2(149, 143), app.world.dance_note.bind(i), Props.PETALS[i])
		glyph(SYMBOLS[i], b.size / 2, 73, INK, b)
		buttons.append(b)
