extends RefCounted

# Only the starting region, difficulty and next step need to be saved.
# A route is derived from those fields and the completed journey count.
const Map = preload("res://game/horizon/geography.gd")
const Book = preload("res://game/catalog.gd")
const Friend = preload("res://game/friend.gd")
const Life = preload("res://game/horizon/life.gd")
const Habitat = Book.Habitat
enum { RIVER, CALF, AMBER, ECHO }
const TITLES := ["Kaybolan Nehir", "Yuvanın Sesi", "Kehribar Yolu", "Yankı Vadisi"]
const ICONS := ["drop", "family", "target", "call"]
const BRIEFS := [
	"Şelalenin sesi kesildi. Eski izleri takip et ve suyun yolunu aç.",
	"Yavruyla tanış. Birlikte yeni yerlerden geçin ve ailesine seslenin.",
	"Duraklarda kehribar hedefleri bul. Her birini kendi hareketinle kır.",
	"Seslerin peşine düş. Doğru yerde durup dinle ve sürüye karşılık ver."
]
const INTRO := ["quest_river", "quest_calf", "quest_amber", "quest_echo"]
const TASKS := [
	["wait", "sing", "skill", "wait", "sing", "restore"],
	["sing", "skill", "lift", "wait", "skill", "sing"],
	["hit", "lift", "hit", "skill", "hit", "hit"],
	["sing", "wait", "sing", "lift", "wait", "sing"]
]
const ACTIONS := {
	"wait": "İzi incele", "skill": "Gücünü kullan", "sing": "Sürüye seslen",
	"hit": "Hedefi kır", "lift": "Geçidi aş", "restore": "Suyun yolunu aç"
}
const COMMANDS := {
	"wait": "İzi incelemek için burada biraz dur",
	"skill": "Özel yeteneğini kullan",
	"sing": "Yıldıza dokun ve sürüye seslen",
	"hit": "Kehribarı kırmak için Saldır’a dokun"
}
const VOICE := {
	"wait": "quest_wait", "skill": "quest_skill", "sing": "quest_sing", "hit": "quest_amberhit"
}
var w
var life: Life
var path: Array[Vector2i] = []
var story := RIVER
var guiding := false
var paused := .0
var announced := false
var observed := 0.
var target
var little
var pending_sing := false
var pending_hit := false
var family := preload("res://game/horizon/reunion.gd").new()


func _init(world):
	w = world
	life = w.life
	pick_story()
	if not life.spring.is_empty():
		w.land.set_spring(life.spring.id, true)
	if has_route():
		build()
		if active():
			guide(false)
			_companion()


func pick_story():
	story = RIVER if life.tours == 0 else 1 + (life.tours - 1) % 3


func title() -> String:
	if w.land.submerged and story == RIVER:
		return "Kaybolan Akıntı"
	return TITLES[story]


func summary() -> String:
	if w.land.submerged and story == RIVER:
		return "Mercanların arasında su durgun. Akıntıyı geri getir, balıklar geri dönsün."
	return BRIEFS[story]


func sound() -> String:
	return "quest_current" if story == RIVER and w.land.submerged else INTRO[story]


func has_route() -> bool:
	return not life.quest.is_empty()


func active() -> bool:
	return has_route() and life.quest.active


func current() -> int:
	return life.quest.step if has_route() else 0


func level() -> int:
	return life.quest.level if has_route() else w.route.level


func total() -> int:
	return 4 + level()


func final_stop() -> bool:
	return current() == total() - 1


func next_task() -> String:
	var options: Array = TASKS[story]
	return options[-1] if final_stop() else options[current()]


func action() -> String:
	var command := next_task()
	if command != "restore":
		return command
	if w.route.habitat != Habitat.LAND:
		return "lift"
	return "hit" if w.actor.style == Book.Friend.BONCUK else "skill"


