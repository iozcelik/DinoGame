extends "res://game/ui.gd"

const Studio = preload("res://game/specimen.gd")
const Book = preload("res://game/catalog.gd")
const Library = preload("res://game/library.gd")
const COVER = preload("res://art/valley.png")
const EACH := Library.PER_PAGE
var app
var index: Library
var space: float
var margins: float
var scale_m: float
var views := []
var options: Control


func display(controller):
	app = controller
	index = app.library
	size = get_viewport_rect().size
	space = minf(size.x - 90., 1430.)
	margins = (size.x - space) * .5
	cover(COVER)
	dim(.781)
	var x := size.x * .5
	pill("Karta dön", "back", Vector2(margins + 110, 56), Vector2(220, 68), app.back, PAPER, 23).name = "Back"
	title("Boy cetveli", Vector2(x, 49), 51)
	label("Yaklaşık ölçüler", Vector2(size.x - margins - 140, 56), 24, PAPER)
	var h := minf(595., size.y - 322.)
	var middle := Vector2(x, (size.y - 112.) * .5)
	var sheet := panel(middle, Vector2(space, h), PAPER, 31, 5)
	var ids := [app.tab, index.compare_with]
	var lane := (h - 21.) * .5
	var start := 308.
	var field := Vector2i(floori(space - start - 323.), floori(lane - 53.))
	scale_m = INF
	for i in 2:
		var id: int = ids[i]
		var y := 10.5 + lane * (.5 + i)
		var tag := Book.Guide.title(id)
		label(tag, Vector2(start * .5, y - 51), fit_size(tag, start - 40, 38, Display), INK, 0, sheet, Display)
		label(Book.Guide.measurement(id), Vector2(start * .5, y + 1), 21, TEAL, 0, sheet, FontBold)
		label(Book.measure(id), Vector2(start * .5, y + 44), 38, TEAL, 0, sheet)
		var frame := SubViewportContainer.new()
		frame.stretch = true
		frame.mouse_filter = MOUSE_FILTER_IGNORE
		put(frame, Vector2(start + field.x * .5, y - 11.), field, sheet)
		var view := Studio.new()
		frame.add_child(view)
		views.append(view)
		scale_m = minf(scale_m, view.ruler_pose(id))
	scale_m *= .957
	panel(Vector2((space - 294.) * .5, h * .5), Vector2(space - 352., 2), Color("c5cfc3"), 1, 0, sheet)
	_difference(sheet, ids)
	for i in 2:
		views[i].ruler_scale(scale_m)
		var y := 10.5 + lane * (1. + i) - 20.
		var measured: float = Book.MEASURES[ids[i]] * scale_m
		var tone := TEAL if i == 0 else Color("ad552d")
		panel(Vector2(start + field.x * .5, y), Vector2(field.x, 7), Color("d9dfcc"), 3, 0, sheet)
		panel(Vector2(start + measured * .5, y), Vector2(measured, 9), tone, 4, 0, sheet)
		for step in floori(field.x / scale_m) + 1:
			var bold := step % 5 == 0
			var px := step * scale_m
			if px > maxf(Book.MEASURES[ids[0]], Book.MEASURES[ids[1]]) * scale_m + .001:
				break
			var mark := INK if px < measured + .001 else Color("aab5ad")
			panel(Vector2(start + px, y), Vector2(2., 23. if bold else 16.), mark, 1, 0, sheet)
		panel(Vector2(start + measured, y), Vector2(5, 23), tone, 2, 0, sheet)
	label("İki çizgi arası 1 metre", Vector2(x - 349., size.y - 184.), 20, PAPER, 0, self, FontBold)
	label("Yanına bir canlı seç", Vector2(x, size.y - 185.), 26, HONEY)
	_choices()


# A magnified inset keeps the shorter animal recognisable even when
# comparing Microraptor with a dinosaur forty times as long.
func _difference(sheet: Panel, ids: Array):
	var a: float = Book.MEASURES[ids[0]]
	var b: float = Book.MEASURES[ids[1]]
	var smaller: int = ids[0] if a <= b else ids[1]
	var h := sheet.size.y - 30.
	var inset := panel(Vector2(space - 150, sheet.size.y * .5), Vector2(268, h), TEAL, 24, 0, sheet)
	var delta := snappedf(absf(a - b), .1)
	var units := str(delta).trim_suffix(".0").replace(".", ",") + " m"
	var cm := roundi(delta * 100.)
	if cm < 100 and cm > 0:
		units = "%d cm" % cm
	var same := is_zero_approx(delta)
	glyph("ruler", Vector2(134, h * .113), 43, HONEY, inset)
	label("Aradaki fark" if not same else "Aynı ölçü", Vector2(134, h * .228), 25, PAPER, 0, inset)
	label(units if not same else Book.measure(smaller), Vector2(134, h * .355), 42, HONEY, 0, inset)
	panel(Vector2(134, h * .496), Vector2(211, 2), Color("ffffff42"), 1, 0, inset)
	label("Yakından bak", Vector2(134, h * .579), 22, PAPER, 0, inset, FontBold)
	var paper := panel(Vector2(134, h * .77), Vector2(232, h * .265), Color("e4ead7"), 17, 0, inset)
	portrait(smaller, paper.size * .5, paper.size - Vector2(10, 8), paper)
	var caption := Book.Guide.title(smaller)
	label(caption, Vector2(134, h * .947), fit_size(caption, 241, 25, Display), PAPER, 0, inset, Display)


func _choices():
	if is_instance_valid(options):
		remove_child(options)
		options.queue_free()
	options = Control.new()
	options.name = "Options"
	options.mouse_filter = MOUSE_FILTER_IGNORE
	put(options, size * .5, size)
	var count := ceili(Book.COUNT / float(EACH))
	label(
		"%d / %d" % [index.comparison_page + 1, count],
		Vector2(size.x * .5 + 349., size.y - 184.),
		23,
		PAPER,
		0,
		options
	)
	var y := size.y - 85.
	circle("back", Vector2(margins + 35, y), _page.bind(-1), PAPER, 70, TEAL, options).name = "Previous"
	circle("next", Vector2(size.x - margins - 35, y), _page.bind(1), PAPER, 70, TEAL, options).name = "Next"
	var width := (space - 162.) / EACH
	for i in EACH:
		var pos := index.comparison_page * EACH + i
		if pos >= Book.COUNT:
			break
		var id: int = Book.MENU[pos]
		var x := size.x * .5 + (i - 2.5) * width
		var extent := Vector2(width - 8., 127.)
		var tone := HONEY if id == index.compare_with else PAPER
		var tile := button(Vector2(x, y), extent, _select.bind(id), tone, false, options)
		tile.name = "Measure%d" % id
		portrait(id, Vector2(extent.x * .5, 48.), Vector2(extent.x - 7., 83.), tile)
		var tag := Book.Guide.title(id)
		label(tag, Vector2(extent.x * .5, 103.), fit_size(tag, extent.x - 11, 23, Display), INK, 0, tile, Display)
		if id == app.tab:
			glyph("check", Vector2(19, 17), 23, TEAL, tile)


func _page(delta: int):
	index.comparison_page = posmod(index.comparison_page + delta, ceili(Book.COUNT / float(EACH)))
	_choices()


func _select(id: int):
	index.compare_with = id
	app.go("measure", app.tab)
