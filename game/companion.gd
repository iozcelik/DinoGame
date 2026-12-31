extends Node3D
# This companion lives in free exploration. The youngster in the story
# has its own family, destination and save data.
const Book = preload("res://game/catalog.gd")
const Wilds = preload("res://game/wilds.gd")
const Friend = preload("res://game/friend.gd")
const Props = preload("res://game/props.gd")
const Atlas = preload("res://game/atlas.gd")
const NAMES := ["Çakıl", "Benek", "Boncuk"]
var w
var book
var id: int
var species: int
var child
var shade
var point: Vector2
var previous: Vector2
var heading := 0.


func setup(world):
	w = world
	id = w.actor.kind
	book = w.app.profile.collection
	# Marine reptiles in the roster bore live young. Rescue a sea turtle
	# hatchling on the beach instead of giving a mosasaur an egg.
	species = Wilds.TURTLE if w.ground.submerged else id
	if hatched():
		spawn()


func hatched() -> bool:
	return book.cracks[id] == 3


func size_stage() -> float:
	return .341 + .083 * book.count(book.care[id])


func nickname() -> String:
	return NAMES[book.named[id]]


func spawn():
	if child:
		return
	child = Friend.new(species)
	add_child(child)
	child.head.scale *= 1.132
	child.scale = Vector3.ONE * size_stage()
	if child.mode == Book.Habitat.LAND:
		shade = Props.make(self, "shade", Vector3.ZERO, Color.WHITE)
	place()
	visible = not book.stay[id]


func place():
	if not child:
		return
	var side := Vector2(2.52, .38).rotated(-w.route.yaw)
	point = w.ground.trails.safe(Atlas.limit(w.at + side))
	child.position = w._v3(point, w._base_height() + w.lift * .6)
	previous = w.at
	heading = w.actor.rotation.y
	child.rotation.y = heading
	_update_shade()


func hatch():
	if book.supplies[id] != 3 or hatched():
		return
	book.cracks[id] += 1
	w.app.profile.save()
	if hatched():
		spawn()
		child.celebrate()


func bond(action: int):
	if not child or not visible or (book.care[id] & (1 << action)):
		return
	book.care[id] |= 1 << action
	w.app.profile.save()
	if book.care[id] == 7:
		w.app.audio.say("kit_grow", .28)
	w.app.audio.note(5, -14)


func _update_shade():
	if shade:
		shade.position = w._surface(point) + Vector3.UP * .061
		shade.scale = Vector3(1.22, 1., 1.58) * child.scale.x


func tick(dt: float):
	if not child or not visible:
		return
	var moving: bool = w.velocity.length_squared() > .15
	if moving:
		heading = lerp_angle(heading, w.actor.rotation.y, 1. - exp(-dt * 3.8))
	var offset := Vector2(1.69, -2.84).rotated(-heading)
	if not moving:
		offset = Vector2(2.724, .372).rotated(-w.route.yaw)
	var target: Vector2 = Atlas.limit(w.at + offset)
	if point.distance_squared_to(w.at) > 11. * 11.:
		point = previous
	previous = w.at
	var pace: float = Book.TRAVEL_SPEED[id]
	var delta: Vector2 = (target - point) * (1. - exp(-dt * (5.4 if moving else 2.31)))
	delta = delta.limit_length(dt * pace * 2.42)
	var q: Vector2 = w.ground.trails.slide(point + delta, delta)
	var d := point.distance_to(q)
	var angle: float = atan2(delta.x, delta.y) if d > .01 else w.actor.rotation.y
	child.rotation.y = lerp_angle(child.rotation.y, angle, 1. - exp(-dt * 5.51))
	child.scale = Vector3.ONE * lerpf(child.scale.x, size_stage(), 1. - exp(-dt * 2.1))
	child.speed = clampf(d / maxf(.001, dt * pace), .0, 1.5)
	point = q
	if child.mode == Book.Habitat.LAND:
		child.tread(d / child.scale.x, w.ground.slope_at(q))
	child.position = w._v3(q, w._base_height() + w.lift * .46)
	child.gesture.sleep = w.actor.gesture.sleep
	child.gesture.sip = w.actor.gesture.sip
	child.gesture.chew = w.actor.gesture.chew
	_update_shade()