func clue() -> String:
	var code := action()
	if code == "lift":
		return ["Yukarı oka dokun ve engeli aş", "Yüksel tuşuna basılı tut", "Dal tuşuna basılı tut"][w.route.habitat]
	if code == "skill":
		return w.skill.info.skill + " gücünü kullan"
	return COMMANDS[code]


func _voice() -> String:
	if action() == "lift":
		return ["stepup", "soar", "dive"][w.route.habitat]
	if next_task() == "restore" and action() == "skill":
		return "quest_final"
	return VOICE[action()]


func goal_text() -> String:
	return "%d/%d · %s" % [current() + 1, total(), ACTIONS[next_task()]]


func _spring(near: Vector2i) -> Vector2i:
	# The area at the nest has a guaranteed spring to the west.
	if near == Vector2i.ZERO:
		return Vector2i.LEFT
	for radius in 17:
		var best := INF
		var choice := near
		for z in range(-radius, radius + 1):
			for x in range(-radius, radius + 1):
				var k := near + Vector2i(x, z)
				if maxi(absi(x), absi(z)) != radius or Map.biome(k) != 2:
					continue
				if x * x + z * z < best:
					best = x * x + z * z
					choice = k
		if best < INF:
			return choice
	return Vector2i.LEFT


func build():
	path.clear()
	var base: Vector2i = life.quest.base
	var seed_value := Map.seed_of(base, life.tours * 1231 + w.actor.kind * 17)
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var face := rng.randi_range(0, 3)
	var strength := 1 if level() == 0 else 2
	var start := base
	if story == RIVER:
		w.land.set_spring(base, false)
		# Circle the source. The final stop is always the real spring.
		var sites := [Vector2i(1,-1), Vector2i(0,-2), Vector2i(-2,-1), Vector2i(-2,1), Vector2i(1,2)]
		for i in total() - 1:
			var point: Vector2i = sites[i]
			if level() == 0:
				point = point.clampi(-1, 1)
			if base != Vector2i.LEFT:
				for _turn in face:
					point = Vector2i(point.y, -point.x)
			path.append(base + point)
		path.append(base)
	else:
		# Move towards a different part of the world on each outing.
		# Forward progress is monotonic even after many save/load cycles.
		var heading: Vector2i = [Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT][face]
		var cross := Vector2i(heading.y, -heading.x)
		for i in total():
			start += heading * rng.randi_range(1, strength) + cross * rng.randi_range(-strength, strength)
			path.append(start)


# A faraway bookmark or the nest can be many kilometres from a paused
# adventure. Return to the previous stop without awarding any distance.
func far_away() -> bool:
	if not has_route() or life.quest.get("anchor", {}).is_empty():
		return false
	var mark: Dictionary = life.quest.anchor
	var from: Vector2 = w.land.local(mark.cell) + mark.at
	return from.distance_to(w.at) > 520. and point().distance_to(w.at) > 550.


func resume():
	var first := not has_route()
	if first:
		var base: Vector2i = _spring(w.location) if story == RIVER else w.location
		life.quest = {"base": base, "level": level(), "step": 0, "active": true, "anchor": w.here()}
		build()
	else:
		if far_away():
			w.relocate(life.quest.anchor)
		life.quest.active = true
	w.hello = false
	_companion()
	w.save_position()
	w.app.go("play")
	guide(false)
	w.app.audio.say(sound() if first else "quest_next", .12)


func pause():
	if not active():
		return
	life.quest.active = false
	clear_pieces()
	w.cancel_track()
	w.stop_moving()
	w.save_position()
	w.app.go("play")
	w.app.audio.say("quest_pause", .13)


func point() -> Vector2:
	var p := Map.landmark(path[current()], w.land.origin)
	if next_task() == "restore":
		return p + Map.POOL + Vector2(0., 6.13)
	return p + Vector2(0., 3.38)


func guide(walk: bool):
	if not active():
		return
	w.stop_moving()
	w.goal = path[current()]
	w.tracked = 0
	guiding = true
	w.tracking_point = point()
	if walk:
		w.walk_to_site()
	w._update_guide()


