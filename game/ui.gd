extends Control

const FontBlack = preload("res://art/fonts/Nunito1000.ttf")
const FontBold = preload("res://art/fonts/Nunito800.ttf")
const Glyph = preload("res://game/glyph.gd")
const Display = preload("res://art/fonts/BarlowCondensed-Bold.ttf")
const GLASS := Color("102423df")
const JADE := Color("9ec8a6")
const INK := Color("142e2b")
const TEAL := Color("28594e")
const HONEY := Color("f3bd60")
const PAPER := Color("f7f1e1")
const BLUE := Color("457f97")
const MINT := Color("9fc7a4")
const PINK := Color("d47756")


static func box(
	color: Color, r: int, edge := Color.TRANSPARENT, w := 0, shade := Color.TRANSPARENT, drop := 0
) -> StyleBoxFlat:
	var b := StyleBoxFlat.new()
	b.bg_color = color
	b.set_corner_radius_all(r)
	b.set_border_width_all(w)
	b.border_color = edge
	b.corner_detail = 20
	b.shadow_color = shade
	b.shadow_offset = Vector2(0, drop)
	b.shadow_size = 1 if drop else 0
	return b


func put(item: Control, at: Vector2, extent: Vector2, parent: Node = self):
	item.size = extent
	item.position = at - extent / 2
	item.pivot_offset = extent / 2
	parent.add_child(item)
	return item


func panel(at: Vector2, extent: Vector2, color := PAPER, radius := 38, drop := 0, parent: Node = self) -> Panel:
	var item := Panel.new()
	item.mouse_filter = MOUSE_FILTER_IGNORE
	item.add_theme_stylebox_override(
		"panel", box(color, radius, Color.TRANSPARENT, 0, Color(0.022, 0.13, 0.17, 0.26), drop)
	)
	return put(item, at, extent, parent)


func label(
	caption: String, at: Vector2, pt := 36, tint := INK, outline := 0, parent: Node = self, font: Font = FontBlack
) -> Label:
	var item := Label.new()
	item.text = caption
	item.add_theme_font_override("font", font)
	item.add_theme_font_size_override("font_size", pt)
	item.add_theme_color_override("font_color", tint)
	item.add_theme_color_override("font_outline_color", INK)
	item.add_theme_constant_override("outline_size", outline)
	item.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	item.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	item.mouse_filter = MOUSE_FILTER_IGNORE
	var extent := font.get_string_size(caption, HORIZONTAL_ALIGNMENT_CENTER, -1, pt).ceil() + Vector2(6, 4)
	put(item, at, extent, parent)
	item.position = (at - item.size / 2).round()
	return item


func paragraph(caption: String, at: Vector2, extent: Vector2, pt := 28, parent: Node = self) -> Label:
	var item := Label.new()
	item.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	item.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	item.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	item.mouse_filter = MOUSE_FILTER_IGNORE
	item.add_theme_font_override("font", FontBold)
	item.add_theme_font_size_override("font_size", pt)
	item.add_theme_color_override("font_color", INK)
	item.text = caption
	return put(item, at, extent, parent)


static func fit_size(caption: String, width: float, pt: int, font: Font = FontBlack) -> int:
	var actual := font.get_string_size(caption, HORIZONTAL_ALIGNMENT_CENTER, -1, pt).x
	return mini(pt, floori(pt * width / maxf(1.,actual)))


func portrait(id: int, at: Vector2, extent: Vector2, parent: Node = self) -> TextureRect:
	var picture := TextureRect.new()
	picture.texture = load("res://art/guide/%d.webp" % id)
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	picture.mouse_filter = MOUSE_FILTER_IGNORE
	picture.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	return put(picture, at, extent, parent)


func glyph(key: String, at: Vector2, d: float, tint := Color.WHITE, parent: Node = self):
	return put(Glyph.new(key, tint), at, Vector2.ONE * d, parent)


func button(at: Vector2, extent: Vector2, action: Callable, tint := PAPER, edge := true, parent: Node = self) -> Button:
	var item := Button.new()
	item.mouse_default_cursor_shape = CURSOR_POINTING_HAND
	item.focus_mode = FOCUS_NONE
	var radius := int(extent.y / 2) if is_equal_approx(extent.x, extent.y) else 19
	var border := 2 if edge else 0
	var rim := Color("fff4d67b") if edge else Color.TRANSPARENT
	var shadow := Color(0.04, 0.15, 0.21, 0.32)
	for state in ["normal", "hover", "pressed", "disabled", "focus"]:
		var fill := tint
		if state == "hover":
			fill = tint.lightened(0.09)
		elif state == "pressed":
			fill = tint.darkened(0.06)
		var style := box(fill, radius, rim, border, shadow, 3)
		item.add_theme_stylebox_override(state, style)
	put(item, at, extent, parent)
	if action.is_valid():
		item.pressed.connect(action)
	item.button_down.connect(func(): item.scale = Vector2.ONE * 0.943)
	item.button_up.connect(func(): item.scale = Vector2.ONE)
	return item


func circle(
	key: String, at: Vector2, action: Callable, tint := PAPER, d := 78, ink := TEAL, parent: Node = self
) -> Button:
	var item := button(at, Vector2.ONE * d, action, tint, true, parent)
	glyph(key, item.size / 2, d * 0.53, ink, item)
	if not key.is_empty():
		item.name = key.capitalize()
	return item


func pill(
	caption: String,
	key: String,
	at: Vector2,
	extent: Vector2,
	action: Callable,
	tint := HONEY,
	pt := 34,
	parent: Node = self
) -> Button:
	var item := button(at, extent, action, tint, true, parent)
	var icon_size := extent.y * 0.48
	var offset := 0.0
	var color := INK if tint.get_luminance() > 0.49 else Color.WHITE
	if not key.is_empty():
		offset = (icon_size + 15) * 0.5
		var width := FontBlack.get_string_size(caption, HORIZONTAL_ALIGNMENT_CENTER, -1, pt).x
		glyph(key, extent / 2 - Vector2(width / 2 + 7, 0), icon_size, color, item)
	label(caption, extent / 2 + Vector2(offset, 0), pt, color, 0, item)
	item.name = caption
	return item


func cover(texture: Texture2D, fill := 1.0):
	var background := TextureRect.new()
	background.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	background.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	background.texture = texture
	background.mouse_filter = MOUSE_FILTER_IGNORE
	background.modulate = Color.WHITE * Color(fill, fill, fill, 1)
	put(background, size / 2, size)


func dim(strength := 0.53):
	var backdrop := ColorRect.new()
	backdrop.color = Color(0.026, 0.092, 0.084, strength)
	backdrop.mouse_filter = MOUSE_FILTER_STOP
	put(backdrop, size / 2, size)


func title(caption: String, at: Vector2, pt := 57, parent: Node = self):
	label(caption, at, pt, PAPER, 3, parent, Display)


func animate_in(node: Control):
	node.scale = Vector2.ONE * 0.92
	node.create_tween().tween_property(node, "scale", Vector2.ONE, 0.28).set_trans(Tween.TRANS_BACK).set_ease(
		Tween.EASE_OUT
	)
