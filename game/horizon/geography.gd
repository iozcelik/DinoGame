extends RefCounted

# A tile is 64 m wide. Heights depend on integer lattice coordinates, never
# on the order in which the player visits tiles or on a large world float.
const SIDE := 64
const HALF := SIDE / 2
const STEP := 2
const QUADS := SIDE / STEP
const WIDTH := QUADS + 1
const BORDER := WIDTH + 2
const REGION := SIDE * 2
const POOL := Vector2(-16, 1)
const NAMES := ["Kemer Vadisi", "Kızıl Kanyon", "Su Bahçesi", "Sis Ormanı", "Bazalt Tepeleri", "Yuva Ovası"]
const REEFS := ["Mercan Geçidi", "Batık Kanyon", "İnci Koyu", "Yosun Ormanı", "Işık Bacaları", "Kum Bahçesi"]
const SYMBOLS := ["land", "track", "drop", "leaf", "twinkle", "egg"]
const STONES := [Color("827e6d"), Color("b46945"), Color("948776"), Color("6a6860"), Color("665f59"), Color("ac9369")]
const WATER := .047

var key: Vector2i
var heights := PackedFloat32Array()
var vertices := PackedVector3Array()
var normals := PackedVector3Array()
var tints := PackedColorArray()
var zones := PackedVector2Array()
var sea := false
var row := 0
var stations := {}
var _gradients := {}


static func title(biome: int, submerged: bool) -> String:
	return REEFS[biome] if submerged else NAMES[biome]


static func shift(p: Vector2) -> Vector2i:
	return Vector2i(((p + Vector2.ONE * HALF) / SIDE).floor())


static func district(cell: Vector2i, at: Vector2) -> Vector2i:
	var center := cell + Vector2i((at / SIDE + Vector2.ONE).floor())
	return Vector2i(center.x >> 1, center.y >> 1)


static func seed_of(location: Vector2i, salt: int) -> int:
	return hash(Vector3i(location.x, location.y, salt))


static func biome(id: Vector2i) -> int:
	# Six different first excursions within a short walk of the nest.
	if id == Vector2i.ZERO:
		return 0
	if id == Vector2i.UP:
		return 1
	if id == Vector2i.LEFT:
		return 2
	if id == Vector2i.RIGHT:
		return 3
	if id == Vector2i.DOWN:
		return 4
	if id == Vector2i(1, -1) or id == Vector2i(-1, 1):
		return 5
	return posmod(seed_of(id, 4951), NAMES.size())


static func landmark(id: Vector2i, relative_to: Vector2i) -> Vector2:
	var offset := Vector2(0., -21.)
	if id != Vector2i.ZERO:
		offset = Vector2(posmod(seed_of(id, 18), 35) - 17, posmod(seed_of(id, 857), 35) - 17)
	return Vector2(id * 2 - relative_to) * SIDE + offset


func _init(tile: Vector2i, submerged: bool):
	key = tile
	sea = submerged
	heights.resize(BORDER * BORDER)
	vertices.resize(WIDTH * WIDTH)
	normals.resize(WIDTH * WIDTH)
	tints.resize(WIDTH * WIDTH)
	zones.resize(WIDTH * WIDTH)


# Bilinear value noise with Hermite interpolation. Cache each corner once
# per tile. No global table accumulates when children keep travelling.
func wave(x: int, z: int, power: int, salt: int) -> float:
	var size := 1 << power
	var u := float(x & (size - 1)) / size
	var v := float(z & (size - 1)) / size
	u *= u * (3. - 2. * u)
	v *= v * (3. - 2. * v)
	var cell := Vector3i(x >> power, z >> power, salt)
	if not _gradients.has(cell):
		const R := 1. / 32767.5
		_gradients[cell] = Vector4(
			(hash(cell) & 65535) * R - 1.,
			(hash(cell + Vector3i.RIGHT) & 65535) * R - 1.,
			(hash(cell + Vector3i.UP) & 65535) * R - 1.,
			(hash(cell + Vector3i(1, 1, 0)) & 65535) * R - 1.
		)
	var field: Vector4 = _gradients[cell]
	return lerpf(lerpf(field.x, field.y, u), lerpf(field.z, field.w, u), v)


