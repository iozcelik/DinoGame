extends Node3D

# In the field only striped amber discs can be selected by an attack.
# Neither the residents nor story goals belong to this list.
const Book = preload("res://game/catalog.gd")
const Props = preload("res://game/props.gd")
const Atlas = preload("res://game/atlas.gd")
const Gesture = preload("res://game/gesture.gd")
const Trail = preload("res://game/strike_trail.gd")


class Target:
	var center: Vector2
	var art: Node3D
	var broken := 0.


var targets: Array[Target] = []
var wave := Trail.new()
var impact: float
var recovery: float
var reach := 7.
var time := -1.
var hits := 0
var reward := 0.
var taught := false
var aimed: Target
var selected: Target
var point: Vector3
var heading := 0.
var greeter: Node3D


func setup(world):
	var id: int = world.actor.kind
	reach = [8.74, 7.46, 6.12][world.route.level] + Trail.reach_bonus(id)
	impact = Trail.impact(id)
	recovery = Trail.recovery(id)
	add_child(wave)
	wave.configure(id)
	if world.endless:
		return
	# The first target is in range on a new island. Follow the others
	# along the paths towards landmarks and animal clearings.
	for offset in [Vector2(-4.92, -3.15), Vector2(5.84, -9.2), Vector2(-3., -17.2)]:
		_place(world, Atlas.SPAWN + offset)
	for i in Atlas.TOTAL:
		var p: Vector2 = world.site(i)[0]
		_place(world, p - p.normalized() * (11.8 if i >= Atlas.SIGHTS else 6.9))
	var clear := true
	for target in targets:
		if target.center.distance_squared_to(world.at) < 99.:
			clear = false
	if clear:
		_place(world, world.at + Vector2(-4.37, -3.22).rotated(-world.route.yaw))


func _place(world, near: Vector2):
	var p: Vector2 = world.ground.trails.safe(world._limit(near), .83)
	var height: float = [1.635, 1.68, 1.47][world.route.habitat]
	var t := Target.new()
	t.center = p
	t.art = Props.make(self, "target", world._v3(p, height), Color.WHITE, .883)
	if world.route.habitat == Book.Habitat.LAND:
		var post := Props.make(t.art, "log", Vector3(0, -1.52, 0), Color("7b5833"))
		post.rotation.z = PI * .5
		post.scale = Vector3(.451, .636, .636)
		post.visibility_range_end = 38.
	t.art.visibility_range_end = 38.
	t.art.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	targets.append(t)


func distance_limit(world) -> float:
	return reach + world.skill.amount("aim")


func closest(world) -> Target:
	if world.endless and world.trek and world.trek.target and _ready_to_hit(world, world.trek.target):
		return world.trek.target
	var best: Target
	var distance := pow(distance_limit(world), 2.)
	for t in targets:
		if t.broken > 0.:
			continue
		var d: float = world.at.distance_squared_to(t.center)
		if d > distance or world.camera.is_position_behind(t.art.position):
			continue
		if not world.ground.trails._straight(world.at, t.center, .06):
			continue
		best = t
		distance = d
	return best


func tap(world, screen: Vector2) -> bool:
	var best: Target
	var distance := 52.
	for t in targets:
		if t.broken > 0. or world.at.distance_squared_to(t.center) > 27. * 27.:
			continue
		if world.camera.is_position_behind(t.art.position):
			continue
		var d: float = world.camera.unproject_position(t.art.position).distance_to(screen)
		if d < distance:
			distance = d
			best = t
	return approach(world, best)


func find_next(world):
	if time >= 0. or world.care.state != world.care.NONE:
		return
	var best: Target
	var distance := INF
	for target in targets:
		if target.broken > 0.:
			continue
		var d: float = world.at.distance_squared_to(target.center)
		if d < distance:
			best = target
			distance = d
	if not approach(world, best):
		world.care.say("Hedefler yenileniyor")


func approach(world, best: Target) -> bool:
	if not best:
		return false
	if time >= 0.:
		return true
	world.journey.looking = false
	world.cancel_track()
	if _ready_to_hit(world, best):
		world.walking = false
		return strike(world, best)
	world.journey.aim(best.center)
	world.walk_to(best.center)
	aimed = best
	world.care.say("Hedefe yaklaşıyorsun")
	return true


