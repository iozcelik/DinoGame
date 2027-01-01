extends "res://tests/interaction.gd"

# Exercise the new controls with actual touch IDs, then drive the two small
# clocks by hand to cover both sides of every decision window.
const Book = preload("res://game/catalog.gd")
const Friend = preload("res://game/friend.gd")
const Duel = preload("res://game/duel.gd")
const Care = preload("res://game/care.gd")
var rounds := 0
var complete := 0


func _run():
	var dims := OS.get_environment("DINO_SIZE").split("x")
	root.size = Vector2i(int(dims[0]), int(dims[1])) if dims.size() == 2 else Vector2i(1280, 800)
	root.content_scale_size = Vector2i(1280, 720)
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND
	screen_size = root.get_visible_rect().size
	seed(460)
	game = Scene.instantiate()
	game.profile = Profile.new("")
	game.profile.sound = false
	root.add_child(game)
	await process_frame
	await process_frame
	_jaws()
	var roster := Book.MENU if OS.get_environment("DINO_ALL") == "1" else Book.ORDER
	for id in roster:
		if failed:
			return
		game.profile.set_difficulty(id % 3)
		game.profile.friend = id
		game.profile.reduced_motion = id in [2, 4] or (id >= 6 and id % 7 == 0)
		var zone: int = [3, 1, 2, 0, 4, 2][id] if id < 6 else id % 5
		if zone == 4:
			game.profile.gems.fill(true)
		game.visit(zone)
		await process_frame
		tap_button(game.screen.get_node("Düello"))
		for j in 5:
			await process_frame
		check(game.page == "duel", "island duel button %d" % id)
		var w = game.world
		var d = game.match_game
		d.set_process(false)
		await _duels(d)
		check(game.page == "play" and w.actor.visible and w.practice.visible, "field restored")
		check(w.camera.current and w.route.step == "roam", "camera returned to original player")
		w.set_process(false)
		await process_frame
		_layout(w)
		await _exercise(w, id)
		_talent(w, id)
		await _meals(w, id)
		_targets(w)
		await _invite(w)
		game.go("map")
		await process_frame
		await process_frame
		complete += 1
		print("PASS activities ", Book.FRIENDS[id].title)
	await _story()
	game.queue_free()
	await process_frame
	await process_frame
	if not failed:
		print("PASS actions %d species, %d rounds, %d checks " % [complete, rounds, assertions], root.size)
	quit(1 if failed else 0)


func _jaws():
	_vertex_colors()
	for id in Wilds.NAMES.size():
		var a := Friend.new(id)
		var b := Friend.new(id)
		var idle := a.jaw.rotation.x
		var eyes := a.eyes.position
		check(_faces_out(a.head.get_child(1).mesh), "palate and head winding %d" % id)
		check(_faces_out(a.jaw.get_child(0).mesh), "chin and tongue winding %d" % id)
		a.gesture.attack(.279)
		a._pose(0.)
		check(a.jaw.get_parent() == a.head and a.eyes.get_parent() == a.head, "jaw pivot separate from eyes")
		check(a.jaw.rotation.x > idle + .16 and idle > 0., "articulated snout %d" % id)
		check(a.eyes.position.is_equal_approx(eyes), "eyes stay on upper skull")
		check(a.jaw != b.jaw and is_equal_approx(b.jaw.rotation.x, idle), "independent cached skeletons")
		a.gesture.attack(.79)
		a._pose(0.)
		check(is_equal_approx(a.jaw.rotation.x, idle), "return to breathing pose")
		a.gesture.sleep = 1.
		a._pose(0.)
		check(a.jaw.rotation.x > 0. and a.jaw.rotation.x < idle, "small breathing gap during sleep %d" % id)
		a.free()
		b.free()


func _vertex_colors():
	# Exercise the same path as a mouth with paler teeth and a smoother lining.
	var model := preload("res://game/clay.gd").new()
	var tint := Color("93765140")
	model.triangle(Vector3.ZERO, Vector3.BACK, Vector3.RIGHT, tint)
	var attributes := model.mesh().surface_get_arrays(0)
	var rgba = attributes[Mesh.ARRAY_CUSTOM0]
	check(rgba is PackedFloat32Array and rgba.size() == 12, "all four color channels for every vertex")
	if rgba is PackedFloat32Array and rgba.size() == 12:
		for k in range(0, rgba.size(), 4):
			var actual := Color(rgba[k], rgba[k + 1], rgba[k + 2], rgba[k + 3])
			check(actual.is_equal_approx(tint), "independent blue and relief channels")


