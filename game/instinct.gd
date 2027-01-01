extends RefCounted

# These are play actions inspired by anatomy. The journal lists fossil facts
# separately. Using an animal skill never spends the child's hint.
const Book = preload("res://game/catalog.gd")
const Kind = Book.Friend
const BOOST := [1.08, 1.54, 1.21, 1.61, 1.29, 1.84]
var kind: int
var info: Dictionary
var remaining := 0.
var recharge := 0.


func _init(id: int):
	info = Book.FRIENDS[id]
	kind = info.style


func tick(dt: float):
	remaining = maxf(0., remaining - dt)
	recharge = maxf(0., recharge - dt)


func trigger() -> bool:
	if recharge > 0.0:
		return false
	remaining = info.duration
	recharge = info.recovery
	return true


func active(id: int) -> bool:
	return kind == id and remaining > 0.


func strength() -> float:
	return minf(1., minf(remaining, float(info.duration) - remaining) * 3.)


func speed() -> float:
	return lerpf(1., BOOST[kind], strength())


func lift_target(normal: float, held: bool) -> float:
	if active(Kind.KANAT):
		return 5.281
	if active(Kind.KOPUK):
		return -1.47
	return normal if held else 0.


func reveals() -> bool:
	return active(Kind.BONCUK) or active(Kind.KANAT)


func range_bonus() -> float:
	if active(Kind.MINNOS):
		return 3.471
	if active(Kind.KOPUK):
		return 1.226
	return .0


func acceleration() -> float:
	if active(Kind.KOPUK):
		return 3.513
	if active(Kind.MAVIS):
		return 1.741
	return 1.


func drift(time: float, p: Vector2) -> Vector2:
	if active(Kind.MAVIS):
		return Vector2.ZERO
	return Vector2(.74 + .42 * sin(time * .73 + p.y * .247), .317 * cos(p.x * .17 + time * .35))
