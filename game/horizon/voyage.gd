extends "res://game/expedition.gd"

const Country = preload("res://game/horizon/country.gd")
const Life = preload("res://game/horizon/life.gd")
const Map = preload("res://game/horizon/geography.gd")
const Herds = preload("res://game/horizon/herds.gd")
const Action = preload("res://game/care.gd")
const Footfall = preload("res://game/horizon/footfall.gd")
const RANGE := 9.25
var land: Country
var life: Life
var trek
var targets := {}
var footfall: Footfall
var airborne := false
var location := Vector2i.ZERO
var stamps_at := Vector2i.ZERO
var looking_at := .0
var auto_follow := false
var follow_next := false
var goal := Vector2i.ZERO
var growth_notice := -1
var body := .0
var saved_at := .0
var spoken := -1
var hello := false
var entered := false
var local_time := .0
var last_place := Vector2i.ZERO


func _prepare_terrain():
	endless = true
	life = app.profile.life_for(app.profile.friend)
	route.zone = 0
	route.phase = 0
	route.at = life.position.at
	route.yaw = life.position.yaw
	land = Country.new()
	land.economy = app.profile.economy
	land.origin = life.position.cell
	ground = land
	body = float(life.stage)
	care.meters = life.needs


func setup(controller, _free := true, _outing := false):
	super.setup(controller, true)
	_apply_size()
	_position_actor()
	_refresh_targets()
	prepare_kit()
	if route.habitat == Biome.LAND:
		footfall = Footfall.new()
		add_child(footfall)
	land.weather = kit.sky
	kit.sky.clock = life.time
	kit.sky.day_choice = life.daylight
	kit.sky.sky_choice = life.weather
	kit.sky.tick(0., true)
	land.herds = Herds.new()
	land.herds.survey(land, at, true)
	land.observer = actor.position
	location = Map.district(land.origin, at)
	last_place = location
	_camera(true)
	entered = true
	trek = preload("res://game/horizon/trek.gd").new(self)
	if not trek.active() and life.meters < 14. and life.stamps == 0:
		navigate(Vector2i.ZERO, false)
		hello = true
	_update_guide()


func _limit(p: Vector2) -> Vector2:
	return p


func _apply_size():
	var i := mini(1, floori(body))
	actor.develop(lerpf(Life.SIZES[i], Life.SIZES[i + 1], body - i), 1. - body * .5)


func _process(dt: float):
	if not entered or app.page not in ["play", "nap"]:
		return
	dt = minf(dt, .084)
	local_time += dt
	super._process(dt)
	if footfall:
		if app.profile.reduced_motion:
			if footfall.visible:
				footfall.reset()
		else:
			footfall.tick(dt, kit.sky.night)
	if land.spring:
		land.spring.listen(app.page == "play" and app.profile.sound)
	saved_at += dt
	if life.stage >= 1 and skill.remaining <= .0:
		skill.recharge = maxf(.0, skill.recharge - dt * .25)
	if saved_at > 9.:
		save_position()
	if app.page != "play":
		return
	if care.state == Action.NONE:
		trek.tick(dt)
	if growth_notice >= 0 and care.state == Action.NONE:
		actor.celebrate()
		_burst(actor.position + Vector3.UP * 1.4, 16)
		var next := "Genç oldun!   ·   Yetenek daha hızlı dolar"
		if growth_notice == 2:
			next = "Yetişkin oldun!   ·   Yeteneğin 2 sn uzadı"
		care.say(next, 4.2)
		app.audio.say("wild_young" if growth_notice == 1 else "wild_adult")
		growth_notice = -1
	if body < life.stage:
		body = float(life.stage) if app.profile.reduced_motion else move_toward(body, life.stage, dt * .68)
		_apply_size()


func _move(dt: float):
	var before := at
	super._move(dt)
	var distance := at.distance_to(before)
	life.meters += distance
	if axis.length() > .12:
		auto_follow = false
	if blocked and walking and lift < .01:
		action(true)
		action(false)
	var shift := Map.shift(at)
	if shift != Vector2i.ZERO:
		_rebase(shift)
	if auto_follow and tracking() and follow_next and not walking:
		walk_to_site()
	if distance > .0 and life.stage < 2:
		_grow()


func _steps(dt: float, distance: float):
	var previous := foot_index
	super._steps(dt, distance)
	if not footfall or app.profile.reduced_motion:
		return
	var size: float = actor.scale.x
	if airborne and lift <= .0:
		footfall.contact(_surface(at), 1.13 * size, kit.sky.wet)
	elif foot_index != previous and not footprints.is_empty():
		var pos: Vector3 = footprints.back()[0].position
		var impulse: float = (1.03 if running else .47) * size
		footfall.contact(pos - Vector3.UP * .055, impulse, kit.sky.wet)
	airborne = lift > .0


