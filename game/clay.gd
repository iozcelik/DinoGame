extends RefCounted

const SURFACE = preload("res://game/clay.gdshader")
var vertices := PackedVector3Array()
var normals := PackedVector3Array()
var colors := PackedColorArray()
var uv := PackedVector2Array()
var indices := PackedInt32Array()
static var spheres := {}
static var shared_material: ShaderMaterial


static func material() -> ShaderMaterial:
	if not shared_material:
		shared_material = ShaderMaterial.new()
		shared_material.shader = SURFACE
	return shared_material


static func sphere_data(steps: int) -> Array:
	if not spheres.has(steps):
		var sphere := SphereMesh.new()
		sphere.radial_segments = steps
		sphere.rings = maxi(3, steps / 2 - 1)
		sphere.height = 2.0
		sphere.radius = 1.0
		spheres[steps] = sphere.get_mesh_arrays()
	return spheres[steps]


func ball(pos: Vector3, radii: Vector3, color: Color, rot := Vector3.ZERO, steps := 16):
	var data := sphere_data(steps)
	var basis := Basis.from_euler(rot)
	var base := vertices.size()
	for v: Vector3 in data[Mesh.ARRAY_VERTEX]:
		vertices.push_back(pos + basis * (v * radii))
		normals.push_back(basis * (v / radii).normalized())
		colors.push_back(color)
	for i: int in data[Mesh.ARRAY_INDEX]:
		indices.push_back(base + i)


func dot(pos: Vector3, radius: float, color: Color, steps := 10):
	ball(pos, Vector3.ONE * radius, color, Vector3.ZERO, steps)


func tube(
	path: PackedVector3Array,
	radii: PackedFloat32Array,
	color: Color,
	steps := 12,
	flat := 1.0,
	stripe := Color.TRANSPARENT
):
	var ax := Vector3.RIGHT
	if absf((path[1] - path[0]).normalized().dot(ax)) > 0.85:
		ax = Vector3.BACK
	for i in path.size():
		var before := maxi(0, i - 1)
		var after := mini(i + 1, path.size() - 1)
		var tangent := (path[after] - path[before]).normalized()
		var ay := tangent.cross(ax).normalized()
		ax = ay.cross(tangent)
		var slope := (radii[after] - radii[before]) / maxf(0.0001, path[before].distance_to(path[after]))
		var base := vertices.size()
		for j in steps:
			var angle := TAU * j / steps
			var x := cos(angle)
			var y := sin(angle)
			var outward := ax * x + ay * y * flat
			vertices.push_back(path[i] + outward * radii[i])
			normals.push_back((ax * x + ay * y / flat - tangent * slope).normalized())
			colors.push_back(stripe if stripe.a > 0.0 and y < -0.45 else color)
			if i > 0:
				var a := base + j
				var b := base + (j + 1) % steps
				indices.append_array([a - steps, a, b, b, b - steps, a - steps])


func rod(a: Vector3, b: Vector3, r1: float, r2: float, color: Color, n := 10):
	tube([a, b], [r1, r2], color, n)


func triangle(a: Vector3, b: Vector3, c: Vector3, color: Color, up := Vector3.UP):
	var base := vertices.size()
	var normal := (b - a).cross(c - a).normalized()
	if up.dot(normal) < 0:
		normal = -normal
	vertices.append_array([a, b, c])
	normals.append_array([normal, normal, normal])
	colors.append_array([color, color, color])
	indices.append_array([base, base + 1, base + 2])


# On Android with ARM translation the RGBA8 vertex packer can repeat the
# first two channels (R,G,R,G). Keep all four components, including the
# terrain shadow and the strength of the scales on the animals.
static func tinted_mesh(data: Array, tints: PackedColorArray) -> ArrayMesh:
	var result := ArrayMesh.new()
	var flags := Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT
	data[Mesh.ARRAY_CUSTOM0] = tints.to_byte_array().to_float32_array()
	result.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, data, [], {}, flags)
	return result


func mesh() -> ArrayMesh:
	var data := []
	data.resize(Mesh.ARRAY_MAX)
	data[Mesh.ARRAY_VERTEX] = vertices
	data[Mesh.ARRAY_NORMAL] = normals
	if not uv.is_empty():
		data[Mesh.ARRAY_TEX_UV] = uv
	data[Mesh.ARRAY_INDEX] = indices
	var result := tinted_mesh(data, colors)
	result.surface_set_material(0, material())
	return result


func attach(parent: Node, at := Vector3.ZERO) -> MeshInstance3D:
	var obj := MeshInstance3D.new()
	obj.mesh = mesh()
	obj.position = at
	parent.add_child(obj)
	return obj
