extends "res://game/ui.gd"

var app
var bar: Panel
var caption: Label
var time := 0.


func display(controller):
	app = controller
	size = get_viewport_rect().size
	circle("pause", Vector2(71, 67), app.pause, GLASS, 76, PAPER)
	circle("sound" if app.profile.sound else "mute", Vector2(size.x - 71, 67), app.toggle_audio, GLASS, 76, PAPER)
	var card := panel(Vector2(size.x / 2, 94), Vector2(422, 119), Color("14233aea"), 38)
	glyph("moon", Vector2(63, 58), 64, HONEY, card)
	caption = label("", Vector2.ZERO, 32, PAPER, 0, card)
	caption.position = Vector2(102, 9)
	caption.size = Vector2(287, 61)
	var track := panel(Vector2(244, 85), Vector2(261, 14), Color("445e76"), 7, 0, card)
	bar = panel(Vector2(0, 7), Vector2(1, 14), HONEY, 7, 0, track)
	bar.position.x = 0.
	pill("Uyan", "sun", Vector2(size.x / 2, size.y - 83), Vector2(302, 86), app.wake_up, HONEY, 34).name = "Wake"
	_process(0.)


func _process(dt: float):
	time += dt
	var care = app.world.care
	caption.text = "Dinlendi" if care.rested else "Uyuyor…"
	bar.size.x = maxf(2., 261. * care.meters.z)
	if not app.profile.reduced_motion:
		queue_redraw()


func _draw():
	var night := Color("081333a1")
	var middle := Color("101d451f")
	var w := size.x
	var h := size.y
	draw_polygon(
		[Vector2.ZERO, Vector2(w, 0), Vector2(w, h * .58), Vector2(0, h * .58)], [night, night, middle, middle]
	)
	draw_polygon([Vector2(0, h * .58), Vector2(w, h * .58), size, Vector2(0, h)], [middle, middle, night, night])
	var tick := time if not app.profile.reduced_motion else 0.
	for i in 46:
		var pos := Vector2(fposmod(39. + i * 303.32, w), 31. + fposmod(i * 142.13, h * .367))
		var r := 1.3 + .86 * sin(tick * 1.424 + i * 7.08)
		var tone := Color("ffedb7")
		if i % 5 == 0:
			Glyph.draw_symbol(self, "twinkle", pos, 9. + 4. * r, tone)
		else:
			draw_circle(pos, r, tone, true, -1, true)
	var a = app.world.actor
	var origin: Vector2 = app.world.camera.unproject_position(a.head.global_position)
	origin.y = maxf(286., origin.y - 23.)
	for i in 3:
		var offset := Vector2(9. * i, -36. * i + 3.8 * sin(tick * 1.4 + i))
		draw_string(FontBlack, origin + offset, "Z", HORIZONTAL_ALIGNMENT_LEFT, -1, 24 + 6 * i, PAPER)


func _unhandled_key_input(event):
	if event is InputEventKey and event.pressed and event.keycode in [KEY_3, KEY_SPACE, KEY_ENTER] and not event.echo:
		app.wake_up()
		get_viewport().set_input_as_handled()
