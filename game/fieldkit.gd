extends Node3D

const Wilds = preload("res://game/wilds.gd")
const Book = preload("res://game/catalog.gd")
const Props = preload("res://game/props.gd")
var sky := preload("res://game/climate.gd").new()
var nest := preload("res://game/companion.gd").new()
var trip := preload("res://game/outings.gd").new()
var w
var eyes := false
var at_eyes := false
var sign
var speaker
var voice_time := -1.
var queue := []
var sheets := {}


# Illustrated atlases are needed only after the first visit to the bag.
# Keep them for the current island and release them with the world.
func sheet(key: String) -> Texture2D:
	if not sheets.has(key):
		sheets[key] = load("res://art/kit/%s.png" % key)
	return sheets[key]


func setup(world):
	w = world
	for system in [sky, nest, trip]:
		add_child(system)
	sky.setup(w.ground)
	if not w.endless:
		nest.setup(w)
	trip.setup(w)
	sign = Props.make(self, "wave", Vector3.ZERO, Color("97fff2"))
	sign.hide()


func tick(dt: float):
	sky.tick(dt)
	sky.listen(w.app.page == "play" and w.app.profile.sound)
	nest.tick(dt)
	_sing(dt)
	if w.app.page == "play":
		trip.tick(dt)


func camera(immediate: bool, dt: float) -> bool:
	var use: bool = eyes and w.care.state == w.care.NONE and not w.dance_mode and w.practice.time < 0.
	var swap: bool = at_eyes != use
	at_eyes = use
	w.actor.visible = not use
	w.shadow.visible = not use
	w.camera.fov = 68. if use else 51.12
	if not use:
		return false
	# Keep the eye line level even while the animal is turning or flapping.
	var a = w.actor
	var up: float = a.base_y + a.head.position.y + a.eye_y * a.head.scale.y
	var eye: Vector3 = a.position + Vector3.UP * maxf(.76, up * a.scale.y)
	var direction := Vector3.FORWARD.rotated(Vector3.UP, w.route.yaw)
	if not (immediate or swap or w.app.profile.reduced_motion):
		eye.y = lerpf(w.camera.position.y, eye.y, 1. - exp(-dt * 8.))
	eye.y = maxf(eye.y, w.ground.floor_at(w.at) + .68)
	var pitch: float = clampf(w.camera_pitch + .117, -.365, .841)
	if a.mode == Book.Habitat.AIR:
		pitch += .23
	var look := direction * cos(pitch) - Vector3.UP * sin(pitch)
	w.camera.look_at_from_position(eye, eye + look)
	w.ground.visibility_from(eye, a.position)
	return true


func toggle_eyes():
	eyes = not eyes
	w.camera_pitch = 0.
	w.journey.looking = false
	w._camera(true)
	w.care.say("Dino gözü   ·   Ekranı kaydır" if eyes else "Dışarıdan bakış")
	if eyes:
		w.app.audio.say("kit_view", .12)


func sing():
	queue.clear()
	voice_time = .0
	speaker = null
	sign.hide()
	var by_kind := {}
	for a in w.ground.wildlife:
		if not a.visible or a.position.distance_squared_to(w.actor.position) > 42. * 42.:
			continue
		if not by_kind.has(a.kind) or _proximity(a) < _proximity(by_kind[a.kind]):
			by_kind[a.kind] = a
	queue = by_kind.values()
	queue.sort_custom(func(a, b): return _proximity(a) < _proximity(b))
	if queue.size() > 3:
		queue.resize(3)
	if nest.visible and nest.child and not queue.any(func(a): return a.kind == nest.species):
		queue.push_front(nest.child)
	if queue.is_empty():
		voice_time = -1.
		w.care.say("Dürbün işaretine yaklaş")
		w.app.audio.say("local_map")
		return
	w.app.audio.stop_voice()
	w.app.audio.effect("reply%d" % w.actor.kind, w.actor.kind)
	w.actor.call_towards(queue.front().position)
	w.care.say("Sürüye seslendin…")


func _proximity(a) -> float:
	return (
		w.actor.position.distance_squared_to(a.position)
		* (1. if w.camera.is_position_in_frustum(a.torso.global_position) else 2.)
	)


func _sing(dt: float):
	if voice_time < 0.:
		return
	voice_time += dt
	if not is_instance_valid(speaker):
		speaker = null
		sign.hide()
	if voice_time > 1.34:
		while not queue.is_empty() and not is_instance_valid(queue[0]):
			queue.pop_front()
		if queue.is_empty():
			voice_time = -1.
			sign.hide()
			speaker = null
			return
		speaker = queue.pop_front()
		voice_time = 0.
		var id: int = speaker.kind
		w.app.audio.effect("reply%d" % id, id)
		if not w.app.profile.reduced_motion:
			speaker.call_towards(w.actor.position)
		w.care.say(Wilds.NAMES[id] + " seslendi!", 1.34)
		var book = w.app.profile.collection
		if (book.echoes & (1 << id)) == 0:
			book.echoes |= 1 << id
			w.app.profile.save()
	if speaker:
		sign.visible = speaker.is_visible_in_tree() and voice_time < 1.
		sign.position = speaker.head.global_position + Vector3.UP * 1.1
		sign.rotation.y = w.route.yaw
		sign.scale = Vector3.ONE * (.55 if w.app.profile.reduced_motion else .27 + .72 * voice_time)
