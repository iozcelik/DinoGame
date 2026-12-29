extends RefCounted

# Coordinates are in the same world units as the player's stride. The camera,
# minimap, paths and collection routes all use this one survey of the islands.
const Wilds = preload("res://game/wilds.gd")
const BOUNDS := Wilds.BOUNDS
const SPAWN := Vector2(0, 30)
const STAGE := Vector2(0, -54)
const CROSSING := Vector2(-8, 1.5)
const POOL := Vector2(4.7, 7.8)
const DISCOVERY_RADIUS := 6.5
const SIGHTS := 6
const TOTAL := SIGHTS + Wilds.FAMILIES
const SITES := [
	[
		[Vector2(0, -8), "falls", "Saklı Şelale"],
		[Vector2(61, -38), "arch", "Kaya Kemeri"],
		[Vector2(79, 24), "nest", "Yuva Tepesi"],
		[Vector2(-8, 68), "grove", "Eğrelti Bahçesi"],
		[Vector2(-76, 24), "herd", "Sürü Çayırı"],
		[Vector2(-58, -46), "pines", "Dev Ağaçlar"],
	],
	[
		[Vector2(11, -16), "arch", "Gökkuşağı Geçidi"],
		[Vector2(52, -51), "peak", "Dumanlı Zirve"],
		[Vector2(81, 9), "pillars", "Bazalt Kuleleri"],
		[Vector2(16, 65), "nest", "Rüzgârlı Yuva"],
		[Vector2(-71, 36), "pines", "Çam Sırtı"],
		[Vector2(-73, -31), "falls", "İkiz Çağlayan"],
	],
	[
		[Vector2(-6, 0), "grove", "Sahil Korusu"],
		[Vector2(45, -53), "falls", "Turkuaz Koy"],
		[Vector2(76, 23), "arch", "Dalga Kemeri"],
		[Vector2(21, 64), "shell", "Kabuk Kumsalı"],
		[Vector2(-64, 44), "nest", "Kum Yuvaları"],
		[Vector2(-78, -24), "pillars", "Gelgit Kayaları"],
	],
	[
		[Vector2(1, -9), "pines", "Ulu Orman"],
		[Vector2(69, -39), "glow", "Ateş Böceği Vadisi"],
		[Vector2(79, 28), "grove", "Yosun Bahçesi"],
		[Vector2(8, 67), "falls", "Ay Işığı Şelalesi"],
		[Vector2(-72, 29), "arch", "Alacakaranlık Geçidi"],
		[Vector2(-62, -43), "nest", "Sessiz Yuvalar"],
	],
	[
		[Vector2(0, -13), "herd", "Buluşma Çayırı"],
		[Vector2(66, -43), "pines", "Altın Koru"],
		[Vector2(81, 15), "falls", "Büyük Şelale"],
		[Vector2(24, 65), "arch", "Gün Batımı Kemeri"],
		[Vector2(-63, 45), "peak", "Eski Yanardağ"],
		[Vector2(-69, -32), "glow", "Fener Vadisi"],
	],
]
const REEFS := [
	["reef", "Mercan Bahçesi"],
	["cave", "Mavi Tünel"],
	["kelp", "Yosun Ormanı"],
	["shoal", "Balık Geçidi"],
	["ammonite", "Sarmal Koy"],
	["vents", "Kabarcık Bacaları"]
]
const NOTES := {
	"falls": "Akan su kayaları yavaşça aşındırır. Şelalenin dibindeki havuzu bulabilir misin?",
	"arch": "Su ve rüzgâr zamanla yumuşak kayayı aşındırıp bir kemer oluşturabilir.",
	"nest": "Dinozorlar yumurtadan çıkardı. Bazı türler yuvalarını yan yana kurardı.",
	"grove": "Eğrelti otları çiçek açmaz. Yapraklarının altında küçük sporlar oluşur.",
	"herd": "Yan yana uzanan ayak izleri, bazı dinozorların birlikte yürüdüğünü gösteriyor.",
	"pines": "İğne yapraklı ağaçlar dinozorlarla aynı dönemde de ormanlar oluştururdu.",
	"peak": "Yanardağlardan çıkan lav soğuyunca katı kayaya dönüşür.",
	"pillars": "Sıcak lav yavaş soğurken çatlayabilir. Böylece taş sütunlar oluşur.",
	"shell": "Bazı kumsallardaki kum taneleri, dalgaların parçaladığı küçücük kabuklardır.",
	"glow": "Ateş böcekleri kendi ışıklarını üretir. Birbirlerine ışıkla işaret verirler.",
	"reef": "Mercanlar küçük hayvanlardan oluşur. Aralarında pek çok canlı saklanır.",
	"cave": "Su, kayaların çatlaklarını genişleterek geçitler açabilir.",
	"kelp": "Deniz yosunları güneş ışığıyla kendi besinlerini üretir.",
	"shoal": "Balıklar birlikte yüzerken neredeyse aynı anda yön değiştirebilir.",
	"ammonite": "Ammonitler denizlerde yaşardı. Çoğunun sarmal biçimli bir kabuğu vardı.",
	"vents": "Deniz tabanındaki çatlaklardan çıkan gazlar, kabarcıklar hâlinde yükselir.",
}


