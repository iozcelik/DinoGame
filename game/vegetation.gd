extends RefCounted

const Props = preload("res://game/props.gd")
const Foliage = preload("res://game/foliage.gd")
const Atlas = preload("res://game/atlas.gd")
const Zone = preload("res://game/catalog.gd").Island
const SURFACE = preload("res://game/landscape.gdshader")
const STONE := ["rock", "ridge", "cliff", "volcano", "log", "basalt"]
const LEAVES := ["fern", "pine", "crown", "cycad", "kelp", "coral"]
const ROCK := [Color("81796c"), Color("a16c51"), Color("9f8e77"), Color("736961"), Color("936c4c")]
const CANOPY := [
	Vector3(.829, 1.013, .948),
	Vector3(1.11, .917, .761),
	Vector3(.862, 1.089, .93),
	Vector3(.672, .967, 1.02),
	Vector3(1.176, .939, .78)
]
var meadows := []
var packets := {}
var materials := {}
var ground
var zone: int
var sea: bool
var stone: Color
var rng := RandomNumberGenerator.new()


func _init(island):
	ground = island
	zone = ground.zone
	for i in Atlas.Wilds.FAMILIES:
		meadows.append(Atlas.Wilds.clearing(zone, i))
	sea = ground.submerged
	stone = ROCK[zone] if not sea else Color("567776")
	rng.seed = 84639 + zone * 9271 + int(sea)


func surface(kind: String, reach: float) -> ShaderMaterial:
	var category := ("leaf" if kind in LEAVES else ("rock" if kind in STONE else "low")) + str(reach)
	if not materials.has(category):
		var shader := ShaderMaterial.new()
		shader.shader = SURFACE
		shader.set_shader_parameter("atlas", preload("res://art/surfaces.png"))
		shader.set_shader_parameter(
			"foliage", preload("res://art/reef.png") if sea else preload("res://art/fronds.png")
		)
		shader.set_shader_parameter("reef", sea)
		shader.set_shader_parameter("leafy", kind in LEAVES)
		shader.set_shader_parameter("stone", kind in STONE)
		shader.set_shader_parameter("leaf_tint", CANOPY[zone])
		shader.set_shader_parameter("daylight", ground.daylight)
		shader.set_shader_parameter("fog", ground.haze)
		shader.set_shader_parameter("haze_end", 54. if sea else 132.)
		shader.set_shader_parameter("far_clip", reach)
		materials[category] = shader
	return materials[category]


# Batch each material by local tile, so mobile GPUs can cull a whole stand of
# ferns at once. Tall trees, cliffs and valley walls have longer view ranges.
func place(key: String, p: Vector2, size: float, color := Color.WHITE, scale3 := Vector3.ONE, offset := 0., yaw := INF):
	var reach := 36.
	if key in ["ridge", "volcano", "cliff"]:
		reach = 206.
	elif key in ["pine", "crown", "fern"]:
		reach = 92.
	elif key in ["grass", "daisy", "kelp"]:
		reach = 24.
	elif key == "cycad":
		reach = 35.
	elif key == "rock" and size > 1.4:
		reach = 92.
	if sea:
		reach = minf(60., reach)
	var side := 23.0 if reach < 48. else 39.0
	var tile := Vector2i(floori(p.x / side), floori(p.y / side))
	var id := key + color.to_html() + str(tile) + str(reach)
	if not packets.has(id):
		var mesh := Foliage.get_model(key) if key in LEAVES else Props.get_mesh(key, color)
		var shader := surface(key, reach)
		packets[id] = [
			mesh,
			shader,
			[],
			reach + side * .72,
			key not in ["ridge", "grass", "cycad", "kelp", "daisy", "volcano", "coral"],
			key
		]
	var pos := Vector3(p.x, ground.floor_at(p) + offset, p.y)
	var angle := rng.randf() * TAU if yaw == INF else yaw
	packets[id][2].append(Transform3D(Basis(Vector3.UP, angle).scaled_local(scale3 * size), pos))


func finish():
	for entry in packets.values():
		var buffer := MultiMesh.new()
		buffer.mesh = entry[0]
		buffer.transform_format = MultiMesh.TRANSFORM_3D
		buffer.instance_count = entry[2].size()
		for i in buffer.instance_count:
			buffer.set_instance_transform(i, entry[2][i])
		var stand := MultiMeshInstance3D.new()
		stand.multimesh = buffer
		stand.material_override = entry[1]
		stand.visibility_range_end = entry[3]
		if entry[5] in ["pine", "crown"]:
			var far := MultiMeshInstance3D.new()
			var lod := MultiMesh.new()
			lod.mesh = Foliage.get_model(entry[5] + "_far")
			lod.transform_format = MultiMesh.TRANSFORM_3D
			lod.instance_count = buffer.instance_count
			for i in lod.instance_count:
				lod.set_instance_transform(i, entry[2][i])
			far.multimesh = lod
			far.material_override = entry[1]
			far.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			stand.visibility_range_end = 43.
			far.visibility_range_begin = 42.7
			far.visibility_range_end = entry[3]
			ground.add_child(far)
		stand.cast_shadow = (
			GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED
			if entry[4]
			else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		)
		ground.add_child(stand)
	packets.clear()