func _faces_out(mesh: ArrayMesh) -> bool:
	# Godot uses clockwise winding. A mirrored face with the original
	# winding has its lighting reversed by the double-sided shader.
	var data := mesh.surface_get_arrays(0)
	var points: PackedVector3Array = data[Mesh.ARRAY_VERTEX]
	var normals: PackedVector3Array = data[Mesh.ARRAY_NORMAL]
	var indices: PackedInt32Array = data[Mesh.ARRAY_INDEX]
	for i in range(0, indices.size(), 3):
		var a := indices[i]
		var b := indices[i + 1]
		var c := indices[i + 2]
		var cross := (points[b] - points[a]).cross(points[c] - points[a])
		var normal := normals[a] + normals[b] + normals[c]
		if cross.normalized().dot(normal.normalized()) > .05:
			return false
	return not indices.is_empty()


func _field_time(w, steps: int):
	for i in steps:
		w._process(.05)
		w.actor._process(.05)
	game.screen._process(.05)


func _finger(point: Vector2):
	finger(6, point, true)
	finger(6, point, false)


func _layout(w):
	var hud = game.screen
	var field = hud.field
	var areas := []
	for card in field.care_buttons:
		areas.append(card.get_global_rect())
	for item in [hud.skill_button, hud.star, hud.action_button, field.attack_pad]:
		areas.append(item.get_global_rect())
	if field.run_pad:
		areas.append(field.run_pad.get_global_rect())
	areas.append(Rect2(hud.stick_center - Vector2.ONE * 103., Vector2.ONE * 206.))
	for i in areas.size():
		check(Rect2(Vector2.ZERO, screen_size).encloses(areas[i]), "inside tablet %s" % [areas[i]])
		for j in i:
			check(not areas[j].intersects(areas[i]), "separate controls %d %d" % [j, i])
	check(is_instance_valid(field.run_pad) == (w.route.habitat == Book.Habitat.LAND), "only land animals run")


func _exercise(w, id: int):
	var hud = game.screen
	var field = hud.field
	var land: bool = w.route.habitat == Book.Habitat.LAND
	var original: Vector2 = w.at
	finger(1, hud.stick_center + Vector2(0, -66), true)
	if land:
		_finger(field.run_center)
		check(w.running and w.axis.y < -.9, "running keeps original touch")
	else:
		w.toggle_run()
		check(not w.running, "no sprint underwater or in the air")
	finger(2, hud.jump_center, true)
	_field_time(w, 7)
	check(w.rising and w.axis.y < -.9, "second finger controls lift")
	if land:
		check(w.lift > .81 and w.actor.position.y > w.ground.rise(w.at) + .29, "jump or step")
	elif w.route.habitat == Book.Habitat.SEA:
		check(w.lift < -.72, "dive")
	else:
		check(w.lift > .91, "ascent")
	finger(2, hud.jump_center, false, true)
	_field_time(w, 8)
	if land:
		check(w.velocity.length() > Book.TRAVEL_SPEED[id] * 1.04, "real speed increase")
		_finger(field.run_center)
		check(not w.running, "return to walk")
	finger(1, hud.stick_center, false)
	_field_time(w, 19)
	check(not w.rising and is_zero_approx(w.lift), "back on level ground")
	check(original.distance_to(w.at) > 1., "moved")
	w.travel_to(-1)
	await process_frame


func _talent(w, id: int):
	var info: Dictionary = Book.FRIENDS[id]
	var hud = game.screen
	w.cooldown = 3.
	var before: Vector3 = w.care.meters
	w.care.meters = Vector3(.21, .24, .27)
	var normal: float = w.practice.distance_limit(w)
	_finger(hud.skill_center)
	check(w.skill.remaining > 0. and hud.skill_label.text == info.skill, "tap real skill %d" % id)
	check(game.audio.played == "skill%d" % id, "species skill clip %d" % id)
	check(is_equal_approx(w.practice.distance_limit(w) - normal, info.effects.get("aim", .0)), "reach %d" % id)
	if info.effects.has("restore"):
		var meter: int = w.skill.METER[info.effects.restore]
		check(is_equal_approx(w.care.meters[meter], 1.), "instant refill %d" % id)
	if info.effects.has("hint"):
		check(w.cooldown == 0., "fresh hint")
	if info.effects.get("scout") == "family":
		check(w.tracked >= Atlas.SIGHTS, "directed to family")
	elif info.effects.get("scout") == "place":
		check(w.tracked >= 0 and w.tracked < Atlas.SIGHTS, "directed to landmark")
	_field_time(w, 8)
	check(w.actor.exertion > .8 and w.talent_cue.visible != game.profile.reduced_motion, "skill cue %d" % id)
	var left: float = w.skill.remaining
	_finger(hud.skill_center)
	check(w.skill.remaining == left, "cooldown prevents second tap")
	w.skill.tick(40.)
	w.cooldown = .0
	_field_time(w, 5)
	check(not w.talent_cue.visible and is_equal_approx(normal, w.practice.distance_limit(w)), "bonus ends")
	w.care.meters = before
	w.travel_to(-1)


