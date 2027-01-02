extends RefCounted

# Browsing survives layout changes. It never changes the current animal
# or story checkpoint until the player explicitly chooses to play.
const Book = preload("res://game/catalog.gd")
const Guide = Book.Guide
const Wilds = preload("res://game/wilds.gd")
const Atlas = preload("res://game/atlas.gd")
const PER_PAGE := 6
const S = Book.S
# Open with six different silhouettes. The character selector retains its
# original quick slots. Both views use the same permanent species ids.
const HIGHLIGHTS := [S.TYRANNOSAURUS, S.SPINOSAURUS, S.ANKYLOSAURUS, S.MICRORAPTOR, S.AMARGASAURUS, S.STYRACOSAURUS]
static var ORDER := HIGHLIGHTS + Book.MENU.filter(func(id): return id not in HIGHLIGHTS)
enum Filter { ALL, DINOSAURS, MEAT, PLANTS, AIR, SEA, FAVORITES, OBSERVED }
const TABS := ["Tümü", "Dinozorlar", "Etçiller", "Otçullar", "Hava", "Su", "Yıldızlı"]
const SYMBOLS := ["book", "track", "meal", "leaf", "air", "sea", "star"]
var origin := "home"
var origin_tab := 0
var filter := Filter.ALL
var query := ""
var shown := []
var move_labels := {}
var page := 0
var quiz := []
var answer := -1
var guesses := []
var return_to_quiz := false
var moves := false
var bag := []
var compare_with := S.TYRANNOSAURUS
var comparison_page := 0


func begin(from: String, old_tab: int, profile, id := -1):
	origin = from
	origin_tab = old_tab
	filter = Filter.ALL
	query = ""
	page = 0
	return_to_quiz = false
	moves = false
	refresh(profile)
	if id >= 0:
		page = maxi(0, shown.find(id)) / PER_PAGE


static func normal(text: String) -> String:
	return (
		text
		. replace("İ", "i")
		. to_lower()
		. replace("ı", "i")
		. replace("ç", "c")
		. replace("ş", "s")
		. replace("ğ", "g")
		. replace("ü", "u")
		. replace("ö", "o")
		. replace("â", "a")
		. replace(" ", "")
		. replace(".", "")
		. replace("-", "")
	)


func _matches(id: int, profile) -> bool:
	var row: Dictionary = Guide.PAGES[id]
	match filter:
		Filter.DINOSAURS:
			return row.group != Guide.Group.OTHER
		Filter.MEAT:
			return row.food in ["Et", "Balık ve et", "Küçük hayvanlar", "Balıklar", "Deniz canlıları"]
		Filter.PLANTS:
			return row.food in ["Bitkiler", "Yapraklar", "Belki bitkiler"]
		Filter.AIR:
			return Book.FRIENDS[id].mode == Book.Habitat.AIR
		Filter.SEA:
			return Book.FRIENDS[id].mode == Book.Habitat.SEA
		Filter.OBSERVED:
			return (profile.observations() & (1 << id)) != 0
		Filter.FAVORITES:
			return (profile.favorites & (1 << id)) != 0
	return true


func refresh(profile):
	var key := normal(query)
	shown.clear()
	move_labels.clear()
	for id in ORDER:
		if not _matches(id, profile):
			continue
		if key:
			var matches := false
			for name in [Guide.title(id), Guide.scientific(id), Guide.PAGES[id].spoken]:
				if key in normal(name):
					matches = true
					break
			if not matches:
				# Put a remembered move on the result itself. Short name
				# searches still take priority over a partial move match.
				var info: Dictionary = Book.FRIENDS[id]
				for label in [info.skill, info.attack]:
					if key in normal(label):
						move_labels[id] = label
						break
				if not move_labels.has(id):
					continue
		shown.append(id)
	page = clampi(page, 0, pages() - 1)


func pages() -> int:
	return maxi(1, ceili(shown.size() / float(PER_PAGE)))


func question():
	if bag.is_empty():
		bag = Book.MENU.duplicate()
		bag.shuffle()
		if bag.back() == answer:
			bag.push_front(bag.pop_back())
	answer = bag.pop_back()
	var others := Book.MENU.duplicate()
	others.erase(answer)
	others.shuffle()
	quiz = [answer, others[0], others[1]]
	quiz.shuffle()
	guesses.clear()


static func meeting(world, id: int) -> int:
	if not is_instance_valid(world) or world.endless or not world.kit or world.kit.trip.active():
		return -1
	for i in Wilds.FAMILIES:
		if Wilds.species(world.route.zone, world.ground.submerged, i) == id:
			return Atlas.SIGHTS + i
	return -1


static func island(id: int) -> String:
	match Book.FRIENDS[id].mode:
		Book.Habitat.AIR:
			return "Tüm adaların göğünde"
		Book.Habitat.SEA:
			return "Tüm adaların sularında"
	var zones := []
	for zone in Wilds.LAND.size():
		if id in Wilds.LAND[zone]:
			zones.append(Book.NAMES[zone])
	if zones.size() == Book.NAMES.size():
		return "Tüm adalarda"
	return " ve ".join(zones)
