extends Node3D

const Route = preload("res://game/route.gd")
const Island = preload("res://game/island.gd")
const Props = preload("res://game/props.gd")
const Friend = preload("res://game/friend.gd")
const Book = preload("res://game/catalog.gd")
const Instinct = preload("res://game/instinct.gd")
const Kind = Book.Friend
const Biome = Book.Habitat
const Atlas = preload("res://game/atlas.gd")
const BOUNDS = Atlas.BOUNDS
static var TRAVEL_SPEED := Book.TRAVEL_SPEED
const CAMERA_ARM := Vector3(0, 2.377, 11.97)
const GOAL_TINT := Color("ffdb3c")
const PAL_RADIUS := 1.16

var app
var route
var actor
var ground: Island
var endless := false
var camera := Camera3D.new()
var shadow: MeshInstance3D
var waypoint: Node3D
var marker: Node3D
var goals := {}
var followers := []
var sparkles := []
var guide := []
var at: Vector2
var axis := Vector2.ZERO
var velocity := Vector2.ZERO
var destination := Vector2.ZERO
var walking := false
var rising := false
var stroke := 0.0
var lift := 0.0
var hop := 0.0
var power := 0.0
var elapsed := 0.0
var idle := 0.0
var hint := -1
var pulse_ring: Node3D
var talent_cue
var tutorial := false
var dance_mode := false
var garden_open := false
var scan := 0.0
var cooldown := 0.0
var blocked := false
var bank := 0.0
var facing := 0.0
var wrong := 0.0
var trust := 0.0
var last_call := ""
var cue := ""
var cue_delay := 0.0
var stride_meters := 0.0
var footprints := []
var foot_index := 0
var camera_pitch := 0.0
var skill
var trial
var safe_points := {}
var site_id := -1
var site_time := 0.
var tracked := -1
var tracking_point := Vector2.INF
var detour_time := 0.
var scent := []
var trail_rings := []
var push_feedback := 0.
var survey_time := 0.
var journey := preload("res://game/journey.gd").new()
var care := preload("res://game/care.gd").new()
var practice := preload("res://game/target_practice.gd").new()
var running := false
var kit


func prepare_kit():
	if kit or route.step != "roam":
		return
	kit = preload("res://game/fieldkit.gd").new()
	add_child(kit)
	kit.setup(self)


func _prepare_terrain():
	ground = Island.new()


func nourished(action: int):
	if kit:
		kit.nest.bond(action)


func setup(controller, free_play := false, outing := false):
	app = controller
	route = Route.new(app.profile, not free_play)
	skill = Instinct.new(app.profile.friend)
	if free_play:
		route.roam()
		route.at = app.profile.camps.get(app.profile.survey_id(route.zone), Route.SPAWN)
		route.yaw = 0.
		route.phase = Route.STEPS[route.zone].size() - 1 if app.profile.gems[route.zone] else 0
	if outing:
		route.trial()
		trial = preload("res://game/trial.gd").new()
		route.at = Atlas.SPAWN
	_prepare_terrain()
	at = _limit(route.at)
	add_child(ground)
	ground.build(route.zone, route.habitat, app.profile.reduced_motion)
	at = ground.trails.safe(at)
	add_child(camera)
	camera.fov = 51.12
	camera.far = 268.0
	camera.near = 0.12
	actor = Friend.new(app.profile.friend, app.profile.paints[app.profile.friend], app.profile.hats[app.profile.friend])
	add_child(actor)
	talent_cue = preload("res://game/talent_cue.gd").new(actor.kind)
	actor.add_child(talent_cue)
	actor.rotation.y = route.yaw + (1.24 if route.habitat == Biome.LAND else -1.028)
	shadow = Props.make(self, "shade", Vector3.ZERO, Color.WHITE, 1.286)
	pulse_ring = Props.make(self, "ring", Vector3.ZERO, GOAL_TINT)
	pulse_ring.hide()
	waypoint = Props.make(self, "ring", Vector3.ZERO, Color.WHITE, 0.64)
	waypoint.hide()
	for i in 7:
		guide.append(
			Props.make(
				self,
				"print" if route.habitat == Biome.LAND and not route.guided else "light",
				Vector3.ZERO,
				Color("ffe693")
			)
		)
	marker = Props.make(self, "ring", Vector3.ZERO, GOAL_TINT)
	if skill.effects.has("scent"):
		for i in 23:
			var mote := Props.make(self, "light", Vector3.ZERO, Color("f7ce79"), .571)
			mote.hide()
			scent.append(mote)
	if skill.effects.has("rings"):
		for i in 5:
			var ring := Props.make(self, "ring", Vector3.ZERO, [Color("ffc26c"), Color("5bedc3")][i % 2], .54)
			ring.hide()
			trail_rings.append(ring)
	_restore()
	_position_actor()
	_camera(true)
	add_child(practice)
	practice.setup(self)
	spawn_goals()
	route.at = at
	route.save()


func _limit(p: Vector2) -> Vector2:
	return Atlas.limit(p)


func _base_height() -> float:
	return 1.51 if route.habitat == Biome.SEA else 0.0


func _v3(pos: Vector2, height := 0.0) -> Vector3:
	var relief := ground.rise(pos)
	return Vector3(pos.x, relief + height, pos.y)


func _surface(pos: Vector2) -> Vector3:
	return Vector3(pos.x, ground.floor_at(pos), pos.y)


func goal_at(id: int) -> Vector2:
	var origin: Vector2 = safe_points.get(id, route.points[id])
	if app.profile.reduced_motion:
		return origin
	if route.step in Route.FOLLOW:
		return origin + Vector2.from_angle(_pal_angle(id)) * PAL_RADIUS
	if route.guided or not (route.step in ["fly", "lights"] or (route.expert and route.step == "party")):
		return origin
	var t := elapsed * (1.06 if route.expert else 0.67) + id * 2.41
	var distance := 1.62 if route.expert else 0.85
	return _limit(origin + Vector2(cos(t), 0.6 * sin(1.65 * t)) * distance)


func _pal_angle(id: int) -> float:
	return elapsed * (.72 + .067 * id) + id * 2.41


func goal_height(id: int) -> float:
	if trial:
		return trial.height(actor.style)
	if not route.elevated(id):
		return _base_height()
	return [1.02, 2.71, 0.06][route.habitat]


func goal_center(id: int) -> Vector3:
	var obj := goals[id].get_node("Goal") as Node3D
	var side := 0.86 if route.step in Route.FOLLOW else 0.48
	return obj.global_position + Vector3.UP * side


