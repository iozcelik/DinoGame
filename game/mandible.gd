extends "res://game/skin.gd"

# Upper and lower jaws meet along longitudinal rows of the same head
# profile. Keep the palate, nostrils and eyes rigid as the chin swings.
const Book = preload("res://game/catalog.gd")
const Kind = Book.Friend
# The last channel controls the strength of the scale texture in skin.gdshader.
const LINING := Color("462e3166")
const TONGUE := Color("80505457")
const DENTINE := Color("d8c4a31e")
const TONGUE_PROFILE := [-1., -.61, -.37, 0., .37, .61, 1.]


func snout(upper, profile: Array, animal):
	var shell = preload("res://game/skin.gd").new()
	var beak: bool = animal.kind == Kind.KANAT
	# Keep the high arch of the sauropod from folding under its cheek.
	var planes := []
	if animal.kind == Kind.MINNOS or animal.kind > Book.S.ARCHELON:
		planes.resize(profile.size())
		planes.fill(0.)
	shell.contour(profile, animal.skin, animal.ivory, animal.spot, 32, 3, .82, planes)
	var count: int = shell.vertices.size() / 32
	for i in count:
		var idx: int = i * 32
		# Angles -22.5° and 202.5° are the left and right edges.
		for is_lower in [false, true]:
			var part = self if is_lower else upper
			var columns := 13 if is_lower else 21
			for j in columns:
				var src: int = idx + ((18 if is_lower else 30) + j) % 32
				var p: Vector3 = shell.vertices[src]
				var color: Color = shell.colors[src]
				if beak:
					color = color.lerp(Color("c8884e"), smoothstep(.19, .38, p.z))
				var k: int = part.vertices.size()
				part.vertices.append(p)
				part.normals.append(shell.normals[src])
				part.colors.append(color)
				if i > 0 and j > 0:
					part.indices.append_array([k - columns - 1, k - 1, k, k, k - columns, k - columns - 1])
	# Add the interior only after all exterior rings are indexed. The
	# triangle strips above require each previous ring to be contiguous.
	for i in range(1, count):
		var edge: Vector3 = shell.vertices[i * 32 + 30]
		var prior: Vector3 = shell.vertices[(i - 1) * 32 + 30]
		line_mouth(upper, prior, edge)
		if animal.kind in [Kind.KOPUK, Kind.MAVIS] and edge.z > .19 and edge.x > .049:
			var length := .084 if animal.kind == Kind.MAVIS else .055
			teeth(upper, prior, edge, length)
		elif animal.group == Book.G.HUNTER and animal.kind != Kind.BONCUK and edge.z > .21 and edge.x > .042:
			teeth(upper, prior, edge, .078 if animal.kind in [Book.S.SPINOSAURUS, Book.S.BARYONYX] else .089)
		elif animal.kind in [Book.S.VELOCIRAPTOR, Book.S.DEINONYCHUS] and edge.z > .25 and edge.x > .045:
			teeth(upper, prior, edge, .048)


func line_mouth(upper, a: Vector3, b: Vector3):
	var other := Vector3(-1, 1, 1)
	upper.triangle(a, b * other, b, LINING, Vector3.DOWN)
	upper.triangle(a, a * other, b * other, LINING, Vector3.DOWN)
	# A shallow tongue follows the inside of the lower jaw. Keep it behind
	# the teeth and taper it where the mouth narrows to a beak.
	for row in 2:
		var edge := a if row == 0 else b
		var h := minf(.037, edge.x * .16) * smoothstep(-.08, .26, edge.z)
		var start := vertices.size()
		for u: float in TONGUE_PROFILE:
			var curve := 1. - smoothstep(.06, .61, absf(u))
			var k := vertices.size()
			vertices.append(Vector3(u * edge.x, edge.y + h * curve, edge.z))
			normals.append(Vector3(u * curve, 1., 0.).normalized())
			colors.append(LINING.lerp(TONGUE, curve))
			if row > 0 and k > start:
				var j := k - TONGUE_PROFILE.size()
				indices.append_array([j - 1, j, k, k, k - 1, j - 1])


func teeth(upper, prior: Vector3, edge: Vector3, length: float):
	# Offset the rows. The lower crowns fit inside the upper arch, in
	# the gaps between its teeth. Shorten and set back the front teeth.
	var r := minf(length * .288, minf(edge.distance_to(prior) * .34, edge.x * .141))
	var h := length * (.88 + .12 * sin(edge.z * 31.)) * lerpf(.57, 1., smoothstep(.18, .52, edge.z))
	var front := 1. - smoothstep(.08, .245, edge.x)
	for side in [-1., 1.]:
		var p := edge * Vector3(.828 * side, 1., 1.)
		p.z -= r * front * 1.24
		_crown(upper, p, -h * (1. - .35 * front), r)
		if edge.z < .975:
			p = edge.lerp(prior, .48) * Vector3(.696 * side, 1., 1.)
			_crown(self, p, h * .61, r * .71)


func tip_teeth(upper, edge: Vector3):
	# Small premaxillary crowns continue around the blunt tip of the snout.
	for side in [-1., 1.]:
		var at := Vector3(0., edge.y, edge.z)
		_crown(upper, at + Vector3(.032 * side, 0., -.01), -.059, .021)
		_crown(self, at + Vector3(.043 * side, .004, -.037), .035, .014)
		_crown(self, at + Vector3(.107 * side, .009, -.045), .039, .016)


func _crown(part, root: Vector3, height: float, radius: float):
	# Curve gently toward the throat and round the tip.
	var axis := Vector3.UP * height
	var bend := Vector3.FORWARD * radius * .68
	part.tube(
		[
			root - axis * .29,
			root + axis * .29,
			root + axis * .73 + bend * .38,
			root + axis * .94 + bend * .81,
			root + axis + bend
		],
		[radius, radius * .96, radius * .648, radius * .399, .001],
		DENTINE,
		8
	)


func mount(animal):
	var hinge := Node3D.new()
	hinge.position = Vector3(0, -.095, -.04)
	animal.head.add_child(hinge)
	# Both parts were modelled in skull coordinates.
	attach_skin(hinge, -hinge.position)
	animal.jaw = hinge
