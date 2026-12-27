extends Control

const UI = preload("res://game/ui.gd")
const FontFace = UI.FontBlack


func _draw():
	var teal := Color("135651")
	var deep := Color("113738")
	for layer in [
		[Vector2(0, 12), deep, deep, 21],
		[Vector2(0, 1), teal, teal, 21],
		[Vector2(0, 2), Color("d47926"), Color("47946a"), 4],
		[Vector2(0, -2), Color("ffbb16"), Color("e7f3ce"), 4],
		[Vector2(0, -5), Color("ffdd75"), Color("fff8dc"), 0]
	]:
		_word("DİNO", 159, -10, 130, layer[0], layer[1], layer[3])
		_word("DÜNYASI", 105, -5, 243, layer[0], layer[2], layer[3])


func _word(word: String, pt: int, track: int, y: float, offset: Vector2, tint: Color, edge: int):
	var widths := []
	var total := 0.0
	for letter in word:
		var w := FontFace.get_string_size(letter, HORIZONTAL_ALIGNMENT_LEFT, -1, pt).x
		total += w + track
		widths.append(w)
	var dx := - (total - track) * 0.5
	for i in word.length():
		var center: float = dx + widths[i] * 0.5
		var angle := center / 1530.0
		draw_set_transform(Vector2(size.x / 2 + center, y + center * angle / 2) + offset, angle)
		var pen := Vector2( - widths[i] * 0.5, 0)
		if edge:
			draw_string_outline(FontFace, pen, word[i], HORIZONTAL_ALIGNMENT_LEFT, -1, pt, edge, tint)
		draw_string(FontFace, pen, word[i], HORIZONTAL_ALIGNMENT_LEFT, -1, pt, tint)
		dx += widths[i] + track
	draw_set_transform(Vector2.ZERO)