func near_roads(p: Vector2, margin: float) -> bool:
	# Keep open lanes near clues, nests and the first view of each island.
	if absf(p.x) < 6.4 and p.y > -8. and p.y < 39.:
		return true
	if ground.survey.trails[ground.survey.index(p)] < margin:
		return true
	for center in meadows:
		if p.distance_squared_to(center) < 172.:
			return true
	for site in Atlas.SITES[zone]:
		if p.distance_squared_to(site[0]) < 91.0:
			return true
	return false


func grow():
	var survey = ground.survey
	var chance: float = [.341, .187, .237, .47, .326][zone]
	var span := Vector2i(Atlas.BOUNDS / 3.64)
	for j in range(-span.y, span.y + 1):
		for i in range(-span.x, span.x + 1):
			var p := Vector2(i, j) * 3.64 + Vector2(rng.randf_range(-1.63, 1.63), rng.randf_range(-1.63, 1.63))
			var edge := (p / Atlas.BOUNDS).length()
			if edge > .992 or near_roads(p, 3.94):
				continue
			var cell: int = survey.index(p)
			if not sea and survey.heights[cell] < .19:
				continue
			var patch: float = survey.growth[cell]
			var rockery := rng.randf()
			var size := rng.randf_range(.719, 1.326)
			if rockery < (.127 if zone == Zone.MOUNTAINS or sea else .061):
				place("rock", p, size * 2.01, stone, Vector3(1.34, 1.474, 1.14))
				ground.register_solid(p, 1.32 * size)
			elif sea and patch > .48:
				if rockery < .52:
					place("coral", p, size * 1.69, Color("ba7560"))
				else:
					place("kelp", p, size * 2.732, Color("4c876e"))
			elif not sea and rng.randf() < chance * (.41 + patch * 1.313):
				var kind := "fern"
				if rng.randf() > [.281, .132, .76, .343, .282][zone]:
					kind = "pine" if rng.randf() < .571 else "crown"
				place(kind, p, size)
				ground.register_solid(p, .469 * size)
			elif not sea and patch > .3:
				place("cycad", p, size * 1.16)
	# Scatter low plants in clumps with bare ground in between.
	var tuft: Color = (
		Color("3d7664")
		if sea
		else [Color("758348"), Color("a29259"), Color("829353"), Color("627a52"), Color("a5994f")][zone]
	)
	for i in 4800 if sea else 11600:
		var p := Vector2(rng.randf_range(-.99, .99), rng.randf_range(-.99, .99)) * Atlas.BOUNDS
		if (p / Atlas.BOUNDS).length() > .99:
			continue
		var cell: int = survey.index(p)
		if survey.trails[cell] < 1.837 or (not sea and survey.heights[cell] < .081):
			continue
		var size := rng.randf_range(.46, 1.392)
		if rng.randf() < .179:
			place("rock", p, size * .68, stone, Vector3(1.27, .643, 1.041))
			continue
		if not sea and rng.randf() < .166:
			place("cycad", p, size * .81)
		for j in 2 if sea else 3:
			var q := p + Vector2.from_angle(j * 2.399) * rng.randf_range(.02, 1.114)
			place("kelp" if sea else "grass", q, size * (.61 + .19 * j), tuft)
		if not sea and rng.randf() < .116:
			for j in 4:
				place("daisy", p + Vector2.from_angle(j * 2.39) * .57, size * .65, Color("ecce87"))
	if not sea:
		for side in [-1, 1]:
			# Frame the first clearing, never place a trunk between the camera and the animal.
			for i in 10:
				var p := Vector2(side * (6.142 + 1.536 * sin(i * 3.875)), 32. - i * 2.61)
				if ground.floor_at(p) < ground.floor_y + .18:
					continue
				place("cycad", p, rng.randf_range(.773, 1.588))
				if i in [1, 5, 9]:
					p.x += 2.873 * side
					if ground.floor_at(p) < ground.floor_y + .31:
						continue
					place("fern" if i == 1 else "crown", p, rng.randf_range(.939, 1.344))
					ground.register_solid(p, .549)
	else:
		for i in 23:
			var p := Vector2((4.32 + sin(i) * .849) * (1 if i % 2 else -1), 32. - i * .878)
			place(
				"kelp" if i % 3 == 1 else "coral",
				p,
				rng.randf_range(1.18, 2.047),
				Color("528f7c") if i % 3 == 1 else Color("d48a65")
			)
