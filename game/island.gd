extends Node3D

const Friend = preload("res://game/friend.gd")
const Props = preload("res://game/props.gd")
const Clay = preload("res://game/clay.gd")
const Catalog = preload("res://game/catalog.gd")
const Atlas = preload("res://game/atlas.gd")
const Relief = preload("res://game/relief.gd")
const Vegetation = preload("res://game/vegetation.gd")
const Sites = preload("res://game/sites.gd")
const Trails = preload("res://game/trails.gd")
const Biome = Catalog.Habitat
const Zone = Catalog.Island
const BOUNDS = Atlas.BOUNDS
const GRASS := [
	Vector3(1.11, 1.09, 1.22),
	Vector3(1.486, .978, 1.114),
	Vector3(1.243, 1.193, 1.094),
	Vector3(1., 1., 1.246),
	Vector3(1.387, 1.116, 1.19)
]
const SAND := [
	Vector3(1.18, 1.214, 1.16),
	Vector3(1.39, 1.017, .906),
	Vector3(1.593, 1.732, 1.846),
	Vector3(1.111, 1.13, 1.287),
	Vector3(1.37, 1.256, 1.12)
]
const SEA := [Color("336f70"), Color("2b6868"), Color("238284"), Color("395577"), Color("527675")]
const SKY := [Color("aec8cf"), Color("c9c7bb"), Color("a4cbd5"), Color("596886"), Color("eac99b")]
const SUN := [
	Vector3(1.036, 1.016, 1.),
	Vector3(1.109, .994, .921),
	Vector3(1.092, 1.132, 1.109),
	Vector3(.665, .739, .969),
	Vector3(1.187, .947, .734)
]

var mode := 0
var zone := 0
var floor_y := 0.
var submerged := false
var survey := Relief.new()
var plants
var animated := []
var elapsed := 0.
var terrain: ShaderMaterial
var water: ShaderMaterial
var calm := false
var logs := []
var wildlife := []
var reserve
var observer := Vector3.INF
var grazers := []
var cruiser
var fish_surface: ShaderMaterial
var atmosphere: ShaderMaterial
var sun: DirectionalLight3D
var sky_material: ShaderMaterial
var falls_material: ShaderMaterial
var daylight: Vector3
var haze: Vector3
var trails := Trails.new()
var ground_trails := trails
var rolls := RandomNumberGenerator.new()


func rise(p: Vector2) -> float:
	return survey.sample(p)


func floor_at(p: Vector2) -> float:
	return floor_y + rise(p)


func xyz(p: Vector2) -> Vector3:
	return Vector3(p.x, floor_at(p), p.y)


func slope_at(p: Vector2) -> Vector3:
	return (
		Vector3(
			rise(p - Vector2(.57, 0)) - rise(p + Vector2(.57, 0)),
			1.14,
			rise(p - Vector2(0, .57)) - rise(p + Vector2(0, .57))
		)
		. normalized()
	)


func build(id: int, habitat: int, reduced: bool):
	mode = habitat
	zone = id
	rolls.seed = 8739 + 53 * zone + mode
	floor_y = -10.8 if mode == Biome.AIR else 0.
	submerged = mode == Biome.SEA
	# Flying players pass over trees, but the animals below still need to
	# walk around their trunks.
	ground_trails = Trails.new() if mode == Biome.AIR else trails
	survey.prepare(zone)
	_surface()
	plants = Vegetation.new(self)
	_distant()
	plants.grow()
	Sites.new(self)
	if mode == Biome.LAND:
		_trunks()
	_wildlife()
	reserve = preload("res://game/reserve.gd").new(self)
	plants.finish()
	set_calm(reduced)


func set_calm(reduced: bool):
	calm = reduced
	for animal in wildlife:
		animal.set_process(not reduced and animal.visible)
	if fish_surface:
		fish_surface.set_shader_parameter("flutter", 0. if reduced else .184)
	var surfaces := [atmosphere, sky_material, falls_material, terrain, water]
	surfaces.append_array(plants.materials.values())
	for shader in surfaces:
		if shader:
			shader.set_shader_parameter("flow", 0. if calm else 1.)


