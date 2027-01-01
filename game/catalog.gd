extends RefCounted

const Guide = preload("res://game/bestiary.gd")
const S = Guide.Species
const G = Guide.Group
const COUNT := Guide.COUNT

enum Habitat { LAND, AIR, SEA }
enum Friend { MINNOS, KANAT, KOPUK, BONCUK, POFUDUK, MAVIS }
enum Island { VALLEY, MOUNTAINS, REEF, FOREST, FESTIVAL }
const PACE := [5.19, 10.48, 7.63, 7.34, 5.65, 8.53]

# The six original actors define the six sets of controls, ability rules
# and tutorial recordings. Species id and play style must remain independent.
const ORDER := [Friend.BONCUK, Friend.KANAT, Friend.KOPUK, Friend.MINNOS, Friend.POFUDUK, Friend.MAVIS]
const ABILITIES := [
	{
		"name": "Minnoş",
		"skill": "Yüksek dal",
		"icon": "neck",
		"use": "Uzun boynunla uzaktaki yapraklara ve yüksek hedeflere eriş.",
		"duration": 6.0,
		"recovery": 11.0,
		"mode": Habitat.LAND,
		"fact": "Uzun boynumla ağaçların tepesindeki yapraklara uzanabilirdim. Ön bacaklarım arka bacaklarımdan uzundu."
	},
	{
		"name": "Kanat",
		"skill": "Süzül",
		"icon": "glide",
		"use": "Sıcak havayla yüksel. Vadinin üzerinden hızla süzül.",
		"duration": 7.0,
		"recovery": 12.0,
		"mode": Habitat.AIR,
		"fact":
		"Ben uçan bir sürüngendim. Uzun bir baş ibiğim ve dişsiz bir gagam vardı. Kanatlarımı açıp denizin üzerinde süzülürdüm."
	},
	{
		"name": "Köpük",
		"skill": "Usta dalış",
		"icon": "dive",
		"use": "Dört yüzgeçle derine in. Dar yerlerde hızla yön değiştir.",
		"duration": 7.0,
		"recovery": 11.0,
		"mode": Habitat.SEA,
		"fact": "Denizde yaşayan bir sürüngendim. Dört yüzgecimle yüzer, nefes almak için suyun yüzeyine çıkardım."
	},
	{
		"name": "Boncuk",
		"skill": "Koku izi",
		"icon": "scent",
		"use": "Havayı kokla. En yakın hedefin izini gör ve hızlan.",
		"duration": 7.0,
		"recovery": 13.0,
		"mode": Habitat.LAND,
		"fact": "Koku duyum çok güçlüydü. İki bacağımın üzerinde yürürken uzun kuyruğum dengemi korumama yardım ederdi."
	},
	{
		"name": "Pofuduk",
		"skill": "Güçlü itiş",
		"icon": "push",
		"use": "Başını eğ ve yolunu kapatan kütükleri kenara it.",
		"duration": 6.0,
		"recovery": 9.0,
		"mode": Habitat.LAND,
		"fact": "Üç boynuzum vardı. Başımın arkasındaki geniş kemikli yakayı gördün mü? Bitkileri gagamla koparırdım."
	},
	{
		"name": "Maviş",
		"skill": "Kuyruk gücü",
		"icon": "fluke",
		"use": "Güçlü kuyruğunla akıntıyı aş. Hedefe doğru hızla yüz.",
		"duration": 6.0,
		"recovery": 10.0,
		"mode": Habitat.SEA,
		"fact": "Ben de bir deniz sürüngeniydim. Suda ilerlemek için güçlü kuyruğumu sağa sola sallardım."
	},
]