func _meals(w, id: int):
	var initial: Vector2 = w.at
	var c = w.care
	for option in [Care.FOOD, Care.WATER, Care.SLEEP]:
		var hud = game.screen
		_finger(hud.field.care_buttons[option].get_global_rect().get_center())
		check(c.state == option, "action %d" % option)
		if option == Care.SLEEP:
			check(game.page == "nap" and not w.practice.visible, "quiet view")
			check(is_instance_valid(c.item) == (w.route.habitat == Book.Habitat.AIR), "perch only for winged animal")
		else:
			check(c.item.get_parent() == w.actor.head, "food and drink at jaw")
			var key: String = Care.FOOD_MODEL[id] if option == 0 else "drink"
			check(
				c.item.mesh == w.Props.get_mesh(key, Color("77abaf") if key == "fish" else Color.WHITE), "species diet"
			)
		_field_time(w, 14)
		if option == Care.FOOD:
			check(w.actor.gesture.chew > .5 and w.actor.jaw.rotation.x > 0., "chewing")
		elif option == Care.WATER:
			check(w.actor.gesture.sip > .5, "drinking")
		else:
			check(w.actor.gesture.sleep == 1. and w.actor.eyes.scale.y < .04, "eyes closed")
			game.pause()
			var t: float = c.time
			await process_frame
			await process_frame
			check(c.time == t, "pause freezes nap")
			game.resume()
			await process_frame
			check(game.page == "nap", "resume nap")
		if option == Care.SLEEP:
			_field_time(w, 32)
		else:
			var tip: float = Care.SNOUT[id].x if id < Care.SNOUT.size() else w.actor.snout.x
			check(c.item.visible and c.item.position.z > tip, "offer the meal in front of the snout")
			_field_time(w, 10)
			if game.profile.reduced_motion:
				check(c.item.position.z > tip, "reduced motion keeps the offer in front")
			else:
				check(c.item.position.z < tip, "food or water reaches the gap between jaws")
			_field_time(w, 14)
		check(is_equal_approx(c.meters[option], 1.), "meter restored %d" % option)
		if option == Care.SLEEP:
			check(c.rested and c.sleeping(), "nap lasts until the player wakes up")
			tap_button(game.screen.get_node("Wake"))
			await process_frame
			check(game.page == "play" and w.practice.visible, "wake")
		check(w.at.is_equal_approx(initial) and c.state == Care.NONE and c.item == null, "finish care in place")
	check(c.refreshed(), "full care earns faster recovery")
	w.skill.remaining = 0.
	w.skill.recharge = 5.
	_field_time(w, 10)
	check(w.skill.recharge < 4.34, "extra recovery")


func _targets(w):
	var p = w.practice
	var hud = game.screen
	_finger(hud.field.attack_center)
	check(p.selected and p.time >= 0., "first target in range")
	_finger(hud.field.attack_center)
	_field_time(w, 6)
	check(p.hits == 0 and w.actor.gesture.strike > .5, "windup before a single impact")
	check(p.wave.visible != game.profile.reduced_motion, "reduced motion hides rings")
	check(p.wave.pose == w.skill.info.pose and p.wave.arc == w.skill.info.arc, "matching trajectory")
	_field_time(w, 12)
	check(p.hits == 1 and not p.targets[0].art.visible, "one target only")
	for id in [1, 2]:
		var t = p.targets[id]
		var screen: Vector2 = w.camera.unproject_position(t.art.position)
		if id == 1:
			_finger(screen)
		else:
			tap_button(hud.field.get_node("NextTarget"))
		for i in 170:
			if w.blocked:
				w.action(true)
				w.action(false)
			_field_time(w, 1)
			if p.hits == id + 1:
				break
		check(p.hits == id + 1, "tap to approach and break target %d, %d, %s" % [id, w.actor.kind, screen])
		_field_time(w, 10)
	check(p.reward > 0. and w.skill.recharge == 0., "three pieces restore talent")
	check(p.targets[0].broken > 0., "spent target absent")
	p.targets[0].broken = .02
	_field_time(w, 1)
	check(p.targets[0].art.visible, "practice can be repeated")


