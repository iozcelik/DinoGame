extends RefCounted

# The old landmarks still form the heart of each island. Outside them, even
# waypoints are animal clearings, odd ones are passes through the foothills.
const Book = preload("res://game/catalog.gd")
const Kind = Book.Friend
const BOUNDS := Vector2(250, 200)
const FAMILIES := 16
const PLACES := FAMILIES * 2
const CHAPTERS := ["tracks", "watch", "escort"]
const S = Book.S
const STEGO := S.STEGOSAURUS
const PARA := S.PARASAUROLOPHUS
const TURTLE := S.ARCHELON

# Four open islands, each with eleven new ground families, plus the original
# five. The festival repeats favourites. Gliders use the moving flocks.
const LAND := [
	[STEGO, Kind.MINNOS, Kind.BONCUK, PARA, Kind.POFUDUK, S.ALLOSAURUS, S.VELOCIRAPTOR,
	 S.DIPLODOCUS, S.ANKYLOSAURUS, S.STYRACOSAURUS, S.IGUANODON, S.CERATOSAURUS,
	 S.APATOSAURUS, S.MAIASAURA, S.COMPSOGNATHUS, S.KENTROSAURUS],
	[PARA, Kind.POFUDUK, STEGO, Kind.MINNOS, Kind.BONCUK, S.CARNOTAURUS, S.YUTYRANNUS,
	 S.DEINONYCHUS, S.ARGENTINOSAURUS, S.PACHYRHINOSAURUS, S.EDMONTONIA, S.PACHYCEPHALOSAURUS,
	 S.AMARGASAURUS, S.CHASMOSAURUS, S.ACROCANTHOSAURUS, S.COELOPHYSIS],
	[Kind.MINNOS, PARA, Kind.BONCUK, Kind.POFUDUK, STEGO, S.SPINOSAURUS, S.BARYONYX,
	 S.OURANOSAURUS, S.GALLIMIMUS, S.SALTASAURUS, S.SAUROPELTA, S.PROTOCERATOPS,
	 S.EDMONTOSAURUS, S.CAMARASAURUS, S.CORYTHOSAURUS, S.GIGANOTOSAURUS],
	[Kind.POFUDUK, STEGO, PARA, Kind.BONCUK, Kind.MINNOS, S.DILOPHOSAURUS, S.THERIZINOSAURUS,
	 S.SINOSAUROPTERYX, S.OVIRAPTOR, S.MAMENCHISAURUS, S.HUAYANGOSAURUS, S.EUOPLOCEPHALUS,
	 S.SCELIDOSAURUS, S.CENTROSAURUS, S.PSITTACOSAURUS, S.LAMBEOSAURUS],
	[Kind.BONCUK, PARA, Kind.MINNOS, STEGO, Kind.POFUDUK, S.SPINOSAURUS, S.ANKYLOSAURUS,
	 S.THERIZINOSAURUS, S.CARNOTAURUS, S.VELOCIRAPTOR, S.STYRACOSAURUS, S.LAMBEOSAURUS,
	 S.AMARGASAURUS, S.YUTYRANNUS, S.PACHYCEPHALOSAURUS, S.OURANOSAURUS]
]
const SEA := [
	TURTLE,
	Kind.KOPUK,
	Kind.MAVIS,
	TURTLE,
	Kind.KOPUK,
	Kind.MAVIS,
	TURTLE,
	Kind.KOPUK,
	Kind.MAVIS,
	TURTLE,
	Kind.KOPUK,
	Kind.MAVIS,
	TURTLE,
	Kind.KOPUK,
	Kind.MAVIS,
	Kind.KOPUK
]
static var NAMES := Book.FRIENDS.map(func(a): return a.title)
static var DETAILS := Book.Guide.PAGES.map(func(a): return a.clue)
const THEMES := [
	["Yuva yolu", "Sürü geçidi", "Yuvaya dönüş"],
	["Zirve izleri", "Dağ sakinleri", "Vadiye iniş"],
	["Kıyı izleri", "Koydaki aileler", "Koya dönüş"],
	["Gece izleri", "Orman sakinleri", "Işıklı patika"],
	["Festival izleri", "Ada sakinleri", "Buluşma yolu"]
]


static func species(zone: int, sea: bool, family: int) -> int:
	return SEA[posmod(family + 3 * zone, FAMILIES)] if sea else LAND[zone][family]


