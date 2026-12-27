extends Node3D

const Route = preload("res://game/route.gd")
const Island = preload("res://game/island.gd")
const Props = preload("res://game/props.gd")
const Friend = preload("res://game/friend.gd")
const Book = preload("res://game/catalog.gd")
const Biome = Book.Habitat
const BOUNDS = Island.BOUNDS
const TRAVEL_SPEED := [4.48, 6.9, 5.1, 5.93, 4.1, 6.04]
const CAMERA_ARM := Vector3(0, 4.37, 10.35)
const GOAL_TINT := Color("ffdb3c")

var app
var route
var actor
var ground := Island.new()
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


func setup(controller, free_play := false):
	app = controller
	route = Route.new(app.profile)
	if free_play:
		route.roam()
		route.at = Route.SPAWN
		route.phase = Route.STEPS[route.zone].size() - 1
	at = _limit(route.at)
	add_child(ground)
	ground.build(route.zone, route.habitat, app.profile.reduced_motion, not route.guided)
	add_child(camera)
	camera.fov = 56
	camera.far = 105.0
	camera.near = 0.12
	actor = Friend.new(app.profile.friend, app.profile.paints[app.profile.friend], app.profile.hats[app.profile.friend])
	add_child(actor)
	actor.rotation.y = route.yaw + (1.01 if route.habitat == Biome.LAND else -0.95)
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
	_restore()
	_position_actor()
	_camera(true)
	spawn_goals()
	route.at = at
	route.save()


func _limit(p: Vector2) -> Vector2:
	return (p / BOUNDS).limit_length(0.98) * BOUNDS


func _base_height() -> float:
	return 1.51 if route.habitat == Biome.SEA else 0.0


func _v3(pos: Vector2, height := 0.0) -> Vector3:
	var relief := 0.0 if route.habitat == Biome.AIR else ground.rise(pos)
	return Vector3(pos.x, relief + height, pos.y)


func _surface(pos: Vector2) -> Vector3:
	return Vector3(pos.x, ground.floor_at(pos), pos.y)


func goal_at(id: int) -> Vector2:
	var origin: Vector2 = route.points[id]
	if app.profile.reduced_motion or route.guided:
		return origin
	var active: bool = (
		route.step in ["fly", "lights"] or (route.expert and route.step in ["shoal", "invite", "pals", "party"])
	)
	if not active:
		return origin
	var t := elapsed * (1.06 if route.expert else 0.67) + id * 2.41
	var distance := 1.62 if route.expert else 0.85
	if route.step in Route.FOLLOW:
		distance = 1.16
	return _limit(origin + Vector2(cos(t), 0.6 * sin(1.65 * t)) * distance)


func goal_height(id: int) -> float:
	if not route.elevated(id):
		return _base_height()
	return [1.02, 2.71, 0.06][route.habitat]


func goal_center(id: int) -> Vector3:
	var obj := goals[id].get_node("Goal") as Node3D
	var side := 0.86 if route.step in Route.FOLLOW else 0.48
	return obj.global_position + Vector3.UP * side


func show_path() -> bool:
	return route.guided or scan > 0.0


func orbit(delta: Vector2):
	route.yaw = wrapf(route.yaw - delta.x * 0.0064, -PI, PI)
	camera_pitch = clampf(camera_pitch - delta.y * 0.004, -0.097, 0.41)
	_camera(true)


func recenter():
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
			var previous := Route.new(app.profile)
			previous.expedition_seed = route.expedition_seed
			previous.phase = 0
			previous._setup()
			for i in previous.count:
				_bloom(previous.points[i], i, false)
		if route.phase > 1:
			for i in 4 if route.expert else 3:
				_add_follower(i)
	if route.zone == Book.Island.FESTIVAL:
		if route.phase > 0:
			for i in 5 + route.level:
				_balloon(i)
		if route.phase > 1:
			for i in 4:
				_add_follower(i)
	if route.zone == Book.Island.REEF and route.phase > 1:
		for i in 4 if route.expert else 3:
			_add_follower(i)
	if route.zone == Book.Island.MOUNTAINS and route.phase > 1:
		for p in Route.BRIDGE:
			_plank(route.position_for(p))
	for id in route.found:
		_remember(id)