func _match_time(d, ticks: int):
	for i in ticks:
		d._process(.05)
		for a in d.actors:
			a._process(.05)
	game.screen._process(.02)


func _duels(d):
	var original: Vector2 = d.world.at
	check(d.phase == Duel.Phase.READY and not d.world.actor.visible and d.view.current, "line-up")
	check(d.actors[0] != d.world.actor, "separate contest models")
	var lobby = game.screen.lobby
	if d.rivals.size() > 1:
		var id: int = d.actors[1].kind
		tap_button(lobby.get_node("Change"))
		await process_frame
		check(id != d.actors[1].kind, "change opponent")
	tap_button(lobby.get_node("Begin"))
	check(d.phase == Duel.Phase.PREPARE, "start match")
	for turn in 3:
		for i in 50:
			if d.phase == Duel.Phase.SIGNAL:
				break
			_match_time(d, 1)
		check(d.phase == Duel.Phase.SIGNAL and d.duration == Duel.WINDOW[d.world.route.level], "level interval")
		if turn == 1:
			game.pause()
			var t: float = d.timer
			await process_frame
			await process_frame
			check(d.timer == t and d.score == [1, 0], "pause does not award a point")
			game.resume()
			await process_frame
		tap_button(game.screen.attack if d.cue == Duel.ATTACK else game.screen.defend)
		d.answer(1 - d.cue)
		_match_time(d, 9)
		check(d.phase == Duel.Phase.EXCHANGE and d.success, "first press counted")
		check(d.shield.visible == (d.cue == Duel.GUARD), "shield")
		_match_time(d, 24)
		check(d.score[0] == turn + 1 and d.score[1] == 0, "one star")
		rounds += 1
	check(d.phase == Duel.Phase.FINISHED, "first to three")
	await process_frame
	tap_button(game.screen.result.get_node("Replay"))
	for turn in 3:
		for i in 200:
			if d.phase == Duel.Phase.SIGNAL and turn == 0:
				d.answer(1 - d.cue)
			_match_time(d, 1)
			if d.score[1] == turn + 1 and d.phase in [Duel.Phase.PREPARE, Duel.Phase.FINISHED]:
				break
		check(d.score == [0, turn + 1], "time-out or other response")
		rounds += 1
	check(d.phase == Duel.Phase.FINISHED and d.world.at == original, "rematch independent of travel")
	tap_button(game.screen.result.get_node("Return"))
	await process_frame


func _invite(w):
	var here: Vector2 = w.at
	var guest
	for animal in w.ground.wildlife:
		if animal.mode == w.route.habitat:
			guest = animal
			break
	for t in w.practice.targets:
		t.broken = 18.
		t.art.hide()
	w.recenter()
	guest.position = w.actor.position + Vector3(0., 0., -5.1)
	guest.show()
	_finger(game.screen.field.attack_center)
	var invited = w.practice.greeter
	check(is_instance_valid(invited) and not w.practice.selected, "a nearby animal hears a call")
	var rival: int = invited.kind
	_field_time(w, 14)
	check(w.journey.sighting == rival and w.practice.hits == 3, "an invitation earns no target points")
	game.screen._process(.02)
	await process_frame
	check(game.screen.field.invite.visible, "challenge from animal card")
	tap_button(game.screen.field.invite)
	await process_frame
	check(game.page == "duel" and game.match_game.actors[1].kind == rival, "invited species")
	game.leave_duel()
	await process_frame
	check(w.at == here and game.page == "play", "return to field")


func _story():
	game.profile.set_difficulty(1)
	game.profile.friend = Book.Friend.BONCUK
	game.start(0)
	var w = game.world
	var checkpoint: Dictionary = game.profile.checkpoints.duplicate(true)
	var original: Vector2 = w.at
	var step: String = w.route.step
	game.challenge(Wilds.STEGO)
	await process_frame
	tap_button(game.screen.lobby.get_node("Begin"))
	await process_frame
	game.leave_duel()
	await process_frame
	check(w.at == original and w.route.step == step and checkpoint == game.profile.checkpoints, "story unmodified")
	game.go("map")
	await process_frame
