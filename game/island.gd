extends Node3D

const Friend = preload("res://game/friend.gd")
const Terrain = preload("res://game/terrain.gdshader")
const Props = preload("res://game/props.gd")
const Clay = preload("res://game/clay.gd")
const Catalog = preload("res://game/catalog.gd")
const Biome = Catalog.Habitat
const Zone = Catalog.Island
const GRASS := [Color("547d35"), Color("ae7441"), Color("d0a671"), Color("415268"), Color("709e47")]
const LIGHT := [Color("acc566"), Color("eab269"), Color("f2d5a3"), Color("74759c"), Color("dbcf69")]
const SAND := [Color("c5a16b"), Color("ebc289"), Color("ffe1ae"), Color("89929d"), Color("dcb777")]
const SEA := [Color("1d97a2"), Color("21989b"), Color("2597af"), Color("335e88"), Color("2495ac")]
const SKY := [Color("87cce2"), Color("a9cdde"), Color("a3dcdf"), Color("6765a5"), Color("ffce96")]
const ROCK := [Color("817767"), Color("96573d"), Color("a46e57"), Color("615978"), Color("a07050")]
const BOUNDS := Vector2(23, 18)

var mode := 0
var zone := 0
var floor_y := 0.0
var rolls := RandomNumberGenerator.new()
var instances := {}
var animated := []
var hoops: Array[MeshInstance3D] = []
var elapsed := 0.0
var terrain: ShaderMaterial
var calm := false
var logs := []
var wildlife := []
var breeze := {}
var small_props := {}
var fish_surface: ShaderMaterial
var atmosphere: ShaderMaterial
var sun: DirectionalLight3D
var sky_material: ShaderMaterial
var falls_material: ShaderMaterial


# This relief is also sampled by the terrain vertex shader. Shores, the
# bridge trench and the waterfall basin remain level with the water.
func rise(p: Vector2) -> float:
	var strength := 1.0 - smoothstep(0.67, 0.99, (p / BOUNDS).length())
	if zone == Zone.MOUNTAINS:
		var dx := absf(p.x) if mode == Biome.AIR else p.x
		var bx := 8.0 if mode == Biome.AIR else -8.0
		strength *= smoothstep(1.03, 1.37, ((Vector2(dx, p.y) - Vector2(bx, 1.5)) / Vector2(4.4, 7.5)).length())
	if zone == Zone.VALLEY:
		strength *= smoothstep(1.0, 1.42, ((p - Vector2(3.2, -18.9)) / Vector2(6.4, 3.48)).length())
	var ridge := (
		0.49
		+ 0.29 * sin(p.x * 0.33 + p.y * 0.146)
		+ 0.2 * cos(p.y * 0.42 - p.x * 0.08)
		+ 0.115 * sin(p.x * 0.78 + p.y * 0.63)
	)
	return strength * ridge * (1.53 if zone == Zone.MOUNTAINS else 1.02)


func floor_at(p: Vector2) -> float:
	return floor_y + rise(p)


func slope_at(p: Vector2) -> Vector3:
	return (
		Vector3(
			rise(p - Vector2(0.32, 0)) - rise(p + Vector2(0.32, 0)),
			0.64,
			rise(p - Vector2(0, 0.32)) - rise(p + Vector2(0, 0.32))
		)
		. normalized()
	)


func _trunks():
	# Rounded collision volumes live on the same line segments as the visible logs.
	var positions := [Vector2(-0.9, 2.0), Vector2(10.2, -0.15), Vector2(-9.5, -6.2), Vector2(4.0, -6.7)]
	var angles := [0.13, -0.42, 0.5, -0.26]
	for i in positions.size():
		if zone == Zone.MOUNTAINS and i == 2:
			continue
		var mid: Vector2 = positions[i]
		var offset := Vector2.from_angle(angles[i]) * 1.93
		var a := mid - offset
		var b := mid + offset
		var y0 := floor_at(a)
		var y1 := floor_at(b)
		var log_item := Props.make(self, "log", Vector3(mid.x, (y0 + y1) * 0.5 + 0.23, mid.y), Color("704834"))
		log_item.rotation = Vector3(0, -angles[i], atan2(y1 - y0, 3.86))
		logs.append([a, b])