func show_path() -> bool:
	return route.guided or scan > 0. or skill.reveals() or (trial != null and skill.remaining > 0.)


func orbit(delta: Vector2):
	journey.looking = false
	route.yaw = wrapf(route.yaw - delta.x * 0.0064, -PI, PI)
	if kit and kit.eyes:
		camera_pitch = clampf(camera_pitch - delta.y * .0035, -.48, .69)
	else:
		camera_pitch = clampf(camera_pitch - delta.y * 0.004, -0.097, 0.41)
	_camera(true)


func recenter():
	journey.looking = false
	route.yaw = 0.0
	camera_pitch = 0
	_camera(true)


func _garden():
	garden_open = true
	for i in 20:
		var pos := Route.STAGE + Vector2(cos(i * 0.36) * 4.112, sin(i * 0.36) * 2.169)
		var flower := Props.make(
			self,
			"coral" if route.habitat == Biome.SEA else "flower",
			_surface(pos),
			Props.PETALS[i % 5],
			0.616 + 0.315 * (i % 2)
		)
		flower.rotation.y = sin(i * 2.663)


func _restore():
	if route.zone == Book.Island.VALLEY:
		if route.phase > 0:
			var previous := Route.new(app.profile, false)
			previous.expedition_seed = route.expedition_seed
			previous.phase = 0
			previous._setup()
			for i in previous.count:
				_bloom(previous.points[i], i, false)
		if route.passed("pals"):
			for i in 4 if route.expert else 3:
				_add_follower(i)
	if route.zone == Book.Island.FESTIVAL:
		if route.phase > 0:
			for i in 5 + route.level:
				_festival_feather(i)
		if route.passed("invite"):
			for i in 4:
				_add_follower(i)
	if route.zone == Book.Island.REEF and route.passed("shoal"):
		for i in 4 if route.expert else 3:
			_add_follower(i)
	if route.zone == Book.Island.MOUNTAINS and route.passed("bridge"):
		for p in Route.BRIDGE:
			_plank(p)
	for id in route.found:
		_remember(id)


func _plank(pos: Vector2):
	var plank := Props.make(self, "plank", _v3(pos, ground.floor_y + 0.029), Color("c8884d"))
	plank.scale.z = 2.56
	plank.position = Vector3(pos.x, ground.floor_y + .133, pos.y)


func _bloom(point: Vector2, id: int, animate: bool):
	var water: bool = route.habitat == Biome.SEA
	var flower := Props.make(self, "coral" if water else "flower", _surface(point), Props.PETALS[id % 5], 0.83)
	flower.rotation.y = id * 0.26
	for i in 4:
		var offset := Vector3(sin(i * PI / 2), 0, cos(i * PI / 2)) * 0.637
		Props.make(flower, "kelp" if water else "daisy", offset, Props.LEAF if water else Props.PETALS[id % 5], 0.727)
	if animate and not app.profile.reduced_motion:
		flower.scale *= 0.3
		(
			flower
			. create_tween()
			. tween_property(flower, "scale", Vector3.ONE * 0.83, 0.476)
			. set_trans(Tween.TRANS_BACK)
			. set_ease(Tween.EASE_OUT)
		)


func _remember(id: int):
	var point: Vector2 = safe_points.get(id, route.points[id])
	if route.step in Route.FOLLOW:
		_add_follower(id)
	elif route.step == "flowers":
		_bloom(point, id, true)
	elif route.step == "bridge":
		_plank(point)
	elif route.step == "party":
		_festival_feather(id)


func _festival_feather(id: int):
	var center: float = 2.0 + route.level * 0.5
	var underwater: bool = route.habitat == Biome.SEA
	Props.make(
		self,
		"bubble" if underwater else "feather",
		_v3(Route.STAGE + Vector2((id - center) * 2.389, 1.2), 2.2 + (id % 3) * .516),
		Props.PETALS[id % 5].lightened(0.42 if underwater else 0.0),
		1.46 if underwater else 1.17
	)


func _add_follower(id: int):
	var small := _pal(id)
	small.position = _v3(at + Vector2((id % 2) * 2 - 1, 1), _base_height())
	followers.append(small)


func _pal(id: int) -> Node3D:
	if route.habitat == Biome.SEA:
		return Props.make(self, "fish", Vector3.ZERO, Props.PETALS[id % 5], 1.295)
	var buddy_kind: int = [0, 4, 3, 1][id % 4]
	if route.habitat == Biome.AIR:
		buddy_kind = 1
	var pal := Friend.new(buddy_kind)
	add_child(pal)
	pal.scale *= 0.612 if route.habitat == Biome.LAND else 0.44
	return pal


func spawn_goals():
	for node in goals.values():
		node.queue_free()
	goals.clear()
	safe_points.clear()
	hint = -1
	scan = 0
	trust = 0.0
	wrong = 0
	last_call = ""
	cue = ""
	journey.prepare(self)
	if route.zone == Book.Island.VALLEY and route.step in ["gem", "roam"] and route.phase > 0 and not garden_open:
		_garden()
	if route.step == "roam" or route.step in Route.PUZZLES:
		for mote in scent:
			mote.hide()
		marker.hide()
		for light in guide:
			light.hide()
		return
	for i in route.count:
		if route.visible_goal(i):
			_spawn_goal(i)
	_update_guide()


