extends Node3D

# A side trip never modifies the island's story Route. Only one may use
# the compass at once. Race times advance in play, never in a menu.
const Book = preload("res://game/catalog.gd")
const Atlas = preload("res://game/atlas.gd")
const Props = preload("res://game/props.gd")
const GATES := [
	Vector2(-3., 17.),
	Vector2(-22., 17.),
	Vector2(-39., -5.),
	Vector2(-21., -23.),
	Vector2(5., -37.),
	Vector2(32., -22.),
	Vector2(39., 9.),
	Vector2(29., 32.),
	Vector2(0., 39.)
]
const MATERIALS := [
	["İnce dallar", "Taze yaprak", "Yumuşak ot"],
	["Yaprak", "Kuru dal", "Tüy"],
	["İlk kabuk", "İkinci kabuk", "Son kabuk"]
]
const TITLES := {"course": "Parkur", "night": "Gece izi", "nest": "Yuva", "record": "İz bırak", "return": "Geri dön"}
const TEMPO := [1.23, 1., .87]
const MAX_MARKS := 56
var w
var book
var mode := ""
var path: Array[Vector2] = []
var index := 0
var time := 0.
var started := false
var elapsed := 0.
var length := 0.
var beacon
var marks := []
var saved_time := 0
var best := false
var finish_notice := 0.
var last_tip := ""
var previous_time := 0


func setup(world):
	w = world
	book = w.app.profile.collection


func active() -> bool:
	return not mode.is_empty()


func going() -> bool:
	return active() and mode != "record"


func key() -> int:
	# Original records occupy 0..89. Add a separate level-major block for
	# each new species, so future additions never move an existing record.
	var id: int = w.actor.kind
	if id < 6:
		return (w.route.level * 6 + id) * 5 + w.route.zone
	return 90 + (id - 6) * 15 + w.route.level * 5 + w.route.zone


static func watch(seconds: float) -> String:
	var hundredths := roundi(seconds * 100.)
	return "%d:%02d.%02d" % [hundredths / 6000, (hundredths / 100) % 60, hundredths % 100]


func record_text() -> String:
	if not book.records.has(key()):
		return "İlk turun"
	return watch(book.records[key()] * .001)


func start(choice: String):
	if choice not in ["course", "night", "nest", "record"]:
		return
	if choice == "nest" and book.supplies[w.actor.kind] == 3:
		return
	stop()
	w.stop_moving()
	w.practice.reset(w)
	w.care.finish(w)
	w.cancel_track()
	if choice == "course":
		w.travel_to(-1)
		w.running = false
		w.skill.remaining = 0.
		w.skill.recharge = 0.
		w.power = 0.
		w.cooldown = 0.
		w.actor.skill_time = 0.
	mode = choice
	w.care.notice = 0.
	w.journey.notice = 0.
	w.site_time = 0.
	w.practice.hide()
	index = 0
	time = 0.
	elapsed = 0.
	length = 0.
	finish_notice = 0.
	started = false
	last_tip = ""
	match choice:
		"record":
			path.append(w.at)
			_mark(w.at, 0.)
			w.app.audio.say("kit_train")
			w.care.say("Biraz ilerle, sonra izini takip et", 3.)
			return
		"course":
			for i in [5, 7, 9][w.route.level]:
				var angle: float = [0., -.48, .637, 1.197, -1.144][w.route.zone]
				var p: Vector2 = Atlas.SPAWN + (GATES[i] - Atlas.SPAWN).rotated(angle)
				path.append(_clear(p))
			w.app.audio.say("kit_course")
		"night":
			previous_time = w.kit.sky.day_choice
			w.kit.sky.set_time(3)
			_nearby(4 + w.route.level, 17.)
			w.app.audio.say("kit_night")
		"nest":
			_nearby(3, 12.)
			index = book.supplies[w.actor.kind]
			w.app.audio.say("kit_shore" if w.ground.submerged else "kit_nest")
	_next()


func _clear(point: Vector2) -> Vector2:
	for i in 40:
		var p: Vector2 = w.ground.trails.safe(Atlas.limit(point + Vector2.from_angle(i * 2.399) * sqrt(float(i))), .74)
		if w.route.habitat != Book.Habitat.LAND or w.ground.obstruction(p).is_zero_approx():
			return p
	return w.ground.trails.safe(Atlas.limit(point))


