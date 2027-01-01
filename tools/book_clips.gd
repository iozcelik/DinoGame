extends SceneTree

# Export the runtime data verbatim for tools/guide_voice.py. No text file
# with a second, potentially stale, copy of the 54 cards goes into the APK.
const Guide = preload("res://game/bestiary.gd")


func _initialize():
	var args := OS.get_cmdline_user_args()
	if args.size() != 1:
		printerr("Expected an output path")
		quit(1)
		return
	var file := FileAccess.open(args[0], FileAccess.WRITE)
	if not file:
		printerr("Could not write the card data")
		quit(1)
		return
	file.store_string(JSON.stringify(Guide.PAGES))
	file.close()
	quit()