func _spawn_goal(id: int):
	var handle := Node3D.new()
	add_child(handle)
	var point: Vector2
	if trial:
		point = trial.point(self, id)
	elif route.step in Route.FOLLOW:
		point = ground.meeting_spot(route.points[id], PAL_RADIUS)
	else:
		point = ground.trails.safe(route.points[id], .48)
	safe_points[id] = point
	var tint: Color = Props.PETALS[id % 5]
	handle.position = _v3(goal_at(id), goal_height(id))
	var item: Node3D
	var airborne: bool = route.habitat == Biome.AIR
	var underwater: bool = route.habitat == Biome.SEA
	match route.step:
		"tracks", "watch", "escort":
			item = journey.marker(handle, self, id)
		"trial":
			item = trial.model(handle, self)
			trial.animate(self, item, 0.)
		"flowers":
			if airborne:
				item = Props.make(handle, "seed", Vector3.UP * 1.1, tint, 0.89)
			elif underwater:
				item = Props.make(handle, "coral", Vector3.ZERO, tint, 0.78)
			else:
				item = Props.make(handle, "flower", Vector3.ZERO, tint, 1.22)
		"stones":
			if airborne:
				item = Props.make(handle, "feather", Vector3.UP * 0.29, tint, 1.13)
			else:
				item = Props.make(handle, "gem", Vector3.UP * 0.783, tint.lerp(Color("8e7659"), 0.28), 0.87)
		"shrooms":
			if airborne:
				item = Props.make(handle, "moth", Vector3.UP * 1.31, tint, 1.17)
			elif underwater:
				item = Props.make(handle, "sponge", Vector3.ZERO, tint, 1.01)
			else:
				item = Props.make(handle, "mushroom", Vector3.ZERO, tint, 1.18)
		"shells":
			if airborne:
				item = Props.make(handle, "cloud", Vector3.UP * 1.21, Color("ffffe8"), 0.434)
			else:
				item = Props.make(handle, "shell", Vector3.UP * 0.316, tint.lightened(0.21), 1.23)
		"pals", "invite", "shoal":
			item = _pal(id)
			item.reparent(handle, false)
			if route.habitat == Biome.SEA:
				item.position.y = 0.84
			elif item.mode == Biome.AIR and not airborne:
				item.position.y = 1.76
		"fly", "lights":
			if underwater:
				item = Props.make(
					handle,
					"ray" if route.step == "fly" else "jelly",
					Vector3.UP * 1.092,
					Color("82bde6") if route.step == "fly" else Color("d79dea"),
					1.0
				)
			else:
				item = Node3D.new()
				handle.add_child(item)
				item.position.y = 1.662
				Props.make(
					item, "stone", Vector3.ZERO, Color("573869") if route.step == "fly" else Color("fff44d"), 0.363
				)
				var color := Color("ec4eaf") if route.step == "fly" else Color("f9ffaf")
				for s in [-1, 1]:
					var wing := Props.make(item, "wing", Vector3.ZERO, color, 1.43)
					wing.scale.x *= s
		"bridge":
			item = Props.make(
				handle, "hoop" if airborne else "star", Vector3.UP * 1.284, GOAL_TINT, 0.914 if airborne else 1.0
			)
		"party":
			item = Props.make(
				handle,
				"bubble" if underwater else "feather",
				Vector3.UP * 1.271,
				tint.lightened(0.44) if underwater else tint,
				1.76 if underwater else 1.02
			)
		"gem", "tree":
			item = Props.make(handle, "gem", Vector3.UP * 1.486, Book.GEMS[route.zone], 1.075)
	item.name = "Goal"
	item.set_meta("base_y", item.position.y)
	if underwater and route.step in ["flowers", "stones", "shrooms", "shells"]:
		# Anchor bottom-dwelling organisms even when swimming above them.
		handle.set_meta("seafloor", true)
		handle.position = _surface(point)
	if route.elevated(id) and route.habitat == Biome.LAND:
		var ledge := Props.make(handle, "rock", Vector3.DOWN * 0.85, Color("92775c"), 1.37)
		ledge.scale.y = 1.46
	if not trial and not route.meeting(id) and (route.habitat == Biome.LAND or route.elevated(id)):
		Props.make(handle, "shade", Vector3.UP * (0.063 - goal_height(id)), Color.WHITE, 1.1)
	var hoop := Props.make(handle, "ring", Vector3.UP * 0.095, Color("fffcad"), 1.067)
	hoop.name = "Circle"
	hoop.visible = not trial and not route.meeting(id) and (route.guided or not route.searching())
	hoop.scale = Vector3.ONE * .9
	goals[id] = handle


func _process(dt: float):
	dt = minf(dt, 0.084)
	if dance_mode:
		elapsed += dt
		_dancing(dt)
		_particles(dt)
		return
	if app.page not in ["play", "nap"] or route.step in Route.PUZZLES:
		return
	care.tick(self, dt)
	if care.state != care.NONE:
		var side := 1. if sin(actor.rotation.y - route.yaw) > 0. else -1.
		actor.rotation.y = rotate_toward(actor.rotation.y, route.yaw + side * 1.171, dt * 3.6)
		if route.habitat == Biome.LAND:
			actor.tread(0., ground.slope_at(at))
		if kit:
			kit.tick(dt)
		_camera(false, dt)
		_particles(dt)
		return
	elapsed += dt
	skill.tick(dt)
	if care.refreshed() and skill.remaining <= 0.:
		skill.recharge = maxf(0., skill.recharge - .5 * dt)
	actor.skill_time = skill.remaining
	talent_cue.sample(actor, elapsed, skill.strength(), app.profile.reduced_motion)
	site_time = maxf(0., site_time - dt)
	push_feedback = maxf(0., push_feedback - dt)
	scan = maxf(0, scan - dt)
	cooldown = maxf(0, cooldown - dt)
	wrong = maxf(0, wrong - dt)
	cue_delay = maxf(0, cue_delay - dt)
	_move(dt)
	_position_actor()
	practice.tick(self, dt)
	_discover(dt)
	if kit:
		kit.tick(dt)
		if app.page != "play":
			return
	journey.motion(self, dt)
	_camera(false, dt)
	_follow(dt)
	_particles(dt)
	_animate_goals(dt)
	_update_guide()
	_check_pickup(dt)
	if tutorial and route.guided and idle > 5.5 and app.audio.suggest("move"):
		tutorial = false


