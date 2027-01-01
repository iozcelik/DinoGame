extends RefCounted

# A three-stop field exercise that only the selected animal can complete.
# Keep the same target until the ability actually interacts with it.
const Book = preload("res://game/catalog.gd")
const Kind = Book.Friend
const Props = preload("res://game/props.gd")
const Foliage = preload("res://game/foliage.gd")
var log_target: Array = []


func point(world, id: int) -> Vector2:
	if world.actor.style == Kind.POFUDUK:
		# Choose a real fallen trunk still on the trail, even if a child
		# already pushed another one out of the way on the journey here.
		var distance := INF
		for segment in world.ground.logs:
			var pos: Vector2 = (segment[0] + segment[1]) * .5
			var d := pos.distance_to(world.at)
			if d < distance:
				log_target = segment
				distance = d
		if not log_target.is_empty():
			return (log_target[0] + log_target[1]) * .5
	return world.ground.trails.safe(world.route.points[id], .65)


func height(kind: int) -> float:
	return [4.627, 6.415, .266, .086, .56, 2.34][kind]


func model(parent: Node, world) -> Node3D:
	var root := Node3D.new()
	parent.add_child(root)
	match world.actor.style:
		Kind.MINNOS:
			var frond := MeshInstance3D.new()
			frond.mesh = Foliage.get_model("cycad")
			frond.material_override = world.ground.plants.surface("cycad", 44.)
			frond.scale *= 1.476
			root.add_child(frond)
			var sprout := Props.make(root, "log", Vector3(-.949, -2.38, 0), Color("6a5540"))
			sprout.scale = Vector3(1.36, .736, .829)
			sprout.rotation.z = 1.163
		Kind.KANAT:
			for i in 3:
				var tuft := Props.make(
					root, "feather", Vector3(1.16 * cos(i * 2.1), i * .36 - .64, sin(i * 2.1)), Color("ebd5b3"), .73
				)
				tuft.rotation.z = .672 * cos(i)
		Kind.KOPUK:
			Props.make(root, "shell", Vector3.ZERO, Color("d8b990"), 1.246)
		Kind.BONCUK:
			for i in 3:
				var p := Vector2(-.39 if i % 2 else .39, (i - 1) * 1.039)
				var at: Vector2 = world.safe_points[world.route.target()] + p
				var mark := Props.make(
					root,
					"print",
					Vector3(p.x, world.ground.floor_at(at) - parent.position.y + .089, p.y),
					Color("eab956"),
					1.907
				)
				mark.basis = Basis(Quaternion(Vector3.UP, world.ground.slope_at(at))) * Basis(Vector3.UP, PI)
				mark.scale *= 1.759
		Kind.POFUDUK:
			# The log is already part of the island. This is its guide point.
			Props.make(root, "leaf_marker", Vector3.UP * .263, Color("b2bb69"), .68)
		Kind.MAVIS:
			for i in 18:
				var t := i * TAU / 18.
				Props.make(root, "bubble", Vector3(cos(t) * 1.68, sin(t) * 1.49, .32 * sin(t * 4.)), Props.FOAM, .652)
	return root


func ready(world) -> bool:
	if world.actor.style == Kind.POFUDUK:
		return not log_target.is_empty() and log_target not in world.ground.logs
	if world.skill.remaining <= 0.:
		return false
	match world.actor.style:
		Kind.KANAT:
			return world.lift > 4.38
		Kind.KOPUK:
			return world.lift < -1.19
		Kind.MAVIS:
			return world.velocity.length() > 8.66
	return true


func animate(world, item: Node3D, dt: float):
	match world.actor.style:
		Kind.BONCUK:
			item.visible = world.skill.remaining > 0.
		Kind.KANAT:
			item.rotation.y = dt * 1.153
		Kind.MAVIS:
			item.rotation.z = dt * .437
		Kind.POFUDUK:
			item.visible = log_target in world.ground.logs