func obstruction(p: Vector2) -> Vector2:
	for pair in logs:
		var foot := Geometry2D.get_closest_point_to_segment(p, pair[0], pair[1])
		var distance := p.distance_to(foot)
		if distance < 0.68:
			var normal := (p - foot).normalized() if distance > 0.0001 else Vector2.UP
			return normal * (0.68 - distance)
	return Vector2.ZERO


func build(id: int, habitat: int, reduced: bool, obstacles := false):
	mode = habitat
	zone = id
	rolls.seed = 8739 + 53 * zone + mode
	floor_y = -6.5 if mode == Biome.AIR else 0.0
	_surface()
	_distant()
	_shore()
	_meadow()
	_landmark()
	_border_plants()
	if obstacles and mode == Biome.LAND:
		_trunks()
	_bake()
	_wildlife()
	set_calm(reduced)


func set_calm(reduced: bool):
	calm = reduced
	for animal in wildlife:
		animal.set_process(not reduced)
	if fish_surface:
		fish_surface.set_shader_parameter("flutter", 0.0 if reduced else 0.184)
	if atmosphere:
		atmosphere.set_shader_parameter("flow", 0.0 if reduced else 1.0)
	for surface in breeze.values():
		surface.set_shader_parameter("wind", 0.0 if reduced else (0.153 if mode == Biome.SEA else 0.084))
	sky_material.set_shader_parameter("flow", 0.0 if calm else 1.0)
	if falls_material:
		falls_material.set_shader_parameter("flow", 0.0 if calm else 1.0)
	terrain.set_shader_parameter("flow", 0.0 if calm else 1.0)


func _surface():
	var submerged := mode == Biome.SEA
	var horizon: Color = SKY[zone].lightened(0.14)
	if submerged:
		horizon = Color("197d99") if zone != Zone.FOREST else Color("6285cf")
	_light(horizon, submerged)
	Clay.material().set_shader_parameter("haze", Vector3(horizon.r, horizon.g, horizon.b))
	Clay.material().set_shader_parameter("haze_start", 17.0 if submerged else 21.0)
	Clay.material().set_shader_parameter("haze_end", 39.0 if submerged else 57.0)
	var plane := PlaneMesh.new()
	plane.size = Vector2.ONE * 128
	# The vertex shader concentrates these subdivisions around the island.
	plane.subdivide_width = 81
	plane.subdivide_depth = 81
	var item := MeshInstance3D.new()
	item.mesh = plane
	item.position.y = floor_y
	terrain = ShaderMaterial.new()
	terrain.shader = Terrain
	var colors := {
		"grass": GRASS[zone], "grass_light": LIGHT[zone], "sand": SAND[zone], "water": SEA[zone], "fog": horizon
	}
	if submerged:
		colors.grass = Color("226e79").lerp(GRASS[zone], 0.147)
		colors.grass_light = Color("97cdb5").lerp(LIGHT[zone], 0.22)
	for key in colors:
		var color: Color = colors[key]
		terrain.set_shader_parameter(key, Vector3(color.r, color.g, color.b))
	terrain.set_shader_parameter("undersea", submerged)
	terrain.set_shader_parameter("island", zone)
	terrain.set_shader_parameter("aloft", mode == Biome.AIR)
	item.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	plane.material = terrain
	add_child(item)


func _scatter(key: String, pos: Vector3, color: Color, zoom := 1.0, yaw := 0.0, stretch := Vector3.ONE):
	pos.y += rise(Vector2(pos.x, pos.z))
	var mesh := Props.get_mesh(key, color)
	if key in ["grass", "kelp", "fern", "shade", "daisy", "ridge", "flower", "coral", "cloud"]:
		small_props[mesh] = true
	if key in ["grass", "kelp", "fern", "palm", "bush", "tree"] and not breeze.has(mesh):
		var surface := Clay.material().duplicate() as ShaderMaterial
		breeze[mesh] = surface
	if not instances.has(mesh):
		instances[mesh] = []
	var transform3 := Transform3D(Basis(Vector3.UP, yaw).scaled_local(stretch * zoom), pos)
	instances[mesh].append(transform3)