func _move(dt: float):
	var dir := axis
	var turn_distance := INF
	var keys := Vector2(
		(
			float(Input.is_key_pressed(KEY_RIGHT) or Input.is_key_pressed(KEY_D))
			- float(Input.is_key_pressed(KEY_LEFT) or Input.is_key_pressed(KEY_A))
		),
		(
			float(Input.is_key_pressed(KEY_DOWN) or Input.is_key_pressed(KEY_S))
			- float(Input.is_key_pressed(KEY_UP) or Input.is_key_pressed(KEY_W))
		)
	)
	if keys != Vector2.ZERO:
		dir = keys.normalized()
	if dir.length() > 0.12:
		journey.looking = false
		dir = dir.rotated(-route.yaw)
		walking = false
	elif walking:
		var delta := ground.trails.next(at, destination) - at
		turn_distance = delta.length()
		if delta.length() < .25:
			walking = false
		else:
			dir = delta.limit_length(1.0)
	var multiplier: float = skill.speed()
	if route.habitat == Biome.LAND:
		# The long-neck takes longer steps. A rex or a Triceratops can
		# sprint. Do not multiply the animal's existing boost twice.
		if running:
			var dash := 1.62 if actor.style == Kind.BONCUK else (1.44 if actor.style == Kind.POFUDUK else 1.27)
			multiplier = maxf(multiplier, dash)
		var grade := ground.slope_at(at)
		var slope := 1.0 + 0.68 * dir.dot(Vector2(grade.x, grade.z))
		multiplier *= clampf(slope, 1. if skill.has("climb") else .73, 1.18)
		if route.zone == Book.Island.MOUNTAINS and Atlas.bridge_distance(at) < 1.:
			var on_deck: bool = (
				(
					route.passed("bridge")
					or (route.step == "bridge" and route.found.size() > 0 and at.y > 9.0 - route.found.size() * 3.0)
				)
				and absf(at.x + 8) < 1.6
			)
			if not on_deck:
				multiplier *= 0.54
	if kit and kit.trip.mode != "course":
		multiplier *= kit.sky.pace(dir)
	var speed: float = TRAVEL_SPEED[actor.kind] * multiplier
	if walking:
		# Brake as the remaining distance shrinks, including during a burst.
		speed = minf(speed, sqrt(32. * turn_distance))
	var acceleration: float = [22.5, 15.8, 16.7][route.habitat]
	acceleration *= skill.acceleration(lift > .0)
	if walking and turn_distance < 5.:
		acceleration = maxf(acceleration, 33.)
	var flow := Vector2.ZERO
	if route.habitat == Biome.SEA and not route.guided and not dir.is_zero_approx() and turn_distance > 3.:
		flow = skill.drift(elapsed, at) * clampf(dir.length(), .0, 1.)
	velocity = velocity.move_toward(dir * speed + flow, dt * acceleration)
	var straight := _limit(at + velocity * dt)
	var proposed := ground.trails.slide(straight, velocity * dt)
	if walking and (straight - proposed).length_squared() > .0001:
		detour_time += dt
		if detour_time > .354:
			ground.trails.plan(at, destination)
			detour_time = 0.
	else:
		detour_time = 0.
	blocked = false
	if route.habitat == Biome.LAND and lift < .31:
		var before := ground.logs.size()
		var correction := ground.obstruction(proposed, skill.can_push(), skill.amount("push"))
		if ground.logs.size() < before:
			skill.event(care, "log")
			push_feedback = 1.72
			app.audio.movement(0, 0)
		if correction.length() > 0.:
			if route.guided:
				if lift == 0.:
					action(true)
			else:
				proposed += correction
				blocked = true
	var distance := at.distance_to(proposed)
	skill.walked(care, distance, running)
	at = proposed
	if distance > 0.002:
		idle = 0.0
		tutorial = false
		facing = atan2(velocity.x, velocity.y)
		var turn := angle_difference(actor.rotation.y, facing)
		bank = lerpf(bank, clampf(turn, -1.0, 1.0) * 0.45, 1.0 - exp(-dt * 5.0))
		actor.rotation.y = lerp_angle(
			actor.rotation.y, facing, 1.0 - exp(-dt * (9.0 if route.habitat == Biome.LAND else 6.7))
		)
	else:
		idle += dt
		bank = lerpf(bank, 0.0, 1.0 - exp(-dt * 4.0))
	actor.speed = minf(1.62, distance / maxf(0.001, dt * TRAVEL_SPEED[actor.kind]))
	actor.gesture.sprint = smoothstep(1., 1.5, actor.speed) if running else 0.
	actor.bank = bank if not app.profile.reduced_motion else 0.0
	if route.habitat == Biome.LAND:
		if lift > 0.0 or hop > 0.0:
			hop -= 14.5 * dt * skill.amount("gravity", 1.)
			lift = maxf(lift + hop * dt, 0.0)
			if lift == 0. and hop < 0.:
				hop = 0.
				app.audio.movement(0, foot_index)
		actor.stretch = lift
		var normal := ground.slope_at(at)
		actor.tread(distance / actor.scale.x, normal)
		var forward := Vector3(sin(actor.rotation.y), 0, cos(actor.rotation.y))
		actor.tilt = lerpf(actor.tilt, normal.dot(forward) * 0.68, 1.0 - exp(-dt * 8.0))
	else:
		var goal := 3.05 if route.habitat == Biome.AIR else -1.47
		var held := stroke > 0 or rising or Input.is_key_pressed(KEY_SPACE)
		stroke = maxf(0.0, stroke - dt)
		var old_lift := lift
		var desired: float = skill.lift_target(goal, held)
		lift = move_toward(lift, desired, dt * (5.377 if skill.remaining > 0. else (3.82 if held else 2.88)))
		var tilt := clampf((old_lift - lift) / maxf(0.001, dt) * 0.084, -0.29, 0.33)
		actor.tilt = lerpf(actor.tilt, tilt, 1.0 - exp(-dt * 6.0))
	_steps(dt, distance)
	waypoint.visible = walking
	power = maxf(power - dt, 0)
	pulse_ring.visible = power > 0.446 and not app.profile.reduced_motion
	if pulse_ring.visible:
		pulse_ring.position = _v3(at, _base_height() + 0.243)
		pulse_ring.scale = Vector3.ONE * (1.0 + (1.36 - power) * 3.6)


func _position_actor():
	var height := lift
	if route.habitat == Biome.LAND:
		height *= .82 if actor.style == Kind.BONCUK else .347
	actor.position = _v3(at, _base_height() + height)
	shadow.position = _surface(at) + Vector3.UP * 0.071
	var normal := ground.slope_at(at)
	shadow.basis = Basis(Quaternion(Vector3.UP, normal)) * Basis(Vector3.UP, actor.rotation.y)
	shadow.scale = Vector3(1.425, 1, 1.651) * (1.0 - absf(lift) * 0.059) * actor.scale.x


func site(id: int) -> Array:
	return Atlas.site(route.zone, route.habitat == Biome.SEA, id)


func tracking() -> bool:
	return tracking_point.is_finite()


func cancel_track():
	tracked = -1
	tracking_point = Vector2.INF


func track(id: int, walk := true):
	if id < 0 or id >= Atlas.TOTAL:
		cancel_track()
		return
	tracked = id
	tracking_point = site(id)[0]
	if walk:
		walk_to_site()


func walk_to_site():
	if kit and kit.trip.going():
		kit.trip.travel()
		return
	var family := tracked >= Atlas.SIGHTS
	var point := tracking_point
	if family:
		point += (at - point).normalized() * 7.38
	journey.aim(tracking_point, family, family)
	walk_to(point)


