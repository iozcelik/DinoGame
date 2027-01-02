extends Node3D

# A short, optional reaction game. The encounter uses independent actors
# at the island clearing. Neither the family AI nor the story is rewound.
const Book = preload("res://game/catalog.gd")
const Wilds = preload("res://game/wilds.gd")
const Atlas = preload("res://game/atlas.gd")
const Friend = preload("res://game/friend.gd")
const Props = preload("res://game/props.gd")
const Trail = preload("res://game/strike_trail.gd")
const Kind = Book.Friend
const Habitat = Book.Habitat
const GOAL := 3
const ATTACK := 0
const GUARD := 1
const WINDOW := [3.36, 1.96, 1.16]
const ROSTER := [
	[Kind.POFUDUK, Kind.BONCUK, Wilds.STEGO, Kind.MINNOS, Wilds.PARA],
	[Kind.KANAT],
	[Kind.MAVIS, Kind.KOPUK, Wilds.TURTLE],
]
enum Phase { READY, PREPARE, SIGNAL, EXCHANGE, FINISHED }

var app
var world
var view := Camera3D.new()
var arena := Atlas.SPAWN
var actors: Array[Node3D] = []
var hidden: Array[Node3D] = []
var rivals := []
var opponent := 0
var score := [0, 0]
var phase := Phase.READY
var cue := ATTACK
var timer := 0.
var duration := 0.
var success := false
var awarded := false
var last_move := -1
var time := 0.
var waves := [Trail.new(), Trail.new()]
var source := 0
var shield: MeshInstance3D
var star: MeshInstance3D
var rng := RandomNumberGenerator.new()
var local := false
# One bit per side. Two correct taps within the same short window share a star.
const TOGETHER := .105
var answers := [-1, -1]
var first := -1.
var winners := 0
var rounds := 0


func setup(controller, guest: int):
	app = controller
	world = app.world
	if world.endless:
		# A level patch beside a spring, independent of the slope the
		# player happened to be on when they invited a sparring partner.
		arena = world.Map.landmark(world.location, world.land.origin) + Vector2(0., 8.36)
		world.land.match_active = true
	for node in world.get_children():
		if node is Node3D and node.visible and node != self and node != world.ground and node != world.camera:
			node.hide()
			hidden.append(node)
	rivals = ROSTER[world.route.habitat].duplicate()
	for id in range(Wilds.TURTLE + 1, Book.COUNT):
		if Book.FRIENDS[id].mode == world.route.habitat:
			rivals.append(id)
	if rivals.size() > 1 and guest != world.actor.kind:
		rivals.erase(world.actor.kind)
	opponent = rivals.find(guest) if guest in rivals else world.route.zone % rivals.size()
	view.fov = 43.8
	view.far = 245.
	add_child(view)
	view.make_current()
	var hero := Friend.new(world.actor.kind, app.profile.paints[world.actor.kind], app.profile.hats[world.actor.kind])
	add_child(hero)
	actors.append(hero)
	for path in waves:
		add_child(path)
	waves[0].configure(hero.kind)
	_rival()
	for i in 2:
		if world.route.habitat != Habitat.AIR:
			var p := _spot(i)
			var shade := Props.make(self, "shade", world._surface(p) + Vector3.UP * .062, Color.WHITE)
			shade.basis = Basis(Quaternion(Vector3.UP, world.ground.slope_at(p)))
			shade.scale = Vector3(2.19, 1., 1.04)
	shield = Props.make(self, "shield", Vector3.ZERO, Color("78e4ec"))
	star = Props.make(self, "star", Vector3.ZERO, Color("ffcb4f"))
	for item in [shield, star]:
		item.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		item.hide()
	_frame()
	_position(0.)


func _spot(i: int) -> Vector2:
	return arena + Vector2(-4.11 if i == 0 else 4.11, -.77)


func _rival():
	if actors.size() > 1:
		var old: Node3D = actors.pop_back()
		old.hide()
		old.queue_free()
	var id: int = rivals[opponent]
	var paint := 0
	if id == world.actor.kind:
		paint = 4 if app.profile.paints[id] != 4 else 1
	var guest := Friend.new(id, paint)
	guest.clock += 1.417
	add_child(guest)
	actors.append(guest)
	waves[1].configure(id)


