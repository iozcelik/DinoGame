extends RefCounted

# The residents live here in all three play modes. Story goals refer to the
# same families that can be found while walking, flying or swimming freely.
const Wilds = preload("res://game/wilds.gd")
const Book = preload("res://game/catalog.gd")
const Friend = preload("res://game/friend.gd")
const Kind = Book.Friend
const Props = preload("res://game/props.gd")
const SIZES := [1.62, 1., 1.07, 1.16, 1.36, 1.27, 1.16, 1.14, .91]

var groups := []
var fliers := []


static func scale_for(id: int) -> float:
	if id < SIZES.size():
		return SIZES[id]
	# Compress the length range so tiny animals can still be seen and
	# photographed beside the trees. The guide reports actual estimates.
	return clampf(.496 + .211 * sqrt(Book.MEASURES[id]), .63, 1.434)


func _init(world):
	for family in Wilds.FAMILIES:
		var center := Wilds.clearing(world.zone, family)
		var kind := Wilds.species(world.zone, world.submerged, family)
		var group := {
			"center": center,
			"kind": kind,
			"animals": [],
			"speed": .0,
			"angle": (family + 3 * world.zone) * 2.399,
			"age": family * 8.13
		}
		groups.append(group)
		var count := 2 if kind == Kind.BONCUK or family % 3 != 1 else 3
		for i in count:
			var animal := _spawn(world, kind, scale_for(kind) * [1., .574, .724][i])
			animal.grazing = Book.FRIENDS[kind].meal == "fronds"
			group.animals.append(animal)
		_place(world, group, 0.)
		_habitat(world, center, family, kind)
	# Small travelling groups cross the interior as well as the shore. Keep
	# some in the first clearing so a short, free outing also has wildlife.
	for i in 9:
		var p := Vector2.from_angle(i * TAU / 9.) * Vector2(98, 76)
		if i == 0:
			p = Vector2(5.2, 13.2)
		elif i == 4:
			p = Vector2(-39., -12.5)
		var kind: int = (
			[Kind.MAVIS, Wilds.TURTLE, Kind.KOPUK][(i + world.zone + 1) % 3] if world.submerged else Kind.KANAT
		)
		if not world.submerged and (i in [1, 5] or (world.zone == Book.Island.FOREST and i == 0)):
			kind = Book.S.MICRORAPTOR
		if not world.submerged and i % 2 == 0:
			var browser: int = [Wilds.STEGO, Wilds.PARA, Kind.MINNOS, Kind.POFUDUK, Kind.BONCUK][world.zone]
			if i > 0:
				browser = Wilds.species(world.zone, false, 5 + i)
			var walker := _spawn(world, browser, 1.064 if i == 0 else scale_for(browser))
			walker.grazing = Book.FRIENDS[browser].meal == "fronds"
			walker.position = world.xyz(_safe_spot(world, p))
			walker.rotation.y = -1.147 + sin(i * 2.61)
			world.grazers.append(world._pasture(walker))
		if i > 0 and not world.submerged and i % 2 == 0:
			continue
		var flock := []
		for j in 2:
			var visitor := _spawn(world, kind, .978 - j * .283)
			visitor.speed = .43
			flock.append(visitor)
		var band := {"center": p, "group": flock, "angle": i * 2.04 + .846}
		fliers.append(band)
		_flight(world, band, 0.)


func _safe_spot(world, near: Vector2) -> Vector2:
	for j in 120:
		var p := near + Vector2.from_angle(j * 2.39996) * sqrt(float(j)) * 1.35
		if world.rise(p) > .29 and world.trails.clear(p, .98) and world.obstruction(p).is_zero_approx():
			return p
	return world.trails.safe(near)


func _spawn(world, kind: int, size: float) -> Node3D:
	var animal := Friend.new(kind)
	animal.scale *= size
	animal.clock += world.rolls.randf() * TAU
	world.add_child(animal)
	world.wildlife.append(animal)
	return animal


