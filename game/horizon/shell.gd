extends Node3D

# Build both edges of the fracture from the same ring of points. The cap
# can lift away from the lower shell without changing the body of the egg.
const Clay = preload("res://game/clay.gd")
const COUNT := 56
var lower := MeshInstance3D.new()
var cap := MeshInstance3D.new()
var wobble := .0
var split := .0
var goal := .0
var calm := false


func display(stage, color: Color, cracks: int, still: bool):
	calm = still
	var surface := ShaderMaterial.new()
	surface.shader = preload("res://game/horizon/shell.gdshader")
	surface.set_shader_parameter("glaze", Color("f3dbae").lerp(color, .187))
	for part in [lower, cap]:
		part.mesh = _shell(part == cap)
		part.material_override = surface
		add_child(part)
	var basket := Clay.new()
	var rng := RandomNumberGenerator.new()
	rng.seed = 74278
	for i in 210:
		var a := i * 2.39996
		var r := rng.randf_range(.762, 1.312)
		var angle := rng.randf_range(.24, .67)
		var tone := Color("b98241").darkened(rng.randf_range(.0, .58))
		var p := Vector3(sin(a) * r, -.879 + rng.randf_range(-.14, .146), cos(a) * r)
		var q := p.rotated(Vector3.UP, angle)
		q.y += rng.randf_range(-.18, .159)
		basket.rod(p, q, rng.randf_range(.019, .047), .012, tone, 6)
	var twig := MeshInstance3D.new()
	twig.mesh = basket.mesh()
	stage.add_child(twig)
	stage.camera.transform = Transform3D(Basis(Vector3.RIGHT, -.196), Vector3(0., 1.813, 9.12))
	stage.camera.size = 3.14
	crack(cracks)
	split = goal
	wobble = 0.
	_process(0.)


func _shell(top: bool) -> ArrayMesh:
	var surface := Clay.new()
	for ring in 17:
		var t := ring / 16.
		for j in COUNT + 1:
			var i := j % COUNT
			var a := i * TAU / COUNT
			var edge := .17 + .089 * sin(3.7 * i) + .111 * cos(1.971 * i) + .101 * sin(6. * a)
			var u := lerpf(edge, 1.57, t) if top else lerpf(-1.57, edge, t)
			var v := Vector3(sin(a) * cos(u), sin(u), cos(a) * cos(u))
			var radius := .834 - .096 * v.y
			surface.vertices.append(v * Vector3(radius, 1.154, radius))
			surface.normals.append((v / Vector3(.836, 1.142, .836)).normalized())
			surface.colors.append(Color.WHITE)
			if j and ring:
				var k := surface.vertices.size() - 1
				surface.indices.append_array([k - COUNT - 2, k - 1, k, k - COUNT - 2, k, k - COUNT - 1])
	return surface.mesh()


func crack(count: int):
	goal = float(count)
	wobble = 1. if not calm else 0.
	if calm:
		split = goal
		_process(.0)


func _process(dt):
	wobble = maxf(.0, wobble - dt * 1.91)
	split = move_toward(split, goal, dt * 4.)
	rotation.z = sin(wobble * TAU) * wobble * .194
	var open := maxf(.0, split - 2.)
	cap.position.y = split * .055 + open * .54 + .072 * wobble
	cap.position.x = -.059 * split - open * .69
	cap.rotation.z = .069 * split + open * .65