func change():
	if phase != Phase.READY:
		return
	opponent = (opponent + 1) % rivals.size()
	_rival()
	_frame()
	_position(0.)
	app.audio.note(3, -14)


func _frame():
	var tall: bool = actors[0].style == Kind.MINNOS or actors[1].style == Kind.MINNOS
	var y: float = [2.23 if tall else 1.29, 1.28, 2.43][world.route.habitat]
	var focus: Vector3 = world._v3(arena, y)
	var aspect := get_viewport().get_visible_rect().size.aspect()
	var distance := maxf(13.77 if tall else 11.72, 23.23 / aspect)
	# A high shoulder above the path can otherwise push the tall head
	# underneath the scoreboard on the mountain island.
	if tall:
		for i in 2:
			if actors[i].style == Kind.MINNOS:
				focus.y = maxf(focus.y, world.ground.rise(_spot(i)) + 2.17)
	var tilt := 3.04 if world.route.habitat != Habitat.AIR else 5.77
	var eye := focus + Vector3(0, tilt, distance)
	if world.endless:
		eye = world._clear_camera(eye, focus)
	view.look_at_from_position(eye, focus)
	world.ground.visibility_from(view.position, focus)


func begin():
	if phase not in [Phase.READY, Phase.FINISHED]:
		return
	score = [0, 0]
	rounds = 0
	last_move = -1
	app.audio.stop_voice()
	_prepare()


func _prepare():
	phase = Phase.PREPARE
	timer = 0.
	duration = 1.26 if score[0] + score[1] == 0 else rng.randf_range(.76, 1.47)
	awarded = false
	answers = [-1, -1]
	first = -1.
	winners = 0
	for a in actors:
		a.gesture.attack(0.)
		a.gesture.guard = 0.
	star.hide()
	shield.hide()
	for path in waves:
		path.clear()


func _signal():
	phase = Phase.SIGNAL
	timer = 0.
	duration = WINDOW[world.route.level]
	var turn := rounds
	# Teach both signs before mixing them. Advanced players also have
	# to watch for repeats instead of memorising a fixed sequence.
	var previous := cue
	if turn < 2 or world.route.guided:
		cue = turn % 2
	else:
		cue = 1 - cue if last_move == cue else rng.randi_range(0, 1)
	last_move = previous if turn > 0 else -1
	app.audio.say("attack" if cue == ATTACK else "defense")
	app.audio.note(4 if cue == ATTACK else 1, -11)


func answer(move: int):
	if phase != Phase.SIGNAL or local:
		return
	_resolve(1 if move == cue else 2)


func vote(side: int, move: int):
	if not local or phase != Phase.SIGNAL or side not in [0, 1] or move not in [ATTACK, GUARD]:
		return
	if answers[side] != -1:
		return
	answers[side] = move
	if cue == move:
		if first < 0.:
			first = timer
		if timer - first <= TOGETHER:
			winners |= 1 << side
	if -1 not in answers:
		_resolve(winners)


func _resolve(mask: int):
	phase = Phase.EXCHANGE
	winners = mask
	success = (mask & 1) != 0
	timer = 0.
	duration = 1.58
	if local and mask == 0:
		app.audio.note(1, -15)
		return
	var block := (success or local) and cue == GUARD
	source = 0 if success != block else 1
	if winners != 3 or not block:
		app.audio.strike(actors[source].kind)
	_exchange()


