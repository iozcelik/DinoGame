extends RefCounted

enum Habitat { LAND, AIR, SEA }
enum Friend { MINNOS, KANAT, KOPUK, BONCUK, POFUDUK, MAVIS }
enum Island { VALLEY, MOUNTAINS, REEF, FOREST, FESTIVAL }
const TRAVEL_SPEED := [5.19, 10.48, 7.63, 7.34, 5.65, 8.53]

# The enum indexes saved games, voice clips and wardrobe items. Change display order here only.
const ORDER := [Friend.BONCUK, Friend.KANAT, Friend.KOPUK, Friend.MINNOS, Friend.POFUDUK, Friend.MAVIS]
const FRIENDS := [
	{
		"name": "Minnoş",
		"species": "Brachiosaurus",
		"title": "Brachiosaurus",
		"skill": "Yüksek dal",
		"icon": "neck",
		"use": "Uzun boynunla uzaktaki yapraklara ve yüksek hedeflere eriş.",
		"duration": 6.0,
		"recovery": 11.0,
		"mode": Habitat.LAND,
		"color": Color("887e59"),
		"mark": Color("424832"),
		"fact": "Uzun boynumla ağaçların tepesindeki yapraklara uzanabilirdim. Ön bacaklarım arka bacaklarımdan uzundu."
	},
	{
		"name": "Kanat",
		"species": "Pteranodon",
		"title": "Pteranodon",
		"skill": "Süzül",
		"icon": "glide",
		"use": "Sıcak havayla yüksel. Vadinin üzerinden hızla süzül.",
		"duration": 7.0,
		"recovery": 12.0,
		"mode": Habitat.AIR,
		"color": Color("997456"),
		"mark": Color("493831"),
		"fact":
		"Ben uçan bir sürüngendim. Uzun bir baş ibiğim ve dişsiz bir gagam vardı. Kanatlarımı açıp denizin üzerinde süzülürdüm."
	},
	{
		"name": "Köpük",
		"species": "Plesiosaurus",
		"title": "Plesiosaurus",
		"skill": "Usta dalış",
		"icon": "dive",
		"use": "Dört yüzgeçle derine in. Dar yerlerde hızla yön değiştir.",
		"duration": 7.0,
		"recovery": 11.0,
		"mode": Habitat.SEA,
		"color": Color("60888c"),
		"mark": Color("293f4b"),
		"fact": "Denizde yaşayan bir sürüngendim. Dört yüzgecimle yüzer, nefes almak için suyun yüzeyine çıkardım."
	},
	{
		"name": "Boncuk",
		"species": "Tyrannosaurus rex",
		"title": "T. rex",
		"skill": "Koku izi",
		"icon": "scent",
		"use": "Havayı kokla. En yakın hedefin izini gör ve hızlan.",
		"duration": 7.0,
		"recovery": 13.0,
		"mode": Habitat.LAND,
		"color": Color("937651"),
		"mark": Color("453e30"),
		"fact": "Koku duyum çok güçlüydü. İki bacağımın üzerinde yürürken uzun kuyruğum dengemi korumama yardım ederdi."
	},
	{
		"name": "Pofuduk",
		"species": "Triceratops",
		"title": "Triceratops",
		"skill": "Güçlü itiş",
		"icon": "push",
		"use": "Başını eğ ve yolunu kapatan kütükleri kenara it.",
		"duration": 6.0,
		"recovery": 9.0,
		"mode": Habitat.LAND,
		"color": Color("787767"),
		"mark": Color("3f4640"),
		"fact": "Üç boynuzum vardı. Başımın arkasındaki geniş kemikli yakayı gördün mü? Bitkileri gagamla koparırdım."
	},
	{
		"name": "Maviş",
		"species": "Mosasaurus",
		"title": "Mosasaurus",
		"skill": "Kuyruk gücü",
		"icon": "fluke",
		"use": "Güçlü kuyruğunla akıntıyı aş. Hedefe doğru hızla yüz.",
		"duration": 6.0,
		"recovery": 10.0,
		"mode": Habitat.SEA,
		"color": Color("52777b"),
		"mark": Color("223640"),
		"fact": "Ben de bir deniz sürüngeniydim. Suda ilerlemek için güçlü kuyruğumu sağa sola sallardım."
	},
]
# Rounded examples for comparison, not maximum lengths. Pteranodon is
# measured wing tip to wing tip. Other specimens are measured nose to tail.
const MEASURES := [22., 6., 3.5, 12., 8., 12.]
const AGE := ["Geç Jura", "Geç Kretase", "Erken Jura", "Geç Kretase", "Geç Kretase", "Geç Kretase"]
const FOOD := ["Yapraklar", "Balıklar", "Balıklar", "Et", "Bitkiler", "Deniz canlıları"]


static func measure(id: int) -> String:
	return str(MEASURES[id]).trim_suffix(".0").replace(".", ",") + " m"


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
