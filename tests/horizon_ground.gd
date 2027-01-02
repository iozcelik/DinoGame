extends SceneTree
const Tile = preload("res://game/horizon/tile.gd")
var checks := 0
var failed := 0


func check(ok: bool, message: String):
	checks += 1
	if not ok:
		if failed < 8:
			printerr("FAILED ", message)
		failed += 1


func _initialize():
	var shapes := {}
	for cell in [Vector2i.ZERO, Vector2i.LEFT, Vector2i.UP, Vector2i(-1, -1), Vector2i(31, -32), Vector2i(-33, 31),
			Vector2i(81, -32), Vector2i(24791, -55127),
			Vector2i(56271911, 81327912), Vector2i(-1739127591, -1504924726)]:
		for sea in [true, false]:
			var t := Tile.new(cell, sea)
			t.bake()
			var copy := Tile.new(cell, sea)
			copy.bake()
			check(t.heights == copy.heights, "heights changed")
			check(t.batches == copy.batches, "forest changed")
			check(not shapes.has(hash(t.heights)), "repeated tile")
			shapes[hash(t.heights)] = true
			for dir in [Vector2i.RIGHT, Vector2i.DOWN]:
				var neighbor := Tile.new(cell + dir, sea)
				neighbor.bake()
				for k in Tile.WIDTH:
					var a := k * Tile.WIDTH + Tile.QUADS if dir.x else Tile.QUADS * Tile.WIDTH + k
					var b := k * Tile.WIDTH if dir.x else k
					check(t.vertices[a] == neighbor.vertices[b] + Vector3(dir.x, 0, dir.y) * Tile.SIDE, "height seam " + str(cell))
					check(t.normals[a] == neighbor.normals[b], "normal seam " + str(cell))
					check(t.tints[a] == neighbor.tints[b], "tint seam " + str(cell))
					check(t.zones[a] == neighbor.zones[b], "biome seam " + str(cell))
					var p := Vector2(t.vertices[a].x, t.vertices[a].z)
					check(is_equal_approx(t.sample(p), t.vertices[a].y), "foot on surface")
	if failed == 0:
		print("PASS horizon_ground  ", checks, " checks on ", shapes.size(), " unique tiles")
	quit(int(failed > 0))
