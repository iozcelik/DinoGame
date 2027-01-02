extends "res://game/island.gd"

# Local coordinates follow the player. Each retained tile moves by exactly
# the same integer multiple of SIDE as the camera, trails and animals.
const Tile = preload("res://game/horizon/tile.gd")
const Spring = preload("res://game/horizon/spring.gd")
var spring_id := Vector2i.ZERO
var restored := false
var spring: Spring
const RADIUS := 2
const MAX_TILES := 25
var origin := Vector2i.ZERO
var tiles := {}
var pending: Array[Vector2i] = []
var baking: Tile
var job := -1
var grid := Tile.triangles()
var offset := Vector2.ZERO
var weather
var logs_by_key := {}
var herds
var economy := false
var match_active := false
var built := 0


func build(_id: int, habitat: int, reduced: bool):
	mode = habitat
	submerged = habitat == Biome.SEA
	floor_y = -10.8 if mode == Biome.AIR else .0
	zone = 0
	calm = reduced
	trails.open_world = true
	if mode == Biome.AIR:
		ground_trails = Trails.new()
		ground_trails.open_world = true
	_surface()
	terrain.set_shader_parameter("wild", true)
	if not submerged:
		water.set_shader_parameter("wild", true)
		falls_material = ShaderMaterial.new()
		falls_material.shader = preload("res://game/falls.gdshader")
	plants = Vegetation.new(self)
	# Register materials before the first weather pass. A new reef or grove
	# joining the view at night must use the very same light as its neighbours.
	for kind in ["grass", "fern", "rock"]:
		for reach in [26., 46., 58., 73., 112.]:
			plants.surface(kind, reach)
	load_around(origin, true)
	set_calm(reduced)


func local(cell: Vector2i) -> Vector2:
	return Vector2(cell - origin) * Tile.SIDE


func _mount(tile: Tile):
	tile.mount(self, grid)
	var p := local(tile.key)
	tile.root.position = Vector3(p.x, floor_y, p.y)
	tiles[tile.key] = tile
	add_child(tile.root)
	if tile.habitat == 2 and spring_id * 2 == tile.key:
		_plant_spring(tile, true)
	built += 1
	if mode == Biome.LAND and tile.trunk.is_finite():
		var center := p + tile.trunk
		var span := Vector2.from_angle(tile.trunk_yaw) * 1.93
		var a := center - span
		var b := center + span
		var y0 := floor_at(a)
		var y1 := floor_at(b)
		var node := Props.make(self, "log", Vector3(center.x, .25 + (y0 + y1) / 2., center.y), Color("704834"))
		node.material_override = plants.surface("log", 46.)
		node.rotation = Vector3(0., -tile.trunk_yaw, atan2(y1 - y0, 3.86))
		logs_by_key[tile.key] = node
		logs.append([a, b, node])
	_obstacles(tile)


func set_spring(id: Vector2i, open: bool, instant := true):
	spring_id = id
	restored = open
	var tile: Tile = tiles.get(spring_id * 2)
	if tile and tile.habitat == 2:
		_plant_spring(tile, instant)


func _plant_spring(tile: Tile, instant: bool):
	if is_instance_valid(tile.spring_life):
		tile.spring_life.hide()
		tile.spring_life.queue_free()
	spring = Spring.new()
	tile.spring_life = spring
	tile.root.add_child(spring)
	spring.setup(tile, true, restored, instant or calm)


func _obstacles(tile: Tile):
	var pos := local(tile.key)
	for solid in tile.solids:
		ground_trails.add(pos + Vector2(solid.x, solid.y), solid.z)


func _forget(cell: Vector2i):
	var tile: Tile = tiles[cell]
	if tile.spring_life:
		spring = null
	tile.root.hide()
	tile.root.queue_free()
	tiles.erase(cell)
	if logs_by_key.has(cell):
		var node = logs_by_key[cell]
		for row in logs:
			if row[2] == node:
				logs.erase(row)
				break
		logs_by_key.erase(cell)
		node.hide()
		node.queue_free()


