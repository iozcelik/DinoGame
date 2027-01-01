extends RefCounted

const Nature = preload("res://game/nature.gd")
const Clay = preload("res://game/clay.gd")
const SHADOW = preload("res://game/shadow.gdshader")
const PETALS := [Color("d75e57"), Color("ea9834"), Color("f3c459"), Color("7d9bcb"), Color("a579a0")]
const LEAF := Color("699d48")
const LIME := Color("9dba4f")
const LEMON := Color("ffce23")
const STEM := Color("316852")
const FOAM := Color("e0ffff")
static var cache := {}


static func get_mesh(key: String, tint := Color.WHITE) -> Mesh:
	var id := key + tint.to_html()
	if cache.has(id):
		return cache[id]
	if key == "shade":
		var plane := PlaneMesh.new()
		plane.material = ShaderMaterial.new()
		plane.material.shader = SHADOW
		cache[id] = plane
	else:
		var part := Clay.new()
		_sculpt(part, key, tint)
		cache[id] = part.mesh()
	return cache[id]


static func make(parent: Node, key: String, at: Vector3, tint := Color.WHITE, zoom := 1.0) -> MeshInstance3D:
	var item := MeshInstance3D.new()
	item.mesh = get_mesh(key, tint)
	if key in ["light", "star", "ring", "shade", "bubble", "fish", "pad", "print", "spray", "daisy", "cloud"]:
		item.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	item.position = at
	item.scale *= zoom
	parent.add_child(item)
	return item


