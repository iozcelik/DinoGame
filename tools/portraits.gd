extends SceneTree

# Run with a GL display, then reimport. Bake at twice the output size so
# browsing all 54 species only requires six small textures at a time.
const Studio = preload("res://game/specimen.gd")
const Book = preload("res://game/catalog.gd")
const DIR := "res://art/guide/"


func _initialize():
	call_deferred("_run")


func _run():
	if DisplayServer.get_name() == "headless":
		push_error("A rendering display is required")
		quit(1)
		return
	DirAccess.make_dir_recursive_absolute(DIR)
	var display := Studio.new()
	root.add_child(display)
	display.size = Vector2i(1120, 560)
	display.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	var output := OS.get_environment("DINO_PORTRAITS")
	var proof := Image.create(1440, 1485, false, Image.FORMAT_RGBA8)
	for id in Book.COUNT:
		display.display(id, true, 0, -1, true)
		await RenderingServer.frame_post_draw
		var img := display.get_texture().get_image()
		img.convert(Image.FORMAT_RGBA8)
		var crop := img.get_used_rect()
		if crop.size.x < 413 or crop.size.y < 97:
			push_error("Portrait %d missing. Rendered area %s" % [id, crop])
			quit(1)
			return
		if crop.position.x <= 2 or crop.position.y <= 2 or crop.end.x >= 1118 or crop.end.y >= 558:
			push_warning("Inspect portrait %d at %s" % [id, crop])
		img.fix_alpha_edges()
		img.resize(560, 280, Image.INTERPOLATE_LANCZOS)
		var rc := img.save_webp(DIR + "%d.webp" % id, true, .92)
		if rc != OK:
			push_error("Portrait %d failed with %d" % [id, rc])
			quit(1)
			return
		if output:
			if id % 18 == 0:
				proof.fill(Color("f3efe1"))
			img.resize(480, 240, Image.INTERPOLATE_CUBIC)
			proof.blend_rect(img, Rect2i(0, 0, 480, 240), Vector2i((id % 3) * 480, ((id % 18) / 3) * 247))
			if id % 18 == 17:
				proof.save_png(output.path_join("sheet%d.png" % (id / 18)))
		print("Portrait ", id, " ", Book.FRIENDS[id].title, " ", crop)
	print("PASS portraits ", Book.COUNT)
	quit()
