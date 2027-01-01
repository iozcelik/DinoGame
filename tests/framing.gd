extends SceneTree

# Check the projected mesh, not its origin. Front paws, tail tips, rising
# wings and the last frame before a disc breaks can all leave the viewport.
const Studio = preload("res://game/specimen.gd")
const Book = preload("res://game/catalog.gd")
const SIZES := [Vector2i(564, 293), Vector2i(564, 435), Vector2i(686, 293), Vector2i(564, 373)]
var camera_space: Transform3D
var half: Vector2
var poses := 0


func _initialize():
	call_deferred("_run")


func _fits(part: MeshInstance3D) -> bool:
	var local := camera_space * part.global_transform
	var box := local * part.get_aabb()
	if box.position.x >= -half.x and box.position.y >= -half.y and box.end.x <= half.x and box.end.y <= half.y:
		return true
	# A rotated mesh can have empty corners outside the shot.
	for surface in part.mesh.get_surface_count():
		var vertices: PackedVector3Array = part.mesh.surface_get_arrays(surface)[Mesh.ARRAY_VERTEX]
		for vertex in vertices:
			var p: Vector3 = local * vertex
			if absf(p.x) > half.x or absf(p.y) > half.y:
				return false
	return true


func _inside(node: Node3D) -> bool:
	if not node.visible:
		return true
	if node is MeshInstance3D and node.mesh and not _fits(node):
		return false
	for child in node.get_children():
		if child is Node3D and not _inside(child):
			return false
	return true


func _run():
	seed(289)
	for id in Book.COUNT:
		for dim in SIZES:
			var scene := Studio.new()
			scene.size = dim
			root.add_child(scene)
			scene.display(id)
			for strike in [false, true]:
				scene.demonstrate(strike, false)
				camera_space = scene.camera.global_transform.affine_inverse()
				half = Vector2(Vector2(dim).aspect(), 1.) * (scene.camera.size * .5)
				var demo = scene.demo
				for f in 71:
					demo.sample(scene, 1. / 24.)
					for node in [scene.animal, demo.trail, demo.target, demo.star]:
						if not _inside(node):
							printerr("FAILED framing %s, %s, attack=%s, frame=%s, node=%s" % [id, dim, strike, f, node])
							scene.free()
							quit(1)
							return
					poses += 1
			scene.free()
		if id % 6 == 5:
			await process_frame
	print("PASS framing ", poses, " poses across ", SIZES.size(), " viewports")
	quit()
