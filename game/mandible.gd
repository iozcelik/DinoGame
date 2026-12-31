extends "res://game/skin.gd"

# Upper and lower jaws meet along longitudinal rows of the same head
# profile. Keep the palate, nostrils and eyes rigid as the chin swings.
const Book = preload("res://game/catalog.gd")
const Kind = Book.Friend
const LINING := Color("462e31")
const DENTINE := Color("e1cfab")


func snout(upper, profile: Array, animal):
	var shell = preload("res://game/skin.gd").new()
	var beak: bool = animal.kind == Kind.KANAT
	shell.contour(profile, animal.skin, animal.ivory, animal.spot, 32, 3, .82)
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
					part.indices.append_array([k - columns - 1, k - columns, k, k, k - 1, k - columns - 1])
	# Add the interior only after all exterior rings are indexed. The
	# triangle strips above require each previous ring to be contiguous.
	for i in range(1, count):
		var edge: Vector3 = shell.vertices[i * 32 + 30]
		line_mouth(upper, shell.vertices[(i - 1) * 32 + 30], edge)
		if animal.kind in [Kind.KOPUK, Kind.MAVIS] and edge.z > .19 and edge.x > .049:
			var length := .084 if animal.kind == Kind.MAVIS else .055
			teeth(upper, edge, length)


func line_mouth(upper, a: Vector3, b: Vector3):
	var other := Vector3(-1, 1, 1)
	for part in [self, upper]:
		var normal := Vector3.UP if part == self else Vector3.DOWN
		part.triangle(a, b, b * other, LINING, normal)
		part.triangle(a, b * other, a * other, LINING, normal)


func teeth(upper, edge: Vector3, length: float):
	# Short, rounded crowns sit inside the jaw, behind the edge of the snout.
	for side in [-1., 1.]:
		var p := edge * Vector3(side * .865, 1., 1.)
		var h := length * (.77 + .23 * sin(p.z * 31.))
		upper.rod(p + Vector3.UP * .019, p + Vector3(0, -h, -.011), length * .272, .009, DENTINE, 8)
		upper.dot(p + Vector3(0, -h, -.011), .009, DENTINE, 6)
		if edge.z < .905:
			var tip := p * Vector3(.84, 1., 1.) + Vector3.UP * h * .58
			rod(p * Vector3(.869, 1., 1.) - Vector3.UP * .012, tip, length * .19, .007, DENTINE, 7)
			dot(tip, .007, DENTINE, 6)


func mount(animal):
	var hinge := Node3D.new()
	hinge.position = Vector3(0, -.095, -.04)
	animal.head.add_child(hinge)
	# Both parts were modelled in skull coordinates.
	attach_skin(hinge, -hinge.position)
	animal.jaw = hinge