func _surface():
	var horizon: Color = SKY[zone]
	daylight = SUN[zone]
	if submerged:
		horizon = Color("19798d") if zone != Zone.FOREST else Color("295177")
		daylight = Vector3(.71, .99, 1.071) if zone != Zone.FOREST else Vector3(.47, .694, .924)
	haze = Vector3(horizon.r, horizon.g, horizon.b)
	_light()
	terrain = ShaderMaterial.new()
	terrain.shader = preload("res://game/terrain.gdshader")
	terrain.set_shader_parameter("atlas", preload("res://art/surfaces.png"))
	terrain.set_shader_parameter("undersea", submerged)
	terrain.set_shader_parameter("grass", GRASS[zone])
	terrain.set_shader_parameter("sand", SAND[zone])
	terrain.set_shader_parameter("light_tint", daylight)
	terrain.set_shader_parameter("fog", haze)
	for tile in survey.tiles:
		var surface := MeshInstance3D.new()
		surface.mesh = tile
		surface.position.y = floor_y
		surface.material_override = terrain
		surface.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		surface.visibility_range_end = 122. if submerged else 207.
		add_child(surface)
	if not submerged:
		var sheet := MeshInstance3D.new()
		var plane := PlaneMesh.new()
		plane.size = Vector2(1024, 1024)
		sheet.mesh = plane
		sheet.position.y = floor_y + Relief.WATER
		water = ShaderMaterial.new()
		water.shader = preload("res://game/water.gdshader")
		var color: Color = SEA[zone]
		water.set_shader_parameter("water", Vector3(color.r, color.g, color.b))
		water.set_shader_parameter("fog", haze)
		plane.material = water
		sheet.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(sheet)


func _light():
	sun = DirectionalLight3D.new()
	sun.name = "Sun"
	sun.rotation_degrees = Vector3(-43, -43, 0)
	sun.shadow_enabled = true
	sun.shadow_bias = .086
	sun.shadow_normal_bias = 1.289
	sun.directional_shadow_max_distance = 37.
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
	sky_material.set_shader_parameter("bank", preload("res://art/sky.png"))
	sky_material.set_shader_parameter("daylight", daylight if zone != Zone.FOREST else Vector3(.379, .453, .62))
	var zenith := Color("75d0cb") if submerged else Color("356a99")
	if zone == Zone.FOREST:
		zenith = Color("182944")
	sky_material.set_shader_parameter("horizon", haze)
	sky_material.set_shader_parameter("zenith", Vector3(zenith.r, zenith.g, zenith.b))
	sky_material.set_shader_parameter("submerged", submerged)
	sky.environment.sky.sky_material = sky_material
	add_child(sky)
	var skin = preload("res://game/skin.gd").skin_material()
	for shader in [skin, Clay.material()]:
		shader.set_shader_parameter("haze", haze)
		shader.set_shader_parameter("haze_start", 8. if submerged else 16.)
		shader.set_shader_parameter("haze_end", 48. if submerged else 112.)
	skin.set_shader_parameter("shade_tint", daylight.lerp(Vector3.ONE, .27))


func reset_colors():
	# Menu models use the same cached materials as residents of the island.
	var skin = preload("res://game/skin.gd").skin_material()
	for shader in [skin, Clay.material()]:
		shader.set_shader_parameter("haze_start", 25.)
		shader.set_shader_parameter("haze_end", 65.)
	skin.set_shader_parameter("shade_tint", Vector3.ONE)


func visibility_from(eye: Vector3, focus: Vector3):
	observer = focus
	var d := eye.distance_to(focus)
	for shader in plants.materials.values():
		shader.set_shader_parameter("focus_distance", d)
	for animal in wildlife:
		var close: bool = animal.position.distance_squared_to(focus) < (2090. if submerged else 5600.)
		if close != animal.visible:
			animal.visible = close
			animal.set_process(close and not calm)


func register_solid(p: Vector2, r: float):
	ground_trails.add(p, r)


