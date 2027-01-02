extends "res://game/horizon/geography.gd"

# All procedural work here is safe to do away from the scene tree. The
# streaming controller alone uploads the batch buffers and attaches nodes.
const Veg = preload("res://game/vegetation.gd")
const Props = preload("res://game/props.gd")
const Foliage = preload("res://game/foliage.gd")
const FLOORS := [Color("71864c"), Color("b49363"), Color("82a260"), Color("588260"),
	Color("898660"), Color("b59955")]
const LUSH := [.34, .092, .285, .61, .16, .126]
var rng := RandomNumberGenerator.new()
var batches := {}
var solids := PackedVector3Array()
var root: Node3D
var sign := Vector2.INF
var habitat := -1
var target := Vector2.ZERO
var trunk := Vector2.INF
var trunk_yaw := .0
var falls := Vector2.INF
var cascade: MeshInstance3D
var spring_life: Node3D
var glows := PackedVector3Array()


func bake():
	fill()
	rng.seed = seed_of(key, 70639 if sea else 982)
	# A jittered grid keeps obstacles apart without rows of identical trees.
	for j in 16:
		for i in 16:
			var p := Vector2(i * 4 - 30 + rng.randf_range(-1.17, 1.17), j * 4 - 30 + rng.randf_range(-1.17, 1.17))
			var id := district(key, p)
			var near := p - landmark(id, key)
			var zone := biome(id)
			var tint := tints[_index(p)]
			var h := sample(p)
			if (not sea and h < .15) or near.length_squared() < 23. * 23. or tint.r > .94 and zone != 1:
				continue
			var scale := rng.randf_range(.68, 1.33)
			var nature := rng.randf()
			if nature < (.119 if zone in [1,4] else .041):
				_rock(p, zone, scale)
			elif sea:
				if nature < .39 + tint.b * .41:
					var kelp := (zone in [3, 5] and nature > .15) or nature > .54
					_plant("kelp" if kelp else "coral", p, scale * (3.6 if kelp else 2.3))
			elif nature < LUSH[zone] * (.62 + tint.b * .88):
				var tree := "fern"
				if zone in [3, 4] or rng.randf() < .68 and zone != 2:
					tree = "pine" if rng.randf() < (.78 if zone == 3 else .4) else "crown"
				_plant(tree, p, scale, .35 * scale)
			elif rng.randf() < .23 + .36 * tint.b:
				_plant("cycad", p, scale * 1.26)
	# Close foliage is binned in quadrants, so even on a large tile its
	# geometry can be culled just outside the player's field of view.
	for i in (123 if sea else 386):
		var p := Vector2(rng.randf_range(-31., 31.), rng.randf_range(-31., 31.))
		var zone := biome(district(key, p))
		var tint := tints[_index(p)]
		if not sea and (sample(p) < .07 or rng.randf() < tint.r * .67):
			continue
		var scale := rng.randf_range(.63, 1.38)
		if rng.randf() < .17:
			_drop("rock", p, STONES[zone], Vector3(1., .52, .81) * scale * .56)
			continue
		if sea:
			_plant("kelp", p, scale * 1.29)
			continue
		for j in 3:
			var q := p + Vector2.from_angle(j * 2.4) * rng.randf_range(.22, .81)
			_drop("grass", q, FLOORS[zone], Vector3.ONE * scale * (.71 + j * .188))
		if zone in [0, 2, 5] and rng.randf() < .133:
			for j in 3:
				_drop("daisy", p + Vector2.from_angle(j * 2.39) * .52, Color("e5be74"), Vector3.ONE * scale * .679)
	var id := district(key, Vector2.ZERO)
	var center := landmark(id, key)
	if shift(center) == Vector2i.ZERO:
		sign = center
		habitat = biome(id)
		_place_sign(id)
	target = Vector2(rng.randf_range(-18., 18.), rng.randf_range(-18., 18.))
	if key == Vector2i.ZERO:
		target = Vector2(-4.83, -3.61)
	elif not sea and rng.randf() < .78:
		var p := -target + Vector2(7., -3.)
		if sample(p) > .27 and p.distance_to(landmark(district(key, p), key)) > 24.:
			trunk = p
			trunk_yaw = rng.randf_range(-1.36, 1.36)


