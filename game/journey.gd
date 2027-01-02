extends RefCounted

const Friend = preload("res://game/friend.gd")
const Props = preload("res://game/props.gd")
const Book = preload("res://game/catalog.gd")
const Wilds = preload("res://game/wilds.gd")
const Habitat = Book.Habitat

var youngster
var home := Vector2.INF
var parent
var looking := false
var overlook := 0.
var shoulder := 0.
var subject := Vector2.ZERO
var wildlife := false
var at_ground := false
var sighting := -1
var behavior := ""
var notice := 0.


func prepare(world):
	var route = world.route
	if route.step != "escort" or youngster:
		return
	home = route.points.back()
	var kind: int = route.family_species(route.count - 1)
	if route.habitat == Habitat.AIR:
		kind = world.actor.kind
		# Flying families reunite at glide height above the same meadow.
		parent = Friend.new(kind)
		world.add_child(parent)
		parent.position = world._v3(home, .91)
		parent.rotation.y = 1.261
		parent.speed = .46
		parent.scale *= 1.217
	youngster = Friend.new(kind)
	world.add_child(youngster)
	youngster.scale *= .56 if kind != Book.Friend.MINNOS else .669
	youngster.clock += 1.36
	youngster.rotation.y = world.actor.rotation.y
	place_beside(world)


func place_beside(world):
	if youngster and world.route.step == "escort":
		var p: Vector2 = world.at + Vector2(-2.17, .86).rotated(-world.route.yaw)
		youngster.position = world._v3(world.ground.trails.safe(p), world._base_height())


func _carry_on(world, dt: float):
	var together: bool = world.route.step == "escort"
	var q := Vector2(youngster.position.x, youngster.position.z)
	var target: Vector2
	var height: float = world._base_height()
	if together:
		# Stay in the child's peripheral vision, with room to turn around.
		var offset := Vector2(-2.37, 1.327).rotated(-world.route.yaw)
		target = world.at + offset
		if world.route.habitat != Habitat.LAND:
			height += world.lift * .53 + .274
	else:
		if world.at.distance_squared_to(home) > 73. * 73.:
			youngster.queue_free()
			youngster = null
			if parent:
				parent.queue_free()
				parent = null
			return
		target = home + Vector2(1.74, .29)
	var speed: float = Book.TRAVEL_SPEED[world.actor.kind]
	var distance := q.distance_to(target)
	var delta := (target - q).limit_length(dt * speed * 2.15)
	if distance < 2.67:
		delta = (target - q) * (1. - exp(-dt * 6.188))
	var p: Vector2 = world.ground.trails.slide(q + delta, delta)
	var advance := q.distance_to(p)
	if advance > .002:
		youngster.rotation.y = lerp_angle(youngster.rotation.y, atan2(delta.x, delta.y), 1. - exp(-dt * 6.142))
	elif together:
		youngster.rotation.y = lerp_angle(youngster.rotation.y, world.actor.rotation.y, 1. - exp(-dt * 2.63))
	if world.route.habitat == Habitat.LAND:
		var slope: Vector3 = world.ground.slope_at(p)
		var forward := Vector3(sin(youngster.rotation.y), 0, cos(youngster.rotation.y))
		youngster.tilt = slope.dot(forward) * .63
		youngster.tread(advance / youngster.scale.x, slope)
		if together:
			height += world.lift * .346
	elif not world.app.profile.reduced_motion:
		height += .152 * sin(world.elapsed * 2.9)
	youngster.position = world._v3(p, height)
	youngster.speed = minf(1.28, advance / maxf(.001, dt * speed))
	if parent and not world.app.profile.reduced_motion:
		var t: float = world.elapsed * .64
		var loc := home + Vector2(cos(t) * 3.93, sin(t) * 2.861)
		parent.position = world._v3(loc, 1.077 + .337 * sin(2. * t))
		parent.rotation.y = atan2(-3.93 * sin(t), 2.861 * cos(t))
		parent.bank = .241


# Tapping a waypoint follows it around a bend. Near a family, move the
# player's shoulder to the left of the scene so even a large animal does
# not cover the young. A swipe, the stick or the compass always takes over.
func aim(point: Vector2, meeting := false, below := false):
	looking = true
	subject = point
	wildlife = meeting
	at_ground = below