func _rebase(shift: Vector2i):
	# Keep all live gameplay in the same frame of reference. No respawns,
	# energy reset, camera cut or discontinuity in a route at a tile edge.
	var delta := Vector2(shift) * Map.SIDE
	var offset := Vector3(delta.x, 0., delta.y)
	at -= delta
	destination -= delta
	if tracking():
		tracking_point -= delta
	journey.subject -= delta
	camera.position -= offset
	waypoint.position -= offset
	for record in footprints + sparkles:
		record[0].position -= offset
	if footfall:
		footfall.shift(offset)
	trek.family.shift(offset)
	for animal in followers:
		animal.position -= offset
	for t in practice.targets:
		t.center -= delta
		t.art.position -= offset
	practice.point -= offset
	for i in practice.wave.starts.size():
		practice.wave.starts[i] -= offset
	land.load_around(land.origin + shift)
	land.herds.move_origin(land, delta)
	_refresh_targets()


func _refresh_targets():
	for cell: Vector2i in targets.keys():
		var d := (cell - land.origin).abs()
		if d.x > 1 or d.y > 1:
			var t = targets[cell]
			if t == practice.selected or t == practice.aimed:
				practice.reset(self)
			practice.targets.erase(t)
			t.art.queue_free()
			targets.erase(cell)
	for z in range(-1, 2):
		for x in range(-1, 2):
			var key := land.origin + Vector2i(x, z)
			if targets.has(key):
				continue
			var point: Vector2 = land.local(key) + land.tiles[key].target
			practice._place(self, point)
			targets[key] = practice.targets.back()


func ability():
	var ready: bool = skill.recharge <= .0 and care.state == Action.NONE
	super.ability()
	if ready and life.stage == 2 and skill.remaining > .0:
		skill.remaining += 2.
		skill.extended += 2.


func nourished(action: int):
	life.cared |= 1 << action
	if action == Action.WATER and current_biome() == 2 and near_site():
		_stamp()
	_grow()
	save_position()


func _grow():
	if life.grow():
		growth_notice = life.stage
		app.audio.note(6)
		save_position()


func current_biome() -> int:
	return Map.biome(location)


func place(id: Vector2i) -> String:
	return Map.title(Map.biome(id), land.submerged)


func near_site() -> bool:
	return at.distance_squared_to(Map.landmark(location, land.origin)) < RANGE * RANGE


func _discover(dt: float):
	location = Map.district(land.origin, at)
	if location != last_place:
		last_place = location
		if not trek.active() and site_time <= .0:
			care.say(place(location), 2.1)
	if tracking() and at.distance_to(tracking_point) < 1.62:
		cancel_track()
	if trek.active() and (trek.guiding or trek.near()):
		looking_at = .0
		return
	if not near_site():
		spoken = -1
		looking_at = .0
		return
	var kind := current_biome()
	if life.stamps & (1 << kind):
		return
	var observed := false
	match kind:
		0:
			observed = true
		1:
			observed = skill.remaining > .0
		2:
			# Land animals can drink at their spring. Sky and sea explorers
			# look for the same landmark from high above or close to the bed.
			observed = lift > 1.4 if route.habitat == Biome.AIR else lift < -.67
		3:
			looking_at = looking_at + dt if velocity.length_squared() < .54 else .0
			observed = looking_at > (1.1 if route.guided else 2.)
		4:
			observed = absf(lift) > .52
		5:
			observed = actor.reply_time > .0
	if observed:
		_stamp()
	elif spoken != kind and local_time > 1.:
		var sound := "wild_%d" % kind
		if kind in [2, 4] and route.habitat != Biome.LAND:
			sound = "soar" if route.habitat == Biome.AIR else "dive"
		if app.audio.suggest(sound, .18):
			spoken = kind


func _stamp():
	var bit := 1 << current_biome()
	if life.stamps & bit:
		return
	life.stamps |= bit
	stamps_at = location
	site_time = 3.5
	if goal == location and not trek.guiding:
		cancel_track()
	skill.event(care, "collect")
	app.audio.note(5)
	_burst(actor.position + Vector3.UP * (1.2 + _base_height()), 13)
	app.audio.say("wild_stamp" if life.count() < Life.STAMPS else "wild_all")
	_grow()
	save_position()


func site(_id: int) -> Array:
	if site_time > 0.:
		return [Map.landmark(stamps_at, land.origin), "pin", place(stamps_at)]
	return [tracking_point, "pin", trek.goal_text() if trek.guiding else place(goal)]


func instruction() -> String:
	var extra: String = trek.cue()
	if not extra.is_empty():
		return extra
	if not trek.guiding and near_site() and (life.stamps & (1 << current_biome())) == 0:
		match current_biome():
			1:
				return "Sarı yetenek tuşuna dokun"
			2:
				return ["Su tuşuyla bir yudum iç", "Yüksel tuşunu tut", "Dal tuşunu tut"][route.habitat]
			3:
				return "Biraz dur ve çevreni dinle"
			4:
				return ["Yukarı oka dokun", "Yüksel tuşunu tut", "Dal tuşunu tut"][route.habitat]
			5:
				return "Sürüye seslenmek için yıldıza dokun"
	if hello and tracking() and life.meters < 4. and local_time < 11.:
		return "Sarı oka dokun ya da yön çubuğunu kullan"
	if life.stage < 2 and idle > 6. and int(local_time) % 14 < 5:
		return "Büyümek için   ·   " + life.tip()
	return ""


