extends "res://tests/diopedia_clip.gd"

# Record on a clean profile at 24 fps. Play the bundled audio and use the
# same card previews, field controls and star duel as the regular game.


func _read_and_try():
	var id: int = game.tab
	print("CARD ", id, " ", frame)
	_press("Listen")
	var duration := _duration("hamle%d" % id)
	await _frames(33)
	_press("Guide/Talent/Try")
	await _frames(ceili(.62 * duration) - 33)
	_press("Guide/Strike/Try")
	await _frames(duration - ceili(.62 * duration) + 11)


func _stars():
	game.challenge(S.ANKYLOSAURUS)
	var duel = game.match_game
	duel.rng.seed = 512
	print("DUEL ", frame)
	await _frames(_duration("duel") + 11)
	duel.begin()
	for i in 3:
		while duel.phase != Duel.Phase.SIGNAL:
			await _frames(1)
		print("TURN ", i, " ", frame)
		await _frames(22)
		var choice: Button = game.screen.attack if duel.cue == Duel.ATTACK else game.screen.defend
		choice.pressed.emit()
		while duel.phase == Duel.Phase.EXCHANGE:
			await _frames(1)
	assert(duel.score == [3, 0])
	await _frames(_duration("win_duel") + 13)
	game.leave_duel()


func _run():
	seed(50743)
	game = Game.instantiate()
	game.profile = Profile.new("")
	game.profile.narration = true
	root.add_child(game)
	await _frames(23)
	_press("Play")
	await _frames(_duration("choose") + 12)
	_press("MoveCard")
	await _frames(16)
	await _read_and_try()
	game.profile.narration = false
	_press("Choose")
	await _frames(24)
	game.explore(Book.Island.VALLEY)
	await _frames(18)
	print("FIELD ", frame)
	game.profile.narration = true
	_tap(game.screen.skill_center)
	await _frames(_duration("skill3") + 5)
	_tap(game.screen.field.attack_center)
	await _frames(40)
	assert(game.world.practice.hits == 1)
	await _travel(Vector2(26, -53), 34)
	await _stars()
	await _frames(16)
	game.profile.narration = false
	game.open_pack()
	await _frames(14)
	game.open_book(S.ANKYLOSAURUS, true)
	await _frames(14)
	_press("Guide/Strike/Try")
	await _frames(76)
	_press("Next")
	await _frames(17)
	assert(game.tab == S.MICRORAPTOR)
	await _read_and_try()
	for i in range(1, 9):
		AudioServer.set_bus_volume_db(0, linear_to_db(1. - float(i) / 9.))
		await _frames(1)
	game.profile.sound = false
	await _frames(8)
	print("PASS movie ", frame)
	quit()
