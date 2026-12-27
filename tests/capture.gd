extends SceneTree
const Game = preload("res://main.tscn")
const Profile = preload("res://game/profile.gd")
var game
var output = OS.get_environment("SHOTS")
func _initialize():
	if output.is_empty():
		output = ProjectSettings.globalize_path("user://captures")
	call_deferred("_run")

func snap(tag,frames=5):
	for i in frames:
		await RenderingServer.frame_post_draw
	var photo = root.get_texture().get_image()
	photo.save_png(output + "/" + str(tag) + ".png")
	print("PHOTO ",tag," ",photo.get_size())

func _run():
	DirAccess.make_dir_recursive_absolute(output)
	game = Game.instantiate()
	game.profile = Profile.new("")
	game.profile.sound = false
	root.add_child(game)
	await snap("home")
	game.go("choose")
	await snap("choose")
	game.go("choose",1)
	await snap("chooseB")
	game.go("map")
	await snap("map")
	for i in 6:
		game.profile.friend = i
		game.profile.gems.fill(true)
		game.start([0,1,2,3,4,0][i])
		await snap(i)
		game.go("home")
		await process_frame
	game.queue_free()
	await process_frame
	quit()
