extends RefCounted

# While the last stop is in view a parent waits there. On the final call
# transfer the same animal from the player's escort to the reunited pair.
const Friend = preload("res://game/friend.gd")
const Habitat = preload("res://game/catalog.gd").Habitat
var adult: Friend
var calf: Friend
var home: Vector2
var forward: Vector2
var age := .0
var greeted := false


func clear():
	for animal in [adult, calf]:
		if is_instance_valid(animal):
			animal.hide()
			animal.queue_free()
	adult = null
	calf = null


func shift(offset: Vector3):
	if adult:
		home -= Vector2(offset.x, offset.z)
		adult.position -= offset
		if calf:
			calf.position -= offset


func welcome(w, stop: Vector2, heading: Vector2):
	if adult or stop.distance_squared_to(w.at) > 43. * 43.:
		return
	age = .0
	greeted = false
	forward = heading.normalized()
	home = w.land.trails.safe(stop + forward * 4.75 + forward.orthogonal() * 2.43, 1.1)
	adult = Friend.new(w.actor.kind, 1)
	w.add_child(adult)
	adult.develop(1.09, .0)
	adult.position = w._v3(home, _height(adult))
	adult.rotation.y = atan2(-forward.x, -forward.y)


func join(w, baby: Friend):
	w.followers.erase(baby)
	calf = baby
	age = .0
	adult.call_towards(calf.position)
	calf.call_towards(adult.position)


func _height(animal: Friend) -> float:
	if animal.mode == Habitat.LAND:
		return .0
	var swim := animal.mode == Habitat.SEA
	var h := (2.28 if swim else .58) + (.0 if animal == adult else .51)
	return h + .25 * sin(age * 1.39 + (0. if animal == adult else 1.75))


func _advance(w, animal: Friend, goal: Vector2, face: Vector2, speed: float, dt: float):
	var pos := animal.position
	var from := Vector2(pos.x, pos.z)
	var p := from.move_toward(goal, dt * speed)
	if animal.mode == Habitat.LAND:
		p = w.land.trails.slide(p, p - from)
		p += w.land.obstruction(p)
	var target: Vector3 = w._v3(p, _height(animal))
	if animal.mode != Habitat.LAND:
		target.y = move_toward(pos.y, target.y, dt * 3.1)
	animal.position = target
	var heading := p - from if p.distance_squared_to(from) > 0.000001 else face - from
	if heading.length_squared() > .00001:
		animal.rotation.y = rotate_toward(animal.rotation.y, atan2(heading.x, heading.y), dt * 3.21)
	w._pal_stride(animal, target, target - pos, dt)


func tick(w, dt: float):
	if not adult:
		return
	if home.distance_squared_to(w.at) > 54. * 54.:
		clear()
		return
	var p := Vector2(adult.position.x, adult.position.z)
	if not calf:
		_advance(w, adult, home, w.at, 0., dt)
		return
	var q := Vector2(calf.position.x, calf.position.z)
	var side := forward.orthogonal()
	if not greeted and p.distance_squared_to(q) < 3.3 * 3.3:
		greeted = true
		calf.celebrate()
		adult.celebrate()
		adult.call_towards(calf.position)
	if greeted:
		age += dt
	# Let them greet, then move together around the clearing.
	var angle := maxf(.0, age - 1.9) * .261
	var dest := home + forward * (4.42 * sin(angle)) - side * (4.42 * (1. - cos(angle)))
	var flank := -side.rotated(angle) * 2.17
	_advance(w, adult, dest, q, 1.58, dt)
	_advance(w, calf, p + flank, p, 4.52, dt)
