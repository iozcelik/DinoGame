extends "res://tests/diopedia_clip.gd"

# Landscape recording with --fixed-fps 24 --write-movie. The opening is
# continuous gameplay. The two closing shots start other named animals.
func _button(key: String):
	var control: Button = game.screen.find_child(key, true, false)
	assert(control != null and control.is_visible_in_tree(), "Missing " + key)
	control.pressed.emit()


func _second_home(id: int, nickname: String):
	game.go("home")
	game.profile.life_for(id).nickname = nickname
	game.begin_wild(id)
	await _frames(7)
	assert(game.world and game.world.endless)
	print("CLIP habitat ", id, " ", frame)
	await _frames(20)
	var hud = game.screen
	var forward: Vector2 = hud.stick_center + Vector2(0., -81.)
	_touch(1, forward, true)
	await _frames(23)
	_touch(2, hud.jump_center, true)
	await _frames(41)
	_touch(2, hud.jump_center, false)
	await _frames(46)
	_touch(1, forward, false)
	await _frames(19)
	assert(game.world.life.meters > 10.)
	print("CLIP moved ", id, " ", game.world.life.meters, " ", frame)


func _run():
	seed(2931)
	game = Game.instantiate()
	game.profile = Profile.new("")
	game.profile.friend = S.TYRANNOSAURUS
	game.profile.narration = true
	game.profile.economy = true
	root.add_child(game)
	await _frames(37)
	_button("Endless")
	await _frames(_duration("wild_choose") + 14)
	_button("Continue")
	print("CLIP hatch ", frame)
	await _frames(_duration("wild_birth") - 20)
	for i in 3:
		_button("Touch")
		await _frames(20)
	assert(game.page == "name")
	await _frames(18)
	for i in 3:
		_button("PrevName")
		await _frames(18)
	assert(game.draft_name == "Çınar")
	_button("StartJourney")
	await _frames(9)
	assert(game.page == "play" and game.world.endless)
	print("CLIP land ", frame)
	await _frames(_duration("wild_first") - 10)
	_tap(game.screen.arrow.get_global_rect().get_center())
	assert(game.world.walking)
	for i in 200:
		await _frames(1)
		if game.world.life.stamps > 0:
			break
	assert(game.world.life.stamps == 1)
	await _frames(_duration("wild_stamp") + 14)
	print("CLIP map ", frame)
	_button("Backpack")
	await _frames(_duration("wild_life") + 12)
	_button("Option0")
	await _frames(_duration("wild_map") + 13)
	_button("Slot0")
	await _frames(_duration("wild_pin") + 13)
	game.back()
	await _frames(14)
	game.open_quest()
	await _frames(_duration("quest_river") + 10)
	game.profile.narration = false
	_button("Follow")
	await _frames(18)
	_tap(game.screen.arrow.get_global_rect().get_center())
	await _frames(15)
	_tap(game.screen.field.run_center)
	await _frames(36)
	_tap(game.screen.jump_center)
	await _frames(111)
	assert(game.world.land.origin != Vector2i.ZERO)
	print("CLIP crossing ", game.world.land.origin, " ", frame)
	await _second_home(S.PTERANODON, "Rüzgâr")
	await _second_home(S.PLESIOSAURUS, "Deniz")
	game.profile.sound = false
	await _frames(10)
	print("PASS horizon_clip ", frame)
	quit()