func load_around(cell: Vector2i, instant := false):
	var delta := local(cell)
	# Finish an outstanding pure-data job only for deliberate fast travel.
	if instant:
		_wait()
	origin = cell
	pending.clear()
	for key: Vector2i in tiles.keys():
		var dist := (key - origin).abs()
		if dist.x > RADIUS or dist.y > RADIUS:
			_forget(key)
	for node: Node3D in logs_by_key.values():
		node.position -= Vector3(delta.x, 0., delta.y)
	for pair in logs:
		pair[0] -= delta
		pair[1] -= delta
	ground_trails.obstacles.clear()
	ground_trails.loaded = false
	ground_trails.grid = AStarGrid2D.new()
	for tile: Tile in tiles.values():
		var p := local(tile.key)
		tile.root.position = Vector3(p.x, floor_y, p.y)
		_obstacles(tile)
	for ring in RADIUS + 1:
		for z in range(-ring, ring + 1):
			for x in range(-ring, ring + 1):
				if maxi(absi(x), absi(z)) != ring:
					continue
				var key := origin + Vector2i(x, z)
				if tiles.has(key):
					continue
				# On tablets start play with the 3x3 core. Bring the outer
				# ring into the fog one tile at a time, even at spawn.
				if ring > 1 and (economy or not instant):
					pending.append(key)
					continue
				# At high simulated speed prioritise the inner nine even if
				# the background generator is still working on the far edge.
				if baking and baking.key == key:
					_wait()
				var patch := Tile.new(key, submerged)
				patch.bake()
				_mount(patch)
	# A 4096 m wrap keeps shader UVs precise on mobile GPUs. The terrain,
	# vegetation and water frequencies each span a whole number of cycles.
	offset = Vector2(posmod(origin.x + 32, 64) - 32, posmod(origin.y + 32, 64) - 32) * Tile.SIDE
	terrain.set_shader_parameter("origin", offset)
	if water:
		water.set_shader_parameter("origin", offset)
	for material in plants.materials.values():
		material.set_shader_parameter("ground_offset", offset)
	for i in trails.bends.size():
		trails.bends[i] -= delta


func _wait():
	if job != -1:
		WorkerThreadPool.wait_for_task_completion(job)
		job = -1
	baking = null


func _exit_tree():
	_wait()


func stream():
	if job != -1:
		if not WorkerThreadPool.is_task_completed(job):
			return
		var patch := baking
		_wait()
		if patch.key in pending:
			pending.erase(patch.key)
			_mount(patch)
	if not pending.is_empty():
		baking = Tile.new(pending[0], submerged)
		job = WorkerThreadPool.add_task(baking.bake, false, "Uzak arazi")


func visibility_from(eye: Vector3, focus: Vector3):
	if match_active:
		for material in plants.materials.values():
			material.set_shader_parameter("focus_distance", eye.distance_to(focus))
		for animal in wildlife:
			animal.hide()
			animal.set_process(false)
		for family in herds.families.values():
			for shade in family.shades:
				shade.hide()
		return
	if not economy:
		super.visibility_from(eye, focus)
		return
	observer = focus
	for material in plants.materials.values():
		material.set_shader_parameter("focus_distance", eye.distance_to(focus))
	# The herd simulation continues behind the player. Skip the much
	# costlier joint poses when a family is behind the camera or in fog.
	var direction := eye.direction_to(focus)
	if eye.distance_squared_to(focus) < 25. and get_viewport().get_camera_3d():
		direction = -get_viewport().get_camera_3d().global_basis.z
	for a in wildlife:
		var delta: Vector3 = a.position - focus
		var nearby: bool = delta.length_squared() < (1156. if submerged else 2116.)
		var in_view: bool = nearby and (a.position - eye).dot(direction) > -4.
		if in_view != a.visible:
			a.visible = in_view
			a.set_process(in_view and not calm)


func rise(p: Vector2) -> float:
	var delta := Tile.shift(p)
	var tile: Tile = tiles.get(origin + delta)
	if tile:
		return tile.sample(p - Vector2(delta) * Tile.SIDE)
	# A compass heading or tap may refer to territory beyond the fog.
	# Walking and foot placement always use the inner nine resident tiles.
	return 0.


func _process(dt: float):
	stream()
	if spring and not match_active:
		spring.draw_water((2. if spring.opening else 0.) if calm else minf(dt, .084))
	if match_active:
		return
	if not calm:
		elapsed += dt
	if herds:
		herds.tick(self, minf(dt, .084))