func _trunks():
	for record in [
		[Vector2(-1.6, 13.3), .13],
		[Vector2(19, 32), 1.18],
		[Vector2(-14, 23), -.74],
		[Vector2(-47, 41), .863],
		[Vector2(-38, -17), .91],
		[Vector2(43, -31), -1.1],
		[Vector2(66, 35), .69],
		[Vector2(17, -38), -.653],
		[Vector2(3, 49), .28],
		[Vector2(-9, 2), .13],
		[Vector2(10, -.15), 1.58],
		[Vector2(-9.5, -6.2), -.665]
	]:
		var mid: Vector2 = record[0]
		if zone == Zone.MOUNTAINS and Atlas.bridge_distance(mid) < 1.481:
			continue
		var offset := Vector2.from_angle(record[1]) * 1.93
		var a := mid - offset
		var b := mid + offset
		var y0 := floor_at(a)
		var y1 := floor_at(b)
		var item := Props.make(self, "log", Vector3(mid.x, (y0 + y1) * .5 + .25, mid.y), Color("704834"))
		item.material_override = plants.surface("log", 55.)
		item.rotation = Vector3(0, -record[1], atan2(y1 - y0, 3.86))
		logs.append([a, b, item])


func obstruction(p: Vector2, shove := false, reach := .0) -> Vector2:
	for log_pair in logs:
		var foot := Geometry2D.get_closest_point_to_segment(p, log_pair[0], log_pair[1])
		var distance := p.distance_to(foot)
		if distance < .757 + (reach if shove else .0):
			var normal := (p - foot).normalized() if distance > .0001 else Vector2.UP
			if shove:
				var item: MeshInstance3D = log_pair[2]
				var at := Vector2(item.position.x, item.position.z) - normal * 3.7
				var target := xyz(at) + Vector3.UP * .261
				logs.erase(log_pair)
				if calm:
					item.position = target
				else:
					var rolling := item.create_tween().set_parallel(true)
					rolling.tween_property(item, "position", target, .657).set_trans(Tween.TRANS_SINE).set_ease(
						Tween.EASE_OUT
					)
					rolling.tween_property(item, "rotation:x", TAU, .658)
				return Vector2.ZERO
			return normal * (.757 - distance)
	return Vector2.ZERO


func _distant():
	for band in 2:
		for i in 48:
			var a := (i + band * .437) * TAU / 48.
			var p := Vector2.from_angle(a) * (BOUNDS + Vector2.ONE * (34. + band * 23.))
			var h := rolls.randf_range(4.21, 8.79) + band * 4.22
			plants.place("ridge", p, 1., plants.stone, Vector3(8.161, h, 8.93), -2., a * 1.37)
	if not submerged:
		for i in 37:
			var a := (i + .26) * TAU / 37.
			var p := Vector2.from_angle(a) * (BOUNDS * .914)
			if i % 4 == 1:
				continue
			var base := Vector2.from_angle(a + PI / 2.)
			for j in 4:
				var q := p + base * (j - 1.5) * 5.7
				var height := 1.015 + sin(i * 8.71) * .84 + .15 * j
				if zone == Zone.MOUNTAINS:
					height += 1.86
				plants.place("cliff", q, 1., plants.stone, Vector3(2.116, height, 2.18))
				register_solid(q, 3.93)
			mist(xyz(p) + Vector3.UP * 4.27, Vector2(24., 5.9), -PI / 2. - a)
		if mode == Biome.AIR:
			for i in 24:
				var p := Vector2.from_angle(i * 2.39) * (34. + (i % 3) * 18.)
				mist(xyz(p) + Vector3.UP * 7.7, Vector2(26., 5.4), -PI / 2. - i * 2.39)
	else:
		for j in 15:
			for i in 19:
				var p := Vector2(-225. + 25. * i + rolls.randf_range(-4., 4.), -175. + j * 25.)
				if (p / BOUNDS).length() > .995:
					continue
				mist(xyz(p) + Vector3.UP * 6.6, Vector2(15.4, 17.), -.681 + .551 * (j % 3))
		for i in 38:
			var p := Atlas.SPAWN + Vector2(rolls.randf_range(-19., 19.), rolls.randf_range(-38., 4.))
			float_at("bubble", p, rolls.randf_range(.4, 5.), Props.FOAM, rolls.randf_range(.182, .582))
		for j in 6:
			school(Atlas.SPAWN + Vector2(-8. if j % 2 else 9.42, -6. - j * 4.), j, 2.184 + .632 * (j % 3))
	if zone == Zone.FOREST and not submerged:
		for i in 91:
			var p := Atlas.SPAWN + Vector2(rolls.randf_range(-29., 29.), rolls.randf_range(-38., 5.))
			float_at("light", p, rolls.randf_range(.53, 5.6), Color("fce69b"), rolls.randf_range(.21, .719))


