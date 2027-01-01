extends "res://tests/interaction.gd"

# Fingerprint outcomes, deliberately excluding names, colours, duration,
# species IDs and nominal walking speed. Two identical moves must fail.
const Book = preload("res://game/catalog.gd")
const Care = preload("res://game/care.gd")
const Instinct = preload("res://game/instinct.gd")
const Studio = preload("res://game/specimen.gd")
const Trail = preload("res://game/strike_trail.gd")
const Gesture = preload("res://game/gesture.gd")
var powers := {}
var strikes := {}


func _probe(id: int) -> Array:
	var instinct := Instinct.new(id)
	var care := Care.new()
	var w := {"care": care, "cooldown": 4.}
	var label: String = instinct.info.title
	care.meters = Vector3(.1, .1, .1)
	check(not instinct.can_push() and not instinct.reaches_high(), "rest " + label)
	check(instinct.trigger() and not instinct.trigger(), "cooldown " + label)
	instinct.begin(w)
	instinct.tick(.48)
	var result := [
		instinct.speed(),
		instinct.acceleration(),
		instinct.acceleration(true),
		instinct.can_push(),
		instinct.amount("push"),
		instinct.reaches_high(),
		instinct.range_bonus(),
		instinct.range_bonus(true),
		instinct.lift_target(1., false),
		instinct.drift(1., Vector2.ZERO),
		instinct.reveals(),
		instinct.has("rings"),
		instinct.has("climb"),
		instinct.amount("leap", 1.),
		instinct.amount("gravity", 1.),
		instinct.amount("aim"),
		instinct.amount("trust", 1.),
		instinct.amount("visit"),
		instinct.amount("wild"),
		instinct.amount("burst"),
		care.meters,
		w.cooldown,
	]
	instinct.walked(care, 5., false)
	result.append(care.meters)
	instinct.walked(care, 5., true)
	result.append(care.meters)
	var reach := instinct.range_bonus()
	for event in ["collect", "hit", "log"]:
		instinct.event(care, event)
		result.append_array([care.meters, instinct.speed(), instinct.extended, instinct.range_bonus()])
	for j in 10:
		instinct.event(care, "collect")
		instinct.event(care, "log")
		instinct.event(care, "hit")
	if id == Book.S.THERIZINOSAURUS:
		check(instinct.gathered == 3 and instinct.range_bonus() > reach + 2., "stack three claw pickups")
	check(instinct.extended <= Instinct.EXTRA_TIME and instinct.strength() <= 1., "bounded " + label)
	instinct.tick(60.)
	check(instinct.speed() == 1. and not instinct.reveals() and instinct.range_bonus(true) == 0., "reset " + label)
	check(not instinct.can_push() and not instinct.reaches_high() and instinct.trigger(), "ready " + label)
	check(is_equal_approx(instinct.range_bonus(), reach), "new skill starts fresh " + label)
	return result