func select_nearest(preference := ""):
	var nearest := -1
	var best := INF
	for id in Atlas.TOTAL:
		if preference == "family" and id < Atlas.SIGHTS:
			continue
		if preference == "place" and id >= Atlas.SIGHTS:
			continue
		var d := at.distance_squared_to(site(id)[0])
		if d < best and not app.profile.seen(route.zone, id):
			nearest = id
			best = d
	if nearest >= 0:
		track(nearest, false)
	elif not preference.is_empty():
		select_nearest()
	else:
		tracking_point = Atlas.SPAWN


func travel_to(id: int) -> bool:
	if id != -1 and not app.profile.seen(route.zone, id):
		return false
	if kit and kit.trip.active():
		return false
	rest()
	practice.reset(self)
	care.finish(self)
	cancel_track()
	var arrival: Vector2 = Atlas.SPAWN if id == -1 else site(id)[0]
	if id >= Atlas.SIGHTS:
		arrival.y += 8.18
	at = ground.trails.safe(arrival)
	journey.shoulder = 0.
	journey.overlook = 0.
	lift = 0.
	hop = 0.
	route.at = at
	survey_time = 0.
	route.yaw = 0.
	camera_pitch = 0.
	journey.place_beside(self)
	journey.notice = 0.
	site_time = 0.
	if id >= Atlas.SIGHTS:
		journey.aim(site(id)[0], true, true)
		journey.identify(self, ground.reserve.groups[id - Atlas.SIGHTS].kind, false)
	actor.rotation.y = 1.24
	_position_actor()
	if kit:
		kit.nest.place()
	for follower in followers:
		follower.position = actor.position
	_camera(true)
	_update_guide()
	rest()
	return true


func _discover(dt: float):
	var reach := 10. if tracked >= Atlas.SIGHTS else (Atlas.DISCOVERY_RADIUS if tracked >= 0 else 1.36)
	if tracked != -2 and tracking() and at.distance_to(tracking_point) < reach:
		cancel_track()
	survey_time -= dt
	if survey_time > 0.:
		return
	survey_time = .179
	for id in Atlas.TOTAL:
		if app.profile.seen(route.zone, id):
			continue
		if id >= Atlas.SIGHTS:
			if at.distance_to(ground.reserve.groups[id - Atlas.SIGHTS].center) > 12. + skill.amount("wild"):
				continue
			if hint >= 0 and route.meeting(hint) and route.family(hint) == id - Atlas.SIGHTS:
				continue
			app.profile.discover(route.zone, id)
			journey.identify(self, ground.reserve.groups[id - Atlas.SIGHTS].kind, route.step == "roam")
			break
		if at.distance_to(site(id)[0]) > Atlas.DISCOVERY_RADIUS + skill.amount("visit"):
			continue
		site_id = id
		site_time = 4.6
		app.profile.discover(route.zone, id)
		app.audio.note(5)
		if route.step == "roam":
			app.audio.suggest("site_" + site(id)[1], .18)
		break


func _camera(immediate: bool, dt := 0.0):
	if kit:
		var was_at_eyes: bool = kit.at_eyes
		if kit.camera(immediate, dt):
			return
		immediate = immediate or was_at_eyes
	var y := _base_height() + (1.927 if route.habitat == Biome.LAND else 1.413)
	if actor.style == Book.Friend.MINNOS:
		y += .369
	if endless:
		y *= lerpf(1., actor.scale.x, .83)
	if route.habitat != Biome.LAND:
		y += lift * 0.56
	var offset := Vector3(2.31 * journey.shoulder, 0, -2.417)
	var draw_back := 1.0
	if get_viewport().get_visible_rect().size.aspect() < 1.45:
		draw_back = 1.127
	if endless:
		draw_back *= lerpf(1., actor.scale.x, .72)
		offset.z *= actor.scale.x
	if dance_mode:
		offset.z = -1.238
		draw_back = 0.967
	var focus := _v3(at, y - journey.overlook * 2.33) + offset.rotated(Vector3.UP, route.yaw)
	var pitch := camera_pitch + .513 * journey.overlook + .052 * journey.shoulder
	var arm := CAMERA_ARM.rotated(Vector3.RIGHT, -pitch).rotated(Vector3.UP, route.yaw)
	draw_back += journey.overlook * .618 - .074 * journey.shoulder
	if not app.profile.reduced_motion:
		draw_back += (.284 if actor.style == Kind.KANAT else .071) * skill.strength()
	var next := focus + arm * draw_back
	next.y = maxf(next.y, ground.floor_at(Vector2(next.x, next.z)) + 1.11)
	if not immediate and not app.profile.reduced_motion:
		next = camera.position.lerp(next, 1.0 - exp(-dt * 7.23))
	if endless:
		next = _clear_camera(next, actor.position + Vector3.UP * .88 * actor.scale.x)
	camera.look_at_from_position(next, focus)
	ground.visibility_from(camera.position, actor.position)


# Keep the entire sight line above the crest, also after camera smoothing.
func _clear_camera(eye: Vector3, head: Vector3) -> Vector3:
	for i in range(1, 11):
		var t := i * .1
		var p := head.lerp(eye, t)
		var y := ground.floor_at(Vector2(p.x, p.z)) + .34 + .48 * t
		if p.y < y:
			eye.y += (y - p.y) / t
	return eye


func _follow(dt: float):
	var rest := 0. if app.profile.reduced_motion else smoothstep(.8, 3.2, idle)
	var weight := 1. - exp(-dt * 3.661)
	for i in followers.size():
		var follower: Node3D = followers[i]
		var side := 1. if i % 2 else -1.
		var row := i / 2
		var offset := Vector2(side * (1.63 + .755 * row), 1.214 + row * 1.449)
		if rest > 0.:
			# Explore beside a stationary player without crossing their path.
			var phase := elapsed * (.73 + .049 * i) + i * 2.4
			var nearby := Vector2(side * (3.25 + cos(phase)), 3.23 * row - 1.38 + sin(phase))
			offset = offset.lerp(nearby, rest)
		var target := at + offset.rotated(-route.yaw)
		var previous := follower.position
		if follower is Friend and follower.mode == Biome.LAND:
			var origin := Vector2(previous.x, previous.z)
			var step := (target - origin) * weight
			var p := ground.trails.slide(origin + step, step)
			follower.position = _v3(p + ground.obstruction(p), lift * .55)
		else:
			var next := _v3(target, _base_height() + lift * .55)
			if route.habitat == Biome.SEA:
				next.y += .819 + .142 * sin(elapsed * 3 + i)
			elif route.habitat == Biome.LAND:
				next.y += 1.76
			follower.position = previous.lerp(next, weight)
		var delta := follower.position - previous
		var heading: float = actor.rotation.y if delta.length() < .002 else atan2(delta.x, delta.z)
		if follower is Friend:
			follower.rotation.y = lerp_angle(follower.rotation.y, heading, 1. - exp(-dt * 6.))
			_pal_stride(follower, follower.position, delta, dt)
		else:
			follower.rotation.y = heading - PI / 2


