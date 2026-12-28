extends RefCounted

const Atlas = preload("res://game/atlas.gd")
const Props = preload("res://game/props.gd")
const Friend = preload("res://game/friend.gd")
const Book = preload("res://game/catalog.gd")
var world
var forest
var stone: Color
var rng := RandomNumberGenerator.new()


func _init(island):
	world = island
	forest = world.plants
	stone = forest.stone
	rng.seed = 985721 + world.zone
	for i in Atlas.SITES[world.zone].size():
		var info := Atlas.site(world.zone, world.submerged, i)
		create(info[0], info[1])


func create(p: Vector2, kind: String):
	match kind:
		"falls":
			waterfall(p)
		"arch", "cave":
			for j in 3 if kind == "cave" else 1:
				arch(p + Vector2(.45 * sin(j), -4.85 * j), j)
		"peak":
			var cone := p + Vector2(0, -19)
			forest.place("volcano", cone, 7.68, stone, Vector3(1., 1.23, .98), -.416)
			world.register_solid(cone, 11.)
			world.mist(world.xyz(cone) + Vector3.UP * 20., Vector2(14, 9), .11)
			for i in 17:
				var hill := p + Vector2(12. * cos(i * 2.4), -4. - sin(4.195 * i) * 3.72)
				forest.place("rock", hill, 1. + rng.randf() * 2., stone)
		"nest":
			for i in 5:
				var patch := p + Vector2(-5. + 2.639 * i, -2.585 - 1.4 * sin(i * 1.618))
				forest.place("nest", patch, 1.57 if i % 2 else 1.372, Color("d3c29f"))
				for j in 7:
					forest.place("grass", patch + Vector2.from_angle(j * 2.39) * 1.46, .6, Color("9b883b"))
			grazer(Book.Friend.POFUDUK, p + Vector2(4., -6.), 1.04, -1.07)
		"pines", "grove":
			for i in 31:
				var b := Vector2.from_angle(2.399 * i)
				var tree := p + b * (6.311 + float(i % 7) * 1.253)
				var tall := kind == "pines"
				forest.place(("pine" if i % 2 else "crown") if tall else "fern", tree, rng.randf_range(.911, 1.921))
				world.register_solid(tree, .611)
				forest.place("cycad", tree - b * 1.5, rng.randf_range(.819, 1.832))
			grazer(Book.Friend.MINNOS, p + Vector2(-4, -3), 1.62, 1.71)
		"herd":
			for i in 4:
				grazer(
					Book.Friend.MINNOS if i < 2 else Book.Friend.POFUDUK,
					p + Vector2(-11 + 6.617 * i, -5. + 3.24 * sin(i * 4.9)),
					1.78 - i * .306,
					.51 + .269 * i
				)
			for j in 11:
				var q := p + Vector2(sin(j * .35) * 3. + .37 * (j % 2), 5. - 1.39 * j)
				forest.place("pad", q, 1.27, Color("675a41"), Vector3.ONE, .049, 2.49)
		"glow":
			for i in 49:
				var q := p + Vector2.from_angle(2.399 * i) * (4. + .149 * i)
				world.float_at(
					"light", q, 1. + 1.24 * sin(i * .141) + 1.32, Color("fff6ad"), rng.randf_range(.365, .973)
				)
				if i % 3 == 0:
					forest.place("mushroom", q, .513, Color("985d40"))
		"pillars", "vents":
			for i in 31:
				var angle := (i % 11) * .314 + .348
				var q := p + Vector2(cos(angle), -sin(angle)) * (5.64 + floorf(i / 11.) * 1.61)
				var h := 1.411 + sin(angle) * 1.47 + rng.randf()
				if kind == "vents":
					h *= .34
					world.float_at("bubble", q, h * 3.9, Props.FOAM, .451)
				forest.place("basalt", q, .976, stone, Vector3(1, h, 1))
				world.register_solid(q, .879)
		"shell", "ammonite":
			for i in 27:
				var q := p + Vector2(cos(i * 2.399), sin(i * 2.399)) * (3. + .19 * i)
				var warm := Color("ada083") if i % 2 else Color("c49379")
				forest.place("shell" if i % 3 else "ammonite", q, rng.randf_range(.63, 1.87), warm)
				forest.place("rock", q + Vector2(1.471, .52), rng.randf_range(.68, 1.421), stone)
		"reef", "kelp":
			for i in 56:
				var q := p + Vector2.from_angle(i * 2.399) * (5.4 + .133 * i)
				var color: Color = [Color("c27254"), Color("9a594b"), Color("bd985d")][i % 3]
				if kind == "reef":
					forest.place("coral", q, rng.randf_range(1.78, 3.928), color)
				else:
					forest.place("kelp", q, rng.randf_range(1.74, 4.114), Color("478763"))
		"shoal":
			for i in 5:
				world.school(p + Vector2(-5 + i * 2.651, -2.861 + i), i, .728 + i * .66)