func _shade(pos: Vector3, radius: float):
	_scatter("shade", Vector3(pos.x + 0.216, floor_y + 0.034, pos.z), Color.WHITE, radius)


func _bake():
	for mesh in instances:
		var multi := MultiMesh.new()
		multi.mesh = mesh
		multi.transform_format = MultiMesh.TRANSFORM_3D
		multi.instance_count = instances[mesh].size()
		for i in multi.instance_count:
			multi.set_instance_transform(i, instances[mesh][i])
		var item := MultiMeshInstance3D.new()
		item.multimesh = multi
		if small_props.has(mesh):
			item.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if breeze.has(mesh):
			item.material_override = breeze[mesh]
		add_child(item)
	instances.clear()
	small_props.clear()


func _spawn(key: String, pos: Vector3, tint: Color, scale_factor: float) -> MeshInstance3D:
	pos.y += rise(Vector2(pos.x, pos.z))
	var child := Props.make(self, key, pos, tint, scale_factor)
	if key == "fish":
		if not fish_surface:
			fish_surface = Clay.material().duplicate() as ShaderMaterial
		child.material_override = fish_surface
	animated.append([child, key, pos, rolls.randf_range(0, TAU)])
	return child


func _distant():
	# Two offset mountain ranges give the islands depth and a continuous
	# horizon. The sky shader draws distant cloud cover.
	var color := Color("467e72").lerp(ROCK[zone], 0.24)
	if mode == Biome.SEA:
		color = Color("245571")
	for band in 2:
		for i in 19:
			var a := (float(i) + band * 0.42) * TAU / 19.0
			var point := Vector3(cos(a) * (37 + 8 * band), floor_y - 0.4, sin(a) * (32 + 9 * band))
			var h := rolls.randf_range(1.44, 2.57) + 1.511 * band
			_scatter("ridge", point, color.lightened(0.071 * band), 1.0, a * 1.5, Vector3(3.6, h, 3.23))
	if mode == Biome.AIR:
		# Low, scattered fog banks leave the middle of the flight path free.
		for i in 9:
			var a := (i + 0.49) * TAU / 9
			var at := Vector3(cos(a) * 25.3, -3.28, sin(a) * 20.1)
			_mist(at, Vector2(16.2, 4.62), -PI / 2 - a)
	if mode == Biome.SEA:
		for i in 7:
			var a := 0.35 + i * TAU / 7
			var at := Vector3(14.2 * cos(a), 5.65, 12.3 * sin(a))
			_mist(at, Vector2(9.9, 14.3), -PI / 2 - a)
		for i in 19:
			var at := Vector3(rolls.randf_range(-19, 19), rolls.randf_range(0.4, 5), rolls.randf_range(-13, 12))
			_spawn("bubble", at, Props.FOAM, rolls.randf_range(0.186, 0.741))
		# Fish within each group share one heading, with small phase offsets.
		for j in 4:
			var center := Vector3(-11.0 if j % 2 else 9.2, 1.63 + float(j % 3) * 0.98, -8 + j * 4)
			for i in 6:
				var at := center + Vector3(-i * 0.563, 0.27 * sin(i * 3.97), (i % 2 - 0.5) * i * 0.52)
				_spawn(
					"fish",
					at,
					[Color("f7ad63"), Color("68b8c9"), Color("ffd269"), Color("b6b7ef")][j],
					rolls.randf_range(0.71, 1.09)
				)
				animated.back()[3] = j * 2.73 + 0.083 * i