static func _sculpt(p, key: String, col: Color):
	match key:
		"target", "shard", "wave", "gust", "shield", "drink", "fronds", "snack", "perch":
			preload("res://game/play_props.gd").model(p, key, col)
		"print", "pad":
			p.ball(Vector3.ZERO, Vector3(0.19, 0.016, 0.224), col, Vector3.ZERO, 9)
			for i in range(-1, 2):
				var offset := Vector3(0.14 * i, 0, 0.21 - absf(i) * 0.036)
				if key == "pad":
					p.ball(offset, Vector3(0.068, 0.012, 0.08), col, Vector3.ZERO, 8)
				else:
					p.ball(offset, Vector3(0.069, 0.016, 0.196), col, Vector3(0, i * 0.52, 0), 8)
		"leaf_marker":
			p.tube(
				[Vector3(-.39, 0, 0), Vector3(-.16, .31, 0), Vector3(.14, .536, 0.), Vector3(.423, .806, 0.)],
				[.01, .227, .276, .003],
				col,
				10,
				.254
			)
		"nest":
			for i in 31:
				var a := TAU * i / 31.
				var p0 := Vector3(cos(a), 0, sin(a))
				var p1 := p0.rotated(Vector3.UP, .513)
				for j in 3:
					var c := Color("926a43").darkened(.1 * j + .071 * sin(i))
					var h := Vector3.UP * (.047 + j * .078)
					p.rod(p0 * (.928 - .021 * j) + h, p1 * (.826 + .034 * j) + h * 1.326, .062, .037, c, 5)
			for i in 5:
				var a := i * 2.399
				var r := .116 * i
				var pos := Vector3(cos(a) * r, .175, sin(a) * r)
				p.ball(pos, Vector3(.136, .224, .138), col.darkened(.021 * i), Vector3(.455 * cos(i), a, .4), 14)
				for j in 8:
					var delta := Vector3(.097 * cos(j * 4.2), .136, .103 * sin(j * 4.2))
					p.dot(pos + delta, .018, Color("a08f77"), 5)
		"ammonite":
			var line := PackedVector3Array()
			var sizes := PackedFloat32Array()
			for i in 90:
				var a := i * .166
				var r := .057 * exp(.171 * a)
				var at := Vector3(r * cos(a), r * sin(a) + .457, 0)
				line.append(at)
				sizes.append(r * .484)
				if i % 2 == 0:
					p.ball(at, Vector3(r * .546, r * .227, r * .517), col.darkened(.267), Vector3(.0, .0, a), 8)
			p.tube(line, sizes, col, 14)
		"basalt":
			for i in 6:
				var a := TAU * i / 6.
				var b := a + TAU / 6.
				var u := Vector3(cos(a), 0, sin(a))
				var v := Vector3(cos(b), 0, sin(b))
				var up := Vector3.UP * 4.
				var color := col.darkened(.033 * i)
				p.triangle(u - .51 * up, v - .51 * up, u + up, color, u + v)
				p.triangle(v - .51 * up, u + up, v + up, color, u + v)
				p.triangle(u + up, v + up, up * 1.024, color.lightened(.175))
		"log":
			var ends := [Vector3(-1.98, 0, 0), Vector3(-1.1, 0.06, 0), Vector3(0.4, 0, 0), Vector3(2.05, -0.04, 0)]
			p.tube(ends, [0.297, 0.358, 0.32, 0.236], col, 11)
			for i in 9:
				var v := Vector3(0, sin(i * 0.69), cos(i * 0.69))
				var tint := col.lightened(0.12) if i % 2 else col.darkened(0.19)
				p.rod(ends[0] + v * 0.29, ends[1] + v * 0.35, 0.019, 0.041, tint, 6)
				p.rod(ends[1] + v * 0.35, ends[3] + v * 0.234, 0.04, 0.013, tint, 6)
			for i in [0, 3]:
				var r := 0.291 if i == 0 else 0.23
				p.ball(ends[i], Vector3(0.015, r, r), Color("bd8957"), Vector3.ZERO, 14)
				p.ball(ends[i], Vector3(0.021, r * 0.56, r * 0.56), Color("98673a"), Vector3.ZERO, 14)
			p.rod(Vector3(0.95, 0, 0), Vector3(1.27, 0.57, 0.14), 0.149, 0.074, col, 8)
			for i in 4:
				p.ball(
					Vector3(-1.4 + i * 0.24, 0.31, 0.06), Vector3(0.24, 0.114, 0.2), Color("67843e"), Vector3.ZERO, 7
				)
		"palm":
			Nature.tree_fern(p, col)
		"fern":
			Nature.cycad(p, col)
		"tree":
			Nature.conifer(p, col)
		"bush":
			Nature.shrub(p, col)
		"grass", "kelp":
			Nature.tuft(p, col, key == "kelp")
		"ridge":
			Nature.ridge(p, col)
		"cliff", "rock":
			Nature.outcrop(p, col, key == "cliff")
		"stone":
			p.ball(Vector3.ZERO, Vector3(0.66, 0.491, 0.607), col, Vector3(0.08, 0.16, 0.12), 9)
			p.dot(Vector3(-0.266, 0.395, 0.141), 0.084, Color.WHITE, 7)
		"cloud":
			for i in range(-2, 3):
				p.ball(
					Vector3(i * 0.811, 0.105 * (i % 2), 0.11 * i),
					Vector3(1.21, 1.22 - 0.334 * absf(i), 1.31),
					col,
					Vector3.ZERO,
					10
				)
		"flower":
			Nature.bloom(p, col)
		"daisy":
			var center := Vector3(0, 0.149, 0)
			for j in 5:
				var a := j * TAU / 5.0
				var axis := Vector3(cos(a), 0, -sin(a))
				Nature.blade(
					p,
					center,
					center + axis * 0.32 + Vector3.UP * 0.068,
					Vector3(-axis.z, 0, axis.x) * 0.126,
					col,
					0.062
				)
				p.triangle(
					center + axis * 0.104,
					center + axis.rotated(Vector3.UP, TAU / 5) * 0.104,
					center + Vector3.UP * 0.139,
					LEMON
				)
			p.triangle(Vector3(-0.024, 0, 0), Vector3(0.024, 0, 0), center, STEM, Vector3.BACK)
		"coral":
			_coral(p, col)
		"shell":
			for i in range(-4, 5):
				var a := i * 0.267
				p.ball(
					Vector3(sin(a) * 0.43, cos(a) * 0.29, -cos(a) * 0.296),
					Vector3(0.137, 0.472, 0.124),
					col.lightened(0.23 if i % 2 else 0.03),
					Vector3(-0.82, 0, -a),
					10
				)
			p.ball(Vector3.ZERO, Vector3(0.368, 0.119, 0.246), col)
			p.dot(Vector3(0, 0.179, 0.029), 0.167, Color("fff5ed"))
		"mushroom":
			p.tube(
				[Vector3(0, -0.04, 0), Vector3(0, 0.237, 0), Vector3(0.085, 0.612, 0), Vector3(0, 0.911, 0)],
				[0.272, 0.227, 0.167, 0.279],
				Color("fff1b7"),
				10
			)
			p.ball(Vector3(0, 0.799, 0), Vector3(0.724, 0.153, 0.724), Color("ffcd84"))
			p.tube(
				[
					Vector3(0, 0.801, 0),
					Vector3(0, 0.939, 0),
					Vector3(0, 1.17, 0),
					Vector3(0, 1.305, 0),
					Vector3(0, 1.321, 0)
				],
				[0.805, 0.756, 0.529, 0.182, 0.001],
				col,
				14
			)
			for i in 7:
				var a := TAU * i / 7
				p.dot(Vector3(0.533 * cos(a), 1.086, 0.531 * sin(a)), 0.106, Color("fff5d2"), 7)
			p.dot(Vector3(0.071, 1.185, -0.072), 0.192, Color("fffac9"), 10)
		"fish":
			Nature.fish(p, col)
		"wing":
			p.ball(Vector3(0.337, 0.22, 0), Vector3(0.251, 0.424, 0.058), col, Vector3(0, 0, -0.45), 12)
			p.ball(Vector3(0.263, -0.226, 0), Vector3(0.221, 0.246, 0.05), col.lightened(0.24), Vector3.ZERO, 10)
			p.dot(Vector3(0.416, 0.38, 0.026), 0.089, Color.WHITE, 7)
		"gem":
			_gem(p, col)
		"balloon":
			p.ball(Vector3.ZERO, Vector3(0.494, 0.611, 0.494), col)
			p.ball(Vector3(-0.199, 0.271, 0.341), Vector3(0.081, 0.119, 0.069), Color("fff1d7"))
			p.rod(Vector3(0, -0.614, 0), Vector3(0, -0.731, 0), 0.021, 0.109, col)
			p.tube(
				[Vector3(0, -0.644, 0), Vector3(0.062, -0.905, 0), Vector3(-0.051, -1.286, 0)],
				[0.017, 0.021, 0.016],
				Color.WHITE,
				6
			)
		"light":
			p.dot(Vector3.ZERO, 0.085, col, 7)
		"bubble":
			_arc(p, 0.343, 0.018, 0.0, TAU, col, 13)
			p.dot(Vector3(-0.114, 0.181, 0.121), 0.047, FOAM, 7)
		"hoop":
			_arc(p, 1.31, 0.119, 0.0, TAU, col, 32)
		"rainbow":
			for i in PETALS.size():
				_arc(p, 3.52 - i * 0.262, 0.151, 0.0, PI, PETALS[i], 36)
		"ring":
			var pts := []
			var widths := []
			for i in 29:
				var a := TAU * i / 28
				pts.append(Vector3(cos(a), 0, sin(a)))
				widths.append(0.036)
			p.tube(pts, widths, col, 6)
		"star":
			for i in 5:
				var a := i * TAU / 5
				var tip := Vector3(sin(a), cos(a), 0)
				p.rod(Vector3.ZERO, tip * 0.61, 0.346, 0.041, col, 8)
				p.dot(tip * 0.61, 0.046, col, 7)
			p.ball(Vector3.ZERO, Vector3(0.395, 0.387, 0.301), col)
		"tent":
			_tent(p, col)
		"flags":
			_flags(p)
		"plank":
			p.ball(Vector3.ZERO, Vector3(1.61, 0.206, 0.611), col, Vector3.ZERO, 10)
		"volcano":
			Nature.peak(p, col)
		"feather":
			Nature.feather(p, col)
		"ray":
			Nature.ray(p, col)
		"jelly":
			Nature.jelly(p, col)
		"seed":
			p.ball(Vector3.ZERO, Vector3(0.162, 0.218, 0.154), Color("91542b"), Vector3.ZERO, 14)
			for side in [-1.0, 1.0]:
				var tip := Vector3(side * 0.927, 0.635, -0.253)
				var edge := Vector3(-side * 0.163, 0.204, 0.209)
				Nature.blade(p, Vector3.ZERO, tip, edge, col, 0.043)
				p.rod(Vector3.ZERO, tip, 0.044, 0.008, Color("ffdaa6"), 8)
		"sponge":
			for i in 6:
				var root := Vector3(sin(i * 2.4), 0, cos(i * 2.4)) * 0.297
				var top := root * 1.71 + Vector3.UP * (0.55 + (i % 3) * 0.268)
				p.tube(
					[
						root - Vector3.UP * 0.114,
						root.lerp(top, 0.48),
						top,
						top - Vector3.UP * 0.051,
						top - Vector3.UP * 0.218
					],
					[0.095, 0.119, 0.177, 0.106, 0.006],
					col,
					11
				)
		"moth":
			p.ball(Vector3.ZERO, Vector3(0.084, 0.267, 0.115), Color("724d3d"))
			for s in [-1.0, 1.0]:
				p.ball(Vector3(0.337 * s, 0.22, 0), Vector3(0.254, 0.46, 0.055), col, Vector3(0, 0, -0.67 * s), 14)
				p.ball(
					Vector3(0.25 * s, -0.153, 0),
					Vector3(0.218, 0.227, 0.041),
					col.lightened(0.18),
					Vector3(0, 0, 0.57 * s),
					14
				)
				p.dot(Vector3(0.483 * s, 0.342, 0.048), 0.077, Color("fff0ac"))
		"spray":
			p.ball(Vector3.ZERO, Vector3(0.175, 0.721, 0.197), FOAM, Vector3.ZERO, 7)