static func site(zone: int, sea: bool, id: int) -> Array:
	if id >= SIGHTS:
		var kind := Wilds.species(zone, sea, id - SIGHTS)
		return [Wilds.clearing(zone, id - SIGHTS), "animal%d" % kind, Wilds.NAMES[kind]]
	var data: Array = SITES[zone][id]
	if sea:
		var sea_site: Array = REEFS[(id + zone) % REEFS.size()]
		return [data[0], sea_site[0], sea_site[1]]
	return data


static func limit(p: Vector2) -> Vector2:
	return (p / BOUNDS).limit_length(.98) * BOUNDS


static func bridge_distance(p: Vector2) -> float:
	return ((p - CROSSING) / POOL).length()


static func roads(zone: int) -> Array:
	var p := []
	for s in SITES[zone]:
		p.append(s[0])
	var routes := [
		[SPAWN, Vector2(-4, 20), Vector2(-1, 12), p[0]],
		[SPAWN, Vector2(25, 33), Vector2(51, 25), p[2], Vector2(75, -8), p[1], Vector2(29, -46), STAGE, p[5]],
		[p[1], Vector2(36, -29), Vector2(17, -18), p[0], Vector2(-23, -7), Vector2(-49, -23), p[5]],
		[p[5], Vector2(-79, -4), p[4], Vector2(-47, 43), Vector2(-21, 36), SPAWN, p[3]],
		[p[2], Vector2(57, 44), p[3], Vector2(-38, 55), p[4]],
		[Vector2(-21, 36), Vector2(-17, 25), Vector2(-8, 10), Vector2(-8, -7), Vector2(-17, -28), STAGE]
	]
	routes.append_array(Wilds.roads(zone))
	# Connect the old trails to the foothills at the nearest pass.
	for site in [p[1], p[2], p[3], p[4], p[5], STAGE]:
		var nearest := Vector2.INF
		for i in range(1, Wilds.PLACES, 2):
			var q := Wilds.point(zone, i)
			if site.distance_squared_to(q) < site.distance_squared_to(nearest):
				nearest = q
		routes.append([site, nearest])
	return routes


# A path gets the same gentle bends in the atlas and in the 3D world.
static func paths(zone: int) -> Array[PackedVector2Array]:
	var lines: Array[PackedVector2Array] = []
	for route in roads(zone):
		var line := PackedVector2Array()
		for i in route.size() - 1:
			var a: Vector2 = route[i]
			var b: Vector2 = route[i + 1]
			var side := (b - a).orthogonal().normalized()
			var length := b.distance_to(a)
			var steps := maxi(1, ceili(length / 3.0))
			for j in steps:
				var t := float(j) / steps
				var twist := 0.0 if a.x == -8 and b.x == -8 else sin(t * PI) * cos(4 * t + i) * length * .067
				line.append(a.lerp(b, t) + side * twist)
		line.append(route.back())
		lines.append(line)
	return lines
