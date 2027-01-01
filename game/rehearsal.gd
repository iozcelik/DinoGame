extends RefCounted

# A specimen-only demonstration. It uses the real joints, effects and
# trajectories, without giving the player points or spending the field skill.
const Book = preload("res://game/catalog.gd")
const Trail = preload("res://game/strike_trail.gd")
const Talent = preload("res://game/talent_cue.gd")
const Props = preload("res://game/props.gd")
var trail := Trail.new()
var cue
var target: MeshInstance3D
var star: MeshInstance3D
var striking: bool
var active := false
var calm: bool
var time := .0
var angle := .0


func setup(studio):
	var animal = studio.animal
	studio.add_child(trail)
	trail.configure(animal.kind)
	cue = Talent.new(animal.kind)
	animal.add_child(cue)
	target = Props.make(studio, "target", Vector3.ZERO)
	star = Props.make(studio, "star", Vector3.ZERO, Color("f8b543"))
	target.hide()
	star.hide()


func begin(studio, is_strike: bool, reduced: bool):
	stop(studio)
	active = true
	angle = studio.angle
	striking = is_strike
	calm = reduced
	time = 0.
	var a = studio.animal
	a.set_process(false)
	a.reply_time = 0.
	# Face the amber disc even if the previous gesture turned the model.
	studio.angle = 1.18 if a.mode != Book.Habitat.AIR else .83
	studio.turn(0.)
	var b: AABB = studio.frame
	var heading: Basis = studio.camera.basis
	var height: float = studio.camera.size
	var width := height * Vector2(studio.size).aspect()
	if striking:
		var radius := width * .079
		var disc := b.get_center() + Vector3(width * .781, .02 * height, 0)
		target.position = heading * disc
		target.basis = heading * Basis.from_scale(Vector3.ONE * radius)
		star.position = target.position
		star.basis = target.basis
		studio.camera.position += heading.x * width * .212
		studio.camera.size *= 1.46
		if a.mode == Book.Habitat.AIR:
			# The wing tips swing below the tail at full extension.
			studio.camera.position -= heading.y * height * .064
			studio.camera.size *= 1.08
		trail.scale_factor = clampf(height * .207, .43, 1.13)
	else:
		studio.camera.size *= 1.32
		var effects: Dictionary = Book.FRIENDS[a.kind].effects
		if effects.get("altitude", 0.) < 0.:
			studio.camera.position -= heading.y * height * .10
			studio.camera.size *= 1.063
		elif effects.has("leap") or effects.has("gravity") or effects.has("air_turn"):
			studio.camera.position += heading.y * height * .065
		elif effects.has("rings"):
			studio.camera.position += heading.x * width * .064
	if calm:
		a.gesture.attack(.28 if striking else 0.)
		a.exertion = 0. if striking else 1.
		a._pose(0.)
		target.visible = striking
		studio.render_target_update_mode = SubViewport.UPDATE_ONCE
	else:
		studio.render_target_update_mode = SubViewport.UPDATE_WHEN_VISIBLE
		sample(studio, 0.)


func sample(studio, dt: float):
	if not active or calm:
		return
	time += dt
	if time >= 2.96:
		stop(studio)
		return
	var a = studio.animal
	if striking:
		# Slow motion leaves time to see where the move starts and ends.
		var p := clampf((time - .25) * .34, 0., .88)
		var hit := Trail.impact(a.kind)
		a.gesture.attack(p)
		a._process(dt)
		var progress := inverse_lerp(.154, hit, p)
		trail.sample(a, target.position, progress, false)
		star.visible = progress >= 1.
		target.visible = not star.visible
		star.rotation.y = sin(time * 6.) * .6
	else:
		var effects: Dictionary = Book.FRIENDS[a.kind].effects
		var u := smoothstep(.0, .52, time) * (1. - smoothstep(2.2, 2.9, time))
		a.skill_time = 1. if time < 2.36 else 0.
		var leap := effects.has("leap") or effects.has("gravity") or effects.has("air_turn")
		if leap:
			a.position.y = sin(clampf((time - .36) * .58, 0., 1.) * PI) * .68
			a.stretch = a.position.y
		elif effects.has("altitude"):
			a.position.y = signf(effects.altitude) * .38 * u
		a.speed = u * (1.23 if effects.has("pace") else .51)
		if effects.has("rooted"):
			a.speed = 0.
		a._process(dt)
		cue.sample(a, time, u, false)


func stop(studio):
	if not active:
		return
	active = false
	var a = studio.animal
	a.speed = 0.
	a.motion = 0.
	a.position = Vector3.ZERO
	a.stretch = 0.
	a.skill_time = 0.
	a.exertion = 0.
	a.gesture.attack(0.)
	a._pose(0.)
	a.set_process(not calm)
	studio.angle = angle
	studio.turn(0.)
	trail.clear()
	cue.hide()
	target.hide()
	star.hide()
	if calm:
		studio.render_target_update_mode = SubViewport.UPDATE_ONCE