func _habitat(world, center: Vector2, index: int, kind: int):
	var plants = world.plants
	var rng: RandomNumberGenerator = world.rolls
	# Frame each meeting on the side away from the centre of the island.
	# This leaves the viewpoint and the two entrances clear.
	for i in 17:
		var angle := center.angle() + (i - 8) * .119
		var p := center + Vector2.from_angle(angle) * rng.randf_range(11.82, 17.44)
		if world.survey.trails[world.survey.index(p)] < 3.2:
			continue
		if world.submerged:
			if (index + i) % 3:
				plants.place("coral", p, rng.randf_range(1.831, 3.567), Color("ba7560"))
			else:
				plants.place("kelp", p, rng.randf_range(2., 4.538), Color("4c876e"))
		elif world.zone == Book.Island.MOUNTAINS or (i + index) % 4 == 1:
			plants.place(
				"basalt" if world.zone == Book.Island.MOUNTAINS else "rock",
				p,
				1.7,
				plants.stone,
				Vector3(1.01, 1. + cos(i * 1.71) * .42, .97)
			)
			world.register_solid(p, 1.55)
		else:
			var tree := "fern" if world.zone == Book.Island.REEF or i % 3 else "pine"
			plants.place(tree, p, rng.randf_range(.836, 1.542))
			world.register_solid(p, .574)
	for j in 16:
		var p := center + Vector2.from_angle(j * 2.4) * rng.randf_range(6.7, 10.79)
		if world.submerged:
			if j % 4 == 1:
				plants.place("kelp", p, rng.randf_range(.581, 1.497), Color("4c876e"))
			else:
				plants.place("shell" if j % 3 else "ammonite", p, rng.randf_range(.359, .832), Color("ada083"))
		elif world.zone == Book.Island.FOREST:
			plants.place("mushroom", p, rng.randf_range(.381, .887), Color("985d40"))
			world.float_at("light", p, rng.randf_range(.45, 2.94), Color("fff6ad"), .517)
		elif world.zone == Book.Island.FESTIVAL:
			plants.place("daisy", p, 1.376, Color("ecce87"))
		else:
			plants.place("cycad", p, rng.randf_range(.42, .881))
	if world.submerged:
		world.school(center + center.normalized() * 10.8, index, 1.801 + index % 3)
	if not world.submerged and (kind == Wilds.STEGO or kind == Wilds.PARA):
		plants.place("nest", center + center.normalized() * 8.65, 1.21, Color("d3c29f"))


func _place(world, group: Dictionary, dt: float):
	var center: Vector2 = group.center
	var visitor := Vector2(world.observer.x, world.observer.z)
	var watching := visitor.distance_squared_to(center) < 13. * 13.
	group.age += dt
	var desired := (1.86 if world.submerged else 1.52) + .21 * sin(group.age * .578)
	if watching:
		desired *= .86
	group.speed = move_toward(group.speed, desired, dt * 1.63)
	group.angle += dt * group.speed / 4.03
	for i in group.animals.size():
		var animal = group.animals[i]
		# Youngsters lag and catch up without losing their place in the
		# family. Follow the tangent and animate the distance actually walked.
		var theta: float = group.angle - [0., 1.67, 3.381][i]
		theta += .215 * sin(2. * theta + i)
		var radius: float = [3.227, 4.417, 4.971][i]
		var axes := Vector2(radius, radius * .86)
		var p := center + Vector2.from_angle(theta) * axes
		var direction := Vector2(-sin(theta), cos(theta)) * axes
		var previous := Vector2(animal.position.x, animal.position.z)
		var advance := previous.distance_to(p) if dt > 0. else 0.
		animal.position = world.xyz(p)
		animal.rotation.y = atan2(direction.x, direction.y)
		if world.submerged:
			animal.position.y += 1.84 + .613 * sin(group.age * .521 + i * 2.3)
			animal.speed = .153 + .231 * group.speed
			animal.bank = .13 * group.speed
			animal.tilt = -.139 * cos(group.age * .521 + i * 2.3)
		else:
			var slope: Vector3 = world.slope_at(p)
			animal.tilt = slope.dot(Vector3(direction.x, 0., direction.y).normalized()) * .695
			animal.speed = minf(1., .427 * advance / dt) if dt > 0. else 0.
			animal.tread(advance / animal.scale.x, slope)
		animal.attention = move_toward(animal.attention, 1. if watching else 0., dt * 1.31)
		if watching:
			var offset := visitor - p
			var angle := angle_difference(animal.rotation.y, atan2(offset.x, offset.y))
			animal.watch = move_toward(animal.watch, clampf(angle, -.56, .56), dt * .974)


func _flight(world, band: Dictionary, dt: float):
	band.angle += dt * (.176 if world.submerged else .219)
	var radius := Vector2(13.6, 9.62) if world.submerged else Vector2(24.21, 16.7)
	for i in band.group.size():
		var animal = band.group[i]
		var theta: float = band.angle - i * .384
		var p: Vector2 = band.center + Vector2.from_angle(theta) * (radius + Vector2.ONE * i * 2.27)
		animal.position = world.xyz(p)
		animal.position.y += ((3.27 if world.submerged else 11.81) + .738 * sin(theta * 2.79) + .69 * i)
		animal.rotation.y = atan2(-sin(theta) * radius.x, cos(theta) * radius.y)
		animal.bank = .192
		animal.tilt = -.133 * cos(theta * 2.79)


func update(world, dt: float):
	var visitor := Vector2(world.observer.x, world.observer.z)
	for group in groups:
		if visitor.distance_squared_to(group.center) < 84. * 84.:
			_place(world, group, dt)
	for band in fliers:
		if visitor.distance_squared_to(band.center) < 108. * 108.:
			_flight(world, band, dt)
