extends RefCounted

# Small reusable meshes, scattered in batches by Island. Vertex colours encode
# the dark root, lit tips and different ages of each rosette.
const BARK := Color("654530")


static func blade(p, start: Vector3, end: Vector3, side: Vector3, tone: Color, bend: float):
	var center := start.lerp(end, 0.47) + Vector3.UP * bend
	var a := center + side
	var b := center - side
	p.triangle(start, a, center + Vector3.UP * side.length() * 0.26, tone.darkened(0.16))
	p.triangle(start, center + Vector3.UP * side.length() * 0.26, b, tone.darkened(0.24))
	p.triangle(a, end, center + Vector3.UP * side.length() * 0.26, tone.lightened(0.12))
	p.triangle(center + Vector3.UP * side.length() * 0.26, end, b, tone)


static func frond(p, start: Vector3, angle: float, length: float, rise: float, tone: Color, segments: int):
	var v := Vector3(sin(angle), 0, cos(angle))
	var along := Vector3(-v.z, 0, v.x)
	var prior := start
	for j in range(1, segments + 1):
		var t := float(j) / segments
		var mid := start + v * t * length + Vector3.UP * (rise * t + length * 0.428 * sin(PI * t))
		var size := length * (0.055 + 0.174 * sin(PI * t)) * (1.0 - 0.34 * t)
		var tip := v * length * (0.07 + 0.23 * t)
		for s in [-1, 1]:
			var end: Vector3 = mid + tip + along * size * s + Vector3.DOWN * size * 0.619
			var delta: Vector3 = along * (0.026 * length) * s
			var shade := tone.lightened(t * 0.173) if s == 1 else tone
			p.triangle(prior, mid, end, shade)
			p.triangle(prior, end, prior.lerp(end, 0.86) + delta - v * (length * 0.086), shade.darkened(0.11))
		var width := along * length * 0.02
		p.triangle(prior + width, mid, prior - width, tone.lightened(0.16))
		prior = mid


static func tree_fern(p, tone: Color):
	var top := Vector3(0.413, 3.441, 0)
	p.tube(
		[Vector3(0, -0.412, 0), Vector3(0.018, 0.443, 0), Vector3(0.057, 1.41, 0), Vector3(0.253, 2.36, 0), top],
		[0.376, 0.286, 0.238, 0.213, 0.251],
		BARK,
		9
	)
	for i in 8:
		var rise := i * 0.298
		p.ball(
			top - Vector3(rise * 0.159, rise, 0),
			Vector3(0.263, 0.102, 0.259),
			BARK.lightened(0.074),
			Vector3(0, 0, -0.174),
			7
		)
	for i in 15:
		var angle := i * 2.399
		var height := -1.02 + 0.165 * i
		frond(p, top, angle, 2.282 - 0.066 * i, height, tone.darkened(0.255 - 0.016 * i), 9)


static func cycad(p, tone: Color):
	for i in 9:
		var a := i * 2.399
		frond(p, Vector3(0, 0.048, 0), a, 0.958 - 0.054 * i, 0.064 + 0.118 * i, tone.darkened((9 - i) * 0.027), 4)


static func tuft(p, tone: Color, kelp := false):
	for i in 13:
		var a := i * 2.399
		var v := Vector3(sin(a), 0, cos(a))
		var start := v * (0.1 + (i % 4) * 0.078) - Vector3.UP * 0.055
		var height := (0.28 + 0.059 * (i % 7)) * (2.3 if kelp else 1.0)
		var end := start + v * (0.19 + 0.074 * (i % 4)) + Vector3.UP * height
		var side := Vector3(v.z, 0, -v.x) * (0.117 if kelp else 0.036)
		if kelp:
			blade(p, start, end, side, tone.lightened(0.039 * (i % 3)), 0.087)
		else:
			var mid := start.lerp(end, 0.55) + Vector3.UP * 0.061
			p.triangle(start - side, start + side, mid + side, tone.darkened(0.31), v)
			p.triangle(start - side, mid + side, mid - side, tone.darkened(0.26), v)
			p.triangle(mid - side, mid + side, end, tone.lightened((i % 3) * 0.038), v)


