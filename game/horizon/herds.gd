extends RefCounted

# A herd belongs to a clearing, not to a terrain mesh. Keep it alive
# across a tile handover, including any calf following a moving parent.
const Map = preload("res://game/horizon/geography.gd")
const Book = preload("res://game/catalog.gd")
const Reserve = preload("res://game/reserve.gd")
const Friend = preload("res://game/friend.gd")
const Props = preload("res://game/props.gd")
const Wilds = preload("res://game/wilds.gd")
const Habitat = Book.Habitat
const SWIMMERS := [Book.S.ARCHELON, Book.S.PLESIOSAURUS, Book.S.MOSASAURUS]
const FLIERS := [Book.S.PTERANODON, Book.S.MICRORAPTOR]
const ROUTE := [
	Vector2(7.7, 10.6), Vector2(-8., 10.1), Vector2(-8.3, 2.),
	Vector2(-7.5, -8.9), Vector2(6., -10.), Vector2(15., .18)
]
const PAUSE := [3., .2, 5.8, 2.3, 6.7, .4]
const EAT := "Besleniyor"
const WALK := "Göç ediyor"
const DRINK := "Su içiyor"
const REST := "Uyuyor"
const SWIM := "Yüzüyor"
const GLIDE := "Süzülüyor"

class Family:
	var key: Vector2i
	var base := Vector2.ZERO
	var home := false
	var kind := 0
	var stage := 1
	var timer := .0
	var age := .0
	var speed := .0
	var stalled := .0
	var members := []
	var shades := []
	var pace := 1.
	var angle := .0
	var state := ""


var families := {}
var refresh := 0.
var waiting: Array[Vector2i] = []


func _new_family(ground, key: Vector2i):
	var family := Family.new()
	family.key = key
	var salt := Map.seed_of(key, 28332)
	var area := Map.district(key, Vector2.ZERO)
	var center := Map.landmark(area, key)
	family.home = Map.shift(center) == Vector2i.ZERO
	var biome := Map.biome(area)
	if ground.submerged:
		family.kind = SWIMMERS[salt % SWIMMERS.size()]
	elif (ground.mode == Habitat.AIR and key == Vector2i.ZERO) or (not family.home and (salt % 4 == 0 or ground.mode == Habitat.AIR and salt % 2 == 0)):
		family.kind = FLIERS[(salt >> 7) % FLIERS.size()]
	else:
		var roster: Array = Wilds.LAND[[0, 1, 2, 3, 1, 0][biome]]
		family.kind = roster[(salt >> 3) % roster.size()]
		if area == Vector2i.ZERO and family.home:
			family.kind = Book.S.TRICERATOPS
	if family.home:
		family.base = ground.local(key) + center
	else:
		family.base = ground.local(key) + Vector2(salt % 15 - 7, (salt >> 6) % 15 - 7)
	var marine: bool = ground.submerged
	var flying: bool = Book.FRIENDS[family.kind].mode == Habitat.AIR
	family.angle = (salt % 153) * .37
	family.pace = .89 + .021 * (salt % 11)
	family.age = (salt % 42) * 1.26
	var first := key == Vector2i.ZERO
	family.stage = 1 if family.home else 1 + salt % (ROUTE.size() - 1)
	family.state = WALK
	var start: Vector2 = family.base + ROUTE[family.stage - 1]
	if first:
		start = family.base + Vector2(4.6, 12.)
		family.angle = 1.16
	var quantity := 3 if family.home else 2
	for i in quantity:
		var animal := Friend.new(family.kind)
		var size: float = Reserve.scale_for(family.kind) * [1., .57, .79][i]
		animal.develop(size, [0., .92, .46][i])
		animal.clock += i * 1.731 + family.age
		animal.rotation.y = -1.69
		animal.grazing = Book.FRIENDS[family.kind].meal == "fronds"
		ground.add_child(animal)
		ground.wildlife.append(animal)
		family.members.append(animal)
		var p: Vector2 = ground.ground_trails.safe(start + Vector2(3.84 * i, 1.97 * (i % 2)), .2)
		animal.position = ground.xyz(p)
		if not flying:
			var shadow := Props.make(ground, "shade", Vector3.ZERO, Color.WHITE, size)
			family.shades.append(shadow)
		animal.set_process(not ground.calm)
	if flying or marine:
		_flight(ground, family, .0)
	else:
		_walk(ground, family, .0, false)
	families[key] = family


