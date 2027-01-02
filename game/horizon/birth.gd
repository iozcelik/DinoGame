extends "res://game/ui.gd"

const Book = preload("res://game/catalog.gd")
const Life = preload("res://game/horizon/life.gd")
const Studio = preload("res://game/specimen.gd")
const Shell = preload("res://game/horizon/shell.gd")
var app
var q: Vector2
var id: int
var marine := false
var shell
var baby
var dots := []
var bubbles := []
var draft: Label
var status: Label
var choice: Button
var board: Panel
var typed := false


func display(controller):
	app = controller
	id = app.profile.friend
	marine = app.live_birth()
	size = get_viewport_rect().size
	q = size * .5
	cover(preload("res://art/valley.png"))
	dim(.66)
	if app.page == "wild_loading":
		_loading()
		return
	circle("back", q + Vector2(-551, -278), app.back, PAPER, 79)
	glyph("infinity", q + Vector2(-443, -278), 58, HONEY)
	title("Sonsuz Dünya", q + Vector2(-274, -282), 51)
	circle("sound" if app.profile.sound else "mute", q + Vector2(551, -278), app.toggle_audio, GLASS, 76, PAPER)
	panel(q + Vector2(0, 32), Vector2(1166, 522), PAPER, 35, 7)
	var birth: bool = app.page == "birth"
	_scene(birth)
	if birth:
		_welcome()
	else:
		_name_form()


func _scene(birth: bool):
	var center := q + Vector2(-279, 32)
	var extent := Vector2(563, 478)
	var sea: bool = Book.FRIENDS[id].mode == Book.Habitat.SEA
	var tint := Color("1a5866") if sea else Color("264b3f")
	var card := button(center, extent, _tap if birth else _greet, tint, false)
	card.name = "Hatch" if birth else "Animal"
	var sun := Color("91cac4") if sea else Color("d0c498")
	var halo := panel(extent * .5, Vector2.ONE * 363, sun, 182, 0, card)
	panel(Vector2.ONE * 181.5, Vector2.ONE * 356, tint.lightened(.133), 178, 0, halo)
	for side in [-1, 1]:
		for i in 4:
			var p := extent * .5 + Vector2(side * (219 - 13 * (i % 2)), (i - 1.5) * 76.)
			var mark = glyph("sea" if sea else "frond", p, 53. + 8. * sin(i), Color(sun, .236), card)
			mark.rotation = side * .561
	var stage := SubViewportContainer.new()
	stage.stretch = true
	stage.mouse_filter = MOUSE_FILTER_IGNORE
	put(stage, extent * .5 + Vector2(0, 4), Vector2(528, 358), card)
	var view := Studio.new()
	stage.add_child(view)
	if birth and not marine:
		shell = Shell.new()
		view.add_child(shell)
		shell.display(view, Book.FRIENDS[id].color, app.hatch_count, app.profile.reduced_motion)
	else:
		view.display(id, app.profile.reduced_motion, app.profile.paints[id], app.profile.hats[id])
		baby = view.animal
		var stage_id: int = app.profile.life_for(id).stage
		baby.develop(.94, 1. - stage_id * .5)
		view.turn(0.)
		if birth:
			for i in 3:
				var point := Vector2(152. + i * 130., 110. - (i % 2) * 38.)
				var bubble := panel(point, Vector2.ONE * 64, Color("86ede655"), 32, 0, card)
				bubble.add_theme_stylebox_override("panel", box(Color("71ddf334"), 32, Color("baf5eb"), 3))
				panel(Vector2(20, 16), Vector2.ONE * 10, PAPER, 5, 0, bubble)
				bubble.visible = i >= app.hatch_count
				bubbles.append(bubble)
	var species: String = Book.FRIENDS[id].title
	label(species, Vector2(extent.x * .5, 38.), fit_size(species, 525., 31), PAPER, 0, card)
	var state := "İlk yüzüş" if marine else "Yavru geliyor"
	if not birth:
		state = Life.STAGES[app.profile.life_for(id).stage]
	label(state, Vector2(extent.x * .5, extent.y - 35.), 24, HONEY, 0, card)


func _greet():
	if baby:
		if not app.profile.reduced_motion:
			baby.celebrate()
		app.audio.effect("reply%d" % id, id)


func _welcome():
	var middle := q + Vector2(286, 0)
	glyph("sea" if marine else "egg", middle - Vector2(0, 148), 64, TEAL)
	label("Hadi yüzelim!" if marine else "Kim çıkacak?", middle - Vector2(0, 71), 42)
	var message := "Yavrunun yanındaki köpüklere üç kez dokun." if marine else "Yumurtaya üç kez dokun ve yavruyla tanış."
	paragraph(message, middle + Vector2(0, 12), Vector2(438, 111), 28)
	for i in 3:
		var tint := JADE if i < app.hatch_count else Color("ddd7c6")
		var dot := panel(middle + Vector2((i - 1) * 65., 105), Vector2.ONE * 43, tint, 22)
		dots.append(dot)
		if i < app.hatch_count:
			glyph("check", Vector2.ONE * 21.5, 31, INK, dot)
	pill("Dokun", "sea" if marine else "egg", middle + Vector2(0, 202), Vector2(343, 86), _tap, HONEY, 32).name = "Touch"
	if app.hatch_count == 3:
		_open_name.call_deferred()