static func _coral(p, col: Color):
	for i in range(-2, 3):
		var foot := Vector3(i * 0.154, 0.296, i % 2 * 0.091)
		var end := Vector3(i * 0.477, 1.99 - 0.387 * absf(i), i % 2 * 0.292)
		p.tube(
			[Vector3.ZERO, foot, end - Vector3.UP * 0.446, end, end + Vector3.UP * 0.07],
			[0.182, 0.155, 0.13, 0.083, 0.002],
			col,
			6
		)
		var branch := end + Vector3(0.186, -0.191, 0.103)
		p.tube(
			[end - Vector3.UP * 0.608, branch, branch + Vector3.UP * 0.068],
			[0.091, 0.076, 0.003],
			col.lightened(0.083),
			5
		)


static func _arc(p, r: float, w: float, start: float, end: float, col: Color, n: int):
	var pts := []
	var widths := []
	for i in n + 1:
		var a := lerpf(start, end, float(i) / n)
		pts.append(Vector3(cos(a), sin(a), 0) * r)
		widths.append(w)
	p.tube(pts, widths, col, 7)


static func _gem(p, col: Color):
	var top := Vector3(0, 1.197, 0)
	var bottom := Vector3(0, -1.109, 0)
	for i in 6:
		var a := i * TAU / 6
		var b := (i + 1) * TAU / 6
		var u := Vector3(cos(a), 0, sin(a))
		var v := Vector3(cos(b), 0, sin(b))
		var near := u * 0.742 + Vector3.UP * 0.41
		var far := v * 0.742 + Vector3.UP * 0.41
		var low := (u + v) * 0.368 - Vector3.UP * 0.369
		var prev := Vector3(cos(a - PI / 6), 0, sin(a - PI / 6)) * 0.637 - Vector3.UP * 0.369
		p.triangle(top, near, far, col.lightened(0.44), Vector3.UP)
		p.triangle(near, low, far, col, u)
		p.triangle(prev, low, near, col.lightened(0.18), u)
		p.triangle(prev, bottom, low, col.darkened(0.19), Vector3.DOWN)


