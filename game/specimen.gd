extends SubViewport

# Isolated, evenly lit studio. Both the live book model and the small
# portraits use the same skeleton and the same orthographic framing.
const Book = preload("res://game/catalog.gd")
const Friend = preload("res://game/friend.gd")
var animal
var camera := Camera3D.new()
var frame := AABB()
var angle := 0.
var elevation := 0.
var distance := .0
var boxes := []
var rest_yaw := 0.
var demo


static func _bounds(node: Node3D, local: Transform3D, result: Array):
	if node is MeshInstance3D and node.mesh:
		result.append(local * node.mesh.get_aabb())
	for child in node.get_children():
		if child is Node3D:
			_bounds(child, local * child.transform, result)


static func measure(model: Node3D) -> AABB:
	var parts := []
	_bounds(model, Transform3D.IDENTITY, parts)
	var area: AABB = parts[0]
	for i in range(1, parts.size()):
		area = area.merge(parts[i])
	return area


func _init():
	own_world_3d = true
	transparent_bg = true
	handle_input_locally = false
	disable_3d = false
	render_target_update_mode = SubViewport.UPDATE_WHEN_VISIBLE
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.near = .1
	camera.far = 38.
	add_child(camera)
	var light := DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-39, 31, 0)
	add_child(light)
	var rim := DirectionalLight3D.new()
	rim.rotation_degrees = Vector3(-32, -142, 0)
	rim.light_color = Color("eed5a1")
	rim.light_energy = .69
	add_child(rim)


func display(id: int, calm := false, paint := 0, hat := -1, portrait := false):
	if demo:
		demo.trail.free()
		demo.target.free()
		demo.star.free()
		demo = null
	if animal:
		animal.free()
	animal = Friend.new(id, paint, hat)
	add_child(animal)
	animal.clock = 0.33
	animal.stride = 1.52
	animal.motion = .43 if portrait else .0
	animal._pose(0.)
	animal.set_process(not calm)
	boxes.clear()
	_bounds(animal, Transform3D.IDENTITY, boxes)
	var flight: bool = animal.mode == Book.Habitat.AIR
	rest_yaw = .314 if flight else 1.245
	elevation = .706 if flight else (.348 if animal.mode == Book.Habitat.SEA else .107)
	angle = rest_yaw
	var heading := Basis(Vector3.RIGHT, -elevation)
	frame = _project(heading.inverse() * Basis(Vector3.UP, angle))
	distance = maxf(frame.size.y, frame.size.x / Vector2(size).aspect()) * (1.046 if portrait else 1.133)
	turn(0.)


func _project(basis: Basis) -> AABB:
	var point := Transform3D(basis, Vector3.ZERO)
	var area: AABB = point * boxes[0]
	for i in range(1, boxes.size()):
		area = area.merge(point * boxes[i])
	return area


func turn(delta: float):
	angle += delta
	animal.rotation.y = angle
	var heading := Basis(Vector3.RIGHT, -elevation)
	frame = _project(heading.inverse() * animal.basis)
	camera.size = maxf(distance, 1.059 * maxf(frame.size.y, frame.size.x / Vector2(size).aspect()))
	camera.transform = Transform3D(heading, heading * (frame.get_center() + Vector3(0, 0, 9.35)))


# Two orthographic views can use a shared pixels-per-metre scale even
# though their skeletons were normalised to very different sizes for play.
# Measurements use a straight tail and a fixed lateral pose. Show both
# gliders from above, with Pteranodon measured across the wings.
func ruler_pose(id: int) -> float:
	display(id, true, 0, -1, true)
	animal.head.rotation = Vector3.ZERO
	if animal.tail:
		animal.tail.rotation = Vector3.ZERO
		animal.end_tail.rotation = Vector3.ZERO
	if animal.mode == Book.Habitat.AIR:
		for limb in animal.limbs:
			limb.rotation = Vector3.ZERO
		for tip in animal.tips:
			tip.rotation = Vector3.ZERO
	elevation = PI * .5 if animal.mode == Book.Habitat.AIR else .071
	angle = 0. if id == Book.S.PTERANODON else PI * .5
	boxes.clear()
	_bounds(animal, Transform3D.IDENTITY, boxes)
	turn(0.)
	var fit := minf(size.x / frame.size.x, size.y / frame.size.y)
	return fit * frame.size.x / float(Book.MEASURES[id])


func ruler_scale(pixels_per_metre: float):
	var units_per_pixel: float = frame.size.x / (Book.MEASURES[animal.kind] * pixels_per_metre)
	camera.size = size.y * units_per_pixel
	var offset := (size.x * units_per_pixel - frame.size.x) * .5
	camera.transform.origin = camera.basis * (frame.get_center() + Vector3(offset, 0, 9.35))
	render_target_update_mode = SubViewport.UPDATE_ONCE


func demonstrate(strike: bool, calm: bool):
	if not demo:
		demo = preload("res://game/rehearsal.gd").new()
		demo.setup(self)
	demo.begin(self, strike, calm)


func cancel_demo():
	if demo:
		demo.stop(self)