func _sample(i: int, j: int):
	var lx := (i - 1) * STEP - HALF
	var lz := (j - 1) * STEP - HALF
	var x := key.x * SIDE + lx
	var z := key.y * SIDE + lz
	var id := Vector2i((x + SIDE) >> 7, (z + SIDE) >> 7)
	if not stations.has(id):
		stations[id] = [biome(id), landmark(id, key)]
	var station: Array = stations[id]
	var kind: int = station[0]
	var p := Vector2(lx, lz) - Vector2(station[1])
	var edge := mini(64 - absi(((x + SIDE) & 127) - 64), 64 - absi(((z + SIDE) & 127) - 64))
	var interior := smoothstep(0., 23., edge)
	var open := smoothstep(23., 39., p.length())
	var hill := wave(x, z, 5, 777)
	var green := wave(x, z, 4, 491)
	var detail := wave(x, z, 3, 125)
	var pebble := wave(x, z, 2, 735)
	var mountain := wave(x, z, 6, 918)
	# A continuous river can cross many tile borders. Wide fords are
	# shallow enough for the smallest land hatchling.
	var river := absf(float((x + 128) & 255) - 128. - 62. - 26. * wave(0, z, 6, 781) - 7. * hill)
	var bed := smoothstep(2.8 + green * 2.1, 15. + green * 3., river)
	var rough := 1.77 * hill + .32 * green + .18 * detail + .065 * pebble
	var height := 3.6 + rough + 3.2 * mountain
	var ridges := smoothstep(.07, .88, mountain * .84 + hill * .47 + .073 * detail)
	height += 8.7 * ridges
	var dry := .0
	match kind:
		1:
			height += interior * (1.21 + 9.5 * smoothstep(-.25, .59, hill + .19 * green))
			dry = .95
		2:
			height = lerpf(height, .71 + rough + 1.8 * mountain, interior)
		3:
			height += interior * green * .843
		4:
			height += interior * (2.1 + 12.6 * smoothstep(-.64, .82, hill - .23 * detail))
			dry = .44
		5:
			height = lerpf(height, 2. + rough + mountain, interior * .74)
			dry = .27
	height = lerpf(-.32, maxf(height, -.32), bed)
	var pool := (p - POOL).length() + .42 * detail
	var coast := smoothstep(4.7, 8.4, pool)
	var garden := lerpf(-.27, .77 + .17 * green + .13 * detail, coast)
	height = lerpf(garden, height, open)
	if id == Vector2i.ZERO:
		# The neighbour also samples points two metres inside the starting
		# cell to derive edge normals. Both use the same global clearing.
		var clearing := smoothstep(13., 31., Vector2(x, z).length())
		height = lerpf(garden, height, clearing)
	if sea:
		height = height * .65 + .36 * detail * open
	heights[i + j * BORDER] = height
	if i == 0 or j == 0 or i > WIDTH or j > WIDTH:
		return
	var k := i - 1 + (j - 1) * WIDTH
	vertices[k] = Vector3(lx, height, lz)
	var shore := 1. - smoothstep(.09, .68, height)
	var path := 1. - smoothstep(.74, 2.65, absf(hill * 11. + 1.24 * green + .58 * detail))
	var pasture := smoothstep(-.87, .86, green * .72 + .53 * detail + .25 * pebble)
	var moss := clampf(maxf(path, dry * interior) - pebble * .129, 0., 1.)
	tints[k] = Color(moss, shore, pasture, .55 + mountain * .26 + green * .22)
	zones[k] = Vector2(kind, interior)


func fill(rows := BORDER) -> bool:
	var end := mini(row + rows, BORDER)
	for j in range(row, end):
		for i in BORDER:
			_sample(i, j)
	row = end
	if row < BORDER:
		return false
	for j in WIDTH:
		for i in WIDTH:
			var k := i + 1 + (j + 1) * BORDER
			var dx := heights[k - 1] - heights[k + 1]
			var dz := heights[k - BORDER] - heights[k + BORDER]
			normals[j * WIDTH + i] = Vector3(dx, STEP * 2., dz).normalized()
	_gradients.clear()
	return true


static func triangles() -> PackedInt32Array:
	var indices := PackedInt32Array()
	for j in QUADS:
		for i in QUADS:
			var a := j * WIDTH + i
			indices.append_array([a, a + WIDTH, a + 1, a + 1, a + WIDTH, a + WIDTH + 1])
	return indices


func mesh(indices: PackedInt32Array) -> ArrayMesh:
	var data := []
	data.resize(Mesh.ARRAY_MAX)
	data[Mesh.ARRAY_VERTEX] = vertices
	data[Mesh.ARRAY_NORMAL] = normals
	data[Mesh.ARRAY_INDEX] = indices
	data[Mesh.ARRAY_TEX_UV] = zones
	return preload("res://game/clay.gd").tinted_mesh(data, tints)


# Triangular interpolation uses the same diagonal as the render mesh.
func sample(p: Vector2) -> float:
	var q := ((p + Vector2.ONE * HALF) / STEP).clampf(-.999, QUADS + .999)
	var x := floori(q.x)
	var z := floori(q.y)
	var k := x + 1 + (z + 1) * BORDER
	var u := q.x - x
	var v := q.y - z
	if u + v <= 1.:
		return heights[k] * (1. - u - v) + heights[k + 1] * u + heights[k + BORDER] * v
	return heights[k + BORDER + 1] * (u + v - 1.) + heights[k + 1] * (1. - v) + heights[k + BORDER] * (1. - u)


# Sample one integer point beyond the loaded tiles for the outer rim
# of the map. This uses the same relief function without making a mesh.
func probe(p: Vector2) -> float:
	var q := Vector2i(((p + Vector2.ONE * HALF) / STEP).round())
	_sample(q.x + 1, q.y + 1)
	return heights[q.x + 1 + (q.y + 1) * BORDER]


func finish():
	vertices.clear()
	normals.clear()
	tints.clear()
	zones.clear()
	stations.clear()