func _preview(id: int) -> Array:
	var scene := Studio.new()
	scene.size = Vector2i(564, 293)
	root.add_child(scene)
	scene.display(id)
	var a = scene.animal
	var original := scene.camera.transform
	scene.turn(.587)
	var yaw := scene.angle
	scene.demonstrate(false, false)
	scene.demo.sample(scene, .7)
	check(scene.demo.active and scene.demo.cue.visible and a.exertion > 0., "skill preview %d" % id)
	scene.demonstrate(true, false)
	check(not scene.demo.cue.visible and scene.demo.target.visible, "interrupt talent %d" % id)
	var hit := Trail.impact(id)
	var wave: Trail = scene.demo.trail
	var bones := []
	var start := .25 + .275 / .34
	scene.demo.sample(scene, start)
	check(wave.visible and wave.parts.size() > 0, "attack preview %d" % id)
	check(wave.starts.size() == wave.parts.size(), "launch points %d" % id)
	if id in [Book.S.OVIRAPTOR, Book.S.APATOSAURUS]:
		check(wave.parts.size() == 2, "both bouncing rings %d" % id)
	if id == Book.S.MICRORAPTOR:
		check(a.hindwings.size() == 2 and wave.starts.size() == 4, "four feather anchors")
		for i in 2:
			var hip = a.hindwings[i]
			check(absf(hip.rotation.y) > .16, "spread hind wing")
			check(wave.starts[i + 2].is_equal_approx(hip.to_global(hip.get_aabb().get_center())), "hind feather")
	if id == Book.S.IGUANODON:
		for leg in a.legs:
			var delta: Vector3 = a.gesture.step(a, leg)
			if leg.fore and leg.side < 0.:
				check(delta.y > .38 and delta.z > .27, "raise one hand")
				check(wave.starts[0].is_equal_approx(leg.paw.to_global(Vector3(.25, .36, .24))), "thumb")
			else:
				check(delta.is_zero_approx(), "three feet planted")
	check(a.gesture.strike > .88 and a.jaw.rotation.x > .16, "articulated jaws %d" % id)
	check(Gesture.move_name(a) == Book.FRIENDS[id].attack, "same label in the field")
	for joint in [a.head, a.torso]:
		check(joint.transform.is_finite(), "joint transform %d" % id)
		bones.append(joint.rotation.snapped(Vector3.ONE * .01))
	for p in wave.starts:
		check(p.is_finite() and p.distance_to(a.torso.global_position) < 12., "anatomical anchor %d" % id)
	for phase in [.24, .54, .79]:
		wave.sample(a, scene.demo.target.position, phase, false)
		for piece in wave.parts:
			if piece.visible:
				check(piece.global_transform.is_finite(), "effect %d" % id)
				bones.append(piece.position.snapped(Vector3.ONE * .01))
	scene.demo.sample(scene, hit / .34)
	check(not scene.demo.target.visible and scene.demo.star.visible and not wave.visible, "star %d" % id)
	scene.demo.sample(scene, 3.)
	check(not scene.demo.active and not scene.demo.star.visible and is_equal_approx(yaw, scene.angle), "reset %d" % id)
	scene.turn(-.587)
	check(original.is_equal_approx(scene.camera.transform), "camera returns %d" % id)
	scene.demonstrate(true, true)
	scene.demo.sample(scene, 5.)
	check(not wave.visible and not a.is_processing() and a.gesture.strike > .8, "calm %d" % id)
	scene.cancel_demo()
	check(is_zero_approx(a.gesture.strike) and not a.is_processing(), "quiet exit %d" % id)
	scene.free()
	return bones


func _voice_priority():
	var sound = game.audio
	game.profile.sound = true
	game.profile.narration = true
	sound.say("duel", .4)
	check(not sound.suggest("move") and sound.pending == "duel", "finish instructions before prompts")
	sound.stop_voice()
	check(sound.suggest("move") and sound.pending == "move", "prompt during a gap")
	sound.stop_voice()
	check(not sound.suggest("move") and sound.pending == "", "no immediate repeated directions")
	sound.breathe = .21
	check(not sound.suggest("scan"), "pause between lines")
	game.profile.narration = false
	sound.read_aloud("hamle3")
	sound.suggest("move")
	check(sound.pending == "hamle3", "manual reading has priority")
	sound.stop_voice()
	game.profile.sound = false


func _run():
	game = Scene.instantiate()
	game.profile = Profile.new("")
	game.profile.sound = false
	root.add_child(game)
	await process_frame
	_voice_priority()
	var labels := {}
	var combos := {}
	var recipes := {}
	for id in Book.COUNT:
		var info: Dictionary = Book.FRIENDS[id]
		var combo := Vector2i(info.pose, info.arc)
		check(not combos.has(combo), "duplicate motion and trajectory " + info.title)
		combos[combo] = id
		for key in ["skill", "attack", "use", "how"]:
			check(info[key].length() > 2 and not labels.has(info[key]), "duplicate " + key + " for " + info.title)
			labels[info[key]] = true
		# Same combination with larger numbers is not a new mechanic.
		var recipe := {}
		for key in info.effects:
			var value = info.effects[key]
			recipe[key] = value if value is String else true
		var pattern := JSON.stringify(recipe)
		check(not recipes.has(pattern), "duplicate skill recipe %d and %d" % [recipes.get(pattern, -1), id])
		recipes[pattern] = id
		var power := str(_probe(id))
		check(not powers.has(power), "same playable skill %d and %d" % [powers.get(power, -1), id])
		powers[power] = id
		var signature := str(_preview(id))
		check(not strikes.has(signature), "same visible attack %d and %d" % [strikes.get(signature, -1), id])
		strikes[signature] = id
		if failed:
			return
		if id % 6 == 5:
			await process_frame
	game.queue_free()
	await process_frame
	if not failed:
		print("PASS signatures %d powers, %d strikes, %d checks" % [powers.size(), strikes.size(), assertions])
	quit(1 if failed else 0)