static func point(zone: int, id: int) -> Vector2:
	var angle := TAU * id / PLACES + .055 * sin(zone * 3.7 + id * 1.18) + zone * .037
	var ring := .806 if id % 2 == 0 else .452
	var radius := ring + .029 * sin(zone * 2.266 + id * 2.637)
	return Vector2.from_angle(angle) * BOUNDS * radius


static func clearing(zone: int, family: int) -> Vector2:
	return point(zone, family * 2)


static func roads(zone: int) -> Array:
	var loop := []
	var branches := []
	for i in FAMILIES:
		var p := clearing(zone, i)
		var next := clearing(zone, (i + 1) % FAMILIES)
		loop.append(p)
		branches.append([p, point(zone, i * 2 + 1), next])
	loop.append(loop.front())
	branches.append(loop)
	return branches


# Move around the coast in just one direction. Longer itineraries include
# more inland passes, without visiting the same clearing twice. Each outing
# has a stretch of signs, a succession of living families, then a reunion.
static func _leg(count: int, passes: int) -> Array:
	var leg := []
	var families := count - passes
	for i in families:
		if (i + 1) * passes / families > i * passes / families:
			leg.append(2 * i + 1)
		leg.append(2 * i + 2)
	return leg


static func _observations(count: int) -> int:
	return 2 if count <= 6 else (3 if count < 11 else 4)


static func _itinerary(count: int) -> Array:
	var watch := _observations(count)
	var outward := (count - watch) / 2
	var home := count - watch - outward
	var passes := maxi(count - FAMILIES, roundi((outward + home) * .26))
	var a := _leg(outward, passes / 2)
	var b := _leg(home, passes - passes / 2)
	a.reverse()
	var ids := []
	for point_id in a:
		ids.append(-point_id)
	for i in watch:
		ids.append(i * 2)
	for point_id in b:
		ids.append(2 * (watch - 1) + point_id)
	# Enter through a pass instead of sending children straight from the
	# island centre to the sea. Each waypoint then has a new view.
	ids[0] += 1 if ids[1] - ids[0] == 2 else -1
	var origin: int = ids[0] - 1
	for i in ids.size():
		ids[i] = posmod(ids[i] - origin, PLACES)
	return ids


static func plan(zone: int, start: Vector2, finish: Vector2, distance: float, direction: int) -> Array:
	var best := INF
	var result := []
	var points := PackedVector2Array()
	for i in PLACES:
		points.append(point(zone, i))
	# Compare entry and exit legs as well as the full distance. Prefer a
	# nearby return to the next story objective over a long empty crossing.
	for n in range(6, 29):
		var offsets := _itinerary(n)
		for side in [direction, -direction]:
			for sector in range(0, PLACES, 2):
				var entrance := start.distance_to(points[posmod(sector + side, PLACES)])
				var end := posmod(sector + offsets.back() * side, PLACES)
				var exit_leg := finish.distance_to(points[end])
				var penalty := maxf(.0, exit_leg - 158.) * 1.56 + entrance * .25 + exit_leg * .121
				penalty += maxf(.0, entrance - 139.) * 1.56
				if side != direction:
					penalty += 8.
				if penalty > best:
					continue
				var previous := start
				var length := exit_leg
				for offset in offsets:
					var next := points[posmod(sector + offset * side, PLACES)]
					length += previous.distance_to(next)
					previous = next
				var error := absf(length - distance) + penalty
				if error < best:
					best = error
					result = []
					for offset in offsets:
						result.append(posmod(sector + offset * side, PLACES))
	return result


static func valid(plan_ids) -> bool:
	if not (plan_ids is Array) or plan_ids.size() < 6 or plan_ids.size() > 28:
		return false
	var seen := {}
	for id in plan_ids:
		if not (id is int) or id < 0 or id >= PLACES or seen.has(id):
			return false
		seen[id] = true
	for chapter in ["watch", "escort"]:
		var ids := segment(plan_ids, chapter)
		if ids.back() % 2:
			return false
		if chapter == "watch":
			for id in ids:
				if id % 2:
					return false
	return true


static func segment(plan_ids: Array, chapter: String) -> Array:
	var watch := _observations(plan_ids.size())
	var first := (plan_ids.size() - watch) / 2
	match chapter:
		"tracks":
			return plan_ids.slice(0, first)
		"watch":
			return plan_ids.slice(first, first + watch)
		"escort":
			return plan_ids.slice(first + watch)
	return []
