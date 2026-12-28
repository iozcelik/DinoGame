extends Control

const UI = preload("res://game/ui.gd")


func _draw():
	var ink := Color("fff6df")
	var gold := Color("f5c270")
	draw_set_transform(Vector2.ZERO, 0., Vector2.ONE * size.x / 476.)
	draw_line(Vector2(2, -6), Vector2(53, -6), gold, 3., true)
	var x := 71.
	for ch in "DOĞANIN İZİNDE":
		draw_string(UI.FontBold, Vector2(x, 2), ch, HORIZONTAL_ALIGNMENT_LEFT, -1, 20, gold)
		x += UI.FontBold.get_string_size(ch, HORIZONTAL_ALIGNMENT_LEFT, -1, 20).x + 3.7
	draw_string(UI.Display, Vector2(-6, 150), "DİNO", HORIZONTAL_ALIGNMENT_LEFT, -1, 137, ink)
	draw_string(UI.Display, Vector2(-4, 287), "DÜNYASI", HORIZONTAL_ALIGNMENT_LEFT, -1, 132, ink)
	draw_set_transform(Vector2.ZERO)
