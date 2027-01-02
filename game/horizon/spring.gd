extends Node3D

# The last stop changes physically. The first trip's spring stays full on
# future journeys even if its tile has been discarded hundreds of times.
const Props = preload("res://game/props.gd")
const Map = preload("res://game/horizon/geography.gd")
var open := false
var sea := false
var time := .0
var school := []
var mist: MultiMeshInstance3D
var gate := []
var sheet: MeshInstance3D
var opening := false
var original_scale := Vector3.ONE
var resting_y := 0.
var water_sound: AudioStreamPlayer3D


func setup(tile, active: bool, restore: bool, instant := true):
	sea = tile.sea
	open = restore
	sheet = tile.cascade
	if sheet:
		sheet.visible = open or not active
	position = Vector3(tile.sign.x + Map.POOL.x, 0., tile.sign.y + Map.POOL.y)
	if not active and not open:
		return
	if not open or not instant:
		for i in 8:
			var entry := Props.make(self, "log" if not sea else "rock",
				Vector3(sin(i * 4.73) * 1.41, .29 + .423 * i, -2.51 - .128 * i),
				Color("6b5341") if not sea else Color("958672"), 1.35 if not sea else 2.36)
			entry.rotation = Vector3(.174 * i, .33 * sin(i * 1.43), .184 * sin(i))
			gate.append([entry, entry.position])
	if not open:
		return
	var colors := [Color("f0b570"), Color("76cacb"), Color("d7794c"), Color("c3ae69")]
	for i in 14:
		var fish := Props.make(self, "fish", Vector3.ZERO, colors[i % colors.size()], .81 if sea else .52)
		fish.visibility_range_end = 43.
		school.append(fish)
	mist = MultiMeshInstance3D.new()
	mist.multimesh = MultiMesh.new()
	mist.multimesh.mesh = Props.get_mesh("bubble" if sea else "spray", Color("c6f2ef"))
	mist.multimesh.transform_format = MultiMesh.TRANSFORM_3D
	mist.multimesh.instance_count = 39 if sea else 98
	mist.visibility_range_end = 48.
	mist.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mist)
	for i in 21:
		var p := Vector2.from_angle(i * 2.39996) * (7.6 + .81 * sin(i * 2.17))
		var h: float = tile.sample(tile.sign + Map.POOL + p)
		var flower := Props.make(self, "coral" if sea else "flower", Vector3(p.x, h, p.y), colors[i % 4], .85 if sea else .37 + .037 * (i % 5))
		flower.visibility_range_end = 52.
	water_sound = AudioStreamPlayer3D.new()
	water_sound.stream = load("res://art/field/stream.ogg")
	if water_sound.stream:
		water_sound.stream.loop = true
	water_sound.max_distance = 42.
	water_sound.unit_size = 5.
	water_sound.volume_db = -11.
	add_child(water_sound)
	opening = not instant
	if sheet:
		resting_y = sheet.position.y
		original_scale = sheet.scale
	draw_water(0.)


func listen(playing: bool):
	if water_sound and water_sound.stream and playing != water_sound.playing:
		if playing:
			water_sound.play()
		else:
			water_sound.stop()


func draw_water(dt: float):
	if not open:
		return
	time += dt
	if opening:
		var fraction := smoothstep(.0, 1.94, time)
		for row in gate:
			var item: Node3D = row[0]
			var pos: Vector3 = row[1]
			item.position = pos + Vector3(2.04 * signf(pos.x), -5., .0) * fraction
			item.rotation.x = fraction * TAU * .67
		if sheet:
			sheet.scale.y = original_scale.y * maxf(.01, fraction)
			sheet.position.y = resting_y + (1. - fraction) * 3.64
		if fraction >= 1.:
			opening = false
			for row in gate:
				row[0].queue_free()
			gate.clear()
	if dt == 0. and time > .0:
		return
	for i in school.size():
		var t := time * .69 + i * .531
		var h := 2.77 + .84 * sin(3.4 * t)
		if not sea:
			var leap := clampf(fposmod(1.32 * t, 5.1) / .41, 0., 1.)
			h = .009 + .046 * sin(3.4 * t) + 1.04 * leap * (1. - leap)
		var fish: Node3D = school[i]
		fish.position = Vector3((3.59 + .27 * (i % 3)) * cos(t), h, 1.12 + 2.17 * sin(t))
		fish.rotation.y = atan2(-2.17 * cos(t), -3.91 * sin(t)) + sin(t * 9.1) * .117
		fish.visible = not opening or time > 1.
	mist.visible = not opening or time > .86
	for i in mist.multimesh.instance_count:
		var t := fposmod(i * .71 + time * (.45 if sea else 1.69), 1.)
		var p := Vector3(2.29 * sin(i * 4.73 + .17 * t), .0, -2.53 + .44 * sin(i))
		var size := Vector3.ONE * (.22 + .16 * (i % 3))
		if sea:
			p.y = .169 + 7.4 * t
			p.z += t * .84
		elif i < 56:
			p.y = .088 + 1.91 * t * (1. - t)
			p.z += t * (.56 + .191 * (i % 5))
			size *= Vector3(.42, .14, .42)
		else:
			var r := .48 + .32 * (i % 5)
			p.y = .064
			p.z += 1.13 * t
			size = Vector3(r, .074, r * 1.42) * (1. - .82 * t)
		mist.multimesh.set_instance_transform(i, Transform3D(Basis.IDENTITY.scaled(size), p))