func _ready_to_hit(world, t: Target) -> bool:
	return (
		t.broken <= 0.
		and world.at.distance_to(t.center) <= distance_limit(world)
		and world.ground.trails._straight(world.at, t.center, .06)
	)


func strike(world, target: Target = null) -> bool:
	if not visible:
		return false
	if time >= 0. or world.care.sleeping() or world.app.page != "play":
		return false
	world.care.finish(world)
	selected = target if target else closest(world)
	aimed = null
	time = 0.
	heading = world.actor.rotation.y
	greeter = null
	if selected:
		point = selected.art.position
		var delta: Vector2 = selected.center - world.at
		heading = atan2(delta.x, delta.y)
	elif world.route.step == "roam" and _invite_neighbor(world):
		# Send a call into the clearing, stopping well before the animal.
		var to_friend: Vector3 = greeter.torso.global_position - world.actor.position
		heading = atan2(to_friend.x, to_friend.z)
		point = world.actor.position + to_friend * .48 + Vector3.UP
		world.care.say("Bir arkadaşın var!  ·  Düelloya çağır")
	else:
		var distance := distance_limit(world)
		point = world.actor.position + Vector3(sin(heading) * distance, 1.27, cos(heading) * distance)
		world.care.say(Gesture.move_name(world.actor) + "  ·  Hedefe yaklaş", 1.33)
	wave.clear()
	world.app.audio.strike(world.actor.kind)
	return true


func _invite_neighbor(world) -> bool:
	var distance := 16. * 16.
	for animal in world.ground.wildlife:
		if not animal.visible or animal.mode != world.route.habitat:
			continue
		var pos: Vector3 = animal.torso.global_position
		var d: float = pos.distance_squared_to(world.actor.torso.global_position)
		if d < distance and world.camera.is_position_in_frustum(pos):
			greeter = animal
			distance = d
	return greeter != null


func reset(world):
	time = -1.
	selected = null
	aimed = null
	greeter = null
	wave.clear()
	world.actor.gesture.attack(0.)


func tick(world, dt: float):
	reward = maxf(0., reward - dt)
	for t in targets:
		if t.broken > 0.:
			t.broken = maxf(0., t.broken - dt)
			if t.broken == 0.:
				t.art.show()
		if t.broken <= 0. and world.at.distance_squared_to(t.center) < 40. * 40.:
			t.art.rotation.y = world.route.yaw
	if aimed:
		if not world.walking or aimed.broken > 0.:
			aimed = null
		elif _ready_to_hit(world, aimed) and time < 0.:
			world.walking = false
			world.velocity = Vector2.ZERO
			strike(world, aimed)
	if time < 0.:
		return
	var calm: bool = world.app.profile.reduced_motion
	var a = world.actor
	var previous := time
	time += dt
	a.gesture.attack(time)
	if (selected or greeter) and time < .35:
		a.rotation.y = rotate_toward(a.rotation.y, heading, dt * 16.)
	wave.sample(a, point, inverse_lerp(.154, impact, time), calm)
	if previous < impact and time >= impact:
		if selected:
			_break(world, selected)
		elif greeter:
			world.journey.identify(world, greeter.kind, false)
			if not calm:
				greeter.celebrate()
			world.app.audio.note(3, -12)
	if time >= recovery:
		a.gesture.attack(0.)
		wave.clear()
		time = -1.
		selected = null
		greeter = null


func _break(world, t: Target):
	t.art.hide()
	t.broken = 36.
	hits += 1
	world.skill.event(world.care, "hit")
	reward = 0.
	world._burst(point, 13)
	if not world.app.profile.reduced_motion:
		for i in 8:
			var bit := Props.make(world, "shard", point, [Color("f4aa41"), Color("ffe192"), Color("42afa4")][i % 3])
			var v := Vector3(cos(2.4 * i) * 2.47, 1.88 + .574 * (i % 4), sin(2.4 * i) * 2.47)
			world.sparkles.append([bit, v, .925])
	if hits % 3 == 0:
		reward = 2.27
		world.skill.recharge = 0.
		world.care.say("Üç hedef!  ·  Yeteneğin hazır", 2.27)
		world.app.audio.note(6, -8)
	else:
		world.care.say("%s   ·   %d / 3" % [Gesture.move_name(world.actor), hits % 3])
	world.app.audio.effect("crunch")
