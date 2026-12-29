extends RefCounted

# Walking routes and manual movement share obstacle circles. Logs are left
# out of this grid deliberately – a player still has to jump or push them.
const Atlas = preload("res://game/atlas.gd")
const EDGE := Vector2i(Atlas.BOUNDS)
const REGION := Rect2i(-EDGE, 2 * EDGE + Vector2i.ONE)
var grid := AStarGrid2D.new()
var obstacles := {}
var loaded := false
var bends := PackedVector2Array()
var cursor := 0


func add(p: Vector2, r: float):
	var solid := Vector3(p.x, p.y, r + .421)
	var lo := Vector2i(((p - Vector2.ONE * (r + 1.)) / 8.).floor())
	var hi := Vector2i(((p + Vector2.ONE * (r + 1.)) / 8.).floor())
	for j in range(lo.y, hi.y + 1):
		for i in range(lo.x, hi.x + 1):
			var cell := Vector2i(i, j)
			if not obstacles.has(cell):
				obstacles[cell] = []
			obstacles[cell].append(solid)


func _map():
	grid.region = REGION
	grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	grid.default_estimate_heuristic = AStarGrid2D.HEURISTIC_OCTILE
	grid.default_compute_heuristic = AStarGrid2D.HEURISTIC_OCTILE
	grid.update()
	var done := {}
	for cell in obstacles:
		for o in obstacles[cell]:
			if done.has(o):
				continue
			done[o] = true
			var p := Vector2(o.x, o.y)
			var d: float = o.z + .308
			for y in range(floori(p.y - d), ceili(p.y + d) + 1):
				for x in range(floori(p.x - d), ceili(p.x + d) + 1):
					if REGION.has_point(Vector2i(x, y)) and p.distance_squared_to(Vector2(x, y)) < d * d:
						grid.set_point_solid(Vector2i(x, y))
	# Fill only the parts of each row outside the playable ellipse.
	for j in range(-EDGE.y, EDGE.y + 1):
		var y := j / Atlas.BOUNDS.y
		var edge := floori(EDGE.x * sqrt(maxf(0., .98 * .98 - y * y)))
		if edge < EDGE.x:
			grid.fill_solid_region(Rect2i(-EDGE.x, j, EDGE.x - edge, 1))
			grid.fill_solid_region(Rect2i(edge + 1, j, EDGE.x - edge, 1))
	loaded = true


func clear(p: Vector2, margin := .0) -> bool:
	for obstacle in obstacles.get(Vector2i((p / 8.).floor()), []):
		var r: float = obstacle.z + margin
		if p.distance_squared_to(Vector2(obstacle.x, obstacle.y)) < r * r:
			return false
	return true


func safe(p: Vector2, margin := .13) -> Vector2:
	if clear(p, margin):
		return p
	for i in range(1, 1221):
		var v := Atlas.limit(p + Vector2.from_angle(i * 2.39996) * .488 * sqrt(float(i)))
		if clear(v, margin):
			return v
	return Atlas.SPAWN


func slide(p: Vector2, motion: Vector2) -> Vector2:
	var bucket := Vector2i((p / 8.).floor())
	for o in obstacles.get(bucket, []):
		var offset := p - Vector2(o.x, o.y)
		var r: float = o.z
		if offset.length_squared() >= r * r:
			continue
		var normal := offset.normalized() if offset.length_squared() > .0001 else Vector2.UP
		var tangent := normal.orthogonal()
		var side := 1. if tangent.dot(motion) >= 0. else -1.
		p += normal * (r - offset.length()) + tangent * side * motion.length() * .71
	return Atlas.limit(p)


func _cell(p: Vector2) -> Vector2i:
	var cell := Vector2i(p.round())
	for i in range(0, 320):
		var test := cell + Vector2i((Vector2.from_angle(i * 2.39996) * sqrt(float(i))).round())
		if grid.is_in_boundsv(test) and not grid.is_point_solid(test):
			return test
	return Vector2i(Atlas.SPAWN)


func _straight(p: Vector2, q: Vector2) -> bool:
	var steps := ceili(p.distance_to(q) * 2.)
	for i in range(1, steps):
		if not clear(p.lerp(q, float(i) / steps), .104):
			return false
	return true


func plan(start: Vector2, end: Vector2):
	cursor = 0
	bends.clear()
	if _straight(start, end):
		return
	if not loaded:
		_map()
	var path := grid.get_point_path(_cell(start), _cell(end))
	# Keep only turns. Never walk stepwise from grid square to grid square.
	var last := start
	for i in range(1, path.size()):
		if (path[i] - path[i - 1]).is_equal_approx(path[i - 1] - path[i - 2]) and i > 1:
			continue
		if not _straight(last, path[i]):
			last = path[i - 1]
			bends.append(last)
	if not _straight(last, end) and not path.is_empty():
		bends.append(path[-1])


func next(at: Vector2, end: Vector2) -> Vector2:
	while cursor < bends.size() and at.distance_squared_to(bends[cursor]) < .876:
		cursor += 1
	return bends[cursor] if cursor < bends.size() else end
