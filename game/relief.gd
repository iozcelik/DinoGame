extends RefCounted

const Wilds = preload("res://game/wilds.gd")
const Atlas = preload("res://game/atlas.gd")
const Zone = preload("res://game/catalog.gd").Island
const STEP := 1.5
const TILE := Vector2i(60, 48)
const TILES := 6
const WIDTH := TILE.x * TILES + 1
const DEPTH := TILE.y * TILES + 1
const ORIGIN := Vector2(WIDTH - 1, DEPTH - 1) * STEP * .5
const CELL_COUNT := WIDTH * DEPTH
const WATER := .047

# Build the survey once per island. The sea and aerial routes use the same
# triangles, with different sea level, vegetation, surface and visibility.
static var surveys := {}
var heights := PackedFloat32Array()
var trails := PackedFloat32Array()
var growth := PackedFloat32Array()
var tiles: Array[ArrayMesh] = []
var falls := Vector2.ZERO
var zone: int


func prepare(id: int):
	if surveys.has(id):
		var previous = surveys[id]
		heights = previous.heights
		growth = previous.growth
		trails = previous.trails
		tiles = previous.tiles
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
			# Open meadows in the lower valleys. More pronounced ridges
			# break the horizon on the high route through the outer ring.
			h *= 1. + smoothstep(.41, .68, coast) * (.37 + .32 * grove)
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
	_clearings(points, colors)
	for j in DEPTH:
		for i in WIDTH:
			var k := j * WIDTH + i
			var dx := heights[maxi(0, i - 1) + j * WIDTH] - heights[mini(i + 1, WIDTH - 1) + j * WIDTH]
			var dz := heights[i + WIDTH * maxi(0, j - 1)] - heights[i + WIDTH * mini(j + 1, DEPTH - 1)]
			normals[k] = Vector3(dx, STEP * 2., dz).normalized()
	# Independent terrain patches let the renderer cull hills behind the
	# camera. Adjacent patches share positions and normals at every seam.
	var indices := PackedInt32Array()
	var stride := TILE.x + 1
	for j in TILE.y:
		for i in TILE.x:
			var a := j * stride + i
			indices.append_array([a, a + stride, a + 1, a + 1, a + stride, a + stride + 1])
	for z in TILES:
		for x in TILES:
			var xyz := PackedVector3Array()
			var tints := PackedColorArray()
			var slopes := PackedVector3Array()
			for row in TILE.y + 1:
				var k := (z * TILE.y + row) * WIDTH + x * TILE.x
				xyz.append_array(points.slice(k, k + stride))
				tints.append_array(colors.slice(k, k + stride))
				slopes.append_array(normals.slice(k, k + stride))
			var data := []
			data.resize(Mesh.ARRAY_MAX)
			data[Mesh.ARRAY_VERTEX] = xyz
			data[Mesh.ARRAY_NORMAL] = slopes
			data[Mesh.ARRAY_COLOR] = tints
			data[Mesh.ARRAY_INDEX] = indices
			var mesh := ArrayMesh.new()
			mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, data)
			tiles.append(mesh)
	# Bound the cache on tablets when moving through all five islands.
	if surveys.size() >= 2:
		surveys.erase(surveys.keys()[0])
	surveys[id] = {"tiles": tiles, "heights": heights, "growth": growth, "trails": trails}


# Give the herds a gently sloping, dry patch. Bake the change into both the
# render mesh and the triangles sampled for the feet and collision paths.
func _clearings(points: PackedVector3Array, colors: PackedColorArray):
	for i in Wilds.FAMILIES:
		var center := Wilds.clearing(zone, i)
		var elevation := maxf(heights[index(center)], 1.36)
		var cell := Vector2i((center + ORIGIN) / STEP)
		for z in range(cell.y - 14, cell.y + 15):
			for x in range(cell.x - 14, cell.x + 15):
				var k := z * WIDTH + x
				var delta := Vector2(x, z) * STEP - ORIGIN - center
				var weight := 1. - smoothstep(9.5, 19., delta.length())
				if weight < .001:
					continue
				var meadow := elevation + .163 * sin(.21 * delta.x + .134 * delta.y)
				heights[k] = lerpf(heights[k], meadow, .934 * weight)
				points[k].y = heights[k]
				colors[k].g *= 1. - weight
				colors[k].r *= 1. - .62 * weight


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