func near() -> bool:
	return active() and point().distance_squared_to(w.at) < (7. * 7. if level() == 0 else 5.3 * 5.3)


func cue() -> String:
	if near():
		return clue()
	if active() and guiding and w.idle > 5. and not w.walking:
		return "İze gitmek için sarı oka dokun"
	return ""


func _companion():
	if story != CALF or current() < 1 or little or not active():
		return
	var friend := Friend.new(w.actor.kind, 1)
	w.add_child(friend)
	little = friend
	friend.develop(.49, 1.)
	friend.position = w._v3(w.at + Vector2(-2.21, .66), w._base_height())
	w.followers.append(friend)


func _remove_target():
	if not target:
		return
	if w.practice.selected == target or w.practice.aimed == target:
		w.practice.reset(w)
	w.practice.targets.erase(target)
	if is_instance_valid(target.art):
		target.art.hide()
		target.art.queue_free()
	target = null


func clear_pieces(keep_family := false):
	if not keep_family:
		family.clear()
	_remove_target()
	if little:
		w.followers.erase(little)
		little.hide()
		little.queue_free()
		little = null
	observed = .0
	announced = false
	pending_sing = false
	pending_hit = false


func tick(dt: float):
	if active() and story == CALF and final_stop() and not family.adult:
		family.welcome(w, point(), Vector2(path[-1] - path[-2]))
	family.tick(w, dt)
	if not active():
		return
	var delta: Vector2 = point() - w.at
	if action() == "hit" and delta.length_squared() < 30. * 30.:
		if not target:
			w.practice._place(w, point() + Vector2(.0, -2.28))
			target = w.practice.targets.back()
			target.art.scale *= 1.151
		if target.broken > .0:
			pending_hit = true
	elif target:
		_remove_target()
	paused = maxf(.0, paused - dt)
	if paused > .0:
		return
	var nearby := near()
	if not nearby and not pending_hit:
		announced = false
		observed = .0
		return
	if not announced:
		announced = w.app.audio.suggest(_voice(), .14)
	var done := false
	match action():
		"wait":
			observed = observed + dt if w.velocity.length_squared() < .62 else .0
			done = observed >= (.86 if level() == 0 else 1.81)
		"hit":
			done = pending_hit
		"skill":
			done = w.skill.remaining > .0
		"sing":
			done = pending_sing
		"lift":
			done = absf(w.lift) > (.54 if w.route.habitat == Habitat.LAND else .975)
	if done:
		_advance()


func _advance():
	var last := final_stop()
	var end := next_task() == "restore"
	var voice := "quest_next"
	var message := "İzi buldun!  ·  Sıradaki durağa git"
	w._burst(w.actor.position + Vector3.UP * 1.13, 13)
	w.app.audio.note(5, -10)
	if target:
		_remove_target()
	paused = 1.
	announced = false
	observed = 0.
	pending_sing = false
	pending_hit = false
	w.stop_moving()
	w.cancel_track()
	if not last:
		life.quest.anchor = w.here()
		life.quest.step += 1
		if story == CALF and current() == 1:
			_companion()
			voice = "quest_friend"
			message = "Yavru yanında!"
		guide(false)
	else:
		if end:
			life.spring = {"id": life.quest.base}
			w.land.set_spring(life.quest.base, true, false)
			w.recenter()
			voice = "quest_tide" if w.land.submerged else "quest_flow"
			message = "Akıntı geri döndü!" if w.land.submerged else "Şelale yeniden akıyor!"
		elif story == CALF:
			if family.adult and little:
				family.join(w, little)
				little = null
			voice = "quest_family"
			message = "Yavru ailesiyle buluştu!"
		else:
			voice = "quest_more"
			message = "Bir macera daha tamamlandı!"
		clear_pieces(story == CALF)
		life.quest = {}
		life.tours += 1
		pick_story()
		path.clear()
		w.actor.celebrate()
	w.care.say(message, 3.1)
	w.app.audio.say(voice, .17)
	w.save_position()