func _tap():
	if app.page != "birth" or app.hatch_count >= 3:
		return
	var i: int = app.hatch_count
	app.hatch_count += 1
	var dot: Panel = dots[i]
	dot.get_theme_stylebox("panel").bg_color = JADE
	glyph("check", Vector2.ONE * 21.5, 31, INK, dot)
	if shell:
		shell.crack(i + 1)
	else:
		bubbles[i].hide()
		if not app.profile.reduced_motion:
			baby.celebrate()
	app.audio.note(2 + i, -10)
	if app.hatch_count == 3:
		_open_name()


func _open_name():
	if not app.profile.reduced_motion:
		await get_tree().create_timer(.38).timeout
	if is_inside_tree() and app.page == "birth":
		app.go("name", id)
		app.audio.say("wild_name", .17)


func _name_form():
	var middle := q + Vector2(286, 0)
	label("Adını sen koy", middle - Vector2(0, 155), 42)
	var tab := panel(middle - Vector2(0, 55), Vector2(330, 84), Color("e1e6d7"), 22)
	draft = label("", Vector2.ZERO, 40, TEAL, 0, tab)
	for sign_x in [-1, 1]:
		var key := "back" if sign_x < 0 else "next"
		circle(key, middle + Vector2(215 * sign_x, -55), _pick.bind(sign_x), JADE, 76).name = "PrevName" if sign_x < 0 else "NextName"
	pill("Kendim yazayım", "paint", middle + Vector2(0, 47), Vector2(366, 70), _keyboard, TEAL, 26).name = "CustomName"
	status = label("Seçtiğin ad yalnız bu cihazda kalır.", middle + Vector2(0, 119), 21, TEAL, 0, self, FontBold)
	var text := "Kaydet" if is_instance_valid(app.world) else "Keşfe başla"
	choice = pill(text, "play", middle + Vector2(0, 207), Vector2(422, 85), app.name_animal, HONEY, 32)
	choice.name = "StartJourney"
	_update()


func _pick(direction: int):
	app.suggested = posmod(app.suggested + direction, Life.NAMES.size())
	app.draft_name = Life.NAMES[app.suggested]
	app.audio.note(4, -14)
	_update()


func _update():
	if draft:
		var word: String = app.draft_name
		draft.text = word if not word.is_empty() else "…"
		draft.add_theme_font_size_override("font_size", fit_size(draft.text, 304., 40))
		draft.size = draft.get_parent().size
		draft.position = Vector2.ZERO
	if status and board and board.visible:
		status.text = app.draft_name if not app.draft_name.is_empty() else "…"


func _keyboard():
	typed = false
	if board:
		board.show()
		_update()
		return
	board = panel(q, size, Color("071c19e8"), 0)
	board.mouse_filter = MOUSE_FILTER_STOP
	var keys_area := panel(size * .5, Vector2(1040, 555), PAPER, 35, 5, board)
	label("Bir takma ad yaz", Vector2(520, 44), 32, TEAL, 0, keys_area)
	status = label("", Vector2.ZERO, 43, INK, 0, keys_area)
	status.position = Vector2(185, 76)
	status.size = Vector2(665, 63)
	for i in Life.LETTERS.length():
		var x := 104 + (i % 10) * 92 + (46 if i >= 20 else 0)
		var key := Life.LETTERS[i]
		var b := button(Vector2(x, 193 + (i / 10) * 88), Vector2(81, 77), _type.bind(key), JADE, false, keys_area)
		b.name = "Key" + key
		label(key, b.size * .5, 30, TEAL, 0, b)
	pill("Sil", "back", Vector2(188, 476), Vector2(215, 78), _type.bind(""), TEAL, 27, keys_area)
	pill("Tamam", "check", Vector2(778, 476), Vector2(332, 78), _close_keys, HONEY, 30, keys_area)
	_update()


func _type(key: String):
	if key.is_empty():
		app.draft_name = app.draft_name.left(-1)
	elif not typed or app.draft_name.is_empty():
		app.draft_name = key
	elif app.draft_name.length() < 10:
		app.draft_name += "ı" if key == "I" else ("i" if key == "İ" else key.to_lower())
	typed = true
	app.audio.note(4, -19)
	_update()


func _close_keys():
	if app.draft_name.is_empty():
		app.draft_name = Life.NAMES[app.suggested]
	board.hide()
	_update()


func _loading():
	var text: String = app.profile.life_for(id).nickname
	var name_size := fit_size(text, 544, 55)
	portrait(id, q + Vector2(0, -72), Vector2(532, 296))
	label(text, q + Vector2(0, 127), name_size, HONEY, 3)
	label("Dünyan hazırlanıyor…", q + Vector2(0, 200), 31, PAPER, 3)