func _mist(at: Vector3, extent: Vector2, yaw: float):
	if not atmosphere:
		atmosphere = ShaderMaterial.new()
		atmosphere.shader = preload("res://game/atmosphere.gdshader")
		atmosphere.set_shader_parameter("submerged", mode == Biome.SEA)
	var card := QuadMesh.new()
	card.size = extent
	card.material = atmosphere
	var sheet := MeshInstance3D.new()
	sheet.mesh = card
	sheet.position = at
	sheet.rotation.y = yaw
	sheet.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(sheet)


func _wildlife():
	# All animals remain outside the objective list. Only marked friends
	# can join the group. Sightings are decoration, never a collision.
	if mode != Biome.SEA and zone != Zone.FESTIVAL:
		for i in 2:
			var grazer := Friend.new(Catalog.Friend.MINNOS if zone != Zone.FOREST else Catalog.Friend.POFUDUK)
			grazer.grazing = true
			grazer.clock += i * 2.32
			var p := Vector2(-11.45 + i * 3.61, -11.92 - i * 0.23)
			grazer.position = Vector3(p.x, floor_at(p), p.y)
			grazer.rotation.y = -1.11 if i == 0 else -0.907
			grazer.scale *= 1.36 if i == 0 else 0.67
			add_child(grazer)
			wildlife.append(grazer)
	var kind := Catalog.Friend.KOPUK if mode == Biome.SEA else Catalog.Friend.KANAT
	var cruiser := Friend.new(kind)
	cruiser.clock += zone * 0.913
	cruiser.speed = 0.46
	cruiser.scale *= 1.178 if mode == Biome.SEA else 0.742
	wildlife.append(cruiser)
	add_child(cruiser)
	_glide()


func _glide():
	var cruiser: Node3D = wildlife.back()
	var a := -1.063 + elapsed * 0.194
	var swimming := mode == Biome.SEA
	var radius := Vector2(18.9, 14.08) if swimming else Vector2(17.5, 12.52)
	var altitude := (3.65 if swimming else 4.72) + 0.728 * sin(a * 3.0)
	cruiser.position = Vector3(radius.x * cos(a), altitude, radius.y * sin(a))
	cruiser.rotation.y = atan2(-sin(a) * radius.x, cos(a) * radius.y)
	cruiser.bank = 0.206
	cruiser.tilt = -0.13 * cos(a * 3.0)


func _shore():
	for i in 76:
		var a := i * TAU / 76.0
		var at := Vector3(cos(a) * 23.8, floor_y, sin(a) * 18.56)
		var far_side := at.z < -4.0
		var zoom := rolls.randf_range(0.72, 1.384)
		var col: Color = ROCK[zone] if mode != Biome.SEA else Color("547d96")
		if absf(at.x - 3.2 if zone == Zone.VALLEY else at.x) < 4.1 and far_side:
			continue
		_scatter("rock", at, col, zoom * 1.22 if far_side else 0.48, a)
		_shade(at, 1.49 * zoom)
		if mode == Biome.SEA:
			if i % 2 == 0:
				_scatter("coral", at, Props.PETALS[i % 5], zoom * 1.574 if far_side else 0.731, a)
			_scatter("fern", at + Vector3.RIGHT, Props.STEM, 1.49 * zoom)
		elif far_side and i % 3 == 1 and (zone != Zone.VALLEY or absf(at.x - 3.2) > 6.12):
			_scatter("cliff", at + Vector3(0, -1.88, -1.71), col, zoom * 1.219, a)
		if mode != Biome.SEA:
			if at.z < 1.19 or absf(at.x) > 21.8:
				match zone:
					Zone.MOUNTAINS:
						if i % 4 == 0:
							_scatter("tree", at, Color("436658"), zoom * 0.82, a)
						elif i % 3 == 0:
							_scatter("cliff", at, Color("bb7756"), zoom * 0.829, a)
						else:
							_scatter("rock", at, Color("bd805b"), zoom * 1.33, a)
					Zone.FOREST:
						if i % 2:
							_scatter("tree", at, Color("556270"), 1.097 * zoom, a)
						else:
							_scatter("mushroom", at, Color("c48469"), zoom * 1.875, a)
					_:
						if i % 3 == 2:
							_scatter("palm", at, Color("769946"), zoom * 1.36, a)
						elif i % 3 == 1:
							_scatter("tree", at, Color("417351"), zoom * 0.73, a)
			_scatter("fern", at, Props.LEAF, zoom if far_side else zoom * 0.71, a)