# Colour studies in order of the stable ids. These are artistic choices,
# never displayed as fossil evidence. The third colour highlights a crest.
const HUES := [
	[Color("887e59"), Color("424832"), Color("b87040")],  # Brachiosaurus
	[Color("997456"), Color("493831"), Color("b55934")],  # Pteranodon
	[Color("60888c"), Color("293f4b"), Color("b3d3c3")],  # Plesiosaurus
	[Color("937651"), Color("453e30"), Color("be8f5a")],  # Tyrannosaurus
	[Color("787767"), Color("3f4640"), Color("c99550")],  # Triceratops
	[Color("52777b"), Color("223640"), Color("64a599")],  # Mosasaurus
	[Color("7e7855"), Color("484833"), Color("b85938")],  # Stegosaurus
	[Color("ae7952"), Color("4d3833"), Color("b45735")],  # Parasaurolophus
	[Color("73948a"), Color("243f40"), Color("baa77b")],  # Archelon
	[Color("897454"), Color("373c2e"), Color("b45131")],  # Allosaurus
	[Color("965038"), Color("422921"), Color("d49453")],  # Carnotaurus
	[Color("55716b"), Color("2b3735"), Color("c36c38")],  # Spinosaurus
	[Color("838567"), Color("343831"), Color("cf913f")],  # Baryonyx
	[Color("736857"), Color("312f2d"), Color("b08c6c")],  # Giganotosaurus
	[Color("7b8e72"), Color("3b5042"), Color("c4572c")],  # Dilophosaurus
	[Color("936443"), Color("41342a"), Color("c18c50")],  # Ceratosaurus
	[Color("726e56"), Color("353326"), Color("ab6035")],  # Acrocanthosaurus
	[Color("968373"), Color("483533"), Color("dcb177")],  # Yutyrannus
	[Color("996c48"), Color("4c372d"), Color("d69a5c")],  # Velociraptor
	[Color("636c64"), Color("292e32"), Color("b76438")],  # Deinonychus
	[Color("3d5160"), Color("1c1f2c"), Color("506b70")],  # Microraptor
	[Color("bd7147"), Color("693726"), Color("e8bf87")],  # Sinosauropteryx
	[Color("836f58"), Color("41342f"), Color("c17733")],  # Oviraptor
	[Color("b09a6b"), Color("544831"), Color("e8c17b")],  # Gallimimus
	[Color("798781"), Color("343f3a"), Color("bf7e4d")],  # Therizinosaurus
	[Color("898157"), Color("46411e"), Color("a96732")],  # Compsognathus
	[Color("aa875a"), Color("60432b"), Color("cf9b59")],  # Coelophysis
	[Color("6a7b68"), Color("334638"), Color("a49764")],  # Diplodocus
	[Color("88795b"), Color("484431"), Color("c1996e")],  # Apatosaurus
	[Color("95664b"), Color("3d3832"), Color("d39853")],  # Amargasaurus
	[Color("767364"), Color("3e3831"), Color("b19772")],  # Argentinosaurus
	[Color("7c8759"), Color("41472e"), Color("b87638")],  # Camarasaurus
	[Color("a18560"), Color("54402c"), Color("c69957")],  # Mamenchisaurus
	[Color("8d6950"), Color("4b3f37"), Color("c49b66")],  # Saltasaurus
	[Color("6f7051"), Color("454333"), Color("c5914f")],  # Kentrosaurus
	[Color("9a744b"), Color("57382a"), Color("a84927")],  # Huayangosaurus
	[Color("6f7257"), Color("394338"), Color("ab9a69")],  # Ankylosaurus
	[Color("927651"), Color("5a412c"), Color("cfb481")],  # Euoplocephalus
	[Color("965c3d"), Color("4a3429"), Color("c9a26c")],  # Edmontonia
	[Color("657467"), Color("334439"), Color("bb975b")],  # Sauropelta
	[Color("a38b60"), Color("4d4635"), Color("c19957")],  # Scelidosaurus
	[Color("a46948"), Color("49332d"), Color("c2884a")],  # Styracosaurus
	[Color("617966"), Color("354038"), Color("b55534")],  # Centrosaurus
	[Color("b18a5e"), Color("604433"), Color("c39051")],  # Protoceratops
	[Color("916b51"), Color("483833"), Color("d8a251")],  # Chasmosaurus
	[Color("747269"), Color("353c40"), Color("b18a58")],  # Pachyrhinosaurus
	[Color("ae7d4c"), Color("493325"), Color("d19353")],  # Psittacosaurus
	[Color("81845d"), Color("42492e"), Color("9f7a4b")],  # Iguanodon
	[Color("a17c4f"), Color("654337"), Color("b26038")],  # Ouranosaurus
	[Color("788365"), Color("2f4438"), Color("c15832")],  # Corythosaurus
	[Color("7a6f58"), Color("3b433c"), Color("d47e41")],  # Edmontosaurus
	[Color("7f7259"), Color("414039"), Color("bb5d39")],  # Lambeosaurus
	[Color("ac8356"), Color("523627"), Color("b97546")],  # Maiasaura
	[Color("89654b"), Color("442e22"), Color("d5aa70")],  # Pachycephalosaurus
]
static var FRIENDS := _register()
static var TRAVEL_SPEED := FRIENDS.map(func(a): return a.speed)
static var MENU := _order()
static var MEASURES := Guide.PAGES.map(func(p): return p.meters)
static var AGE := Guide.PAGES.map(func(p): return p.period)
static var FOOD := Guide.PAGES.map(func(p): return p.food)


