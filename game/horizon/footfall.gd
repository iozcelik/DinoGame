extends MultiMeshInstance3D

# One batch for all ripples, grains of dust and little water droplets.
const WATER = preload("res://game/relief.gd").WATER
const SLOTS := 12

class Step:
	var point: Vector3
	var wet: bool
	var energy: float
	var age := .0
	var angle: float

var steps: Array[Step] = []
var next_angle := .0


func _init():
	var batch := MultiMesh.new()
	batch.transform_format = MultiMesh.TRANSFORM_3D
	batch.use_custom_data = true
	batch.mesh = QuadMesh.new()
	batch.instance_count = SLOTS * 6
	batch.visible_instance_count = 0
	multimesh = batch
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var shader := ShaderMaterial.new()
	shader.shader = preload("res://game/horizon/footfall.gdshader")
	material_override = shader
	hide()


func reset():
	steps.clear()
	multimesh.visible_instance_count = 0
	hide()


func shift(offset: Vector3):
	for step in steps:
		step.point -= offset


func contact(point: Vector3, energy: float, rain: float):
	var step := Step.new()
	step.wet = point.y <= WATER
	if not step.wet and (rain > .48 or energy < .37):
		return
	if steps.size() == SLOTS:
		steps.pop_front()
	step.energy = energy
	step.point = point
	step.angle = next_angle
	next_angle = fposmod(next_angle + 2.39996, TAU)
	if step.wet:
		step.point.y = WATER + .015
	steps.append(step)


func _put(index: int, p: Vector3, size_m: float, kind: float, t: float, light: float):
	multimesh.set_instance_transform(index, Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * size_m), p))
	multimesh.set_instance_custom_data(index, Color(kind, t, light, 1.))


func tick(dt: float, night: float):
	if steps.is_empty():
		return
	var index := 0
	var light := 1. - .67 * night
	for i in range(steps.size() - 1, -1, -1):
		var step := steps[i]
		step.age += dt
		var duration := 1.28 if step.wet else .55
		if step.age >= duration:
			steps.remove_at(i)
			continue
		var t := step.age / duration
		var power := step.energy
		if step.wet:
			var width := (.33 + power) * (.42 + 2.23 * sqrt(t))
			_put(index, step.point, width, .0, t, light)
			index += 1
		for j in (5 if step.wet else 3):
			var angle := step.angle + j * 2.4
			var out := Vector3(cos(angle), .0, sin(angle))
			var speed := power * (.79 + float(j % 3) * .21)
			var p := step.point + out * (.054 + step.age * speed)
			if step.wet:
				var v := .91 + 1.94 * speed
				p.y += step.age * (v - 4.905 * step.age)
				if p.y < step.point.y:
					continue
				_put(index, p, .045 + .058 * power, 1., step.age * 4.905 / v, light)
			else:
				p.y += .102 + speed * (.38 * t - .11 * t * t)
				_put(index, p, (.18 + t * .68) * power, .5, t, light)
			index += 1
	multimesh.visible_instance_count = index
	visible = index > 0
