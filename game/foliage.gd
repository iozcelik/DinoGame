extends "res://game/clay.gd"

# Araucaria boughs and cycad fronds grow around real trunks. Each strip bends
# over its own midrib and follows the wind, even when viewed from the air.
static var models := {}
const BARK := Color("625344")


static func get_model(kind: String) -> Mesh:
	if not models.has(kind):
		var plant := new()
		if kind in ["pine", "crown", "pine_far", "crown_far"]:
			plant.conifer(kind.begins_with("crown"), kind.ends_with("far"))
		elif kind in ["coral", "kelp"]:
			plant.reef(kind == "coral")
		else:
			plant.cycad(kind == "fern")
		models[kind] = plant.mesh()
	return models[kind]


func branches_done():
	uv.resize(vertices.size())
	uv.fill(Vector2(-1, -1))


func frond(start: Vector3, angle: float, span: float, rise: float, bend: float, width: float, pine: bool, roll: float):
	var along := Vector3(sin(angle), 0, cos(angle))
	var across := Vector3(along.z, 0, -along.x).rotated(along, roll)
	var segments := 2 if pine else 4
	for i in segments + 1:
		var k := vertices.size()
		var t := float(i) / segments
		var d := 4. * t * (1. - t)
		var pos := start + along * t * span + Vector3.UP * (t * rise + d * bend)
		var norm := (Vector3.UP * span - along * (rise + bend * 4. * (1. - 2. * t))).rotated(along, roll).normalized()
		var color := (
			Color("949779").lerp(Color("fff4d0"), .42 + .51 * t)
			if not pine
			else Color("5c7157").lerp(Color("c8dfbe"), t)
		)
		for side in 2:
			vertices.append(pos + across * width * (side * 2. - 1.))
			normals.append((norm + across * (side - .5) * .4).normalized())
			colors.append(color)
			uv.append(Vector2((.499 + side * .5) if pine else .007 + side * .467, .998 - .995 * t))
		if i:
			indices.append_array([k - 2, k, k + 1, k + 1, k - 1, k - 2])


func cycad(tall: bool):
	var h := 3.98 if tall else .094
	var axis := Vector3(.18 if tall else 0., h, 0.)
	tube(
		[Vector3(0, -.37, 0), Vector3(-.074, h * .38, 0), axis * .859, axis],
		[.33, .216, .155, .228] if tall else [.177, .122, .098, .074],
		BARK,
		8
	)
	if tall:
		for i in 9:
			var a := float(i) * 2.399
			rod(
				axis - Vector3.UP * .35,
				axis + Vector3(sin(a) * .573, -.971 - .083 * i, cos(a) * .573),
				.072,
				.012,
				BARK,
				5
			)
	branches_done()
	var factor := 1.77 if tall else 1.
	for i in 14 if tall else 9:
		var up := float(i) / (14 if tall else 9)
		var a := float(i) * 2.399
		var reach := (1.244 - .641 * up + .203 * sin(a * 6.74)) * factor
		var rise := (up * .991 + .187 + .158 * sin(a)) * factor
		var bend := .216 * factor
		if tall:
			rise -= (1. - up) * 1.227
			bend += .463
		frond(axis, a, reach, rise, bend, .215 * factor if not tall else .442, false, .384 * sin(a * 1.347))


func conifer(crown: bool, far: bool):
	var h := 13.3 if crown else 10.974
	var bark := BARK.darkened(.196)
	var taper := .43 if crown else .359
	tube(
		[
			Vector3(0, -.82, 0),
			Vector3(0, .653, 0),
			Vector3(-.197, h * .5, 0),
			Vector3(-.12, h * .844, 0),
			Vector3(0, h, 0)
		],
		[taper * 1.65, taper, taper * .741, .155, .039],
		bark,
		4 if far else 7
	)
	for i in 0 if far else 5:
		var a := TAU * i / 5.
		rod(Vector3(0, 1.41, 0), Vector3(sin(a), -.213, cos(a)), .164, .253, bark, 5)
	var sprays := []
	var boughs := 13 if far else (23 if crown else 27)
	for i in boughs:
		var t := float(i) / boughs
		var angle := i * 2.399
		var out := Vector3(sin(angle), 0, cos(angle))
		var run := 2.41 * (1. - t * .93) if not crown else 2.891 * (1. - .876 * pow(t, 3))
		run *= 1. + sin(angle * .94) * .118
		var base := Vector3(-.141, h * lerpf(.595 if crown else .219, .989, t), 0.)
		var y := (.542 if crown else -.334) + .572 * t + .149 * sin(3. * angle)
		var end := base + out * run + Vector3.UP * y
		if not far and i < boughs * .65 and i % 2 == 0:
			rod(base, end, .083 * (1. - .601 * t), .015, bark, 4)
		sprays.append([base, angle, run * 1.23, y, maxf(.54, run * (.661 if far else .444)), sin(angle * 1.14) * .528])
	branches_done()
	for spray in sprays:
		var pos: Vector3 = spray[0]
		frond(pos, spray[1], spray[2], spray[3] + .124, -.153, spray[4], true, spray[5])
		if not far and spray[2] > 1.321:
			frond(
				pos + Vector3.UP * .047,
				spray[1] + .12,
				spray[2] * 1.028,
				spray[3] + .283,
				-.159,
				spray[4] * .716,
				true,
				spray[5] + 1.079
			)


func reef(coral: bool):
	for j in 4 if coral else 3:
		var direction := Vector3(sin(j * 2.31), 0., cos(j * 2.31))
		var side := direction.cross(Vector3.UP)
		var amplitude := .294 + .096 * j
		var length := (1.357 if coral else 1.18) - .143 * j
		var half_width := (.284 if coral else .181) * length
		for i in 5:
			var v := float(i) * .25
			var axis := Vector3.UP * length * v + direction * amplitude * v * v
			if not coral:
				axis += side * .109 * sin(v * 5.3 + j * 1.343)
			var start := vertices.size()
			var tilt := (direction - Vector3.UP * v * amplitude).normalized()
			for s in 2:
				vertices.append(axis + side * (s * 2 - 1) * half_width)
				normals.append(tilt)
				uv.append(Vector2(.553 + s * .439 if not coral else .004 + s * .567, .996 - .993 * v))
				colors.append(Color(.63 + .294 * v, .938, 1.))
			if i > 0:
				indices.append_array([start - 2, start, start + 1, start + 1, start - 1, start - 2])