func _index(p: Vector2) -> int:
	var local := Vector2i(((p + Vector2.ONE * HALF) / STEP).round())
	return local.x + local.y * WIDTH


func _drop(name: String, p: Vector2, tint: Color, size: Vector3, offset := 0., yaw := INF, radius := 0.):
	var reach := 46.
	if name in ["pine", "crown", "fern", "cliff", "basalt"]:
		reach = 112.
	elif name == "rock" and size.x > 1.:
		reach = 73.
	elif name in ["grass", "daisy", "kelp"]:
		reach = 26.
	if sea:
		reach = minf(58., reach)
	var part := (int(p.x > 0.) + 2 * int(p.y > 0.)) if reach <= 46. else 0
	var batch := name + tint.to_html(false) + str(part) + str(int(reach))
	if not batches.has(batch):
		batches[batch] = [name, tint, reach, []]
	var pos := Vector3(p.x, sample(p) + offset, p.y)
	var axis := rng.randf() * TAU if yaw == INF else yaw
	batches[batch][3].append(Transform3D(Basis(Vector3.UP, axis).scaled_local(size), pos))
	if radius > .0:
		solids.append(Vector3(p.x, p.y, radius))


func _plant(name: String, p: Vector2, size: float, radius := 0.):
	_drop(name, p, Color.WHITE, Vector3.ONE * size, -.066, INF, radius)


func _rock(p: Vector2, zone: int, scale: float):
	if zone in [4, 1] and rng.randf() > .63:
		_drop("basalt" if zone == 4 else "cliff", p, STONES[zone],
			Vector3(1.15, rng.randf_range(.73, 1.9), 1.14) * scale, -.22, INF, 1.16 * scale if zone == 4 else 2.08 * scale)
	else:
		_drop("rock", p, STONES[zone], Vector3(2.3, 2.48, 2.21) * scale, -.085, INF, 1.47 * scale)


func _place_sign(id: Vector2i):
	var c := sign
	var tint: Color = STONES[habitat]
	# Different silhouettes also mark the same six stamp families under
	# water. Keep the opening and an approach lane clear for every animal.
	match habitat:
		0:
			for side in [-1., 1.]:
				for j in 3:
					var q := c + Vector2(side * (6.46 + 2.37 * j), -.38 - j * 1.17)
					_drop("cliff", q, tint, Vector3(1.29, 1.92 - j * .44, 1.46), -.27, INF, 2.46)
					_plant("coral" if sea else "cycad", q, 1.71)
				_drop("rock", c + Vector2(side * 3.71, -.51), tint, Vector3(3.86, 2.43, 3.17), 5.98, .06)
			_drop("rock", c + Vector2(0, -.48), tint, Vector3(5.33, 2.52, 3.81), 6.57, .02)
			for i in 9:
				var q := c + Vector2((i - 4) * 1.48, -.63)
				_drop("coral" if sea else "cycad", q, Color.WHITE, Vector3.ONE * rng.randf_range(.8, 1.41),
					7.31 + .858 * (1. - absf(i - 4.) / 4.))
		1:
			for side in [-1., 1.]:
				for j in 5:
					var q := c + Vector2(side * (7.11 + 1.17 * sin(j * 1.64)), (j - 2.) * 4.21)
					var size := rng.randf_range(1.42, 2.56)
					_drop("cliff", q, tint, Vector3(1.72, size, 1.54), -.31, INF, 3.25)
					if sea:
						glows.append(Vector3(q.x - side * 3., sample(q) + 2.79, q.y))
		2:
			var lake := c + POOL
			for j in 6:
				var p := lake + Vector2((j - 2.5) * 3.16, -6.47 + absf(2.5 - j) * .846)
				_drop("cliff", p, tint, Vector3(1.13, 2.14 - absf(2.5 - j) * .44, 1.19), -.08, INF, 2.17)
			if sea:
				for i in 12:
					var q := c + Vector2.from_angle(i * .524) * 6.7
					_drop("shell", q, Color("f7c4a8"), Vector3.ONE * rng.randf_range(1.36, 2.4), .79)
			else:
				falls = lake
		3:
			for i in 17:
				var q := c + Vector2.from_angle(i * TAU / 17.) * (9. + rng.randf() * 3.)
				if absf(q.x - c.x) < 3.:
					continue
				_plant("kelp" if sea else "pine", q, rng.randf_range(1.3, 2.2) * (3.2 if sea else 1.), .0 if sea else .68)
				glows.append(Vector3(q.x, sample(q) + 1.13 + sin(i * 2.3) * .46, q.y))
		4:
			for side in [-1., 1.]:
				for j in 17:
					var q := c + Vector2(side * (5.97 + (j % 3) * 1.86), (float(j / 3) - 2.5) * 2.09)
					var size := .7 + 1.33 * pow(cos(j * 1.14), 2.)
					_drop("basalt", q, tint, Vector3(1.119, size, 1.119), .0, .16, 1.086)
					if j % 4 == 0:
						glows.append(Vector3(q.x, sample(q) + 4. * size + .58, q.y))
		5:
			for j in 7:
				var q := c + Vector2.from_angle(j * TAU / 7.) * 6.61
				_drop("sponge" if sea else "nest", q, Color("f1d5a5"), Vector3.ONE * (1.41 + .25 * sin(j * 2.)))
				_plant("coral" if sea else "fern", c + (q - c) * 1.67, 1.17, .0 if sea else .49)
	if not sea:
		# Native plants wrap the spring shared by the local herd.
		for i in 23:
			var q := c + POOL + Vector2.from_angle(i * 2.4) * rng.randf_range(6.38, 8.43)
			_plant("cycad", q, rng.randf_range(.72, 1.48))
	if id == Vector2i.ZERO:
		for side in [-1., 1.]:
			for j in 8:
				var q := Vector2(side * (6.7 + .928 * sin(j * 1.372)), 5. - j * 2.28)
				_plant("coral" if sea else "cycad", q, rng.randf_range(1.17, 1.76))
				if j in [1, 4]:
					_plant("kelp" if sea else ("fern" if j == 1 else "crown"),
						q + Vector2(side * 2.2, .0), 2.92 if sea else 1.317, 0. if sea else .48)