func _nearby(count: int, distance: float):
	var base: Vector2 = w.at
	var angle: float = -w.route.yaw - PI * .5
	if (base / Atlas.BOUNDS).length() > .59:
		angle = (-base).angle()
	for i in count:
		var d := distance * (1. + .16 * sin(i * 1.41))
		var p := _clear(base + Vector2.from_angle(angle + .71 * sin(i * 2.02)) * d)
		if p.distance_to(base) < 5.:
			p = _clear(base + base.direction_to(Vector2.ZERO) * d)
		path.append(p)
		base = p


func _mark(p: Vector2, angle: float):
	var habitat: int = w.route.habitat
	var kind: String = ["print" if w.actor.style == Book.Friend.BONCUK else "pad", "feather", "bubble"][habitat]
	var tint: Color = [Color("e2b777"), Color("ebfaf7"), Color("80fbff")][habitat]
	var pos: Vector3 = w._v3(p, w._base_height() + [.092, 1.21, .81][habitat])
	var m := Props.make(self, kind, pos, tint, [1.66, 1.47, 1.56][habitat])
	if habitat == Book.Habitat.LAND:
		m.basis = Basis(Quaternion(Vector3.UP, w.ground.slope_at(p))) * Basis(Vector3.UP, angle) * 1.66
	else:
		m.rotation.y = w.route.yaw
	marks.append(m)


func turn_back():
	if mode != "record":
		return
	if path.size() < 2:
		w.care.say("Biraz daha ilerle")
		return
	mode = "return"
	index = 0
	w.stop_moving()
	path.reverse()
	marks.reverse()
	w.app.audio.say("kit_return")
	_next()


func _record():
	var p: Vector2 = path.back()
	var delta: Vector2 = w.at - p
	if delta.length() < 4.4:
		return
	length += delta.length()
	path.append(w.at)
	_mark(w.at, atan2(-delta.x, -delta.y))
	if path.size() >= MAX_MARKS:
		turn_back()


func stop():
	if active():
		w.cancel_track()
		w.journey.looking = false
		w.stop_moving()
	if mode == "night" and w.kit.sky.day_choice == 3:
		w.kit.sky.set_time(previous_time)
	mode = ""
	for child in get_children():
		child.hide()
		child.queue_free()
	path.clear()
	marks.clear()
	beacon = null
	w.practice.show()


func _next():
	if beacon:
		beacon.hide()
		beacon.queue_free()
	beacon = Node3D.new()
	add_child(beacon)
	var target: Vector2 = path[index]
	w.tracking_point = target
	w.tracked = -2
	w.journey.aim(target)
	beacon.position = w._v3(target, _height())
	match mode:
		"course":
			var tint := Color("ffc057") if high() else Color("80eaca")
			var size: float = TEMPO[w.route.level]
			Props.make(beacon, "hoop", Vector3.ZERO, tint, size * 1.33)
			for side in [-1., 1.]:
				Props.make(beacon, "star", Vector3(1.75 * side * size, 0, 0), Color("fff5d4"), .67)
			Props.make(beacon, "star", Vector3(0, 1.74 * size, 0), tint, .93)
		"night":
			if w.ground.submerged:
				Props.make(beacon, "jelly", Vector3.ZERO, Color("58ffee"), 1.73)
			else:
				Props.make(beacon, "moth", Vector3.ZERO, Color("fffab2"), 1.442)
			for i in 10:
				Props.make(
					beacon, "light", Vector3.ZERO, Color("83fde9") if w.ground.submerged else Color("ffec83"), 1.31
				)
			var glow := MeshInstance3D.new()
			var aura := ShaderMaterial.new()
			aura.shader = preload("res://game/halo.gdshader")
			aura.set_shader_parameter("underwater", w.ground.submerged)
			glow.mesh = QuadMesh.new()
			glow.material_override = aura
			glow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			glow.position.z = .64
			glow.scale = Vector3.ONE * 5.4
			beacon.add_child(glow)
		"nest":
			var parts: Array = [
				["log", "leaf_marker", "fronds"], ["leaf_marker", "log", "feather"], ["shell", "shell", "shell"]
			][w.route.habitat]
			var kind: String = parts[index]
			var tint: Color = (
				{
					"log": Color("c5925d"),
					"leaf_marker": Color("99ce52"),
					"fronds": Color("8ec85b"),
					"feather": Color("f1ad55")
				}
				. get(kind, Color("ffd9b2"))
			)
			var item := Props.make(beacon, kind, Vector3.ZERO, tint, 1.77)
			if kind == "log":
				item.scale = Vector3(.74, .87, .87)
				item.rotation.z = .41
		"return":
			Props.make(beacon, "ring", Vector3.ZERO, Color("88f7c9"), .88)
	w._update_guide()
	last_tip = ""