func motion(world, dt: float):
	notice = maxf(0., notice - dt)
	if youngster:
		_carry_on(world, dt)
	if world.app.profile.reduced_motion:
		shoulder = 0.
		overlook = 0.
		return
	var route = world.route
	var delta: Vector2 = subject - world.at
	var amount := 0.
	var tilt := 0.
	if looking and wildlife:
		amount = 1. - smoothstep(9., 24., delta.length())
		if route.habitat == Habitat.AIR and at_ground:
			tilt = 1. - smoothstep(10., 34., delta.length())
	elif world.hint >= 0 and route.step == "watch" and route.habitat == Habitat.AIR:
		tilt = 1. - smoothstep(10., 34., world.at.distance_to(world.goal_at(world.hint)))
	shoulder = move_toward(shoulder, amount, dt * 1.29)
	overlook = move_toward(overlook, tilt, dt * 1.376)
	# The marks that lead home are closer together than regular landmarks.
	var turning_distance := 3. if wildlife else 6.
	if world.kit and world.kit.trip.mode == "return":
		turning_distance = 1.
	if looking and delta.length() > turning_distance:
		var azimuth := -PI * .5 - delta.angle() + .904 * shoulder
		world.route.yaw = wrapf(rotate_toward(route.yaw, azimuth, dt * 1.31), -PI, PI)


func identify(world, kind: int, speak := true):
	sighting = kind
	if world.endless:
		world.life.seen |= 1 << kind
	notice = 6.1
	if speak:
		world.app.audio.say("animal%d" % kind, .149)


# Tap a nearby animal to hear a short observation. Only the visible body
# can take a tap, so a distant herd never intercepts an ordinary walk.
func inspect_animal(world, screen: Vector2) -> bool:
	var nearest := 49.
	var found := -1
	var watching := ""
	for animal in world.ground.wildlife:
		if not animal.visible or animal.position.distance_squared_to(world.actor.position) > 27. * 27.:
			continue
		var p: Vector3 = animal.torso.global_position
		if world.camera.is_position_behind(p):
			continue
		var d: float = screen.distance_to(world.camera.unproject_position(p))
		if d < nearest:
			nearest = d
			found = animal.kind
			watching = animal.activity
	if found < 0:
		return false
	behavior = watching
	identify(world, found)
	return true


func marker(handle: Node3D, world, id: int) -> Node3D:
	var route = world.route
	if route.meeting(id):
		# The living family belongs to the landscape. Removing a goal must
		# never remove its animals, even after the player earns a crystal.
		var pivot := Node3D.new()
		handle.add_child(pivot)
		pivot.position.y = 1.37
		return pivot
	if route.step == "tracks":
		match route.habitat:
			Habitat.LAND:
				var prints := Node3D.new()
				handle.add_child(prints)
				var p: Vector2 = world.safe_points[id]
				var q: Vector2 = (
					route.points[id + 1]
					if id < route.count - 1
					else Wilds.point(route.zone, route.itinerary[route.count])
				)
				var yaw := atan2(q.x - p.x, q.y - p.y)
				for j in range(-2, 3):
					var step := Vector2(.327 if j % 2 == 0 else -.327, j * .83).rotated(-yaw)
					var pos: Vector3 = world._surface(p + step) - handle.position
					var track := Props.make(prints, "print", pos + Vector3.UP * .075, Color("e4ad47"), 1.59)
					track.basis = (
						Basis(Quaternion(Vector3.UP, world.ground.slope_at(p + step))) * Basis(Vector3.UP, yaw)
					)
					track.scale *= 1.59
				return prints
			Habitat.AIR:
				return Props.make(handle, "feather", Vector3.UP, Color("f6d48c"), 1.862)
			_:
				var foam := Props.make(handle, "bubble", Vector3.UP, Color("c5eff2"), 2.)
				for j in 4:
					Props.make(
						foam, "bubble", Vector3(.411 * sin(j * 3.7), -.73 + j * .341, .34 * cos(j)), Props.FOAM, .477
					)
				return foam
	var shape: String = ["flower", "feather", "shell", "mushroom", "leaf_marker"][route.zone]
	if route.habitat == Habitat.SEA:
		shape = ["coral", "ammonite", "shell", "jelly", "sponge"][route.zone]
	var tint: Color = [Color("fac16a"), Color("f2e7ae"), Color("edaa82"), Color("cca4f3"), Color("eac346")][route.zone]
	var lift := .53 if shape in ["feather", "shell", "ammonite", "jelly"] else .04
	return Props.make(handle, shape, Vector3.UP * lift, tint, 1.396)
