extends Node3D

const Clay = preload("res://game/clay.gd")
const HideMesh = preload("res://game/skin.gd")
const TIMES := ["Gün döngüsü", "Gündüz", "Gün batımı", "Gece"]
const WEATHER := ["Değişken", "Açık", "Yağmur", "Sis"]
const CURRENTS := ["Değişken", "Durgun", "Akıntı", "Bulanık su"]
const CYCLE := 255.
const PERIOD := 57.
var ground
var day_choice := 0
var sky_choice := 0
var clock := 0.
var night := 0.
var sunset := 0.
var wet := 0.
var mist := 0.
var refresh := 0.
var drops: MultiMeshInstance3D
var motes: MultiMeshInstance3D
var quiet := false
var applied := Vector4.INF
var rain := AudioStreamPlayer.new()


func setup(island):
	ground = island
	quiet = ground.calm
	drops = _swarm(false, 220 if ground.submerged else 530)
	motes = _swarm(true, 96)
	rain.stream = load("res://art/field/stream.ogg" if ground.submerged else "res://art/field/rain.ogg")
	if rain.stream:
		rain.stream.loop = true
	add_child(rain)
	_apply()


func _swarm(glow: bool, total: int) -> MultiMeshInstance3D:
	var cloud := MultiMeshInstance3D.new()
	cloud.multimesh = MultiMesh.new()
	cloud.multimesh.transform_format = MultiMesh.TRANSFORM_3D
	cloud.multimesh.use_custom_data = true
	cloud.multimesh.mesh = QuadMesh.new()
	cloud.multimesh.instance_count = total
	var rng := RandomNumberGenerator.new()
	rng.seed = 10671 if glow else 4052
	for i in total:
		cloud.multimesh.set_instance_transform(i, Transform3D.IDENTITY)
		cloud.multimesh.set_instance_custom_data(i, Color(rng.randf(), rng.randf(), rng.randf(), rng.randf()))
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://game/drift.gdshader")
	mat.set_shader_parameter("underwater", ground.submerged)
	mat.set_shader_parameter("fireflies", glow)
	cloud.material_override = mat
	cloud.custom_aabb = AABB(Vector3(-300, -90, -300), Vector3(600, 180, 600))
	cloud.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	cloud.hide()
	add_child(cloud)
	return cloud


func conditions() -> Array:
	return CURRENTS if ground.submerged else WEATHER


func set_time(index: int):
	day_choice = clampi(index, 0, 3)
	tick(0., true)


func set_sky(index: int):
	sky_choice = clampi(index, 0, 3)
	tick(0., true)


func _pattern() -> int:
	if sky_choice != 0:
		return sky_choice
	return [1, 2, 1, 3][floori(clock / PERIOD) % 4]


func pace(direction: Vector2) -> float:
	if ground.submerged:
		# A following current helps swimmers, but never moves a resting child.
		return 1. + wet * .19 * direction.dot(Vector2(.94, -.34))
	return 1. - wet * .047 if ground.mode == 0 else 1. + wet * .107 * direction.x


func tick(dt: float, snap := false):
	if not ground.calm:
		clock += dt
	var sun := cos(clock * TAU / CYCLE)
	night = 1. - smoothstep(-.57, .08, sun) if day_choice == 0 else float(day_choice == 3)
	sunset = (1. - smoothstep(.025, .523, absf(sun - .066))) if day_choice == 0 else float(day_choice == 2)
	var kind := _pattern()
	var fade := 1. if snap else clampf(dt * .26, 0., 1.)
	wet = move_toward(wet, float(kind == 2), fade)
	mist = move_toward(mist, float(kind == 3), fade)
	for item in [drops, motes]:
		var opacity := wet if item == drops else night
		item.visible = opacity > .02 and (not ground.calm or item == motes)
		if item.visible:
			item.material_override.set_shader_parameter("clock", clock)
			item.material_override.set_shader_parameter("strength", opacity)
	refresh -= dt
	if snap or refresh <= 0. or ground.calm != quiet:
		var light := Vector4(night, sunset, wet, mist)
		if snap or ground.calm != quiet or not light.is_equal_approx(applied):
			_apply()
			applied = light
		quiet = ground.calm
		refresh = .167


func listen(enabled: bool):
	if enabled and wet > .015 and rain.stream:
		rain.volume_db = linear_to_db(wet * .091)
		if not rain.playing:
			rain.play()
	elif rain.playing:
		rain.stop()


func _apply():
	var sea: bool = ground.submerged
	var haze: Vector3 = ground.haze
	var factor := Vector3.ONE
	factor = factor.lerp(Vector3(1.16, .79, .608), sunset)
	factor = factor.lerp(Vector3(.71, .814, .95), wet)
	factor = factor.lerp(Vector3(.387, .514, .789) if sea else Vector3(.437, .578, .849), night)
	var light: Vector3 = ground.daylight * factor
	haze = haze.lerp(Vector3(.825, .912, .61) if sea else Vector3(.995, .61, .31), sunset * .83)
	haze = haze.lerp(Vector3(.126, .482, .587) if sea else Vector3(.429, .582, .713), wet * .82)
	haze = haze.lerp(Vector3(.452, .784, .776) if sea else Vector3(.824, .857, .846), mist * .76)
	haze = haze.lerp(Vector3(.044, .142, .278) if sea else Vector3(.106, .184, .322), night)
	var clarity := 1. - mist * .681 - wet * .236
	ground.sky_material.set_shader_parameter(
		"daylight", light if ground.zone != 3 else Vector3(.379, .453, .62) * factor
	)
	ground.sky_material.set_shader_parameter("night", night)
	ground.sky_material.set_shader_parameter("veil", mist + wet * .62)
	ground.sky_material.set_shader_parameter("horizon", haze)
	ground.sun.rotation_degrees = Vector3(-43. + 22. * sunset, -43. + 49. * sunset, 0.)
	ground.terrain.set_shader_parameter("light_tint", light)
	ground.terrain.set_shader_parameter("fog", haze)
	ground.terrain.set_shader_parameter("wet", wet)
	ground.terrain.set_shader_parameter("clarity", clarity)
	if ground.falls_material:
		ground.falls_material.set_shader_parameter("light_tint", factor)
	if ground.atmosphere:
		ground.atmosphere.set_shader_parameter("light_tint", factor)
	if ground.water:
		var color: Color = ground.SEA[ground.zone]
		ground.water.set_shader_parameter("water", Vector3(color.r, color.g, color.b) * factor)
		ground.water.set_shader_parameter("fog", haze)
		ground.water.set_shader_parameter("clarity", clarity)
	for shader in ground.plants.materials.values():
		shader.set_shader_parameter("daylight", light)
		shader.set_shader_parameter("fog", haze)
		shader.set_shader_parameter("haze_end", (54. if sea else 132.) * clarity)
	for shader in [HideMesh.skin_material(), Clay.material(), ground.fish_surface]:
		if shader:
			shader.set_shader_parameter("haze", haze)
			shader.set_shader_parameter("haze_start", (8. if sea else 16.) * clarity)
			shader.set_shader_parameter("haze_end", (48. if sea else 112.) * clarity)
	HideMesh.skin_material().set_shader_parameter("shade_tint", light.lerp(Vector3.ONE, .27))