func _meadow():
	var water := mode == Biome.SEA
	var sprout := Props.LEAF if zone != Zone.FOREST else Color("668993")
	if water:
		sprout = Color("15aaa1")
	for i in 487:
		var pos := Vector2(rolls.randf_range(-24, 24), rolls.randf_range(-19, 19))
		var dist := (pos / BOUNDS).length()
		if zone == Zone.MOUNTAINS and ((pos - Vector2(-8, 1.5)) / Vector2(4.18, 7.18)).length() < 1.0:
			continue
		if dist > 1.0:
			continue
		var at := Vector3(pos.x, floor_y, pos.y)
		var zoom := rolls.randf_range(0.37, 0.95)
		var rot := rolls.randf_range(0, TAU)
		if i % 7 == 0 and not water:
			_scatter("daisy", at, Props.PETALS[i % 5] if i % 2 else Color("fffceb"), zoom, rot)
		elif absf(pos.x - 5 * sin(pos.y * 0.24 + 0.7)) > 1.7 and absf(dist - 0.67) > 0.087:
			if i % 6 == 1:
				_scatter("fern", at, sprout, zoom, rot)
				_shade(at, zoom * 0.863)
			else:
				_scatter("kelp" if water else "grass", at, Props.LIME if i % 2 and not water else sprout, zoom, rot)
		if i % 14 == 0:
			_scatter("rock", at, ROCK[zone] if not water else Color("7baebe"), zoom * 0.751, rot)
			_shade(at, zoom * 0.862)
	for i in 22:
		var a := i * TAU / 22.0
		var at := Vector3(20.72 * cos(a), floor_y, 16.19 * sin(a))
		var plant := "fern"
		var color := sprout
		if water or zone == Zone.REEF:
			plant = "coral"
			color = Props.PETALS[i % 5]
		elif zone == Zone.FOREST:
			plant = "mushroom"
			color = Props.PETALS[4 - i % 2]
		_scatter(plant, at, color, rolls.randf_range(0.646, 1.171), a)
		_shade(at, 1.021)
	for i in 19:
		_spawn(
			"light",
			Vector3(rolls.randf_range(-22, 22), rolls.randf_range(0.59, 4.42), rolls.randf_range(-14, 12)),
			Color("fff965") if zone == Zone.FOREST else Color("fff9cb"),
			1.04 if zone == Zone.FOREST else 0.442
		)


func _landmark():
	var base := Vector3(0, floor_y, -19.56)
	match zone:
		Zone.VALLEY:
			if mode == Biome.SEA:
				for i in 11:
					var a := PI * i / 10
					_scatter("rock", base + Vector3(6 * cos(a), 5 * sin(a), 0), Color("417398"), 2.12, a)
				_scatter("coral", base + Vector3(2, 4, 0), Props.PETALS[0], 1.25)
			else:
				_waterfall(base + Vector3(3.2, 0, 0))
		Zone.MOUNTAINS:
			for s in [-1, 1]:
				_scatter("volcano", base + Vector3(s * 8, -0.6, -4), Color("d36139"), 4.067)
			_scatter("rainbow", base + Vector3(2.19, 0.05, 0), Color.WHITE, 2.47)
			for i in 9:
				_scatter("rock", base + Vector3(i - 4, 0, 1), ROCK[zone], 1.4)
		Zone.REEF:
			for i in range(-4, 5):
				_scatter(
					"coral",
					base + Vector3(i * 1.98, -0.2, -2),
					Props.PETALS[abs(i) % 5],
					rolls.randf_range(1.58, 3.691),
					i
				)
			_scatter("shell", base + Vector3(0, 0.2, 0.649), Color("fc7195"), 4.8)
		Zone.FOREST:
			for j in range(-3, 4):
				_scatter(
					"mushroom",
					base + Vector3(j * 3.844, 0, 0),
					Color("d55fff") if j % 2 else Color("ff6da5"),
					3.26 + sin(j) * 1.124
				)
			_scatter("tree", base + Vector3(0, 0, -3.857), Color("356066"), 2.12)
		Zone.FESTIVAL:
			_scatter("tree", base, Color("ffc51e"), 2.75)
			for j in [-1, 1]:
				_scatter("tent", base + Vector3(j * 7.94, 0, 1), Props.PETALS[0] if j == -1 else Props.PETALS[3], 1.488)
				_scatter("flags", base + Vector3(-4 + 4 * j, 0, 2.476), Color.WHITE)
				_scatter("flags", Vector3(j * 16, floor_y, -8), Color.WHITE, 1.12, j * 0.99)
			for i in 12:
				_spawn(
					"balloon",
					Vector3(rolls.randf_range(-14, 14), rolls.randf_range(2.1, 7.8), -15.6),
					Props.PETALS[i % 5],
					0.894
				)
	if mode == Biome.AIR:
		for i in 5:
			var a := (i + 0.5) * TAU / 5.0
			var hoop := Props.make(self, "hoop", Vector3(15 * sin(a), 1.28, 11 * cos(a)), Color("ffcf42"), 1.471)
			hoop.rotation.y = a * 0.62
			hoops.append(hoop)


