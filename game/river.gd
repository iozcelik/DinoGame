extends RefCounted

# Port bits clockwise from north. Routes are handed to children scrambled,
# but each board has a verified solution and accepts any connecting path.
const PORTS := [1, 2, 4, 8]
const DELTA := [Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT]
const ROUTES := [
	[0, 1, 4, 5, 8],
	[4, 0, 1, 5, 9, 10, 6, 2, 3, 7],
	[0, 5, 10, 11, 6, 1, 2, 3, 8, 7, 12, 13, 14, 9, 4]
]
var width: int
var height := 3
var inlet: int
var outlet: int
var cells := []
var solution := []
var wet := {}
var complete := false


func _init(level: int, expedition_seed: int, previous: Array = []):
	width = 3 + level
	var rng := RandomNumberGenerator.new()
	rng.seed = expedition_seed * 413 + 17
	var path: Array = ROUTES[level].duplicate()
	if rng.randi() % 2 == 1:
		for i in path.size():
			path[i] = (height - 1 - path[i] / width) * width + path[i] % width
	if rng.randi() % 2 == 1:
		path.reverse()
		for i in path.size():
			path[i] = path[i] / width * width + width - 1 - path[i] % width
	inlet = path.front()
	outlet = path.back()
	for id in width * height:
		var n := path.find(id)
		var shape := 0
		if n >= 0:
			shape |= 8 if id == inlet else _port(id, path[n - 1])
			shape |= 2 if id == outlet else _port(id, path[n + 1])
		else:
			shape = [3, 6, 12, 9, 10, 5][rng.randi_range(0, 5)]
		solution.append(shape)
		for turn in rng.randi_range(0, 3):
			shape = rotate_shape(shape)
		cells.append(shape)
	if level == 0:
		for id in path:
			if id != path[1] and id != path[3]:
				cells[id] = solution[id]
	if valid_state(previous):
		cells = previous.duplicate()
	else:
		# Leave one wet starting tile so the direction is clear, and one
		# deliberately disconnected end even for a lucky shuffle.
		cells[inlet] = solution[inlet]
		cells[path[1]] = rotate_shape(solution[path[1]])
		cells[outlet] = rotate_shape(solution[outlet])
		while (cells[outlet] & 2) != 0:
			cells[outlet] = rotate_shape(cells[outlet])
	flow()


func valid_state(previous: Array) -> bool:
	if previous.size() != solution.size():
		return false
	for i in previous.size():
		if not previous[i] is int or previous[i] not in [3, 6, 12, 9, 10, 5]:
			return false
		if (previous[i] in [5, 10]) != (solution[i] in [5, 10]):
			return false
	return true


func _port(id: int, other: int) -> int:
	var dx := other - id
	if absi(dx) == 1:
		return 2 if dx > 0 else 8
	return 4 if dx > 0 else 1


static func rotate_shape(mask: int) -> int:
	return ((mask << 1) & 15) | (mask >> 3)


func turn(id: int):
	if complete or id < 0 or id >= cells.size():
		return
	cells[id] = rotate_shape(cells[id])
	flow()


func flow():
	wet.clear()
	complete = false
	if (cells[inlet] & 8) == 0:
		return
	var frontier := [inlet]
	while not frontier.is_empty():
		var id: int = frontier.pop_back()
		if wet.has(id):
			continue
		wet[id] = true
		if id == outlet and (cells[id] & 2) != 0:
			complete = true
		for d in 4:
			if (cells[id] & PORTS[d]) == 0:
				continue
			var p: Vector2i = Vector2i(id % width, id / width) + DELTA[d]
			if p.x < 0 or p.x >= width or p.y < 0 or p.y >= height:
				continue
			var to: int = p.x + width * p.y
			if not wet.has(to) and (cells[to] & PORTS[(d + 2) % 4]) != 0:
				frontier.push_back(to)