static func _order() -> Array:
	# The first six slots stay exactly where returning players left them.
	var ids := ORDER.duplicate()
	ids.append_array([
		S.SPINOSAURUS, S.VELOCIRAPTOR, S.ANKYLOSAURUS, S.MICRORAPTOR, S.DIPLODOCUS, S.STYRACOSAURUS,
		S.STEGOSAURUS, S.PARASAUROLOPHUS, S.ARCHELON, S.CARNOTAURUS, S.THERIZINOSAURUS, S.IGUANODON
	])
	for i in COUNT:
		if i not in ids:
			ids.append(i)
	return ids


static func _style(id: int) -> int:
	if id < ABILITIES.size():
		return id
	if id == S.ARCHELON:
		return Friend.KOPUK
	if id == S.MICRORAPTOR:
		return Friend.KANAT
	if Guide.PAGES[id].group == G.NECK:
		return Friend.MINNOS
	if Guide.PAGES[id].group in [G.HUNTER, G.RUNNER, G.DOME] or id == S.PSITTACOSAURUS:
		return Friend.BONCUK
	return Friend.POFUDUK


static func _register() -> Array:
	var result := []
	for id in COUNT:
		var style := _style(id)
		var data: Dictionary = ABILITIES[style].duplicate()
		var page: Dictionary = Guide.PAGES[id]
		data.style = style
		data.species = Guide.scientific(id)
		data.title = Guide.title(id)
		data.color = HUES[id][0]
		data.mark = HUES[id][1]
		data.speed = PACE[style]
		var plant: bool = page.group in [G.NECK, G.ARMOR, G.FRILL, G.BEAK, G.DOME]
		plant = plant or id in [S.THERIZINOSAURUS, S.OVIRAPTOR, S.GALLIMIMUS]
		data.meal = "fronds" if plant else "snack"
		if page.group == G.OTHER or id in [S.SPINOSAURUS, S.BARYONYX]:
			data.meal = "fish"
		if id >= ABILITIES.size():
			data.name = page.epithet
			data.fact = page.clue + " " + page.note
			# Lighter runners move a little faster on a route, larger walkers
			# get longer bursts. The route planner uses the actual walk speed.
			var weight := clampf(page.meters / 18., 0., 1.)
			data.speed *= lerpf(1.045, .968, weight)
			data.duration += snappedf((weight - .3) * 1.7, .1)
			data.recovery += snappedf((weight - .4) * 1.35, .1)
			if style == Friend.POFUDUK:
				data.use = "Kütüğe yaklaş ve onu yolun dışına doğru it."
			if id == S.MICRORAPTOR:
				data.use = "Dört tüylü kanadını aç. Hava akımıyla yüksel ve süzül."
		result.append(data)
	return result


static func measure(id: int) -> String:
	return Guide.length_text(id)


const HABITATS := ["Kara", "Hava", "Su"]
const NAMES := ["Yeşil Vadi", "Gökkuşağı Dağları", "Mercan Krallığı", "Işıltılı Orman", "Dino Festivali"]
const GEMS := [Color("4ddd7c"), Color("ff596b"), Color("3fc5f3"), Color("b884ff"), Color("ffca30")]
const GIFTS := ["Çiçek", "Gözlük", "Denizci şapkası", "Yıldız", "Taç"]
const PAINTS := [
	[Color("ab745b"), Color("533830")],
	[Color("be9d63"), Color("6d4d32")],
	[Color("8a9773"), Color("424b3f")],
	[Color("73848b"), Color("33404d")],
]


static func palette(friend: int, paint: int) -> Array:
	if paint == 0:
		return [FRIENDS[friend].color, FRIENDS[friend].mark]
	return PAINTS[paint - 1]
