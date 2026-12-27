extends SceneTree

const Game = preload("res://main.tscn")
const Profile = preload("res://game/profile.gd")
const Route = preload("res://game/route.gd")
var game
var output = OS.get_environment("SHOTS")


func _initialize():
	if output.is_empty():
		output = ProjectSettings.globalize_path("user://screens")
	call_deferred("_run")


func snap(tag):
	for i in 4:
		await RenderingServer.frame_post_draw
	var photo = root.get_texture().get_image()
	photo.save_png(output + "/" + str(tag) + ".png")
	print("PHOTO ", tag, " ", photo.get_size())


func _run():
	seed(42941)
	DirAccess.make_dir_recursive_absolute(output)
	game = Game.instantiate()
	game.profile = Profile.new("")
	game.profile.sound = false
	root.add_child(game)
	await snap("home")
	for key in ["level", "settings", "map", "journal"]:
		game.go(key)
		await snap(key)
	for difficulty in [1, 2, 0]:
		game.profile.set_difficulty(difficulty)
		game.profile.gems.fill(true)
		for zone in 5:
			var phase = Route.STEPS[zone].size() - 2
			game.profile.checkpoints[zone] = {"phase": phase, "at": Route.SPAWN, "found": []}
			game.start(zone)
			await snap(str(difficulty) + game.world.route.step)
			if difficulty == 2 and zone == 0:
				var board = game.screen.board
				for id in 6:
					board.flip(board.deck.find(id))
					board.flip(board.deck.rfind(id))
				await snap("fossil_names")
			game.go("map")
			await process_frame
	game.queue_free()
	await process_frame
	quit()