func _pal_stride(pal: Node3D, pos: Vector3, delta: Vector3, dt: float):
	var advance := Vector2(delta.x, delta.z).length()
	pal.speed = minf(1.28, advance * .46 / maxf(dt, .001))
	if pal.mode == Biome.LAND:
		pal.tread(advance / pal.scale.x, ground.slope_at(Vector2(pos.x, pos.z)))


func _animate_goals(dt := 0.):
	var still: bool = app.profile.reduced_motion
	for i in goals:
		var anchor: Node3D = goals[i]
		var obj := anchor.get_node("Goal") as Node3D
		var previous := anchor.position
		anchor.position = (_surface(goal_at(i)) if anchor.has_meta("seafloor") else _v3(goal_at(i), goal_height(i)))
		if route.step in Route.FOLLOW:
			if not still:
				obj.rotation.y = -_pal_angle(i) - (PI / 2. if route.habitat == Biome.SEA else 0.)
			if obj is Friend:
				_pal_stride(obj, anchor.position, Vector3.ZERO if still else anchor.position - previous, dt)
			continue
		if route.meeting(i) or (route.step == "tracks" and route.habitat == Biome.LAND):
			continue
		if trial:
			trial.animate(self, obj, 0. if still else elapsed)
			continue
		var t := elapsed * 2.713 + float(i)
		if not still:
			if route.step in ["flowers", "shrooms"] or anchor.has_meta("seafloor"):
				obj.rotation.y = 0.368 * sin(t * 0.56)
			elif route.habitat == Biome.AIR and route.step == "bridge":
				obj.rotation.y = 0.0
			else:
				obj.position.y = obj.get_meta("base_y") + 0.173 * sin(t)
				obj.rotation.y = elapsed * 1.38 if route.step in ["gem", "tree"] else 0.287 * sin(t)
		if route.habitat != Biome.SEA and route.step in ["fly", "lights"] and not still:
			for j in [1, 2]:
				obj.get_child(j).rotation.y = sin(elapsed * 11) * (1 if j == 1 else -1)


func _update_guide():
	hint = route.nearest(at)
	var active := tracking() or (hint >= 0 and show_path())
	marker.visible = active and (tracking() or not route.meeting(hint))
	for light in guide:
		light.hide()
	for mote in scent:
		mote.hide()
	for ring in trail_rings:
		ring.hide()
	if active:
		var point := tracking_point if tracking() else goal_at(hint)
		var phase := 0. if app.profile.reduced_motion else fmod(elapsed * 1.55, 1.)
		var h := _base_height() if tracking() else goal_height(hint)
		marker.position = _v3(point, h + .135)
		marker.scale = Vector3.ONE * (1.21 + .108 * sin(phase * TAU))
		var direction := (point - at).normalized()
		var limit := at.distance_to(point)
		if walking and destination.distance_to(point) < 3.:
			direction = (ground.trails.next(at, destination) - at).normalized()
		for i in guide.size():
			var d := 1.32 + (i + phase) * 1.078
			if d >= limit - .86:
				break
			var light: Node3D = guide[i]
			light.show()
			var pos := at + direction * d
			if route.habitat == Biome.LAND:
				pos += Vector2(-direction.y, direction.x) * (.172 if i % 2 else -.172)
				light.position = _surface(pos) + Vector3.UP * .127
				light.rotation.y = atan2(direction.x, direction.y)
				light.scale = Vector3.ONE * 1.27
			else:
				light.position = _v3(pos, _base_height() + .38)
				light.scale = Vector3.ONE * (1.57 + .37 * sin(phase * TAU - i))
		if skill.has("rings"):
			for i in trail_rings.size():
				var d := (i + 1 + phase) * 1.99
				if d < limit:
					var ring: Node3D = trail_rings[i]
					ring.position = _surface(at + direction * d) + Vector3.UP * .15
					ring.show()
		if skill.has("scent"):
			var t := 0. if app.profile.reduced_motion else elapsed
			for i in scent.size():
				var d := fposmod(float(i) * .91 - t * 3.43, 20.)
				if d > limit:
					continue
				var q := at + direction * d + direction.orthogonal() * .42 * sin(d * 1.04 + t * 2.1 + i * .71)
				scent[i].position = _v3(q, 1.476 + .649 * cos(i * 2.1 + t * 2.37))
				scent[i].show()
	_cue()


func _cue():
	cue = ""
	if trial and hint >= 0 and at.distance_to(goal_at(hint)) < 7. and not trial.ready(self):
		cue = "trial%d" % actor.style
	elif blocked:
		cue = "trail"
	elif hint < 0:
		return
	elif at.distance_to(goal_at(hint)) < collection_radius() + 1.13 and not at_height():
		cue = ["stepup", "soar", "dive"][route.habitat] if route.elevated(hint) else "relax"
	elif observing() and at.distance_to(goal_at(hint)) <= collection_radius():
		cue = "gather" if route.step == "escort" else "observe"
	elif wrong > 0:
		cue = "look"
	if not cue.is_empty() and cue != last_call and cue_delay <= 0 and app.audio.suggest(cue):
		last_call = cue
		cue_delay = 2.75
	elif cue.is_empty() and cue_delay <= 0:
		last_call = ""


func goal_on_screen(id: int) -> Vector2:
	var origin := goal_center(id)
	if camera.is_position_behind(origin):
		var delta := (goal_at(id) - at).rotated(route.yaw)
		return get_viewport().get_visible_rect().size * 0.5 + delta.normalized() * 4096.0
	return camera.unproject_position(origin)


func tap(screen: Vector2):
	if care.state != care.NONE:
		return
	if kit and kit.trip.tap(screen):
		return
	var best := -1
	var distance := 87.0 if route.guided else 60.0
	for i in goals:
		var d := screen.distance_to(goal_on_screen(i))
		if d < distance:
			best = i
			distance = d
	if best >= 0:
		tap_goal(best)
	elif practice.visible and practice.tap(self, screen):
		return
	elif journey.inspect_animal(self, screen):
		return
	else:
		journey.looking = false
		var from := camera.project_ray_origin(screen)
		var dir := camera.project_ray_normal(screen)
		# An upward tap on a ridge or the sky means 'go that way'. A horizontal
		# ray can otherwise intersect the plane behind the player.
		var ray_step := 1.
		while ray_step < 156.:
			var pos := from + dir * ray_step
			var q := Vector2(pos.x, pos.z)
			if pos.y <= _v3(q, _base_height()).y:
				walk_to(q)
				return
			ray_step += clampf((pos.y - _v3(q, _base_height()).y) * .76, .186, 3.8)
		walk_to(at + Vector2(dir.x, dir.z).normalized() * 47.)