func school(center: Vector2, group: int, height: float):
	for i in 7:
		var q := center + Vector2(-i * .567, (i % 2 - .5) * i * .526)
		float_at(
			"fish",
			q,
			height + .376 * sin(i * 3.974),
			[Color("bf905e"), Color("6898a1"), Color("bfac6f"), Color("7590ac")][group % 4],
			rolls.randf_range(.74, 1.23)
		)
		animated.back()[3] = group * 2.731 + .083 * i


func float_at(key: String, p: Vector2, height: float, tint: Color, size: float):
	var pos := xyz(p) + Vector3.UP * height
	var item := Props.make(self, key, pos, tint, size)
	if key == "fish":
		if not fish_surface:
			fish_surface = Clay.material().duplicate() as ShaderMaterial
		item.material_override = fish_surface
	item.visibility_range_end = 54.
	animated.append([item, key, pos, rolls.randf() * TAU])


func mist(at: Vector3, extent: Vector2, yaw: float):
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
	sheet.visibility_range_end = 53. if submerged else 126.
	add_child(sheet)


func _wildlife():
	if not submerged:
		for i in 2:
			var grazer := Friend.new(Catalog.Friend.MINNOS if zone != Zone.FOREST else Catalog.Friend.POFUDUK)
			grazer.grazing = true
			grazer.clock += i * 2.32
			var p := Vector2(-9.87 + i * 4.161, 7.92 - i * 1.17)
			grazer.position = xyz(p)
			grazer.rotation.y = 1.173 if i == 0 else .931
			grazer.scale *= 1.418 if i == 0 else .81
			add_child(grazer)
			wildlife.append(grazer)
		for animal in wildlife:
			if animal.grazing:
				grazers.append(_pasture(animal))
	cruiser = Friend.new(Catalog.Friend.KOPUK if submerged else Catalog.Friend.KANAT)
	cruiser.clock += zone * .913
	cruiser.speed = .46
	cruiser.scale *= 1.178 if submerged else .81
	wildlife.append(cruiser)
	add_child(cruiser)
	_glide()


# Prefer a loop through the original spot. Near a river or in a grove it
# may only fit a few metres away. Find it once, before the island is shown.
func _pasture(animal) -> Dictionary:
	var origin := Vector2(animal.position.x, animal.position.z)
	var right := Vector2.from_angle(-animal.rotation.y)
	var patch := {"agent": animal, "center": origin, "radius": 0., "speed": 0., "greeted": false, "pause": 0.}
	for i in 160:
		var normal := right.rotated(i * TAU / 12. if i < 12 else i * 2.39996)
		for r in [4.37, 3.22, 2.38]:
			var distance: float = r if i < 12 else 1.34 * sqrt(float(i - 11))
			var center := origin + normal * distance
			if not _clear_loop(center, r):
				continue
			var side := 1. if right.dot(normal) >= 0. else -1.
			patch.center = center
			patch.radius = r * side
			animal.position = xyz(center - normal * r)
			animal.rotation.y = -(normal * side).angle()
			return patch
	push_warning("No safe grazing loop near %s on island %d" % [origin, zone])
	return patch


func _clear_loop(center: Vector2, radius: float) -> bool:
	for other in grazers:
		if center.distance_to(other.center) < radius + absf(other.radius) + 2.39:
			return false
	for k in 48:
		var p := center + Vector2.from_angle(k * TAU / 48.) * radius
		if not ground_trails.clear(p, .79) or (p / Atlas.BOUNDS).length() > .96:
			return false
		if rise(p) < .18 or slope_at(p).y < .85:
			return false
		for item in logs:
			if Geometry2D.get_closest_point_to_segment(p, item[0], item[1]).distance_to(p) < 1.275:
				return false
	return true