static func _tent(p, col: Color):
	p.tube([Vector3(0, 0, 0), Vector3(0, 1.836, 0)], [1.67, 1.611], Color("fff2c7"), 16)
	for i in 20:
		var a := i * TAU / 20
		var b := (i + 1) * TAU / 20
		var u := Vector3(cos(a), 0, sin(a))
		var v := Vector3(cos(b), 0, sin(b))
		var near := u * 2.013 + Vector3.UP * 1.82
		var far := v * 2.013 + Vector3.UP * 1.82
		var tint := col if i % 2 else Color("fff1cf")
		p.triangle(Vector3(0, 3.618, 0), near, far, tint, Vector3.UP)
		p.ball((u + v) * 0.984 + Vector3.UP * 1.817, Vector3(0.334, 0.29, 0.335), tint, Vector3.ZERO, 8)
	p.dot(Vector3(0, 3.6, 0), 0.211, LEMON)
	p.ball(Vector3(0, 0.154, 1.52), Vector3(0.631, 1.32, 0.223), Color("883f57"))


static func _flags(p):
	for i in 2:
		p.rod(Vector3(i * 8, 0, 0), Vector3(i * 8, 3.215, 0), 0.052, 0.071, STEM)
	for i in 10:
		var a := Vector3(0.8 * i, 3.106 - 0.721 * sin(PI * i / 10), 0)
		var b := Vector3(0.8 * (i + 1), 3.106 - 0.721 * sin(PI * (i + 1) / 10), 0)
		p.rod(a, b, 0.03, 0.03, Color.WHITE)
		p.triangle(a, b, (a + b) * 0.5 + Vector3(0, -0.791, 0.193), PETALS[i % 5], Vector3.BACK)
