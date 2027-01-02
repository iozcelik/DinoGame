extends RefCounted

# Walking routes and manual movement share obstacle circles. Logs are left
# out of this grid deliberately – a player still has to jump or push them.
const Atlas = preload("res://game/atlas.gd")
const EDGE := Vector2i(Atlas.BOUNDS)
const REGION := Rect2i(-EDGE, 2 * EDGE + Vector2i.ONE)
var grid := AStarGrid2D.new()
var obstacles := {}
var loaded := false
var open_world := false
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
	loaded = true
	if open_world:
		return
	# Fill only the parts of each row outside the playable ellipse.
	for j in range(-EDGE.y, EDGE.y + 1):
		var y := j / Atlas.BOUNDS.y
		var edge := floori(EDGE.x * sqrt(maxf(0., .98 * .98 - y * y)))
		if edge < EDGE.x:
			grid.fill_solid_region(Rect2i(-EDGE.x, j, EDGE.x - edge, 1))
			grid.fill_solid_region(Rect2i(edge + 1, j, EDGE.x - edge, 1))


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
		var v := p + Vector2.from_angle(i * 2.39996) * .488 * sqrt(float(i))
		if not open_world:
			v = Atlas.limit(v)
		if clear(v, margin):
			return v
	return p if open_world else Atlas.SPAWN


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
	return p if open_world else Atlas.limit(p)


# The nearest free grid point can be on the far side of a tree. Connect
# both ends to a visible point, including after sliding against a rock.
func _cell(p: Vector2) -> Vector2i:
	var cell := Vector2i(p.round())
	var fallback := Vector2i(Atlas.SPAWN)
	var have_fallback := false
	for radius in 19:
		for y in range(-radius, radius + 1):
			for x in range(-radius, radius + 1):
				if maxi(absi(x), absi(y)) != radius:
					continue
				var test := cell + Vector2i(x, y)
				if not grid.is_in_boundsv(test) or grid.is_point_solid(test):
					continue
				if _straight(p, Vector2(test), .0):
					return test
				if not have_fallback:
					fallback = test
					have_fallback = true
	return fallback


func _straight(p: Vector2, q: Vector2, margin := .216) -> bool:
	if obstacles.is_empty():
		return true
	var steps := ceili(p.distance_to(q) * 2.5)
	for i in range(1, steps):
		if not clear(p.lerp(q, float(i) / steps), margin):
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
	if path.is_empty():
		return
	# Test the end of each straight run, before turning. A shortcut is
	# safe only as far as the last corner we could actually see.
	var last := start
	var visible := path[0]
	for i in range(1, path.size()):
		if i + 1 < path.size() and path[i + 1] - path[i] == path[i] - path[i - 1]:
			continue
		if not _straight(last, path[i]):
			bends.append(visible)
			last = visible
		visible = path[i]
	if not _straight(last, end):
		bends.append(visible)


func next(at: Vector2, end: Vector2) -> Vector2:
	while cursor < bends.size():
		var distance := at.distance_squared_to(bends[cursor])
		if distance >= .876:
			break
		# Turn early on open ground, but stay on the path through a narrow gap.
		var onward := bends[cursor + 1] if cursor + 1 < bends.size() else end
		if distance > .106 and not _straight(at, onward, .124):
			break
		cursor += 1
	return bends[cursor] if cursor < bends.size() else end
