extends RefCounted

# Small field props, built once per material through Props.get_mesh.
const AMBER := Color("eb9d3d")
const IVORY := Color("fff4c0")
const TEAL := Color("12514e")
const SKY := Color("7bd7ee")


static func band(p, radius: float, thickness: float, z: float, color: Color, n := 28):
	var path := PackedVector3Array()
	var widths := PackedFloat32Array()
	for i in n + 1:
		var angle := TAU * i / n
		path.append(Vector3(sin(angle) * radius, cos(angle) * radius, z))
		widths.append(thickness)
	p.tube(path, widths, color, 7)


static func model(p, key: String, color: Color):
	match key:
		"target":
			# A banded piece of amber. The eye of the target is painted on
			# its cut face. No red marker or targeting ring goes on an animal.
			for i in 11:
				var a := i * TAU / 11.
				var n := Vector3(sin(a), cos(a), 0)
				var shade := AMBER.lerp(Color("99512d"), .21 + .236 * cos(3.91 * i))
				p.rod(n * .46, n * (.883 + .113 * cos(i * 3.)) - Vector3.BACK * .04, .32, .123, shade, 5)
			p.ball(Vector3.ZERO, Vector3(.826, .826, .424), TEAL, Vector3.ZERO, 20)
			band(p, .686, .056, .25, AMBER)
			band(p, .477, .085, .35, IVORY)
			p.ball(Vector3.BACK * .402, Vector3(.256, .256, .088), AMBER)
			p.dot(Vector3(-.063, .062, .474), .048, IVORY)
		"shard":
			p.rod(Vector3(.01, -.24, 0), Vector3(.064, .29, .046), .196, .06, color, 5)
			p.rod(Vector3(.01, -.24, 0), Vector3(0, -.287, .02), .196, .012, color.darkened(.19), 5)
		"gust":
			# A soft curved ribbon, lit along its leading edge.
			for j in 2:
				var points := PackedVector3Array()
				var widths := PackedFloat32Array()
				for i in 15:
					var t := PI * i / 14.
					points.append(Vector3(-.656 * cos(t), sin(t) * .34 - j * .145, sin(t) * .61 - j * .38))
					widths.append((.009 + .082 * sin(t)) * (1. if j == 0 else .43))
				p.tube(points, widths, color if j == 0 else IVORY, 7)
		"wave":
			band(p, .721, .042, 0, color)
			band(p, .53, .027, -.135, IVORY)
			for i in 9:
				var a := i * TAU / 9.
				p.rod(
					Vector3(.62 * sin(a), .62 * cos(a), 0),
					Vector3(.53 * sin(a), .53 * cos(a), -.35),
					.023,
					.005,
					color,
					5
				)
		"shield":
			band(p, 1.38, .07, 0, color)
			band(p, 1.218, .026, 0, IVORY)
			var path := PackedVector3Array()
			var widths := PackedFloat32Array()
			for v in [
				Vector2(0, .76),
				Vector2(.62, .534),
				Vector2(.56, -.26),
				Vector2(.38, -.576),
				Vector2(0, -.834),
				Vector2(-.38, -.576),
				Vector2(-.56, -.26),
				Vector2(-.62, .534),
				Vector2(0, .76)
			]:
				path.append(Vector3(v.x, v.y, 0))
				widths.append(.075)
			p.tube(path, widths, color, 8)
		"drink":
			for i in 5:
				p.dot(Vector3(.149 * sin(i * 3.), .094 * i, .178 * cos(i * 2.)), .087 + .039 * sin(i * 4.), SKY, 8)
			p.ball(Vector3.ZERO, Vector3(.207, .281, .207), Color("54bdd9"), Vector3.ZERO, 14)
			p.rod(Vector3.UP * .15, Vector3.UP * .454, .177, .019, SKY, 11)
			p.dot(Vector3(.121, .053, .135), .047, Color("fffce3"), 9)
		"fronds":
			for i in 6:
				var a := TAU * i / 6.
				var tint := Color("519349") if i % 2 else Color("a1bc56")
				var v := Vector3(cos(a), .316 + .134 * sin(i * 3.1), sin(a))
				p.tube([Vector3.ZERO, v * .25, v * .418, v * .536], [.019, .142, .102, .002], tint, 9, .24)
			for j in 3:
				p.dot(Vector3(.13 * cos(j * 2.1), .126, .13 * sin(j * 2.1)), .097, Color("ce7833"), 9)
		"snack":
			p.rod(Vector3(-.48, 0, 0), Vector3(.142, 0, 0), .065, .098, IVORY, 12)
			for s in [-1., 1.]:
				p.dot(Vector3(-.489, s * .057, 0), .086, IVORY, 12)
			p.ball(Vector3(.159, 0, 0), Vector3(.376, .235, .228), Color("b56b37"))
			p.ball(Vector3(.164, .061, 0), Vector3(.32, .189, .229), Color("d79245"))
		"perch":
			var bark := Color("76573b")
			p.tube(
				[
					Vector3(-1.67, -14., 1.6),
					Vector3(-1.16, -6.93, 1.27),
					Vector3(-.25, -3.2, .32),
					Vector3(-.66, -1.19, .22),
					Vector3(0, -.22, 0),
					Vector3(1.68, -.16, .25)
				],
				[.934, .71, .51, .39, .229, .08],
				bark,
				12,
				1.,
				Color("503d29")
			)
			for i in 6:
				var a := i * 2.4
				var start := Vector3(-.51, -2.43 + i * .348, .162)
				var tip := start + Vector3(1.96 * cos(a), .53, 1.6 * sin(a))
				p.rod(start, tip, .217, .048, bark, 8)
				for j in 8:
					var angle := j * TAU / 8.
					var offset := Vector3(cos(angle), .054, sin(angle))
					var tint := Color("577b40").lightened((i % 3) * .074)
					p.tube(
						[tip, tip + offset * .536 + Vector3.UP * .22, tip + offset * 1.423 - Vector3.UP * .23],
						[.05, .284, .004],
						tint,
						9,
						.21
					)