static func conifer(p, tone: Color):
	p.tube(
		[Vector3(0, -0.688, 0), Vector3(0, 0.39, 0), Vector3(0.081, 3.01, 0), Vector3(0.047, 6.73, 0)],
		[0.481, 0.314, 0.194, 0.023],
		BARK,
		9
	)
	for i in 6:
		var a := 2.391 * i
		p.rod(Vector3(0, 0.71, 0), Vector3(sin(a), -0.154, cos(a)) * 0.881, 0.19, 0.055, BARK, 6)
	for layer in 8:
		var origin := Vector3(0.06, 1.72 + layer * 0.663, 0)
		var radius := 2.181 - 0.227 * layer
		for j in 8:
			var a := 0.785398 * j + layer * 2.2
			var axis := Vector3(sin(a), 0, cos(a))
			var ortho := Vector3(axis.z, 0, -axis.x)
			var end := origin + axis * radius * (0.94 + 0.11 * sin(a * 13))
			var hub := origin.lerp(end, 0.51) + Vector3.UP * 0.31
			var shade := tone.darkened(0.382 - layer * 0.047)
			for side in [-1.0, 1.0]:
				var tip := end + Vector3.UP * (0.29 + 0.139 * sin(12 * a))
				var edge: Vector3 = origin.lerp(end, 0.694) + ortho * radius * side * 0.318 - Vector3.UP * 0.052
				p.triangle(origin, hub, edge, shade.darkened(0.17))
				p.triangle(hub, tip, edge, shade.lightened(0.056))
				p.triangle(hub, edge, edge + axis * 0.42 + Vector3.UP * 0.165, shade)
				p.triangle(hub, edge + axis * 0.39, tip, shade)
			p.triangle(origin, origin + Vector3.DOWN * 0.103, end, BARK)
	p.rod(Vector3(0, 6.06, 0), Vector3(0, 7.31, 0), 0.451, 0.007, tone, 7)


static func outcrop(p, color: Color, big := false):
	var n := 12 if big else 9
	var radius := 2.13 if big else 0.72
	var height := 3.852 if big else 0.783
	var rows := []
	var levels := [-0.37, 0.16, 0.27, 0.307, 0.61, 0.731, 0.791, 0.946, 1.0] if big else [-0.28, 0.271, 0.776, 1.0]
	var radii := [0.99, 0.92, 0.89, 0.93, 0.86, 0.828, 0.873, 0.754, 0.677] if big else [1.042, 1.0, 0.72, 0.341]
	for i in levels.size():
		var row := []
		for j in n:
			var a := TAU * j / n
			var r: float = radius * radii[i] * (1.0 + 0.13 * cos(3 * a + 0.73) + 0.071 * sin(j * 7.17 + i * 0.323))
			row.append(
				Vector3(
					sin(a) * r,
					height * (levels[i] + 0.053 * sin(a * 2 + i * 0.128) + 0.034 * cos(a)),
					cos(a) * r * 0.91
				)
			)
		rows.append(row)
		if i == 0:
			continue
		for j in n:
			var nxt := (j + 1) % n
			var outer := Vector3(sin(j * TAU / n), 0.207, cos(j * TAU / n))
			var value := color.darkened(0.263 * (1.0 - float(i) / levels.size()))
			if big and i in [3, 6]:
				value = value.darkened(0.23)
			if j % 4 == 0:
				value = value.lightened(0.09)
			p.triangle(rows[i - 1][j], row[j], row[nxt], value, outer)
			p.triangle(rows[i - 1][j], row[nxt], rows[i - 1][nxt], value.darkened(0.038), outer)
	var ridge_color := color.lightened(0.073)
	if big:
		ridge_color = ridge_color.lerp(Color("709244"), 0.671)
	for j in n:
		p.triangle(rows[-1][j], rows[-1][(j + 1) % n], Vector3(0, height * 1.057, 0), ridge_color)


static func shrub(p, col: Color):
	for i in 39:
		var a := i * 2.399
		var origin := Vector3.UP * 0.116
		var spread := Vector3(sin(a), 0, cos(a))
		var to := spread * (0.793 - 0.013 * i) + Vector3.UP * (0.25 + i * 0.024)
		blade(
			p,
			origin,
			to + spread * 0.421,
			Vector3(spread.z, 0, -spread.x) * (0.116 + 0.018 * (i % 5)),
			col.darkened(0.36 - i * 0.009),
			0.36
		)


