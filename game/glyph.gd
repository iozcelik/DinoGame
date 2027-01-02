extends Control

var symbol: String
var ink := Color.WHITE


func _init(key: String, tint := Color.WHITE):
	symbol = key
	ink = tint
	mouse_filter = MOUSE_FILTER_IGNORE


func _draw():
	draw_symbol(self, symbol, size * 0.5, minf(size.x, size.y), ink)


static func draw_symbol(c: CanvasItem, key: String, center: Vector2, d: float, tint := Color.WHITE):
	c.draw_set_transform(center, 0, Vector2.ONE * d / 48.0)
	var v := Vector2.ZERO
	match key:
		"infinity":
			var loop := PackedVector2Array()
			for i in 81:
				var t := i * TAU / 80.
				loop.append(Vector2(21. * cos(t), 10.31 * sin(2. * t)))
			_stroke(c, loop, 4.31, tint)
		"bag":
			c.draw_arc(Vector2(0, -12), 8, PI, TAU, 14, tint, 4, true)
			c.draw_arc(Vector2(0, -1), 15, PI, TAU, 26, tint, 4, true)
			_stroke(
				c,
				[
					Vector2(-15, -1),
					Vector2(-15, 16),
					Vector2(-12, 19),
					Vector2(12, 19),
					Vector2(15, 16),
					Vector2(15, -1)
				],
				4,
				tint
			)
			_stroke(c, [Vector2(-8, 12), Vector2(-8, 4), Vector2(8, 4), Vector2(8, 12)], 3, tint)
			_stroke(c, [Vector2(-6, -5), Vector2(6, -5)], 3, tint)
			for x in [-20., 20.]:
				_stroke(c, [Vector2(x, 3), Vector2(x, 13)], 3, tint)
		"lens":
			_stroke(
				c,
				[
					Vector2(-20, -11),
					Vector2(-10, -11),
					Vector2(-7, -16),
					Vector2(7, -16),
					Vector2(10, -11),
					Vector2(20, -11),
					Vector2(20, 15),
					Vector2(-20, 15),
					Vector2(-20, -11)
				],
				3.7,
				tint
			)
			c.draw_arc(Vector2(0, 2), 8, 0, TAU, 30, tint, 3.45, true)
			c.draw_circle(Vector2(14, -5), 1.8, tint, true, -1, true)
		"eye":
			for sign_y in [-1., 1.]:
				var lid := PackedVector2Array()
				for i in 21:
					lid.append(Vector2(i * 2. - 20., sign_y * sin(i * .05 * PI) * 13.))
				_stroke(c, lid, 3.3, tint)
			c.draw_circle(v, 7.2, tint, true, -1, true)
		"weather":
			c.draw_circle(Vector2(-8, -5), 9, tint)
			c.draw_circle(Vector2(2, -9), 11, tint)
			c.draw_circle(Vector2(11, -5), 8, tint)
			c.draw_rect(Rect2(-10, -5, 21, 9), tint)
			for x in [-9., 2., 13.]:
				_stroke(c, [Vector2(x, 9), Vector2(x - 4, 17)], 3.6, tint)
		"race":
			_stroke(c, [Vector2(-13, -19), Vector2(-13, 20)], 4, tint)
			for y in 3:
				for x in 4:
					var at := Vector2(-13 + 8 * x, -19 + 8 * y + 2. * sin(x * 2.))
					if (x + y) % 2 == 0:
						c.draw_rect(Rect2(at, Vector2(8, 8)), tint)
					else:
						c.draw_rect(Rect2(at, Vector2(8, 8)), Color(tint, .53), false, 1.)
		"egg":
			var shape := PackedVector2Array()
			for i in 40:
				var a := i * TAU / 40
				shape.append(Vector2(14 * cos(a) * (1. + sin(a) * .16), 19 * sin(a)))
			shape.append(shape[0])
			_stroke(c, shape, 3.6, tint)
			for p in [Vector2(-5, -1), Vector2(4, -7), Vector2(5, 7)]:
				c.draw_circle(p, 2.5, tint, true, -1, true)
		"call":
			for x in 7:
				var h: float = [3., 9., 15., 8., 18., 9., 4.][x]
				_stroke(c, [Vector2(x * 6. - 18., h), Vector2(x * 6. - 18., -h)], 3.4, tint)
		"target":
			c.draw_arc(v, 19, 0, TAU, 44, tint, 3.5, true)
			c.draw_arc(v, 11, 0, TAU, 32, tint, 3.5, true)
			c.draw_circle(v, 4.5, tint, true, -1, true)
		"attack":
			# Three swept claw shapes, the same on the control and the cue.
			for dx in [-10., 0., 10.]:
				var o := Vector2(dx, absf(dx) * .378)
				c.draw_colored_polygon(
					[
						o + Vector2(-13, 16),
						o + Vector2(-7, 0),
						o + Vector2(3, -16),
						o + Vector2(12, -21),
						o + Vector2(5, -10),
						o + Vector2(-2, 3)
					],
					tint
				)
		"shield":
			_stroke(
				c,
				[
					Vector2(0, -20),
					Vector2(17, -13),
					Vector2(15, 4),
					Vector2(10, 13),
					Vector2(0, 20),
					Vector2(-10, 13),
					Vector2(-15, 4),
					Vector2(-17, -13),
					Vector2(0, -20)
				],
				4.,
				tint
			)
			_stroke(c, [Vector2(-7, 0), Vector2(-2, 5), Vector2(8, -6)], 3.5, tint)
		"duel":
			for s in [-1., 1.]:
				var a := Vector2(s * 14., 0)
				c.draw_circle(a + Vector2(0, -8), 5., tint, true, -1, true)
				_stroke(
					c,
					[
						a + Vector2(-s * 4., 11),
						a + Vector2(-s * 4., 6),
						a + Vector2(0, 3),
						a + Vector2(s * 4., 6),
						a + Vector2(s * 4., 11)
					],
					5.,
					tint
				)
			c.draw_colored_polygon(
				[
					Vector2(1, -20),
					Vector2(7, -20),
					Vector2(1, -3),
					Vector2(6, -3),
					Vector2(-5, 18),
					Vector2(-1, 1),
					Vector2(-6, 1)
				],
				tint
			)
		"rush":
			for x in [-12., 2.]:
				_stroke(c, [Vector2(x, -14), Vector2(x + 13, 0), Vector2(x, 14)], 6., tint)
		"meal":
			_stroke(c, [Vector2(-16, 16), Vector2(1, -1)], 5., tint)
			for p in [Vector2(-18, 12), Vector2(-12, 18)]:
				c.draw_circle(p, 4., tint, true, -1, true)
			c.draw_circle(Vector2(7, -7), 12., tint, true, -1, true)
			_stroke(c, [Vector2(-4, 4), Vector2(4, -4)], 15., tint)
		"drop":
			c.draw_colored_polygon([Vector2(-13, 0), Vector2(0, -22), Vector2(13, 0)], tint)
			c.draw_circle(Vector2(0, 6), 14.4, tint, true, -1, true)
			c.draw_arc(Vector2(0, 6), 8.7, PI * .588, PI * .983, 12, Color("edfaff"), 3., true)
		"moon":
			var pts := PackedVector2Array()
			# Outline a crescent with two meeting arcs.
			for i in 32:
				pts.append(Vector2(-1, 0) + Vector2.from_angle(lerpf(.29, 4.55, i / 31.)) * 19.)
			for i in 32:
				pts.append(Vector2(7., -7.) + Vector2.from_angle(lerpf(3.941, .902, i / 31.)) * 16.)
			c.draw_colored_polygon(pts, tint)
			for i in 2:
				var center_star: Vector2 = [Vector2(10., -10.), Vector2(19., -17.)][i]
				var r := 5. if i == 0 else 2.5
				for axis in [Vector2.UP, Vector2.RIGHT]:
					_stroke(c, [center_star + axis * r, center_star - axis * r], 2.6, tint)
		"scent":
			_stroke(
				c,
				[Vector2(-20, -2), Vector2(-3, -2), Vector2(4, -6), Vector2(5, -13), Vector2(1, -17), Vector2(-5, -16)],
				3.8,
				tint
			)
			_stroke(c, [Vector2(-14, 5), Vector2(12, 5), Vector2(17, 2), Vector2(19, -2), Vector2(17, -7)], 3.8, tint)
			_stroke(c, [Vector2(-8, 12), Vector2(7, 12), Vector2(10, 16), Vector2(8, 20), Vector2(3, 20)], 3.4, tint)
		"neck":
			_stroke(
				c, [Vector2(-14, 18), Vector2(-11, 7), Vector2(-4, -11), Vector2(2, -16), Vector2(12, -15)], 7.1, tint
			)
			_stroke(c, [Vector2(1, -16), Vector2(6, -13), Vector2(15, -13)], 6., tint)
			c.draw_colored_polygon(
				[Vector2(2, 19), Vector2(4, 9), Vector2(12, 4), Vector2(21, 4), Vector2(18, 13), Vector2(9, 18)], tint
			)
		"glide":
			c.draw_colored_polygon(
				[
					Vector2(-22, -15),
					Vector2(-7, -11),
					Vector2(0, -3),
					Vector2(7, -11),
					Vector2(22, -15),
					Vector2(12, -5),
					Vector2(5, 1),
					Vector2(0, 8),
					Vector2(-6, 1),
					Vector2(-12, -5)
				],
				tint
			)
			for i in [-1, 1]:
				_stroke(c, [Vector2(i * 18, 8), Vector2(i * 11, 12), Vector2(i * 6, 18)], 3.4, tint)
		"dive":
			_stroke(
				c,
				[Vector2(-19, -12), Vector2(-11, -15), Vector2(0, -11), Vector2(10, -15), Vector2(19, -12)],
				3.7,
				tint
			)
			_stroke(c, [Vector2(0, -4), Vector2(0, 18)], 4.9, tint)
			_stroke(c, [Vector2(-10, 8), Vector2(0, 18), Vector2(10, 8)], 4.9, tint)
			c.draw_arc(Vector2(14, -3), 3., 0, TAU, 16, tint, 2.3, true)
		"push":
			for i in [-1, 1]:
				c.draw_colored_polygon(
					[
						Vector2(6 * i, 6),
						Vector2(9 * i, -2),
						Vector2(20 * i, -19),
						Vector2(16 * i, 2),
						Vector2(12 * i, 7)
					],
					tint
				)
			c.draw_colored_polygon(
				[Vector2(-16, 4), Vector2(0, 7), Vector2(16, 4), Vector2(12, 15), Vector2(0, 21), Vector2(-12, 15)],
				tint
			)
			_stroke(c, [Vector2(0, -6), Vector2(0, 5)], 4., tint)
		"fluke":
			c.draw_colored_polygon(
				[
					Vector2(-21, -14),
					Vector2(-10, -14),
					Vector2(0, -7),
					Vector2(11, -14),
					Vector2(21, -14),
					Vector2(15, -3),
					Vector2(5, 3),
					Vector2(2, 12),
					Vector2(-4, 12),
					Vector2(-6, 3),
					Vector2(-16, -3)
				],
				tint
			)
			_stroke(c, [Vector2(-18, 14), Vector2(-7, 18), Vector2(7, 15), Vector2(18, 18)], 3.7, tint)
		"binoculars":
			# This mark is repeated sixteen times on the survey. A single
			# textured quad per pin avoids hundreds of small line draws.
			c.draw_texture_rect(preload("res://art/binoculars.svg"), Rect2(-24, -24, 48, 48), false, tint)
		"family":
			for k in 2:
				var center_p := Vector2(-8, 2) if not k else Vector2(12, 13)
				var r := 9. if not k else 6.2
				c.draw_circle(center_p, r, tint)
				for j in [-1, 0, 1]:
					c.draw_circle(center_p + Vector2(j * 1.13, -1.77 + .448 * abs(j)) * r, .475 * r, tint)
		"pin":
			c.draw_arc(Vector2(0, -5), 13., .6, PI - .6 + TAU, 40, tint, 4., true)
			_stroke(c, [Vector2(-11, 2), Vector2(0, 20), Vector2(11, 2)], 4., tint)
			c.draw_circle(Vector2(0, -5), 4.7, tint)
		"ammonite":
			# Ribbed spiral shell in the fossil cabinet.
			var line := PackedVector2Array()
			for i in 108:
				var t := float(i) / 107.0
				var a := t * 4.65 * PI - 1.9
				var r := 1.0 + 18.9 * t * t
				var p := Vector2.from_angle(a) * r
				line.append(p)
				if i > 47 and i % 3 == 0:
					c.draw_line(p, Vector2.from_angle(a - 0.087) * r * 0.63, tint, 1.74, true)
			c.draw_polyline(line, tint, 3.4, true)
			_stroke(c, [line[-1], Vector2(15, 11)], 4.0, tint)
		"track":
			c.draw_circle(Vector2(0, 9), 9, tint)
			for i in range(-1, 2):
				var base := Vector2(5 * i, 5)
				var point := Vector2(18.5 * i, -21 + 9 * absi(i))
				var end := point.lerp(base, 0.33)
				_stroke(c, [base, end], 7.6, tint)
				var side := (point - base).normalized().orthogonal() * 3.8
				c.draw_colored_polygon([end - side, point, end + side], tint)
		"frond":
			_stroke(c, [Vector2(-10, 20), Vector2(-2, 4), Vector2(1, -5), Vector2(4, -20)], 2.5, tint)
			for i in 7:
				var p := Vector2(-7.0 + 2.1 * i, 14.0 - 4.7 * i)
				var wide := 8.0 + 7.7 * sin(i * 0.58)
				for side in [-1.0, 1.0]:
					var end := p + Vector2(side * wide, -4.8 + side * 2.4)
					c.draw_colored_polygon([p, end, p.lerp(end, 0.61) + Vector2.UP * 3.5, p + Vector2.UP], tint)
		"dragonfly":
			_stroke(c, [Vector2(0, -11), Vector2(0, 19)], 3.1, tint)
			c.draw_circle(Vector2(0, -4), 4.2, tint)
			for side in [-1.0, 1.0]:
				c.draw_circle(Vector2(side * 2, -12), 3, tint)
				for delta in [-1.0, 1.0]:
					var wing := Vector2(20 * side, -4 + 8.9 * delta)
					_stroke(c, [Vector2(0, -4), wing * .72 + Vector2(1.1 * side, 0), wing], 3.8, tint)
					_stroke(c, [Vector2(2 * side, -4), wing * .71 + Vector2(0, 3.2 * delta)], 2.4, tint)
		"scallop":
			var bottom := Vector2(0, 17)
			for i in range(-4, 5):
				var dir := Vector2.from_angle(i * 0.23 - PI / 2)
				var end := bottom + dir * (33.0 - 2.8 * absf(i))
				_stroke(c, [bottom, end], 4.2, tint)
			_stroke(c, [Vector2(-7, 18), Vector2(7, 18)], 4.3, tint)
		"fish_print":
			c.draw_colored_polygon(
				[
					Vector2(-13, 0),
					Vector2(-6, -9),
					Vector2(7, -10),
					Vector2(18, -4),
					Vector2(21, 0),
					Vector2(16, 6),
					Vector2(3, 10),
					Vector2(-7, 7)
				],
				tint
			)
			c.draw_colored_polygon([Vector2(-10, 0), Vector2(-22, -11), Vector2(-19, 0), Vector2(-22, 11)], tint)
			c.draw_colored_polygon([Vector2(-7, -7), Vector2(-7, -16), Vector2(6, -8)], tint)
			c.draw_circle(Vector2(12, -2), 2.1, Color.WHITE)
			c.draw_arc(Vector2(15, 0), 10, 2.4, 3.9, 10, Color.WHITE, 1.8, true)
		"leaf":
			c.draw_colored_polygon(
				[
					Vector2(-14, 10),
					Vector2(-17, 0),
					Vector2(-11, -11),
					Vector2(1, -16),
					Vector2(20, -19),
					Vector2(17, -1),
					Vector2(11, 10),
					Vector2(1, 15),
					Vector2(-9, 14)
				],
				tint
			)
			_stroke(c, [Vector2(-18, 19), Vector2(5, -5)], 4, tint)
			c.draw_line(Vector2(-10, 10), Vector2(11, -10), Color.WHITE, 2.5, true)
		"sun":
			c.draw_circle(v, 11, tint)
			for i in 8:
				var ray := Vector2.from_angle(i * PI * 0.25)
				_stroke(c, [ray * 16, ray * 21], 4, tint)
		"compass":
			c.draw_arc(v, 20, 0, TAU, 48, tint, 3, true)
			c.draw_colored_polygon([Vector2(0, -17), Vector2(-8, 4), Vector2(0, 1), Vector2(8, 4)], Color("e96436"))
			c.draw_colored_polygon([Vector2(0, 17), Vector2(-8, 4), Vector2(0, 6), Vector2(8, 4)], tint)
		"ruler":
			c.draw_set_transform(center, -.423, Vector2.ONE * d / 48.)
			c.draw_rect(Rect2(-21,-10,42,20),tint,false,3.5,true)
			for i in range(-2,3):
				var x := 7. * i
				c.draw_line(Vector2(x,-10),Vector2(x,1 if i % 2 == 0 else -4),tint,2.6,true)
		"level":
			for i in 3:
				var x := -15 + i * 15
				_stroke(c, [Vector2(x, 16), Vector2(x, 7 - 11 * i)], 9, tint)
		"play":
			var points := PackedVector2Array([Vector2(-12, -18), Vector2(17, 0), Vector2(-12, 18)])
			c.draw_colored_polygon(points, tint)
			for p in points:
				c.draw_circle(p, 3, tint, true, -1, true)
			c.draw_polyline([points[0], points[1], points[2], points[0]], tint, 6, true)
		"pause":
			for i in [-9, 9]:
				_stroke(c, [Vector2(i, -15), Vector2(i, 15)], 10, tint)
		"back", "next", "up", "down", "jump":
			var a: float = {"back": PI, "next": 0.0, "up": -PI / 2.0, "down": PI / 2.0, "jump": -PI / 2.0}[key]
			c.draw_set_transform(center, a, Vector2.ONE * d / 48.0)
			_stroke(c, [Vector2(-1, -15), Vector2(15, 0), Vector2(-1, 15)], 8, tint)
			_stroke(c, [Vector2(-16, 0), Vector2(12, 0)], 8, tint)
		"close":
			for i in [-1, 1]:
				_stroke(c, [Vector2(-13, i * 13), Vector2(13, -i * 13)], 8, tint)
		"check":
			_stroke(c, [Vector2(-16, 0), Vector2(-6, 12), Vector2(18, -13)], 8, tint)
		"gear":
			for i in 8:
				_stroke(c, [Vector2.from_angle(PI * i / 4) * 12, Vector2.from_angle(PI * i / 4) * 19], 9, tint)
			c.draw_arc(v, 11.7, 0, TAU, 48, tint, 10, true)
		"sound", "mute":
			c.draw_colored_polygon(
				[
					Vector2(-20, -7),
					Vector2(-14, -7),
					Vector2(-3, -17),
					Vector2(-3, 17),
					Vector2(-14, 7),
					Vector2(-20, 7)
				],
				tint
			)
			_stroke(c, [Vector2(-19, -6), Vector2(-19, 6)], 6, tint)
			_stroke(c, [Vector2(-4, -16), Vector2(-4, 16)], 5, tint)
			if key == "sound":
				for r in [11, 21]:
					c.draw_arc(Vector2(-2, 0), r, -0.81, 0.81, 24, tint, 5, true)
			else:
				for i in [-1, 1]:
					_stroke(c, [Vector2(7, i * 6), Vector2(19, -i * 6)], 5, tint)
		"home":
			_stroke(c, [Vector2(-19, -1), Vector2(0, -17), Vector2(19, -1)], 7, tint)
			c.draw_colored_polygon(
				[
					Vector2(-14, -2),
					Vector2(0, -14),
					Vector2(14, -2),
					Vector2(14, 17),
					Vector2(5, 17),
					Vector2(5, 4),
					Vector2(-5, 4),
					Vector2(-5, 17),
					Vector2(-14, 17)
				],
				tint
			)
		"book", "map":
			for i in [-1, 1]:
				c.draw_colored_polygon(
					[
						Vector2(i * 2, -11),
						Vector2(i * 11, -16),
						Vector2(i * 21, -16),
						Vector2(i * 21, 13),
						Vector2(i * 10, 13),
						Vector2(i * 2, 17)
					],
					tint
				)
				c.draw_line(Vector2(i * 4, 20), Vector2(i * 20, 17), tint, 2, true)
		"star", "twinkle":
			var p := PackedVector2Array()
			var n := 5 if key == "star" else 4
			for i in n * 2:
				var radius := 22.0 if i % 2 == 0 else (11.5 if n == 5 else 6.0)
				p.append(Vector2.from_angle(PI * i / n - PI / 2) * radius)
			c.draw_colored_polygon(p, tint)
		"gem":
			var top := Vector2(0, -22)
			var bot := Vector2(0, 22)
			for s in [-1, 1]:
				var side := Vector2(16 * s, -6)
				var lower := Vector2(14 * s, 9)
				c.draw_colored_polygon([top, side, lower, bot], tint.darkened(0.25 if s == 1 else 0.1))
				c.draw_colored_polygon([top, side, Vector2(0, -3)], tint.lightened(0.45 if s < 0 else 0.2))
			c.draw_colored_polygon([Vector2(0, -18), Vector2(-9, 0), Vector2(0, 17), Vector2(9, 0)], tint)
			_stroke(c, [Vector2(-9, -5), Vector2(-4, -11)], 3, Color.WHITE)
		"land":
			for i in [-1, 1]:
				c.draw_circle(Vector2(i * 8, 10), 8, tint)
			c.draw_circle(Vector2(0, 6), 10, tint)
			for i in [-1, 0, 1]:
				c.draw_circle(Vector2(14 * i, -14 + 5 * abs(i)), 5, tint)
		"air":
			_stroke(
				c, [Vector2(-19, -12), Vector2(-9, -11), Vector2(0, -2), Vector2(9, -11), Vector2(19, -12)], 5, tint
			)
			_stroke(c, [Vector2(-12, 5), Vector2(-5, 6), Vector2(0, 12), Vector2(5, 6), Vector2(12, 5)], 5, tint)
		"sea":
			for i in [-1, 1]:
				var p := PackedVector2Array()
				for x in range(-19, 20):
					p.append(Vector2(x, 7 * i + sin(x * 0.29) * 3.0))
				_stroke(c, p, 5, tint)
		"lock":
			c.draw_arc(v, 11, PI, TAU, 24, tint, 5, true)
			_stroke(c, [Vector2(-9, 9), Vector2(9, 9)], 17, tint)
		"music":
			for i in [0, 1]:
				c.draw_circle(Vector2(-14 + 22 * i, 13 - 6 * i), 7, tint)
				c.draw_line(Vector2(-10 + 22 * i, 12 - 6 * i), Vector2(-10 + 22 * i, -14 - 6 * i), tint, 6, true)
			c.draw_line(Vector2(-11, -11), Vector2(13, -17), tint, 8, true)
		"flower":
			for i in 6:
				c.draw_circle(Vector2.from_angle(i * PI / 3) * 13, 9, tint)
			c.draw_circle(v, 8, Color("ffc931"))
		"paint":
			c.draw_circle(Vector2(0, -8), 13, tint)
			c.draw_circle(Vector2(-11, 10), 12, tint)
			c.draw_circle(Vector2(11, 10), 12, tint)
			for i in [Vector2(0, -8), Vector2(-11, 10), Vector2(11, 10)]:
				c.draw_circle(i, 5, Color.WHITE)
	c.draw_set_transform(Vector2.ZERO)


static func _stroke(c: CanvasItem, points: PackedVector2Array, width: float, color: Color):
	c.draw_polyline(points, color, width, true)
	if points.size() > 8:
		c.draw_circle(points[0], width / 2, color, true, -1, true)
		c.draw_circle(points[-1], width / 2, color, true, -1, true)
		return
	for p in points:
		c.draw_circle(p, width / 2, color, true, -1, true)