func call_family():
	if trek.near() and trek.action() == "sing":
		trek.pending_sing = true
	kit.sing()
	if actor.reply_time <= .0:
		actor.call_towards(actor.position + Vector3.FORWARD.rotated(Vector3.UP, route.yaw))
		app.audio.effect("reply%d" % actor.kind, actor.kind)
		care.say("Sesin vadide yankılandı")
	if current_biome() == 5 and near_site() and not trek.near():
		_stamp()


func scan_path():
	if trek.active() and care.state == Action.NONE:
		if trek.near() and trek.action() == "sing":
			call_family()
		elif not tracking():
			trek.guide(true)
		else:
			walk_to_site()
		return
	if near_site() and current_biome() == 5 and care.state == Action.NONE:
		call_family()
		return
	if tracking() and care.state == Action.NONE:
		walk_to_site()
		return
	super.scan_path()


func select_nearest(_preference := ""):
	if trek.active():
		trek.guide(false)
		return
	var found := false
	var best := INF
	var target := location
	for z in range(-3, 4):
		for x in range(-3, 4):
			var id := location + Vector2i(x, z)
			var point := Map.landmark(id, land.origin)
			var d := point.distance_to(at)
			var new_site := not bool(life.stamps & (1 << Map.biome(id)))
			if d < RANGE and not new_site:
				continue
			if (new_site and not found) or (new_site == found and d < best):
				best = d
				target = id
				found = new_site
	navigate(target, false)


func navigate(id: Vector2i, walk := true):
	trek.guiding = false
	goal = id
	tracked = 0
	auto_follow = false
	tracking_point = Map.landmark(id, land.origin)
	if walk:
		walk_to_site()
	_update_guide()


func walk_to_site():
	if not tracking():
		return
	auto_follow = true
	var delta := tracking_point - at
	follow_next = delta.length() > 92.
	var point := at + delta.limit_length(92.)
	journey.aim(tracking_point)
	super.walk_to(point)


func walk_to(point: Vector2):
	auto_follow = false
	super.walk_to(at + (point - at).limit_length(105.))


func cancel_track():
	if trek:
		trek.guiding = false
	auto_follow = false
	super.cancel_track()


func stop_moving():
	super.stop_moving()
	auto_follow = false


func here() -> Dictionary:
	return {"cell": land.origin, "at": at, "yaw": route.yaw}


func save_position():
	if not entered:
		return
	life.position = here()
	life.needs = care.meters
	life.time = kit.sky.clock
	life.daylight = kit.sky.day_choice
	life.weather = kit.sky.sky_choice
	saved_at = .0
	app.profile.save()


func rest():
	stop_moving()
	save_position()


func pin(slot: int):
	if slot >= 0 and slot < Life.PINS:
		save_position()
		life.pins[slot] = life.position.duplicate()
		app.profile.save()


func warp(slot: int) -> bool:
	if slot < -1 or slot >= Life.PINS:
		return false
	var record: Dictionary = Life.HOME if slot < 0 else life.pins[slot]
	if record.is_empty():
		return false
	relocate(record)
	care.say("Yuvana döndün" if slot < 0 else "İşaretine döndün")
	return true


func relocate(record: Dictionary):
	stop_moving()
	cancel_track()
	trek.clear_pieces()
	if footfall:
		footfall.reset()
	airborne = false
	practice.reset(self)
	care.finish(self)
	kit.voice_time = -1.
	kit.speaker = null
	kit.queue.clear()
	kit.sign.hide()
	for entry in footprints + sparkles:
		entry[0].queue_free()
	footprints.clear()
	sparkles.clear()
	for item in practice.targets:
		item.art.queue_free()
	targets.clear()
	practice.targets.clear()
	hello = false
	var change := land.local(record.cell)
	land.load_around(record.cell, true)
	land.herds.move_origin(land, change)
	at = land.trails.safe(record.at)
	land.herds.survey(land, at, true)
	location = Map.district(land.origin, at)
	last_place = location
	route.yaw = record.yaw
	actor.rotation.y = route.yaw + 1.24
	actor.tilt = .0
	actor.bank = .0
	actor.stretch = .0
	camera_pitch = .0
	lift = .0
	hop = .0
	journey.notice = .0
	journey.shoulder = .0
	journey.overlook = .0
	site_time = .0
	looking_at = .0
	_refresh_targets()
	_position_actor()
	trek._companion()
	_camera(true)
	_update_guide()
	rest()