func _border_plants():
	for i in 47:
		var angle := TAU * i / 47
		var at := Vector3(21.99 * cos(angle), floor_y, 17.1 * sin(angle))
		if zone == Zone.VALLEY and absf(at.x - 3.2) < 5.1 and at.z < 0:
			continue
		var tone := Color("417c41") if i % 2 else Color("85a447")
		if zone == Zone.FOREST:
			tone = Color("588281")
		if mode == Biome.SEA:
			tone = Color("17b497")
		var h := rolls.randf_range(0.95, 1.63) if at.z < 2 else rolls.randf_range(0.61, 0.97)
		_scatter("bush", at, tone, h, angle)
		_shade(at, 1.441 * h)
		if i % 2 == 1:
			var patch := at + Vector3(sin(angle), 0.13, cos(angle))
			_scatter("fern", patch, tone.lightened(0.139), h * 1.49, angle + 0.375)
			if mode != Biome.SEA:
				_scatter("flower", patch + Vector3(0.589, 0.2, 0.529), Props.PETALS[i % 5], 0.842)
	for i in 22:
		var x := rolls.randf_range(-17, 17)
		var z := rolls.randf_range(-11.2, 13.6)
		if zone == Zone.MOUNTAINS and absf(x + 8) < 4.0:
			continue
		if absf(x) < 4.2 or absf(x - 5 * sin(z * 0.24 + 0.7)) < 1.725:
			continue
		var at := Vector3(x, floor_y, z)
		_scatter("fern", at, Props.LEAF if mode != Biome.SEA else Props.STEM, 1.183, i)
		_shade(at, 1.072)
		for j in 4:
			var tip := at + Vector3(sin(j * 2.4), 0, cos(j * 2.4)) * 0.661
			_scatter(
				"kelp" if mode == Biome.SEA else "daisy",
				tip,
				Color("339984") if mode == Biome.SEA else (Props.PETALS[i % 5] if j % 3 else Color.WHITE),
				rolls.randf_range(0.561, 0.985)
			)
	if mode != Biome.SEA and zone == Zone.VALLEY:
		for j in [-1, 1]:
			_scatter("palm", Vector3(13.83 * j, floor_y, -9.45), Color("779950"), 1.122, j * 2.4)
			_scatter("bush", Vector3(13.83 * j, floor_y, -9.45), Color("538541"), 1.093)
			_shade(Vector3(13.83 * j, floor_y, -9.45), 2.239)