static func bloom(p, col: Color):
	var center := Vector3(0, 1.03, 0)
	p.tube([Vector3.ZERO, Vector3(0.041, 0.46, 0), center], [0.051, 0.037, 0.021], Color("598337"), 8)
	for i in 6:
		var a := 2.4 * i
		var axis := Vector3(sin(a), 0, cos(a))
		var edge := axis * 0.56 + Vector3.UP * (0.08 + 0.077 * i)
		blade(p, Vector3(0, 0.06 * i, 0), edge, Vector3(axis.z, 0, -axis.x) * 0.148, Color("72a13a"), 0.254)
	var normal := Vector3(0, 0.759, 0.651)
	for i in 17:
		var a := i * 2.399
		var axis := Vector3(sin(a), cos(a) * 0.651, -cos(a) * 0.759)
		var tip := center + axis * (0.588 - i * 0.014) + normal * (i * 0.018)
		blade(p, center, tip, axis.cross(normal) * 0.145, col.lightened(i * 0.02), 0.085)
	p.dot(center + normal * 0.134, 0.148, Color("ffcd32"), 13)
	for i in 8:
		var a := i * 0.7854
		p.dot(
			center + normal * 0.189 + Vector3(sin(a), cos(a) * 0.651, -cos(a) * 0.759) * 0.151,
			0.043,
			Color("f49025"),
			7
		)


static func feather(p, tint: Color):
	var stem := Vector3(-0.23, 0.14, 0)
	for i in 14:
		var t := (i + 1.0) / 14.0
		var tip := Vector3(0.61 * t * t - 0.23, 0.14 + t * 1.37, 0.093 * t)
		var width := sin(PI * t) * 0.31
		for side in [-1.0, 1.0]:
			var v := Vector3(width * side, 0.16 - 0.37 * width * side, 0.047)
			var color := tint.lightened(0.15 * t if side == 1 else 0.27 * t)
			p.triangle(stem, tip, tip + v, color, Vector3.BACK)
			p.triangle(stem, tip + v, stem + v * 0.92, color, Vector3.BACK)
		p.rod(stem, tip, 0.018, 0.015, Color("fff5d7"), 6)
		stem = tip


static func ray(p, col: Color):
	var back := col.darkened(0.22)
	p.ball(Vector3.ZERO, Vector3(0.266, 0.174, 0.542), back, Vector3.ZERO, 15)
	for s in [-1.0, 1.0]:
		p.tube(
			[
				Vector3.ZERO,
				Vector3(0.342 * s, 0.019, -0.043),
				Vector3(0.716 * s, 0.038, -0.129),
				Vector3(0.996 * s, 0.176, -0.24)
			],
			[0.516, 0.376, 0.176, 0.006],
			col,
			12,
			0.18
		)
		p.dot(Vector3(0.125 * s, 0.131, 0.31), 0.044, Color("122f40"))
	p.rod(Vector3(0, 0, -0.451), Vector3(0, 0.15, -1.23), 0.038, 0.009, back)


static func jelly(p, col: Color):
	p.tube(
		[Vector3.ZERO, Vector3.UP * 0.216, Vector3.UP * 0.356, Vector3.UP * 0.42],
		[0.463, 0.406, 0.229, 0.001],
		col.lightened(0.23),
		18
	)
	p.ball(Vector3.ZERO, Vector3(0.464, 0.085, 0.464), col, Vector3.ZERO, 14)
	for i in 9:
		var o := Vector3(sin(i * 0.699) * 0.292, 0, cos(i * 0.699) * 0.292)
		p.tube(
			[
				o,
				o + Vector3(0.079, -0.223, -0.09),
				o + Vector3(-0.1, -0.452, 0.02),
				o + Vector3(0, -0.636 - 0.097 * (i % 3), 0.088)
			],
			[0.043, 0.04, 0.029, 0.004],
			col.lightened(0.46),
			7
		)