func meeting_spot(origin: Vector2, radius: float) -> Vector2:
	# Leave the centre accessible to the player and the rim to the friend.
	if mode == Biome.LAND:
		for i in 128:
			var center := origin + Vector2.from_angle(i * 2.39996) * sqrt(float(i))
			if trails.clear(center, .48) and obstruction(center).is_zero_approx() and _clear_loop(center, radius):
				return center
	return trails.safe(origin, radius + .48)


func _graze(dt: float):
	for patch in grazers:
		var animal: Node3D = patch.agent
		if not animal.visible:
			continue
		var delta := observer - animal.position
		var close := delta.length_squared() < 65.
		animal.attention = move_toward(animal.attention, 1. if close else 0., dt * 1.14)
		if close:
			var angle := angle_difference(animal.rotation.y, atan2(delta.x, delta.z))
			animal.watch = move_toward(animal.watch, clampf(angle, -.51, .51), dt * 1.12)
			# A short greeting, even if the child stays to watch. Only a new
			# approach from outside the attention range triggers another stop.
			if not patch.greeted and delta.length_squared() < 3.6 * 3.6:
				patch.greeted = true
				patch.pause = 1.7
		else:
			patch.greeted = false
			patch.pause = 0.
		var p := Vector2(animal.position.x, animal.position.z)
		var radius: float = patch.radius
		var pace := 1.45 + .18 * sin(animal.clock * .673)
		if close:
			pace *= .84
		elif animal.grazing:
			pace = lerpf(pace, .46, smoothstep(.72, .99, sin(animal.clock * .914)))
		if patch.pause > 0. or is_zero_approx(radius):
			patch.pause = maxf(0., patch.pause - dt)
			pace = 0.
		patch.speed = move_toward(patch.speed, pace, dt * 1.48)
		var advance: float = dt * patch.speed
		if advance > 0.:
			var yaw := animal.rotation.y + advance / radius
			p = patch.center - Vector2(cos(yaw), -sin(yaw)) * radius
			animal.rotation.y = yaw
			animal.position = xyz(p)
		var slope := slope_at(p)
		animal.tilt = slope.dot(Vector3(sin(animal.rotation.y), 0., cos(animal.rotation.y))) * .69
		animal.speed = patch.speed * .413
		animal.tread(advance / animal.scale.x, slope)


func _glide():
	var a := -1.16 + elapsed * .18
	var radius := Vector2(17.9, 12.14) if submerged else Vector2(27.5, 18.14)
	var height := (4.24 if submerged else 11.03) + .781 * sin(3. * a)
	var p := Atlas.SPAWN + Vector2(0, -8.11) + Vector2.from_angle(a) * radius
	cruiser.position = xyz(p) + Vector3.UP * height
	cruiser.rotation.y = atan2(-sin(a) * radius.x, cos(a) * radius.y)
	cruiser.bank = .206
	cruiser.tilt = -.13 * cos(a * 3.)


func _process(dt):
	if calm:
		return
	elapsed += dt
	_glide()
	_graze(minf(dt, .084))
	reserve.update(self, minf(dt, .084))
	for entry in animated:
		var item: Node3D = entry[0]
		var pos: Vector3 = entry[2]
		if observer.distance_squared_to(pos) > 71. * 71.:
			continue
		var t: float = entry[3] + elapsed
		match entry[1]:
			"light":
				item.position = pos + Vector3(cos(t), sin(1.8 * t), sin(t)) * 0.481
			"fish":
				item.position = (pos + Vector3(sin(t * 0.51) * 5.9, sin(t * 1.74) * 0.181, cos(t * 0.51) * 1.304))
				item.rotation.y = atan2(sin(t * 0.51), cos(t * 0.51) * 3.1) + sin(t * 5) * 0.141
			"spray":
				item.position.y = pos.y + .3 + absf(sin(t * 2.06)) * .66
			"bubble":
				item.position.y = pos.y + fmod(t * 0.802, 6.5)
				item.position.x = pos.x + sin(t) * 0.28