func _plank(pos: Vector2):
	var plank := Props.make(self, "plank", _v3(pos, ground.floor_y + 0.029), Color("c8884d"))
	plank.scale.z = 2.56
	plank.position = _surface(pos) + Vector3.UP * 0.047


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
	var point: Vector2 = route.points[id]
	if route.step in Route.FOLLOW:
		_add_follower(id)
	elif route.step == "flowers":
		_bloom(point, id, true)
	elif route.step == "bridge":
		_plank(point)
	elif route.step == "party":
		_balloon(id)


func _balloon(id: int):
	var center: float = 2.0 + route.level * 0.5
	var underwater: bool = route.habitat == Biome.SEA
	Props.make(
		self,
		"bubble" if underwater else "balloon",
		Vector3((id - center) * 2.389, 2.2 + (id % 3) * 0.516, -12.3),
		Props.PETALS[id % 5].lightened(0.42 if underwater else 0.0),
		1.46 if underwater else 0.82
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
	hint = -1
	scan = 0
	trust = 0.0
	wrong = 0
	last_call = ""
	cue = ""
	if route.zone == Book.Island.VALLEY and route.step in ["gem", "roam"] and not garden_open:
		_garden()
	if route.step == "roam" or route.step in Route.PUZZLES:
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
	var point: Vector2 = route.points[id]
	var tint: Color = Props.PETALS[id % 5]
	handle.position = _v3(point, goal_height(id))
	var item: Node3D
	var airborne: bool = route.habitat == Biome.AIR
	var underwater: bool = route.habitat == Biome.SEA
	match route.step:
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
				"bubble" if underwater else "balloon",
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
	if route.habitat == Biome.LAND or route.elevated(id):
		Props.make(handle, "shade", Vector3.UP * (0.063 - goal_height(id)), Color.WHITE, 1.1)
	var hoop := Props.make(handle, "ring", Vector3.UP * 0.095, Color("fffcad"), 1.067)
	hoop.name = "Circle"
	hoop.visible = route.guided or not route.searching()
	hoop.scale = Vector3.ONE * 0.9
	goals[id] = handle


func _process(dt: float):
	dt = minf(dt, 0.084)
	elapsed += dt
	if dance_mode:
		_dancing(dt)
		_particles(dt)
		return
	if app.page != "play" or route.step in Route.PUZZLES:
		return
	scan = maxf(0, scan - dt)
	cooldown = maxf(0, cooldown - dt)
	wrong = maxf(0, wrong - dt)
	cue_delay = maxf(0, cue_delay - dt)
	_move(dt)
	_position_actor()
	_fly_through()
	_camera(false, dt)
	_follow(dt)
	_particles(dt)
	_animate_goals()
	_update_guide()
	_check_pickup(dt)
	if tutorial and route.guided and idle > 5.5:
		app.audio.say("move")
		tutorial = false


func _move(dt: float):
	var dir := axis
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
		dir = dir.rotated(-route.yaw)
		walking = false
	elif walking:
		var delta := destination - at
		if delta.length() < 0.25:
			walking = false
		else:
			dir = delta.limit_length(1.0)
	var multiplier := 1.0
	if power > 0.0 and app.profile.friend in [Book.Friend.BONCUK, Book.Friend.KANAT, Book.Friend.MAVIS]:
		multiplier = 1.46
	if route.habitat == Biome.LAND:
		var grade := ground.slope_at(at)
		multiplier *= clampf(1.0 + 0.68 * dir.dot(Vector2(grade.x, grade.z)), 0.73, 1.18)
		if route.zone == Book.Island.MOUNTAINS and ((at - Vector2(-8, 1.5)) / Vector2(4.0, 7.0)).length() < 1.0:
			var on_deck: bool = (
				(
					route.phase > 1
					or (route.step == "bridge" and route.found.size() > 0 and at.y > 9.0 - route.found.size() * 3.0)
				)
				and absf(at.x + 8) < 1.6
			)
			if not on_deck:
				multiplier *= 0.54
	var speed: float = TRAVEL_SPEED[actor.kind] * multiplier
	var acceleration: float = [22.5, 15.8, 16.7][route.habitat]
	if walking and dir.length() < 0.85:
		acceleration = 32
	velocity = velocity.move_toward(dir * speed, dt * acceleration)
	var proposed := _limit(at + velocity * dt)
	blocked = false
	if route.habitat == Biome.LAND and lift < 0.31 and not route.guided:
		var correction := ground.obstruction(proposed)
		if correction.length() > 0.0:
			proposed += correction
			blocked = true
	var distance := at.distance_to(proposed)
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
	actor.speed = minf(1.32, distance / maxf(0.001, dt * TRAVEL_SPEED[actor.kind]))
	actor.bank = bank if not app.profile.reduced_motion else 0.0
	if route.habitat == Biome.LAND:
		if lift > 0.0 or hop > 0.0:
			hop -= 14.5 * dt
			lift = maxf(lift + hop * dt, 0.0)
		actor.stretch = lift
		var normal := ground.slope_at(at)
		actor.tread(distance, normal)
		var forward := Vector3(sin(actor.rotation.y), 0, cos(actor.rotation.y))
		actor.tilt = lerpf(actor.tilt, normal.dot(forward) * 0.68, 1.0 - exp(-dt * 8.0))
	else:
		var goal := 3.05 if route.habitat == Biome.AIR else -1.47
		var held := stroke > 0 or rising or Input.is_key_pressed(KEY_SPACE)
		stroke = maxf(0.0, stroke - dt)
		var old_lift := lift
		lift = move_toward(lift, goal if held else 0.0, dt * (3.82 if held else 2.25))
		var tilt := clampf((old_lift - lift) / maxf(0.001, dt) * 0.084, -0.29, 0.33)
		actor.tilt = lerpf(actor.tilt, tilt, 1.0 - exp(-dt * 6.0))
	_steps(dt, distance)
	waypoint.visible = walking
	power = maxf(power - dt, 0)
	pulse_ring.visible = power > 0.446
	if pulse_ring.visible:
		pulse_ring.position = _v3(at, _base_height() + 0.243)
		pulse_ring.scale = Vector3.ONE * (1.0 + (1.36 - power) * 3.6)


func _position_actor():
	var height := lift
	if route.habitat == Biome.LAND:
		height *= 0.47
	actor.position = _v3(at, _base_height() + height)
	shadow.position = _surface(at) + Vector3.UP * 0.071
	var normal := ground.slope_at(at)
	shadow.basis = Basis(Quaternion(Vector3.UP, normal)) * Basis(Vector3.UP, actor.rotation.y)
	shadow.scale = Vector3(1.425, 1, 1.651) * (1.0 - absf(lift) * 0.059)


func _fly_through():
	for i in ground.hoops.size():
		var hoop := ground.hoops[i]
		var distance := at.distance_to(Vector2(hoop.position.x, hoop.position.z))
		if distance < 1.6 and hoop.visible and absf(hoop.position.y - (lift + actor.base_y)) < 1.41:
			hoop.hide()
			app.audio.note(i + 1)
			actor.celebrate()
			_burst(hoop.position, 10)
		elif distance > 4.0:
			hoop.show()


func _camera(immediate: bool, dt := 0.0):
	var y := _base_height() + (1.66 if route.habitat == Biome.LAND else 1.22)
	if route.habitat != Biome.LAND:
		y += lift * 0.56
	var offset := Vector3(0, 0, -2.48)
	var draw_back := 1.0
	if get_viewport().get_visible_rect().size.aspect() < 1.45:
		draw_back = 1.127
	if dance_mode:
		offset.z = -1.238
		draw_back = 0.967
	var focus := _v3(at, y) + offset.rotated(Vector3.UP, route.yaw)
	var arm := CAMERA_ARM.rotated(Vector3.RIGHT, -camera_pitch).rotated(Vector3.UP, route.yaw)
	var next := focus + arm * draw_back
	if not immediate and not app.profile.reduced_motion:
		next = camera.position.lerp(next, 1.0 - exp(-dt * 7.23))
	camera.look_at_from_position(next, next - arm)
	ground.visibility_from(camera.position, actor.position)


func _follow(dt: float):
	for i in followers.size():
		var follower: Node3D = followers[i]
		var offset := Vector2((1.0 if i % 2 else -1.0) * (1.63 + 0.755 * (i / 2)), 1.214 + (i / 2) * 1.449)
		var next := _v3(at + offset.rotated(-route.yaw), _base_height() + lift * 0.55)
		if route.habitat == Biome.SEA:
			next.y += 0.819 + 0.142 * sin(elapsed * 3 + i)
		follower.position = follower.position.lerp(next, 1.0 - exp(-dt * 3.661))
		if follower is Friend:
			follower.speed = actor.speed
			follower.rotation.y = lerp_angle(follower.rotation.y, actor.rotation.y, dt * 3.81)
		else:
			follower.rotation.y = actor.rotation.y - PI / 2


func _animate_goals():
	var still: bool = app.profile.reduced_motion
	for i in goals:
		var anchor: Node3D = goals[i]
		var obj := anchor.get_node("Goal") as Node3D
		anchor.position = _surface(goal_at(i)) if anchor.has_meta("seafloor") else _v3(goal_at(i), goal_height(i))
		var t := elapsed * 2.713 + float(i)
		if not still:
			if route.step in ["pals", "invite", "shoal", "flowers", "shrooms"] or anchor.has_meta("seafloor"):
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
	var active := show_path()
	marker.visible = hint >= 0 and active
	for i in guide.size():
		guide[i].visible = false
	if hint < 0:
		return
	var point := goal_at(hint)
	var phase := 0.0 if app.profile.reduced_motion else fmod(elapsed * 1.55, 1)
	if active:
		marker.position = _v3(point, goal_height(hint) + 0.135)
		marker.scale = Vector3.ONE * (1.21 + 0.108 * sin(phase * TAU))
		var direction := (point - at).normalized()
		for i in guide.size():
			var d := 1.32 + (i + phase) * 1.078
			if d >= at.distance_to(point) - 0.86:
				break
			var light: Node3D = guide[i]
			light.show()
			var pos := at + direction * d
			if not route.guided and route.habitat == Biome.LAND:
				pos += Vector2(-direction.y, direction.x) * (0.172 if i % 2 else -0.172)
				light.position = _surface(pos) + Vector3.UP * 0.119
				light.rotation.y = atan2(direction.x, direction.y)
				light.scale = Vector3.ONE * 1.27
			else:
				light.position = _v3(pos, _base_height() + 0.38)
				light.scale = Vector3.ONE * (1.57 + 0.61 * sin(phase * TAU - i))
	_cue()


func _cue():
	cue = ""
	if blocked:
		cue = "trail"
	elif at.distance_to(goal_at(hint)) < collection_radius() + 1.13 and not route.correct_height(hint, lift):
		cue = ["stepup", "soar", "dive"][route.habitat] if route.elevated(hint) else "relax"
	elif observing() and at.distance_to(goal_at(hint)) <= collection_radius():
		cue = "observe"
	elif wrong > 0:
		cue = "look"
	if not cue.is_empty() and cue != last_call and cue_delay <= 0:
		app.audio.say(cue)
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
	var best := -1
	var distance := 87.0 if route.guided else 60.0
	for i in goals:
		var d := screen.distance_to(goal_on_screen(i))
		if d < distance:
			best = i
			distance = d
	if best >= 0:
		tap_goal(best)
	else:
		for hoop in ground.hoops:
			if (
				hoop.visible
				and not camera.is_position_behind(hoop.position)
				and screen.distance_to(camera.unproject_position(hoop.position)) < 82
			):
				walk_to(Vector2(hoop.position.x, hoop.position.z))
				return
		var from := camera.project_ray_origin(screen)
		var dir := camera.project_ray_normal(screen)
		var pos := from + dir * maxf(0.0, from.y - _base_height()) / maxf(0.032, -dir.y)
		for iter in 3:
			var level := _v3(Vector2(pos.x, pos.z), _base_height()).y
			pos = from + dir * maxf(0.0, from.y - level) / maxf(0.032, -dir.y)
		walk_to(Vector2(pos.x, pos.z))


func tap_goal(id: int):
	if not goals.has(id):
		return
	if not route.available(id):
		wrong = 1.93
		return
	var point := goal_at(id)
	if observing():
		if at.distance_to(point) <= collection_radius():
			walking = false
			return
		point += (at - point).normalized() * 1.88
	walk_to(point)


func walk_to(point: Vector2):
	destination = _limit(point)
	waypoint.position = _v3(destination, _base_height() + 0.152)
	walking = true


func action(held: bool):
	rising = held
	if not held:
		return
	if route.habitat == Biome.LAND and lift <= 0:
		hop = 6.17
		app.audio.note(4, -12)
	elif route.habitat != Biome.LAND:
		stroke = 0.4
		app.audio.note(2, -12)
		_burst(actor.position + Vector3.UP * 0.481, 6)


func ability():
	if power > 0.481 or cooldown > 0.0:
		return
	power = 1.36
	if not route.guided and route.step != "roam":
		scan = 3.0 if route.expert else 5.0
		cooldown = 12.0 if route.expert else 8.0
		app.audio.say("scan")
	actor.celebrate()
	app.audio.note(5, -9)
	_burst(actor.position + Vector3.UP * 1.426, 10)


func observing() -> bool:
	return not route.guided and route.step in Route.FOLLOW


func collection_radius() -> float:
	if observing():
		return 3.68 if route.expert else 4.05
	return 4.12 if route.guided and power > 0.446 else route.reach()


func _check_pickup(dt: float):
	if hint < 0:
		return
	if not route.correct_height(hint, lift) or at.distance_to(goal_at(hint)) > collection_radius():
		trust = maxf(0.0, trust - dt * 0.51)
		return
	if observing():
		if velocity.length() < 0.73:
			trust = minf(1.0, trust + dt / (1.89 if route.expert else 1.22))
			var delta := goal_at(hint) - at
			actor.rotation.y = lerp_angle(actor.rotation.y, atan2(delta.x, delta.y), 1.0 - exp(-dt * 4.1))
		else:
			trust = maxf(0.0, trust - dt * 0.66)
		if trust < 1.0:
			return
	if not route.take(hint):
		return
	trust = 0.0
	var id := hint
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
	walking = false
	axis = Vector2.ZERO
	rising = false
	velocity = Vector2.ZERO
	if route.step in ["gem", "tree"]:
		app.victory()
		return
	route.advance()
	spawn_goals()
	app.task()


func _burst(point: Vector3, count: int):
	if app.profile.reduced_motion:
		return
	for i in count:
		var dir := Vector3(sin(i * 2.4) * 2.4, 1.6 + (i % 4) * 1.31, cos(i * 2.4) * 2.4)
		var bubble: bool = route.habitat == Biome.SEA and i % 2 == 1
		var key := "bubble" if bubble else "star"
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
	route.yaw = 0
	camera_pitch = 0
	dance_mode = true
	at = Vector2(0, -8)
	actor.rotation.y = 0.229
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
			buddy.position.y = _base_height() + 0.79 + 0.356 * sin(i + elapsed * 5.0)


func dance_note(index: int):
	actor.celebrate()
	var performer: Node3D = followers[index] if index < followers.size() else actor
	_burst(performer.position + Vector3.UP, 9)
	app.audio.note(index)


func rest():
	velocity = Vector2.ZERO
	axis = Vector2.ZERO
	rising = false
	stroke = 0.0
	walking = false
	actor.speed = 0
	route.at = at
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
	var interval: float = [actor.step_length(), 5.62, 2.32][route.habitat]
	if stride_meters < interval or (route.habitat == Biome.LAND and lift > 0.2):
		return
	stride_meters = fposmod(stride_meters, interval)
	foot_index += 1
	app.audio.movement(route.habitat, foot_index)
	if app.profile.reduced_motion:
		return
	if route.habitat == Biome.AIR:
		return
	var side := 1.0 if foot_index % 2 == 0 else -1.0
	var pos := at + Vector2(side * 0.37, -0.58).rotated(-actor.rotation.y)
	var imprint: MeshInstance3D
	if route.habitat == Biome.SEA:
		imprint = Props.make(self, "bubble", _v3(pos, _base_height() + lift + 0.92), Props.FOAM, 0.32)
	else:
		var tint := Color("635138") if route.zone != Book.Island.FOREST else Color("454366")
		imprint = Props.make(
			self, "print" if actor.kind == Book.Friend.BONCUK else "pad", _surface(pos) + Vector3.UP * 0.055, tint
		)
		var align := Basis(Quaternion(Vector3.UP, ground.slope_at(pos)))
		imprint.basis = align * Basis(Vector3.UP, actor.rotation.y)
	footprints.append([imprint, 2.61, imprint.scale])