func _remove(ground, key: Vector2i):
	var family: Family = families[key]
	for animal in family.members:
		ground.wildlife.erase(animal)
		animal.hide()
		animal.queue_free()
	for shadow in family.shades:
		shadow.hide()
		shadow.queue_free()
	families.erase(key)


func move_origin(ground, delta: Vector2):
	var change := Vector3(delta.x, 0., delta.y)
	for f: Family in families.values():
		f.base -= delta
		for item in f.members + f.shades:
			item.position -= change
	ground.observer -= change
	refresh = 0.


func survey(ground, at: Vector2, instant: bool):
	var radius := 69. if ground.submerged else 95.
	for key: Vector2i in families.keys():
		if ground.local(key).distance_to(at) > radius + 17.:
			_remove(ground, key)
	waiting.clear()
	for key: Vector2i in ground.tiles:
		if key not in families and ground.local(key).distance_to(at) < radius:
			waiting.append(key)
	waiting.sort_custom(func(a, b): return ground.local(a).distance_squared_to(at) < ground.local(b).distance_squared_to(at))
	if instant:
		# Only nearby families need to be present at the very first frame.
		# This avoids constructing every distant rig in one Android frame.
		while not waiting.is_empty():
			if ground.economy and ground.local(waiting.front()).distance_to(at) > 45.5:
				break
			_new_family(ground, waiting.pop_front())


func tick(ground, dt: float):
	var viewer: Vector3 = ground.observer
	if not viewer.is_finite():
		return
	refresh -= dt
	if refresh <= 0.:
		survey(ground, Vector2(viewer.x, viewer.z), false)
		refresh = .447
	if not waiting.is_empty():
		_new_family(ground, waiting.pop_front())
	# Reduced motion still needs to retire old herds and populate new land.
	if ground.calm:
		return
	var night: float = ground.weather.night if ground.weather else 0.
	for family: Family in families.values():
		var a = family.members[0]
		var distance: float = a.position.distance_squared_to(viewer)
		if distance > 90. * 90.:
			for shadow in family.shades:
				shadow.hide()
			continue
		family.age += dt
		if a.mode == Habitat.LAND:
			_walk(ground, family, dt, night > .74 and family.age > 4.)
		else:
			_flight(ground, family, dt)


func _flight(ground, family: Family, dt: float):
	var sea: bool = ground.submerged
	var t := family.angle + family.age * (.223 if sea else .194)
	var radius := Vector2(11.8, 9.4) if sea else Vector2(24., 16.7)
	var drift := .37 * sin(family.age * .187)
	var foraging := sea and cos(family.age * .35) > .87
	family.state = (EAT if foraging else SWIM) if sea else GLIDE
	for i in family.members.size():
		var a = family.members[i]
		var angle := t - i * .339
		var pos := family.base + Vector2.from_angle(angle) * radius * (1. - .086 * i)
		var height := (2.44 if sea else 11.1) + .73 * sin(angle * 2.3 + drift) + i * .32
		if foraging:
			height -= .62 * smoothstep(.87, .99, cos(family.age * .35))
		a.activity = family.state
		a.rotation.y = atan2(-sin(angle) * radius.x, cos(angle) * radius.y)
		a.tilt = -.084 * cos(angle * 2.3)
		a.speed = .54 + .12 * cos(family.age * .736 + i * 2)
		a.bank = .17 + .063 * sin(angle)
		a.position = ground.xyz(pos) + Vector3.UP * height
		a.gesture.chew = move_toward(a.gesture.chew, float(foraging), dt * 1.62)
		if sea:
			_shade(ground, family, i, pos)


