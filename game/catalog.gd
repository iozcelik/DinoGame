extends RefCounted

enum Habitat { LAND, AIR, SEA }
enum Friend { MINNOS, KANAT, KOPUK, BONCUK, POFUDUK, MAVIS }
enum Island { VALLEY, MOUNTAINS, REEF, FOREST, FESTIVAL }

const FRIENDS := [
	{
		"name": "Minnoş",
		"species": "Brachiosaurus",
		"mode": Habitat.LAND,
		"color": Color("91a755"),
		"mark": Color("3b6650"),
		"fact": "Uzun boynumla ağaçların tepesindeki yapraklara uzanabilirdim. Ön bacaklarım arka bacaklarımdan uzundu."
	},
	{
		"name": "Kanat",
		"species": "Pteranodon",
		"mode": Habitat.AIR,
		"color": Color("df9044"),
		"mark": Color("a64c32"),
		"fact":
		"Ben uçan bir sürüngendim. Uzun bir baş ibiğim ve dişsiz bir gagam vardı. Kanatlarımı açıp denizin üzerinde süzülürdüm."
	},
	{
		"name": "Köpük",
		"species": "Plesiosaurus",
		"mode": Habitat.SEA,
		"color": Color("429eac"),
		"mark": Color("225379"),
		"fact": "Denizde yaşayan bir sürüngendim. Dört yüzgecimle yüzer, nefes almak için suyun yüzeyine çıkardım."
	},
	{
		"name": "Boncuk",
		"species": "Tyrannosaurus rex",
		"mode": Habitat.LAND,
		"color": Color("b47b4c"),
		"mark": Color("714333"),
		"fact": "İki güçlü bacağımın üzerinde yürürdüm. Uzun kuyruğum dengemi korumama yardım ederdi."
	},
	{
		"name": "Pofuduk",
		"species": "Triceratops",
		"mode": Habitat.LAND,
		"color": Color("72968a"),
		"mark": Color("3e5d61"),
		"fact": "Üç boynuzum vardı. Başımın arkasındaki geniş kemikli yakayı gördün mü? Bitkileri gagamla koparırdım."
	},
	{
		"name": "Maviş",
		"species": "Mosasaurus",
		"mode": Habitat.SEA,
		"color": Color("368780"),
		"mark": Color("1e445b"),
		"fact": "Ben de bir deniz sürüngeniydim. Suda ilerlemek için güçlü kuyruğumu sağa sola sallardım."
	},
]
const HABITATS := ["Kara", "Hava", "Su"]
const NAMES := ["Yeşil Vadi", "Gökkuşağı Dağları", "Mercan Krallığı", "Işıltılı Orman", "Dino Festivali"]
const GEMS := [Color("4ddd7c"), Color("ff596b"), Color("3fc5f3"), Color("b884ff"), Color("ffca30")]
const GIFTS := ["Çiçek", "Gözlük", "Denizci şapkası", "Yıldız", "Taç"]
const PAINTS := [
	[Color("ff88c7"), Color("c64993")],
	[Color("fbc637"), Color("f97528")],
	[Color("83edbd"), Color("16aa84")],
	[Color("9cb4ff"), Color("6956cf")],
]


static func palette(friend: int, paint: int) -> Array:
	if paint == 0:
		return [FRIENDS[friend].color, FRIENDS[friend].mark]
	return PAINTS[paint - 1]
