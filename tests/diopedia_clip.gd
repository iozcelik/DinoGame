extends "res://tests/field_clip.gd"

# The whole recording uses the game's interface, narration and ambient sounds.
# Use --fixed-fps 24 --write-movie guide.avi at a landscape resolution.
const FPS := 24
const S = Book.S


func _duration(key: String) -> int:
	var sound: AudioStream = load("res://art/voice/%s.ogg" % key)
	return ceili(FPS * sound.get_length())


func _press(path: String):
	game.screen.get_node(path).pressed.emit()


func _travel(direction: Vector2, count: int):
	var where: Vector2 = game.screen.stick_center + direction
	_touch(1, where, true)
	await _frames(count)
	_touch(1, where, false)
	await _frames(10)


func _run():
	seed(1572)
	game = Game.instantiate()
	game.profile = Profile.new("")
	game.profile.narration = false
	root.add_child(game)
	await _frames(36)
	game.open_book()
	game.audio.read_aloud("diopedia")
	await _frames(_duration("diopedia") + 14)
	print("SPINOSAURUS ", frame)
	_press("Cards/Entry%d" % S.SPINOSAURUS)
	await _frames(13)
	_press("Listen")
	var span := _duration("bilgi%d" % S.SPINOSAURUS)
	# Pause on the two profiles, then turn slowly back to the opening pose.
	var previous := 0.
	for i in span:
		var t := float(i) / span
		var angle := .5 * TAU * (1. - cos(TAU * t))
		game.screen.view.turn(angle - previous)
		previous = angle
		await _frames(1)
	await _frames(12)
	_press("Star")
	await _frames(17)
	_press("Call")
	await _frames(34)
	print("RULER ", frame)
	_press("Diorama/Ruler")
	await _frames(60)
	_press("Options/Next")
	await _frames(14)
	_press("Options/Measure%d" % S.MICRORAPTOR)
	await _frames(65)
	game.back()
	await _frames(11)
	game.back()
	await _frames(20)
	print("QUIZ ", frame)
	game.library.bag = [S.STYRACOSAURUS]
	_press("Guess")
	var clue := "animal%d" % S.STYRACOSAURUS
	game.audio.read_aloud(clue)
	await _frames(_duration(clue) + 19)
	_press("Pick%d" % S.STYRACOSAURUS)
	await _frames(41)
	game.screen._reveal()
	await _frames(50)
	_press("Choose")
	await _frames(26)
	print("VALLEY ", frame)
	game.explore(Book.Island.VALLEY)
	await _frames(10)
	await _travel(Vector2(57, -47), 90)
	game.open_pack()
	await _frames(20)
	game.open_book(S.STYRACOSAURUS)
	await _frames(36)
	_press("Track")
	await _frames(37)
	game.go("map")
	game.open_book(S.MICRORAPTOR)
	await _frames(53)
	_press("Choose")
	await _frames(23)
	print("FOREST ", frame)
	game.explore(Book.Island.FOREST)
	await _frames(10)
	await _travel(Vector2(-60, -35), 106)
	for i in range(1, 9):
		AudioServer.set_bus_volume_db(0, linear_to_db(1. - float(i) / 9.))
		await _frames(1)
	game.profile.sound = false
	await _frames(6)
	print("PASS movie ", frame)
	quit()
