extends RefCounted

# Tiny, per-player state. All tuning is on the same species card the child
# reads. Habitat trials still share a goal, never a species' bonus.
const Book = preload("res://game/catalog.gd")
const Kind = Book.Friend
const BASE_PACE := [1.08, 1.23, 1.21, 1.25, 1.18, 1.28]
const METER := {"food": 0, "water": 1, "rest": 2}
const EXTRA_TIME := 5.
var kind: int
var info: Dictionary
var effects: Dictionary
var remaining := 0.
var recharge := 0.
var dash := 0.
var extended := 0.
var gathered := 0


func _init(id: int):
	info = Book.FRIENDS[id]
	kind = info.style
	effects = info.effects


func tick(dt: float):
	remaining = maxf(0., remaining - dt)
	recharge = maxf(0., recharge - dt)
	dash = minf(remaining, maxf(0., dash - dt))


func trigger() -> bool:
	if recharge > 0.0:
		return false
	remaining = info.duration
	recharge = info.recovery
	dash = 0.
	extended = 0.
	gathered = 0
	return true


func active(id: int) -> bool:
	return kind == id and remaining > 0.


func has(key: String) -> bool:
	return remaining > 0. and effects.has(key)


func amount(key: String, fallback := 0.) -> float:
	return float(effects.get(key, fallback)) if remaining > 0. else fallback


func strength() -> float:
	return clampf(minf(remaining, float(info.duration) + extended - remaining) * 3., 0., 1.)


func speed() -> float:
	var top := amount("pace", BASE_PACE[kind])
	if dash > 0.:
		top = maxf(top, amount("log_dash"))
	return lerpf(1., top, strength())


func lift_target(normal: float, held: bool) -> float:
	return amount("altitude", normal if held else 0.)


func reveals() -> bool:
	return has("trail")


func range_bonus(still := false) -> float:
	return amount("gather") + amount("collect_reach") * gathered + (amount("rooted") if still else .0)


func reaches_high() -> bool:
	return active(Kind.MINNOS) or has("high")


func can_push() -> bool:
	return active(Kind.POFUDUK) or has("push")


func acceleration(airborne := false) -> float:
	var turn := amount("turn", 1.)
	return amount("air_turn", turn) if airborne else turn


func drift(time: float, p: Vector2) -> Vector2:
	if has("steady"):
		return Vector2.ZERO
	return Vector2(.74 + .42 * sin(time * .73 + p.y * .247), .317 * cos(p.x * .17 + time * .35))


func _refill(care, key: String, gain: float):
	if has(key):
		var meter: int = METER[effects[key]]
		care.meters[meter] = minf(1., care.meters[meter] + gain)


func begin(world):
	_refill(world.care, "restore", 1.)
	if has("hint"):
		world.cooldown = 0.


func walked(care, meters: float, running: bool):
	if remaining <= 0. or meters < .001:
		return
	_refill(care, "walk_restore", meters * .022)
	if running:
		_refill(care, "run_restore", meters * .014)


func event(care, key: String):
	if remaining <= 0.:
		return
	if key == "collect" and has("collect_reach"):
		gathered = mini(gathered + 1, 3)
	if key == "log" and has("log_dash"):
		dash = 2.4
	_refill(care, key + "_restore", .48)
	# Extending a skill must not cost a turn or let a chain last forever.
	var seconds := minf(amount(key + "_extend"), EXTRA_TIME - extended)
	extended += seconds
	remaining += seconds
