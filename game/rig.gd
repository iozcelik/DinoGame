extends RefCounted

# Bake each unpainted skeleton once. Only geometry and materials are shared.
# Every animal still has its own joints, stride, expression and accessories.
static var cache := {}
# Always retain the original nine. Limit additional templates on tablets.
const MAX_TEMPLATES := 28
static var recent := []
var snout: Vector2
var template := PackedScene.new()
var joints := {}
var legs := []
var limbs := []
var tips := []
var hindwings := []
var base_y: float
var eye_y: float


func _own(root: Node, node: Node):
	for child in node.get_children():
		child.name = "Part%d" % child.get_index()
		child.owner = root
		_own(root, child)


func _init(model):
	var root: Node3D = model.torso
	root.name = "Body"
	_own(root, root)
	base_y = model.base_y
	eye_y = model.eye_y
	snout = model.snout
	for key in ["head", "eyes", "jaw", "tail", "end_tail"]:
		if model.get(key):
			joints[key] = root.get_path_to(model.get(key))
	for leg in model.legs:
		var spec: Dictionary = leg.duplicate()
		for key in ["thigh", "shin", "paw"]:
			spec[key] = root.get_path_to(leg[key])
		legs.append(spec)
	for limb in model.limbs:
		limbs.append(root.get_path_to(limb))
	for tip in model.tips:
		tips.append(root.get_path_to(tip))
	for wing in model.hindwings:
		hindwings.append(root.get_path_to(wing))
	if template.pack(root) == OK:
		cache[model.kind] = self
		if model.kind >= 9:
			recent.append(model.kind)
		if cache.size() > MAX_TEMPLATES:
			cache.erase(recent.pop_front())


func build(model):
	var root := template.instantiate() as Node3D
	model.torso = root
	model.add_child(root)
	model.base_y = base_y
	model.eye_y = eye_y
	model.snout = snout
	for key in joints:
		model.set(key, root.get_node(joints[key]))
	for spec in legs:
		var leg: Dictionary = spec.duplicate()
		for key in ["thigh", "shin", "paw"]:
			leg[key] = root.get_node(leg[key])
		model.legs.append(leg)
	for path in limbs:
		model.limbs.append(root.get_node(path))
	for path in tips:
		model.tips.append(root.get_node(path))
	for path in hindwings:
		model.hindwings.append(root.get_node(path))
