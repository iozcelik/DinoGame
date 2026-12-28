extends RefCounted

const Atlas = preload("res://game/atlas.gd")
const Zone = preload("res://game/catalog.gd").Island
const STEP := 1.25
const WIDTH := 201
const DEPTH := 161
const ORIGIN := Vector2(125, 100)
const CELL_COUNT := WIDTH * DEPTH
const WATER := .047

# Build the survey once per island. The sea and aerial routes use the same
# triangles, with different sea level, vegetation, surface and visibility.
static var surveys := {}
var heights := PackedFloat32Array()
var trails := PackedFloat32Array()
var growth := PackedFloat32Array()
var mesh := ArrayMesh.new()
var falls := Vector2.ZERO
var zone: int


func prepare(id: int):
	if surveys.has(id):
		var previous = surveys[id]
		heights = previous.heights
		growth = previous.growth
		trails = previous.trails
		mesh = previous.mesh
		return
	zone = id
	for site in Atlas.SITES[zone]:
		if site[1] == "falls":
			falls = site[0] + Vector2(0, -3)
	paths()
	heights.resize(CELL_COUNT)
	growth.resize(CELL_COUNT)
	var hills := FastNoiseLite.new()
	hills.seed = 13971 + zone * 1459
	hills.frequency = [.022, .019, .028, .025, .018][zone]
	hills.fractal_octaves = 3
	hills.fractal_gain = .385
	var green := FastNoiseLite.new()
	green.seed = 38716 + zone * 3317
	green.frequency = .051
	green.fractal_octaves = 3
	var high: float = [6.1, 10.75, 3.21, 6.51, 7.5][zone]
	var points := PackedVector3Array()
	var colors := PackedColorArray()
	var normals := PackedVector3Array()
	var indices := PackedInt32Array()
	points.resize(CELL_COUNT)
	colors.resize(CELL_COUNT)
	normals.resize(CELL_COUNT)
	for j in DEPTH:
		for i in WIDTH:
			var k := j * WIDTH + i
			var p := Vector2(i, j) * STEP - ORIGIN
			var grove := green.get_noise_2d(p.x, p.y)
			var ridge := hills.get_noise_2d(p.x, p.y)
			var coast := (p / Atlas.BOUNDS).length() + .046 * ridge + .023 * grove
			var river := _watercourse(p)
			var edge := maxf(coast - 1., (1. - river) * .066)
			var h := (.568 + .69 * ridge) * high + .274 * grove
			# The trailhead sits on a gentle rise with an open view of the first site.
			h *= .57 + .43 * smoothstep(8., 38., p.distance_to(Atlas.SPAWN))
			h *= smoothstep(.66, 2.56, river) * (1. - smoothstep(.764, 1.037, coast))
			h -= .269 * smoothstep(-.017, .038, edge)
			h -= smoothstep(.999, 1.084, coast) * 1.57
			if zone == Zone.MOUNTAINS:
				var bridge := Atlas.bridge_distance(p)
				h = lerpf(-.129, h, smoothstep(1.01, 1.62, bridge))
			heights[k] = h
			var turf := clampf(.51 + .89 * grove, 0., 1.)
			growth[k] = turf
			var shore := maxf(smoothstep(.875, 1., coast), 1. - smoothstep(.928, 1.61, river))
			var worn := 1. - smoothstep(1.19, 2.52, trails[k] + grove * .5)
			colors[k] = Color(worn, shore, turf, clampf(.42 + .63 * ridge, 0., 1.))
			points[k] = Vector3(p.x, h, p.y)
			if i > 0 and j > 0:
				indices.append_array([k - WIDTH - 1, k - WIDTH, k - 1, k - 1, k - WIDTH, k])
	for j in DEPTH:
		for i in WIDTH:
			var k := j * WIDTH + i
			var dx := heights[maxi(0, i - 1) + j * WIDTH] - heights[mini(i + 1, WIDTH - 1) + j * WIDTH]
			var dz := heights[i + WIDTH * maxi(0, j - 1)] - heights[i + WIDTH * mini(j + 1, DEPTH - 1)]
			normals[k] = Vector3(dx, STEP * 2., dz).normalized()
	var data := []
	data.resize(Mesh.ARRAY_MAX)
	data[Mesh.ARRAY_VERTEX] = points
	data[Mesh.ARRAY_NORMAL] = normals
	data[Mesh.ARRAY_COLOR] = colors
	data[Mesh.ARRAY_INDEX] = indices
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, data)
	surveys[id] = {"mesh": mesh, "heights": heights, "growth": growth, "trails": trails}


func _watercourse(p: Vector2) -> float:
	var delta := p - falls
	var lake := (delta / Vector2(11.28, 7.769)).length()
	var bed := delta.x - 11. * sin(delta.y * .047) - 2.6 * sin(delta.y * .108)
	var brook := absf(bed) / (2.029 + .52 * cos(delta.y * .21))
	if zone == Zone.MOUNTAINS:
		brook = minf(brook, absf(p.y - 1.5 - 5. * sin((p.x + 8.) * .071)) / (2.19 + .8 * cos(.15 * p.x)))
		lake = minf(lake, Atlas.bridge_distance(p))
	if zone == Zone.REEF:
		lake = minf(lake, ((p - Vector2(32, 23)) / Vector2(12, 15)).length())
	if zone == Zone.FOREST:
		lake = minf(lake, ((p - Vector2(-35, 38)) / Vector2(15, 8)).length())
	return minf(lake, maxf(-delta.y * .4, brook))


func paths():
	trails.resize(CELL_COUNT)
	trails.fill(100.)
	for line in Atlas.paths(zone):
		for n in line.size() - 1:
			var a := (line[n] + ORIGIN) / STEP
			var b := (line[n + 1] + ORIGIN) / STEP
			for j in range(floori(a.y) - 5, ceili(a.y) + 6):
				for i in range(floori(a.x) - 5, ceili(a.x) + 6):
					var k := j * WIDTH + i
					var p := Vector2(i, j)
					var foot := Geometry2D.get_closest_point_to_segment(p, a, b)
					trails[k] = minf(trails[k], p.distance_to(foot) * STEP)


func index(p: Vector2) -> int:
	var cell := (p + ORIGIN) / STEP
	return clampi(roundi(cell.y), 0, DEPTH - 1) * WIDTH + clampi(roundi(cell.x), 0, WIDTH - 1)


func sample(p: Vector2) -> float:
	# Interpolate using the very diagonal used by the visible triangles.
	var q := ((p + ORIGIN) / STEP).clamp(Vector2.ZERO, Vector2(WIDTH - 1.001, DEPTH - 1.001))
	var x := int(q.x)
	var y := int(q.y)
	var k := y * WIDTH + x
	var u := q.x - x
	var v := q.y - y
	if u + v <= 1.:
		return heights[k] * (1. - u - v) + heights[k + 1] * u + heights[k + WIDTH] * v
	return heights[k + WIDTH + 1] * (u + v - 1.) + heights[k + 1] * (1. - v) + heights[k + WIDTH] * (1. - u)
