extends RefCounted

# Meals and naps are choices the child can make anywhere. Time passes only
# while playing. The meters never take an ability or a story step away.
const Book = preload("res://game/catalog.gd")
const Kind = Book.Friend
const Props = preload("res://game/props.gd")
enum { NONE = -1, FOOD, WATER, SLEEP }
static var FOOD_MODEL := Book.FRIENDS.map(func(a): return a.meal)
# Length and height of each snout in the local frame of the head.
const SNOUT := [
	Vector2(.72, -.11),
	Vector2(1.4, -.147),
	Vector2(.675, -.12),
	Vector2(1.028, -.175),
	Vector2(.785, -.154),
	Vector2(1.068, -.127)
]
const DIET := {"fronds": "Yaprak", "fish": "Balık", "snack": "Et"}

var state := NONE
var meters := Vector3(.71, .68, .74)
var time := 0.
var item: Node3D
var rested := false
var hidden: Array[Node3D] = []
var message := ""
var notice := 0.


func say(text: String, duration := 1.8):
	message = text
	notice = duration


func sleeping() -> bool:
	return state == SLEEP


func refreshed() -> bool:
	return meters.x >= .82 and meters.y >= .82 and meters.z >= .82


func begin(world, id: int):
	if id < FOOD or id > SLEEP:
		return
	if state == id:
		if sleeping():
			wake(world)
		return
	finish(world)
	state = id
	time = 0.
	notice = 0.
	world.stop_moving()
	world.journey.looking = false
	world.actor.gesture.sprint = 0.
	var a = world.actor
	if sleeping():
		rested = false
		# Keep a resting animal in view without its guide, targets or a
		# follower in the foreground. Restore only previously visible nodes.
		var nearby := [world.practice, world.marker, world.pulse_ring]
		nearby.append_array(world.guide)
		nearby.append_array(world.scent)
		nearby.append_array(world.followers)
		for node in nearby:
			if node.visible:
				hidden.append(node)
				node.hide()
		if a.mode == Book.Habitat.AIR:
			# A folded-wing pterosaur rests on a branch, never in mid-flight.
			item = Props.make(a, "perch", Vector3(0, .667, -.93), Color.WHITE)
		return
	var key: String = FOOD_MODEL[a.kind] if id == FOOD else "drink"
	var color := Color("77abaf") if key == "fish" else Color.WHITE
	item = Props.make(a.head, key, Vector3.ZERO, color)
	item.hide()
	if key == "fish":
		item.rotation.y = PI * .5
	elif key == "snack":
		item.rotation.y = .74
	world.app.audio.effect("sip" if id == WATER else "munch")


func finish(world):
	if state == NONE:
		return
	if is_instance_valid(item):
		item.hide()
		item.queue_free()
	for node in hidden:
		if is_instance_valid(node):
			node.show()
	hidden.clear()
	item = null
	world.actor.gesture.chew = 0.
	world.actor.gesture.sip = 0.
	world.actor.gesture.sleep = 0.
	state = NONE


func wake(world):
	if not sleeping():
		return
	finish(world)
	say("Dinçsin! Yetenek daha hızlı dolar" if refreshed() else "Günaydın!")
	world.app.audio.note(5, -11)


func tick(world, dt: float):
	notice = maxf(0., notice - dt)
	if state == NONE:
		var active: float = minf(1.5, world.velocity.length() * .127)
		meters = (meters - dt * Vector3(.0021 + .0022 * active, .0027 + .0036 * active, .0013 + .0034 * active)).maxf(
			0.
		)
		return
	time += dt
	var a = world.actor
	var calm: bool = world.app.profile.reduced_motion
	var ease := 1. if calm else smoothstep(0., .52, time)
	if sleeping():
		a.gesture.sleep = ease
		meters.z = move_toward(meters.z, 1., dt * .21)
		if not rested and time > 1.8 and meters.z >= 1.:
			rested = true
			if world.kit:
				world.kit.nest.bond(SLEEP)
			world.app.audio.note(4, -15)
		return
	var weight := ease * (1. - smoothstep(1.34, 1.87, time))
	a.gesture.chew = weight if state == FOOD else 0.
	a.gesture.sip = weight if state == WATER else 0.
	var bite := 1. if calm else 1. - smoothstep(.41, 1.6, time)
	var amount: float = (.74 + bite * .34) / a.head.scale.x
	if state == FOOD and FOOD_MODEL[a.kind] == "fish":
		amount *= .79
	item.scale = Vector3.ONE * maxf(.002, amount * (1. if calm else ease * bite))
	# Follow the moving gap between the jaws as the mouth takes a bite.
	var tip: Vector2 = SNOUT[a.kind] if a.kind < SNOUT.size() else a.snout
	var upper := Vector3(0., tip.y, tip.x * lerpf(.64, 1., bite))
	var lower: Vector3 = a.jaw.transform * (upper - a.jaw.position)
	var dip := .264 if state == WATER else .088
	item.position = upper.lerp(lower, .5) + Vector3(0., -dip, .284) * bite
	item.show()
	if time >= .26:
		meters[state] = move_toward(meters[state], 1., dt * .793)
	if time >= 1.89:
		meters[state] = 1.
		if world.kit:
			world.kit.nest.bond(state)
		say("Dinçsin! Yetenek daha hızlı dolar" if refreshed() else ("Afiyet olsun!" if state == FOOD else "Su içtin!"))
		finish(world)
		if not calm:
			a.celebrate()
		world.app.audio.note(3, -11)


func cue(kind: int) -> String:
	if state == FOOD:
		return DIET[FOOD_MODEL[kind]] + " yiyorsun"
	if state == WATER:
		return "Su içiyorsun"
	return message if notice > 0. else ""