func tap_goal(id: int):
	if not goals.has(id):
		return
	if not route.available(id):
		wrong = 1.93
		return
	cancel_track()
	# Aim for the clearing so even a single tap can meet a moving friend.
	var point: Vector2 = safe_points[id] if route.step in Route.FOLLOW else goal_at(id)
	if route.on_trail():
		journey.aim(point, route.meeting(id), route.step == "watch")
	else:
		journey.looking = false
	if observing():
		if at.distance_to(point) <= collection_radius():
			walking = false
			return
		point += (at - point).normalized() * (7.38 if route.meeting(id) else 1.88)
	walk_to(point)


func walk_to(point: Vector2):
	practice.aimed = null
	var target := ground.trails.safe(_limit(point))
	if not walking or target.distance_squared_to(destination) > .973:
		ground.trails.plan(at, target)
	destination = target
	waypoint.position = _v3(destination, _base_height() + 0.152)
	walking = true


func action(held: bool):
	if held and care.state != care.NONE:
		return
	rising = held
	if not held:
		return
	if skill.active(Kind.KANAT) or skill.active(Kind.KOPUK):
		skill.remaining = 0.
	if route.habitat == Biome.LAND and lift <= 0:
		hop = (6.63 if actor.style == Kind.BONCUK else 6.17) * skill.amount("leap", 1.)
		app.audio.note(4, -12)
	elif route.habitat != Biome.LAND:
		stroke = 0.4
		app.audio.note(2, -12)
		_burst(actor.position + Vector3.UP * 0.481, 6)


func ability():
	if care.state != care.NONE or not skill.trigger():
		return
	actor.skill_time = skill.remaining
	skill.begin(self)
	if skill.has("burst"):
		# A tail beat provides thrust even after tap-to-swim has braked
		# at a bubble ring. A stationary swimmer moves in its facing direction.
		var thrust := (
			velocity.normalized()
			if velocity.length_squared() > 1.
			else Vector2(sin(actor.rotation.y), cos(actor.rotation.y))
		)
		if axis.length_squared() > .015:
			thrust = axis.normalized().rotated(-route.yaw)
		elif trial and hint >= 0 and at.distance_to(goal_at(hint)) > .81 and at.distance_to(goal_at(hint)) < 5.:
			thrust = at.direction_to(goal_at(hint))
		velocity = thrust * maxf(velocity.length(), skill.amount("burst"))
		if not app.profile.reduced_motion:
			_burst(actor.position - Vector3(thrust.x, 0., thrust.y) * 1.782, 9)
	if route.step == "roam" and not tracking() and skill.reveals() and not (kit and kit.trip.active()):
		select_nearest(skill.effects.get("scout", ""))
	app.audio.say("skill%d" % actor.kind)
	if skill.has("scent"):
		app.audio.sniff()
	else:
		app.audio.movement(route.habitat, 2)
	_update_guide()


func scan_path():
	if care.state != care.NONE or power > 0.481 or cooldown > 0.0:
		return
	if kit and kit.trip.active():
		if kit.trip.going():
			kit.trip.travel()
		else:
			kit.trip.turn_back()
		return
	power = 1.36
	if route.step == "roam" and not tracking():
		select_nearest()
	if not route.guided and route.step != "roam":
		scan = 3.0 if route.expert else 5.0
		cooldown = 12.0 if route.expert else 8.0
		app.audio.say("scan")
	actor.celebrate()
	app.audio.note(5, -9)
	_burst(actor.position + Vector3.UP * 1.426, 10)


func observing() -> bool:
	return (hint >= 0 and route.meeting(hint)) or (not route.guided and route.step in Route.FOLLOW)


func collection_radius() -> float:
	if trial:
		if actor.style == Kind.POFUDUK:
			return 9.
		if actor.style == Kind.MAVIS:
			return 3.8
		return (2.22 if not route.expert else 1.719) + skill.range_bonus(velocity.length_squared() < .54)
	if hint >= 0 and route.meeting(hint):
		return [12., 10.77, 9.3][route.level]
	if observing():
		return 3.68 if route.expert else 4.05
	if route.on_trail():
		return [3.17, 2.22, 1.57][route.level] + skill.range_bonus(velocity.length_squared() < .54)
	return (4.12 if route.guided and power > .446 else route.reach()) + skill.range_bonus(velocity.length_squared() < .54)


func at_height() -> bool:
	if trial:
		return trial.ready(self)
	return skill.reaches_high() or route.correct_height(hint, lift)


func _check_pickup(dt: float):
	if hint < 0:
		return
	if not at_height() or at.distance_to(goal_at(hint)) > collection_radius():
		trust = maxf(0.0, trust - dt * 0.51)
		return
	if observing():
		if velocity.length() < 0.73:
			trust = minf(1.0, trust + dt * skill.amount("trust", 1.) / (1.89 if route.expert else 1.22))
			var delta := goal_at(hint) - at
			actor.rotation.y = lerp_angle(actor.rotation.y, atan2(delta.x, delta.y), 1.0 - exp(-dt * 4.1))
		else:
			trust = maxf(0.0, trust - dt * 0.66)
		if trust < 1.0:
			return
	if not route.take(hint):
		return
	skill.event(care, "collect")
	if route.meeting(hint):
		var kind: int = route.family_species(hint)
		app.profile.discover(route.zone, Atlas.SIGHTS + route.family(hint))
		if route.step == "escort" and route.habitat == Biome.AIR:
			kind = actor.kind
		journey.identify(self, kind, not route.complete_step())
	trust = 0.0
	var id := hint
	if not route.meeting(id):
		journey.looking = false
	scan = 0.0
	wrong = 0.0
	_burst(goals[id].position + Vector3.UP * 0.895, 14)
	goals[id].queue_free()
	goals.erase(id)
	app.audio.note(route.found.size() - 1)
	if route.step == "shells":
		app.audio.say(["one", "two", "three", "four", "five", "six", "seven"][route.found.size() - 1])
	actor.celebrate()
	_remember(id)
	route.at = at
	if route.complete_step():
		next_task()
	else:
		route.save()
		if route.step in Route.ORDERED:
			_spawn_goal(route.found.size())
		_update_guide()
		app.screen.progress()