func _height() -> float:
	var base: float = w._base_height()
	if mode == "return":
		return base + .29
	if mode == "nest":
		return base + 1.223
	var delta: float = [1.17, 2.55, -1.237][w.route.habitat] if high() else .0
	return base + 1.612 + delta


func high() -> bool:
	return mode == "course" and not w.route.guided and (index % 2 == 1 or (w.route.expert and index == 6))


func needs_lift() -> bool:
	if not high():
		return false
	return absf(w.lift) < [.47, 1.72, .868][w.route.habitat]


func travel():
	if not going():
		return
	w.journey.aim(path[index])
	w.walk_to(path[index])


func tap(screen: Vector2) -> bool:
	if not going() or w.camera.is_position_behind(beacon.position):
		return false
	if w.camera.unproject_position(beacon.position).distance_to(screen) > 93.:
		return false
	travel()
	return true


func button_text() -> String:
	match mode:
		"record":
			return "Geri dön   ·   %d m" % roundi(length)
		"course":
			return "%d/%d   ·   %s" % [index, path.size(), watch(time)]
		"nest":
			return "%s   ·   %d/3" % [MATERIALS[w.route.habitat][index], index]
	return "%s   ·   %d/%d" % [TITLES.get(mode, ""), index, path.size()]


func cue() -> String:
	if finish_notice > 0.:
		return ("Yeni rekor!   " if best else "Parkur bitti!   ") + watch(saved_time * .001)
	if mode == "record":
		return "İzlerin hazır   ·   Geri dön" if path.size() > 1 else "İlk iz için ilerle"
	if not going():
		return ""
	if mode == "course" and not started:
		return "Hareket edince süre başlar"
	if needs_lift() and w.at.distance_to(path[index]) < 10.:
		return ["Zıpla ya da aş!", "Yüksel tuşuna basılı tut", "Dal tuşuna basılı tut"][w.route.habitat]
	return "Sıradaki durak için üstteki düğmeye dokun" if w.idle > 3.8 else ""


func tick(dt: float):
	finish_notice = maxf(0., finish_notice - dt)
	if not active():
		return
	elapsed += dt
	if mode == "record":
		_record()
		return
	if mode == "course" and (started or w.velocity.length_squared() > .03):
		started = true
		time += dt
	if w.care.state != w.care.NONE:
		return
	var t := 0. if w.ground.calm else elapsed
	beacon.rotation.y = w.route.yaw
	if mode == "night":
		for j in 10:
			var angle := j * 2.4 + t * .771
			beacon.get_child(j + 1).position = Vector3(1.52 * cos(angle), sin(t * 2. + j) * .883, 1.52 * sin(angle))
	if mode in ["night", "nest"]:
		beacon.position.y = w._v3(path[index], _height()).y + .277 * sin(t * 2.37)
	var d: float = w.at.distance_to(path[index])
	if needs_lift() and d < 9. and last_tip.is_empty():
		last_tip = ["stepup", "soar", "dive"][w.route.habitat]
		w.app.audio.say(last_tip)
	var radius: float = 2.19 * TEMPO[w.route.level] if mode == "course" else (2.36 if mode == "return" else 3.07)
	if d > radius or needs_lift():
		return
	w._burst(beacon.position, 11)
	w.app.audio.note(2 + index % 5)
	if mode == "nest":
		book.supplies[w.actor.kind] = index + 1
		w.app.profile.save()
	elif mode == "return":
		marks[index].hide()
	index += 1
	if index >= path.size():
		_finish()
	else:
		_next()


func _finish():
	var done := mode
	if mode == "course":
		saved_time = clampi(roundi(time * 1000.), 1, 86400000)
		best = saved_time < int(book.records.get(key(), 86400001))
		if best:
			book.records[key()] = saved_time
		finish_notice = 6.
	elif mode == "night":
		book.nights |= 1 << w.route.zone
	elif mode == "return":
		book.longest = maxi(book.longest, roundi(length))
	stop()
	w.app.profile.save()
	if done == "nest":
		w.app.go("nursery")
		w.app.audio.say("kit_egg")
	elif done == "course":
		w.app.audio.say("kit_racewon")
	else:
		w.care.say("Başladığın yere döndün!" if done == "return" else "Gece izini tamamladın!", 3.2)
		w.app.audio.say("kit_finish")