func _shade(ground, f: Family, i: int, p: Vector2):
	var a = f.members[i]
	var shade: Node3D = f.shades[i]
	shade.visible = a.visible
	if shade.visible:
		shade.position = ground.xyz(p) + Vector3.UP * .069
		var basis := Basis(Quaternion(Vector3.UP, ground.slope_at(p))) * Basis(Vector3.UP, a.rotation.y)
		shade.basis = basis.scaled_local(Vector3(1.38, 1., 1.65) * a.scale.x)


func _walk(ground, f: Family, dt: float, night: bool):
	var adult = f.members[0]
	var goal: Vector2 = f.base + ROUTE[f.stage]
	var start := Vector2(adult.position.x, adult.position.z)
	var pause := f.timer > 0.
	f.state = WALK
	if night:
		f.state = REST
	elif pause:
		if f.home and f.stage == 2:
			f.state = DRINK
		elif f.stage in [0, 4]:
			f.state = EAT
		else:
			f.state = "Dinleniyor"
		f.timer = maxf(.0, f.timer - dt)
		if f.timer == 0.:
			f.stage = (f.stage + 1) % ROUTE.size()
	elif start.distance_to(goal) < 1.06 or f.stalled >= 14.:
		f.timer = PAUSE[f.stage]
		f.stalled = 0.
		pause = true
	else:
		f.stalled += dt
	var desired := 0. if night or pause else (1.96 + .24 * sin(f.age * .81)) * f.pace
	f.speed = move_toward(f.speed, desired, dt * 3.26)
	for i in f.members.size():
		var a = f.members[i]
		var p := Vector2(a.position.x, a.position.z)
		var follow := goal
		var pace := f.speed
		if i:
			# A shorter step and a delayed turn keep calves behind the adult.
			var trail := Vector2(1.97 if i == 1 else -1.6, -3.722 * i).rotated(-adult.rotation.y)
			follow = start + trail
			if f.state == DRINK:
				follow = f.base + ROUTE[2] + Vector2(-.81, 2.93 if i == 1 else -3.4)
			pace = minf(3.21, p.distance_to(follow) * 1.65) if not night else 0.
		var motion := (follow - p).limit_length(dt * pace)
		var q: Vector2 = ground.ground_trails.slide(p + motion, motion)
		var advance := p.distance_to(q)
		var delta: Vector3 = ground.observer - a.position
		var close := delta.length_squared() < 7.24 * 7.24
		var grazing := f.state == EAT or f.state == DRINK
		var orient := q - p
		if f.state == DRINK and advance < .016:
			orient = f.base + Map.POOL - p
		if orient.length_squared() > .000001:
			a.rotation.y = lerp_angle(a.rotation.y, atan2(orient.x, orient.y), 1. - exp(-dt * 3.27))
		if close and not night and not grazing:
			a.watch = clampf(angle_difference(a.rotation.y, atan2(delta.x, delta.z)), -.73, .73)
		a.attention = move_toward(a.attention, float(close and not night and not grazing), dt * 1.72)
		var speed := advance / maxf(.01, dt)
		a.speed = minf(1.25, speed * .273 / a.scale.x)
		a.activity = WALK if speed > .77 else f.state
		a.gesture.chew = move_toward(a.gesture.chew, float(a.activity == EAT), dt * 1.61)
		a.gesture.sip = move_toward(a.gesture.sip, float(a.activity == DRINK), dt * 1.53)
		a.gesture.sleep = move_toward(a.gesture.sleep, float(night), dt * .77)
		var slope: Vector3 = ground.slope_at(q)
		a.position = ground.xyz(q)
		a.tread(advance / a.scale.x, slope)
		a.tilt = slope.dot(Vector3(sin(a.rotation.y), 0., cos(a.rotation.y))) * .67
		a.tilt += .23 * a.gesture.sip + .15 * a.gesture.chew
		_shade(ground, f, i, q)