func next_task():
	practice.reset(self)
	walking = false
	axis = Vector2.ZERO
	rising = false
	velocity = Vector2.ZERO
	if trial:
		trial = null
		app.earned()
		return
	if route.step in ["gem", "tree"]:
		app.victory()
		return
	var reunited: bool = route.step == "escort"
	route.advance()
	spawn_goals()
	app.task(reunited)


func _burst(point: Vector3, count: int):
	if app.profile.reduced_motion:
		return
	for i in count:
		var dir := Vector3(sin(i * 2.4) * 2.4, 1.6 + (i % 4) * 1.31, cos(i * 2.4) * 2.4)
		var bubble: bool = route.habitat == Biome.SEA and i % 2 == 1
		var key := "bubble" if bubble else "light"
		var color: Color = Props.FOAM if bubble else Props.PETALS[i % 5]
		var item := Props.make(self, key, point, color, 0.37)
		sparkles.append([item, dir, 0.81])


func _particles(dt: float):
	for i in range(sparkles.size() - 1, -1, -1):
		var e: Array = sparkles[i]
		e[2] -= dt
		if e[2] <= 0:
			e[0].queue_free()
			sparkles.remove_at(i)
		else:
			e[0].position += e[1] * dt
			e[1].y -= dt * 9.1
			e[0].rotation.z += dt * 2.721
			e[0].scale = Vector3.ONE * 0.532 * e[2]


func begin_dance():
	care.finish(self)
	practice.reset(self)
	practice.hide()
	route.yaw = 0
	camera_pitch = 0
	dance_mode = true
	at = Route.STAGE + Vector2(0, 5.5)
	actor.rotation.y = 0.229
	talent_cue.hide()
	actor.dancing = true
	lift = 0
	_position_actor()
	_camera(true)
	shadow.position = _surface(at) + Vector3.UP * 0.067
	for i in followers.size():
		var pal: Node3D = followers[i]
		pal.position = _v3(at + Vector2((i - 1.5) * 2.849, -0.685), _base_height() + 0.22)
		pal.rotation.y = -0.31 * (i - 1.5)
		if pal is Friend:
			pal.dancing = true
	_dancing(0.0)


func _dancing(dt):
	for i in followers.size():
		var buddy: Node3D = followers[i]
		buddy.rotation.y += sin(elapsed * 4.0 + i) * dt * 1.12
		if not buddy is Friend:
			buddy.position.y = (
				ground.rise(Vector2(buddy.position.x, buddy.position.z))
				+ _base_height()
				+ 0.79
				+ 0.356 * sin(i + elapsed * 5.0)
			)


func dance_note(index: int):
	actor.celebrate()
	var performer: Node3D = followers[index] if index < followers.size() else actor
	_burst(performer.position + Vector3.UP, 9)
	app.audio.note(index)


func stop_moving():
	journey.looking = false
	velocity = Vector2.ZERO
	axis = Vector2.ZERO
	rising = false
	stroke = 0.0
	walking = false
	waypoint.hide()
	practice.aimed = null
	actor.speed = 0
	actor.gesture.sprint = 0.


func take_break(id: int):
	if app.page != "play":
		return
	practice.reset(self)
	lift = 0.
	hop = 0.
	actor.stretch = 0.
	actor.tilt = 0.
	actor.bank = 0.
	_position_actor()
	talent_cue.hide()
	care.begin(self, id)
	if care.sleeping():
		app.go("nap")
		app.audio.say("goodnight")


func toggle_run():
	if route.habitat != Biome.LAND or care.state != care.NONE:
		return
	running = not running
	var text := "Hızlı adım" if actor.style == Kind.MINNOS else "Koşu"
	care.say(text + "  ·  Yön çubuğunu kullan" if running else "Yürüyüş")
	app.audio.note(4 if running else 2, -12)


func rest():
	stop_moving()
	route.at = at
	if route.step == "roam":
		app.profile.camps[app.profile.survey_id(route.zone)] = at
		app.profile.save()
	else:
		route.save()


func _steps(dt: float, distance: float):
	for i in range(footprints.size() - 1, -1, -1):
		var record: Array = footprints[i]
		record[1] -= dt
		if record[1] <= 0:
			record[0].queue_free()
			footprints.remove_at(i)
		elif record[1] < 0.8:
			record[0].scale = record[2] * (record[1] / 0.8)
		else:
			if route.habitat == Biome.SEA:
				record[0].position.y += dt * 0.81
	if distance <= 0.001:
		return
	stride_meters += distance
	var interval: float = [actor.step_length() * actor.scale.x, 5.62, 2.32][route.habitat]
	if stride_meters < interval or (route.habitat == Biome.LAND and lift > 0.2):
		return
	stride_meters = fposmod(stride_meters, interval)
	foot_index += 1
	app.audio.movement(route.habitat, foot_index)
	if app.profile.reduced_motion:
		return
	if route.habitat == Biome.AIR:
		if kit and kit.trip.mode == "record":
			for sign_x in [-1., 1.]:
				var wingtip := Vector3(2.48 * sign_x, .86, -.78).rotated(Vector3.UP, actor.rotation.y)
				var ribbon := Props.make(self, "light", actor.position + wingtip, Color("bfe5ef"))
				ribbon.rotation.y = actor.rotation.y
				ribbon.scale = Vector3(.48, .43, 9.1)
				footprints.append([ribbon, 1.5, ribbon.scale])
		return
	var side := 1.0 if foot_index % 2 == 0 else -1.0
	var pos := at + Vector2(side * 0.37, -0.58).rotated(-actor.rotation.y) * float(actor.scale.x)
	var imprint: MeshInstance3D
	if route.habitat == Biome.SEA:
		imprint = Props.make(self, "bubble", _v3(pos, _base_height() + lift + 0.92), Props.FOAM, 0.32)
	else:
		var tint := Color("635138") if route.zone != Book.Island.FOREST else Color("454366")
		imprint = Props.make(
			self, "print" if actor.style == Book.Friend.BONCUK else "pad", _surface(pos) + Vector3.UP * 0.055, tint
		)
		var align := Basis(Quaternion(Vector3.UP, ground.slope_at(pos)))
		imprint.basis = align * Basis(Vector3.UP, actor.rotation.y)
	imprint.scale *= actor.scale.x
	footprints.append([imprint, 2.61, imprint.scale])