func _exchange():
	if winners == 0:
		return
	var block := (success or local) and cue == GUARD
	if winners == 3:
		var shared: Vector3 = actors[0].torso.global_position.lerp(actors[1].torso.global_position, .5)
		for i in actors.size():
			var twin = actors[i]
			twin.gesture.attack(timer if not block else 0.)
			twin.gesture.guard = sin(clampf(timer / .87, 0., 1.) * PI) if block else 0.
			if not block:
				waves[i].sample(twin, shared, inverse_lerp(.177, .664, timer), app.profile.reduced_motion)
		_award(shared)
		return
	var target := 1 - source
	var a = actors[source]
	var b = actors[target]
	a.gesture.attack(timer)
	b.gesture.guard = smoothstep(0., .254, timer) * (1. - smoothstep(.71, 1.05, timer)) if block else 0.
	var sign_x := 1. if source == 0 else -1.
	var midpoint: Vector3 = (a.torso.global_position + b.torso.global_position) * .5 + Vector3(0, .298, .547)
	var finish := midpoint + Vector3(sign_x * 1.268, 0, 0)
	var calm: bool = app.profile.reduced_motion
	shield.visible = block and timer > .14 and timer < .91
	if shield.visible:
		shield.position = finish
		shield.rotation.y = -.647 * sign_x
	waves[source].sample(a, finish, inverse_lerp(.177, .664, timer), calm)
	_award(finish)


func _award(finish: Vector3):
	var calm: bool = app.profile.reduced_motion
	if not awarded and timer >= .664:
		awarded = true
		# A shared star is one round. Otherwise simultaneous players
		# on Minik would see only the first of the two signs.
		rounds += 1
		for who in 2:
			if winners & (1 << who):
				score[who] += 1
				if not calm:
					actors[who].celebrate()
		app.audio.note(4 + score[0 if success else 1] if success or local else 2, -9)
		if not calm:
			world._burst(finish, 13)
	star.visible = awarded and not calm
	if star.visible:
		var recipient = actors[0 if success else 1]
		var u := smoothstep(.669, 1.398, timer)
		var above: Vector3 = recipient.torso.global_position + Vector3(0, 1.84, .67)
		if winners == 3:
			above = finish + Vector3.UP * 2.
		star.position = finish.lerp(above, u) + Vector3.UP * sin(u * PI) * 1.35
		star.rotation.y = .71 * sin(u * TAU)
		star.scale = Vector3.ONE * (.724 + .371 * sin(u * PI))


func _position(dt: float):
	for i in 2:
		var p := _spot(i)
		var a = actors[i]
		var advance: float = .0 if app.profile.reduced_motion else .392 * a.gesture.strike - .19 * a.gesture.draw
		p.x += advance * (1. if i == 0 else -1.)
		var previous: Vector3 = a.position
		a.rotation.y = 1.326 if i == 0 else -1.326
		a.position = world._v3(p, world._base_height())
		if world.route.habitat == Habitat.LAND:
			var distance: float = previous.distance_to(a.position) if dt > 0. else 0.
			var normal: Vector3 = world.ground.slope_at(p)
			a.tread(distance, normal)
			a.tilt = normal.dot(Vector3(sin(a.rotation.y), 0, cos(a.rotation.y))) * .68
			a.speed = minf(.73, distance / maxf(.01, dt * 5.4))
		elif not app.profile.reduced_motion:
			a.position.y += .197 * sin(time * 2.07 + i * 1.61)
			a.speed = .373


func _process(dt: float):
	if app.page != "duel":
		return
	dt = minf(dt, .084)
	time += dt
	timer += dt
	match phase:
		Phase.PREPARE:
			if timer >= duration:
				_signal()
		Phase.SIGNAL:
			if local:
				if (first >= 0. and timer - first > TOGETHER) or (first < 0. and timer >= duration):
					_resolve(winners)
			elif timer >= duration:
				answer(-1)
		Phase.EXCHANGE:
			_exchange()
			if timer >= duration:
				if GOAL in score:
					phase = Phase.FINISHED
					star.hide()
					for a in actors:
						a.celebrate()
					if local:
						app.audio.say("pair_end")
					else:
						app.audio.say("win_duel" if score[0] == GOAL else "again_duel")
				else:
					_prepare()
	_position(dt)
	world._particles(dt)


func close():
	for node in hidden:
		if is_instance_valid(node):
			node.show()
	if world.endless:
		world.land.match_active = false
	world.camera.make_current()
	world._camera(true)
	hide()
	queue_free()