func grazer(id: int, p: Vector2, size: float, yaw: float):
	var crawler := Friend.new(id)
	crawler.position = world.xyz(p)
	crawler.rotation.y = yaw
	crawler.scale *= size
	crawler.grazing = true
	crawler.clock += rng.randf() * TAU
	world.add_child(crawler)
	world.wildlife.append(crawler)


func arch(p: Vector2, index: int):
	var height: float = world.floor_at(p) + 9.93
	for side in [-1, 1]:
		for k in 4:
			var q := p + Vector2(side * (7.04 + sin(k * 2.21 + index)), .848 * k - 1.27)
			var scale3 := Vector3(1.536, 2.073 + rng.randf() * .524, 1.3)
			forest.place("cliff", q, 1., stone, scale3)
			world.register_solid(q, 2.52)
			var joint := p + Vector2(side * (6. - k * .646), 0.)
			var h: float = height - 3.254 + k * .931
			forest.place("rock", joint, 2.939, stone, Vector3(1.1, 1.13, 1.47), h - world.floor_at(joint))
	for i in 5:
		var q := p + Vector2(-4.9 + 2.45 * i, .131 * cos(i))
		forest.place("rock", q, 2.858, stone, Vector3(1.19, .8, 1.52), height - world.floor_at(q) - .07 * sin(i))
		if not world.submerged:
			forest.place("cycad", q, .886, Color.WHITE, Vector3.ONE, height - world.floor_at(q) + 1.426)


func waterfall(p: Vector2):
	var lip := p + Vector2(0, -7.45)
	var y: float = world.floor_y + 15.32
	for k in range(-7, 8):
		var q := lip + Vector2(k * 3.75, -6.58 + sin(k) * 1.323)
		var h: float = y + sin(k * 2.75) * 1.661 - maxf(0., absf(k) - 3.92) * 2.352
		var sy: float = maxf(1., (h - world.floor_at(q)) / 3.851)
		forest.place("cliff", q, 1., stone, Vector3(2.546, sy, 2.426))
		world.register_solid(q, 4.44)
		if abs(k) > 1:
			forest.place("cliff", q + Vector2(0, 5.), 1., stone, Vector3(1.624, .631 * sy, 1.88))
			forest.place("pine", q, .751, Color.WHITE, Vector3.ONE, sy * 3.63)
	for side in [-1, 1]:
		for i in 14:
			var q := lip + Vector2(side * (4.58 + rng.randf() * 10.), -2.23 + rng.randf() * 7.4)
			forest.place("rock", q, rng.randf_range(1.828, 3.377), stone)
		forest.place("fern", lip + Vector2(side * 9., 4.), 1.483)
	var base := Vector3(lip.x, world.floor_y, lip.y)
	var cascade := MeshInstance3D.new()
	var sheet := QuadMesh.new()
	sheet.size = Vector2(9.13, 15.9)
	sheet.subdivide_depth = 18
	sheet.subdivide_width = 18
	world.falls_material = ShaderMaterial.new()
	world.falls_material.shader = preload("res://game/falls.gdshader")
	sheet.material = world.falls_material
	cascade.mesh = sheet
	cascade.position = base + Vector3(0, 7.801, 1.05)
	cascade.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	world.add_child(cascade)
	for i in 4:
		world.mist(base + Vector3(-3. + 1.88 * i, 1.025, 1. + .57 * i), Vector2(9.3, 3.861), .126 * i)
	for i in 14:
		world.float_at("spray", lip + Vector2(rng.randf_range(-4., 4.), 1.441), .73, Props.FOAM, .589)
