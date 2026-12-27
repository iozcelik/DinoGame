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
		"leaf":
			c.draw_colored_polygon([Vector2(-14, 10), Vector2(-17, 0), Vector2(-11, -11), Vector2(1, -16), Vector2(20, -19), Vector2(17, -1), Vector2(11, 10), Vector2(1, 15), Vector2(-9, 14)], tint)
			_stroke(c, [Vector2(-18, 19), Vector2(5, -5)], 4, tint)
			c.draw_line(Vector2(-10, 10), Vector2(11, -10), Color.WHITE, 2.5, true)
		"sun":
			c.draw_circle(v, 11, tint)
			for i in 8:
				var ray := Vector2.from_angle(i * PI * 0.25)
				_stroke(c, [ray * 16, ray * 21], 4, tint)
		"compass":
			c.draw_arc(v, 20, 0, TAU, 48, tint, 3, true)
			c.draw_colored_polygon([Vector2(0,-17), Vector2(-8,4), Vector2(0,1), Vector2(8,4)], Color("e96436"))
			c.draw_colored_polygon([Vector2(0,17), Vector2(-8,4), Vector2(0,6), Vector2(8,4)], tint)
		"level":
			for i in 3:
				var x := -15 + i * 15
				_stroke(c, [Vector2(x, 16), Vector2(x, 7 - 11*i)], 9, tint)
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
			var a: float = {"back": PI, "next": 0.0, "up": - PI / 2.0, "down": PI / 2.0, "jump": - PI / 2.0}[key]
			c.draw_set_transform(center, a, Vector2.ONE * d / 48.0)
			_stroke(c, [Vector2(-1, -15), Vector2(15, 0), Vector2(-1, 15)], 8, tint)
			_stroke(c, [Vector2(-16, 0), Vector2(12, 0)], 8, tint)
		"close":
			for i in [-1, 1]:
				_stroke(c, [Vector2(-13, i * 13), Vector2(13, - i * 13)], 8, tint)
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
					_stroke(c, [Vector2(7, i * 6), Vector2(19, - i * 6)], 5, tint)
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
	for p in points:
		c.draw_circle(p, width / 2, color, true, -1, true)