static func peak(p, col: Color):
	var rings := []
	for layer in 7:
		var row := []
		for j in 24:
			var a := TAU * j / 24
			var r := pow(1.0 - layer * 0.138, 1.64) * 2.78 + 0.47
			r *= 1.0 + 0.092 * cos(7 * a + 0.18 * layer) + 0.098 * cos(11 * a - 0.03 * layer)
			var height := layer * 0.492 - 0.357 + sin(4 * a) * 0.063 + 0.045 * cos(a * 13 + layer)
			if layer == 6:
				r *= 0.571
				height -= 0.34
			row.append(Vector3(sin(a) * r, height, cos(a) * r))
		rings.append(row)
		if layer == 0:
			continue
		for j in 24:
			var next := (j + 1) % 24
			var normal := Vector3(sin(TAU * j / 24), 0.41, cos(TAU * j / 24))
			var color := col.lerp(Color("75544a"), 0.52 - 0.074 * layer).darkened(0.06 * (j % 3))
			if layer == 6:
				color = Color("71534c")
			elif layer == 5 and j % 4 != 2:
				color = color.lerp(Color("dfb878"), 0.48)
			p.triangle(rings[layer - 1][j], row[j], row[next], color, normal)
			p.triangle(rings[layer - 1][j], row[next], rings[layer - 1][next], color.lightened(0.063), normal)
	for j in 24:
		p.triangle(Vector3(0, 2.21, 0), rings[6][j], rings[6][(j + 1) % 24], Color("564745"))


# Asymmetric rock strata. Each ridge is reused at different angles so the
# silhouette changes as the camera turns without a high draw-call cost.
static func ridge(p, tint: Color):
	var last := []
	for i in 6:
		var row := []
		var h := float(i) / 5.0
		for j in 22:
			var a := TAU * j / 22.0
			var folded := 0.18 * sin(7 * a + h) + 0.14 * cos(3 * a - h) + 0.054 * sin(13 * a)
			var r := 3.4 * (1.0 - h) * (1.0 + folded)
			row.append(Vector3(r * sin(a) + 0.72 * h, h * 3.86 - 0.51 + folded * r * 0.49, r * cos(a) * 0.84))
		if i > 0:
			for j in 22:
				var k := (j + 1) % 22
				var tone := tint.lightened(h * 0.139).darkened(0.1 * (j % 3))
				p.triangle(last[j], row[j], last[k], tone)
				if i < 5:
					p.triangle(row[j], row[k], last[k], tone.lightened(0.049))
		last = row


static func fish(p, tint: Color):
	# The fins flare away from the flank, with a narrow tail stock and a forked tail.
	var upper := tint.darkened(0.27)
	var cream := Color("ffe9b5")
	p.tube(
		[
			Vector3(-0.48, 0, 0),
			Vector3(-0.31, 0, 0),
			Vector3(-0.04, 0, 0),
			Vector3(0.23, 0, 0),
			Vector3(0.39, 0, 0),
			Vector3(0.478, -0.034, 0)
		],
		[0.039, 0.094, 0.186, 0.163, 0.092, 0.021],
		tint,
		13,
		0.79,
		cream
	)
	for side in [-1.0, 1.0]:
		var edge := Vector3(-0.704, side * 0.232, 0)
		p.triangle(Vector3(-0.413, 0.031 * side, 0), edge, Vector3(-0.556, 0, 0), upper, Vector3.BACK)
		p.triangle(Vector3(-0.446, 0, 0), edge, Vector3(-0.382, 0.041 * side, 0), tint.lightened(0.13), Vector3.BACK)
		p.dot(Vector3(0.319, 0.035, 0.094 * side), 0.054, cream, 8)
		p.dot(Vector3(0.327, 0.041, 0.121 * side), 0.036, Color("142c38"), 8)
		var base := Vector3(0.105, -0.032, 0.117 * side)
		p.triangle(
			base,
			base + Vector3(-0.256, -0.116, 0.127 * side),
			base + Vector3(-0.177, 0.055, 0.009 * side),
			tint.lightened(0.17)
		)
	p.triangle(Vector3(0.107, 0.139, 0), Vector3(-0.205, 0.281, 0), Vector3(-0.316, 0.071, 0), upper, Vector3.BACK)
	p.triangle(Vector3(0.067, 0.161, 0), Vector3(-0.108, 0.283, 0), Vector3(-0.232, 0.119, 0), tint, Vector3.BACK)