func _stand(model: Mesh, batch: Array, surface: ShaderMaterial, near: float, far: float, shade: bool):
	var buffer := MultiMesh.new()
	buffer.mesh = model
	buffer.transform_format = MultiMesh.TRANSFORM_3D
	buffer.instance_count = batch.size()
	for i in batch.size():
		buffer.set_instance_transform(i, batch[i])
	var stand := MultiMeshInstance3D.new()
	stand.multimesh = buffer
	stand.material_override = surface
	stand.visibility_range_begin = near
	stand.visibility_range_end = far
	stand.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED if shade else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(stand)


func mount(world, grid: PackedInt32Array):
	root = Node3D.new()
	var ground := MeshInstance3D.new()
	ground.mesh = mesh(grid)
	ground.material_override = world.terrain
	ground.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(ground)
	for entry in batches.values():
		var kind: String = entry[0]
		var reach: float = entry[2]
		var model: Mesh = Foliage.get_model(kind) if kind in Veg.LEAVES else Props.get_mesh(kind, entry[1])
		var material: ShaderMaterial = world.plants.surface(kind, reach)
		var shade := kind in ["pine", "crown", "fern", "cliff", "basalt", "rock"]
		var lod := kind in ["pine", "crown"]
		var end := reach + (22. if reach <= 46. else 45.)
		_stand(model, entry[3], material, .0, 64. if lod else end, shade)
		if lod:
			_stand(Foliage.get_model(kind + "_far"), entry[3], material, 63.8, end, false)
	if falls.is_finite():
		cascade = MeshInstance3D.new()
		var sheet := QuadMesh.new()
		sheet.subdivide_depth = 10
		sheet.size = Vector2(5.06, 7.39)
		sheet.material = world.falls_material
		cascade.mesh = sheet
		cascade.position = Vector3(falls.x, 3.59, falls.y - 2.47)
		cascade.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		cascade.visibility_range_end = 100.
		root.add_child(cascade)
	for p in glows:
		var item := Props.make(root, "bubble" if sea else "light", p, Color("ffe69e"), .717)
		item.visibility_range_end = 45.
	batches.clear()
	finish()