func _waterfall(base: Vector3):
	for j in range(-2, 3):
		_scatter("cliff", base + Vector3(j * 3.71, -0.221, -2.805), Color("988679"), 2.151 - 0.285 * abs(j))
	for i in 9:
		var x := (i - 4) * 0.541
		if i == 0:
			var falls := MeshInstance3D.new()
			var surface := QuadMesh.new()
			surface.size = Vector2(6.49, 8.151)
			surface.subdivide_depth = 15
			falls_material = ShaderMaterial.new()
			falls_material.shader = preload("res://game/falls.gdshader")
			surface.material = falls_material
			falls.mesh = surface
			falls.position = base + Vector3(0, 4.01, 2.067)
			falls.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			add_child(falls)
		_scatter("cloud", base + Vector3(x * 1.27, 0.16, 2.072), Props.FOAM, 0.576)
		_spawn("spray", base + Vector3(x, 0, 2.22), Props.FOAM, 0.652)
	for side in [-1, 1]:
		_scatter("palm", base + Vector3(side * 4.1, 0.1, 2.19), Color("749944"), 1.48)
		_scatter("fern", base + Vector3(side * 3.49, 0, 2.45), Props.LEAF, 1.76)


func _process(dt):
	if calm:
		return
	elapsed += dt
	_glide()
	for entry in animated:
		var item: Node3D = entry[0]
		var pos: Vector3 = entry[2]
		var t: float = entry[3] + elapsed
		match entry[1]:
			"light", "balloon":
				item.position = pos + Vector3(cos(t), sin(1.8 * t), sin(t)) * 0.481
			"fish":
				item.position = pos + Vector3(sin(t * 0.51) * 5.9, sin(t * 1.74) * 0.181, cos(t * 0.51) * 1.304)
				item.rotation.y = atan2(sin(t * 0.51), cos(t * 0.51) * 3.1) + sin(t * 5) * 0.141
			"spray":
				item.position.y = floor_y + 7.186 - fmod(t * 4.9, 7.023)
			"bubble":
				item.position.y = fmod(t * 0.802 + pos.y, 6.5)
				item.position.x = pos.x + sin(t) * 0.28


func visibility_from(eye: Vector3, focus: Vector3):
	var d := eye.distance_to(focus)
	for surface in breeze.values():
		surface.set_shader_parameter("focus_distance", d)


func _light(horizon: Color, submerged: bool):
	sun = DirectionalLight3D.new()
	sun.name = "Sun"
	sun.rotation_degrees = Vector3(-48, -39, 0)
	sun.light_energy = 1.0
	sun.shadow_enabled = true
	sun.shadow_bias = 0.07
	sun.shadow_normal_bias = 1.2
	sun.directional_shadow_max_distance = 28
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	add_child(sun)
	var sky := WorldEnvironment.new()
	sky.environment = Environment.new()
	sky.environment.background_mode = Environment.BG_SKY
	sky.environment.sky = Sky.new()
	sky.environment.sky.radiance_size = Sky.RADIANCE_SIZE_32
	sky.environment.sky.process_mode = Sky.PROCESS_MODE_REALTIME
	sky.environment.ambient_light_source = Environment.AMBIENT_SOURCE_DISABLED
	sky.environment.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	sky_material = ShaderMaterial.new()
	sky_material.shader = preload("res://game/sky.gdshader")
	var zenith := Color("75e2de") if submerged else Color("258acb")
	if zone == Zone.FOREST:
		zenith = Color("172647")
	elif zone == Zone.FESTIVAL and not submerged:
		zenith = Color("5097bb")
	sky_material.set_shader_parameter("horizon", Vector3(horizon.r, horizon.g, horizon.b))
	sky_material.set_shader_parameter("zenith", Vector3(zenith.r, zenith.g, zenith.b))
	sky_material.set_shader_parameter("submerged", submerged)
	sky.environment.sky.sky_material = sky_material
	add_child(sky)
	var skin = preload("res://game/skin.gd").skin_material()
	skin.set_shader_parameter("haze", Vector3(horizon.r, horizon.g, horizon.b))
	skin.set_shader_parameter("haze_start", 14.5 if submerged else 21.0)
	skin.set_shader_parameter("haze_end", 33.0 if submerged else 59.0)
