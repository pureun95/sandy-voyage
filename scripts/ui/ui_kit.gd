class_name UiKit
extends RefCounted
## Shared widget helpers for every screen.
## Phase 3: one design system. With the Crystal Sand look (Glass.enabled(), the release look)
## every helper below draws Soft Glass (GlassSurface presets in Glass.SURFACES) and the color
## names map to the Glass tokens (INK text, coral action accent, lavender neutrals). The
## "classic" look (paper / pixel postcard style, ui_style.look = "classic" or --ui-look=classic in
## debug builds) is kept only as a comparison mode; screens never pick colors or boxes themselves.

static var GLASS := Glass.enabled()

static func _pick(classic: String, glass: Variant) -> Color:
	return (glass if glass is Color else Color(str(glass))) if GLASS else Color(classic)

static var BG := _pick("#fff6ec", Glass.CREAM)
static var PANEL := _pick("#ffe9d6", Color(1, 1, 1, 0.70))
static var PANEL_DARK := _pick("#f3d5bd", "#DCD4EC")
static var TEXT := _pick("#6b4f4f", Glass.INK)
static var TEXT_SOFT := _pick("#a3857a", Glass.INK_SOFT)
static var ACCENT := _pick("#ff9f7a", Glass.CORAL)
static var BUTTON := _pick("#ffd2b8", Color(1, 1, 1, 0.80))
static var BUTTON_HOVER := _pick("#ffc6a6", Color(1, 1, 1, 0.92))
static var BUTTON_PRESSED := _pick("#ffb08c", "#E8E1F5")
static var EMPTY_SAND := _pick("#f4eadf", "#EEEAF5")
static var BOARD_BG := _pick("#f9e4d2", "#F1EDF8")
static var BOARD_CELL := _pick("#f3d9c4", Glass.SLOT)
static var WALL := _pick("#d9b8a3", Glass.WALL_BODY)

static var _theme: Theme


## Re-reads the look (debug comparison tools switch it at runtime via Glass.override_look).
static func refresh_look() -> void:
	GLASS = Glass.enabled()
	BG = _pick("#fff6ec", Glass.CREAM)
	PANEL = _pick("#ffe9d6", Color(1, 1, 1, 0.70))
	PANEL_DARK = _pick("#f3d5bd", "#DCD4EC")
	TEXT = _pick("#6b4f4f", Glass.INK)
	TEXT_SOFT = _pick("#a3857a", Glass.INK_SOFT)
	ACCENT = _pick("#ff9f7a", Glass.CORAL)
	BUTTON = _pick("#ffd2b8", Color(1, 1, 1, 0.80))
	BUTTON_HOVER = _pick("#ffc6a6", Color(1, 1, 1, 0.92))
	BUTTON_PRESSED = _pick("#ffb08c", "#E8E1F5")
	PAPER = _pick("#fffaf3", "#FFFFFF")
	RIM = _pick("#f0c9ae", "#D9D1EC")
	SHADOW = _pick("#e8cbb3", "#D8D0EA")
	SHADOW_SOFT = _pick("#efd9c6", "#E6E0F2")
	ACCENT_DARK = _pick("#e98762", Glass.CORAL_DEEP)
	ACCENT_SOFT = _pick("#ffd0b8", "#FFD9CB")
	MINT = _pick("#8fc9b9", "#7FCDB8")
	PIP_OFF = _pick("#f3d5bd", "#E2DCEE")
	LOCKED = _pick("#b9a497", "#A69EC2")
	STAMP = _pick("#e98762", "#E8806B")
	_theme = null


static func box(color: Color, radius := 18, border := 0, border_color := Color.TRANSPARENT) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = color
	s.set_corner_radius_all(radius)
	s.set_border_width_all(border)
	s.border_color = border_color
	s.content_margin_left = 16
	s.content_margin_right = 16
	s.content_margin_top = 10
	s.content_margin_bottom = 10
	return s


## StyleBox fallback of a glass pane, for places that need a StyleBox (default Theme, labels):
## translucent white body, light rim, soft lavender shadow. Real glass uses GlassSurface.
static func glass_box(radius := 24, alpha := 0.72, rim := Color(1, 1, 1, 0.95), shadow := 10) -> StyleBoxFlat:
	var s := box(Color(1, 1, 1, alpha), radius, 2, rim)
	s.shadow_color = Color(Glass.SHADOW, 0.14)
	s.shadow_size = shadow
	s.shadow_offset = Vector2(0, shadow * 0.5)
	s.anti_aliasing = true
	return s


static func theme() -> Theme:
	if _theme:
		return _theme
	var t := Theme.new()
	t.default_font_size = 26
	t.set_color("font_color", "Label", TEXT)
	if GLASS:
		for state in ["normal", "hover", "pressed", "focus", "disabled"]:
			var a: float = {"normal": 0.78, "hover": 0.9, "pressed": 0.6, "focus": 0.78, "disabled": 0.4}[state]
			t.set_stylebox(state, "Button", glass_box(36, a, Color(1, 1, 1, 0.95), 0 if state == "pressed" else 8))
		t.set_stylebox("panel", "PanelContainer", glass_box(28, 0.72))
		t.set_stylebox("background", "ProgressBar", box(PIP_OFF, 10))
		t.set_stylebox("fill", "ProgressBar", box(ACCENT, 10))
	else:
		for state in ["normal", "hover", "pressed", "focus", "disabled"]:
			var c: Color = {"normal": BUTTON, "hover": BUTTON_HOVER, "pressed": BUTTON_PRESSED,
				"focus": BUTTON, "disabled": PANEL_DARK}[state]
			t.set_stylebox(state, "Button", box(c, 22, 3, Color("#e8a988")))
		t.set_stylebox("panel", "PanelContainer", box(PANEL, 26, 3, Color("#f0c9ae")))
		t.set_stylebox("background", "ProgressBar", box(PANEL_DARK, 10))
		t.set_stylebox("fill", "ProgressBar", box(ACCENT, 10))
	for c in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		t.set_color(c, "Button", TEXT)
	t.set_color("font_disabled_color", "Button", TEXT_SOFT)
	_theme = t
	return t


static func label(text: String, size := 26, color := TEXT, align := HORIZONTAL_ALIGNMENT_LEFT) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.horizontal_alignment = align
	return l


## Plain action button (settings, classic game chrome). Glass: a Soft Glass button.
static func button(text: String, cb: Callable, size := 26) -> Button:
	if GLASS:
		return Glass.button(text, cb, "button", "", size)
	var b := Button.new()
	b.text = text
	b.add_theme_font_size_override("font_size", size)
	b.custom_minimum_size = Vector2(0, 72)
	b.pressed.connect(func():
		Sfx.tap()
		cb.call())
	return b


static func lighten(c: Color, amount: float) -> Color:
	return c.lerp(Color.WHITE, amount)


# ---------------------------------------------------------------- travel postcard style

static var PAPER := _pick("#fffaf3", "#FFFFFF")
static var RIM := _pick("#f0c9ae", "#D9D1EC")
static var SHADOW := _pick("#e8cbb3", "#D8D0EA")
static var SHADOW_SOFT := _pick("#efd9c6", "#E6E0F2")
static var ACCENT_DARK := _pick("#e98762", Glass.CORAL_DEEP)
static var ACCENT_SOFT := _pick("#ffd0b8", "#FFD9CB")
static var MINT := _pick("#8fc9b9", "#7FCDB8")
static var PIP_OFF := _pick("#f3d5bd", "#E2DCEE")
static var LOCKED := _pick("#b9a497", "#A69EC2")
static var STAMP := _pick("#e98762", "#E8806B")

const ICONS := {
	"plane": ["...#....", "...##...", "#..###..", "########", "#..###..", "...##...", "...#....", "........"],
	"lock": ["..####..", ".#....#.", ".#....#.", "########", "###..###", "###..###", "########", "........"],
	"gear": ["...##...", ".######.", ".##..##.", "##....##", "##....##", ".##..##.", ".######.", "...##..."],
	"book": ["........", "###..###", "#..##..#", "#..##..#", "#..##..#", "#..##..#", "########", "........"],
	"map": ["##..##..", "#.##.##.", "#..#..##", "#..#..#.", "#..#..#.", "##.##.#.", "..##..##", "........"],
	"back": ["...#....", "..##....", ".#######", "########", ".#######", "..##....", "...#....", "........"],
	"star": ["...##...", "...##...", "########", ".######.", "..####..", ".##..##.", "##....##", "........"],
	"check": ["........", ".......#", "......##", "#....##.", "##..##..", ".####...", "..##....", "........"],
	"retry": ["..####.#", ".#....##", "#....###", "#.......", "#......#", "#......#", ".#....#.", "..####.."],
	"sound": ["....#...", "...##...", "####.#..", "####..#.", "####..#.", "####.#..", "...##...", "....#..."],
	"mute": ["....#...", "...##...", "####....", "####.#.#", "####..#.", "####.#.#", "...##...", "....#..."],
	"close": ["........", ".#....#.", "..#..#..", "...##...", "...##...", "..#..#..", ".#....#.", "........"],
	"sparkle": ["...#....", "...#....", "..###...", "#######.", "..###...", "...#....", "...#....", "........"],
}

static var _bold: FontVariation
static var _icon_cache := {}


static func bold_font() -> Font:
	if _bold == null:
		_bold = FontVariation.new()
		_bold.base_font = ThemeDB.fallback_font
		_bold.variation_embolden = 0.7
	return _bold


## Label in the bold UI font.
## Phase 6 (15 languages): shrinks a one-line label's font until its text fits `width`
## (not below `min_size`; past that the label's own clip / ellipsis applies). Returns the size used.
static func fit_font(l: Label, width: float, min_size := 12) -> int:
	var fs := l.get_theme_font_size("font_size")
	var font := l.get_theme_font("font")
	if font == null or l.text == "":
		return fs
	var w := font.get_string_size(l.text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	if w <= width:
		return fs
	var n := maxi(min_size, int(floor(fs * width / w)))
	l.add_theme_font_size_override("font_size", n)
	return n


static func title(text: String, size := 26, color := TEXT, align := HORIZONTAL_ALIGNMENT_LEFT) -> Label:
	var l := label(text, size, color, align)
	l.add_theme_font_override("font", bold_font())
	return l


## 8x8 pixel icon as a texture (cached per name/color).
static func icon_texture(icon_name: String, color: Color, px := 1) -> Texture2D:
	var key := "%s%s%d" % [icon_name, color.to_html(), px]
	if _icon_cache.has(key):
		return _icon_cache[key]
	var img := Image.create(8 * px, 8 * px, false, Image.FORMAT_RGBA8)
	var rows: Array = ICONS.get(icon_name, [])
	for y in rows.size():
		for x in 8:
			if str(rows[y])[x] == "#":
				img.fill_rect(Rect2i(x * px, y * px, px, px), color)
	var tex := ImageTexture.create_from_image(img)
	_icon_cache[key] = tex
	return tex


static func icon(icon_name: String, color: Color, px := 4) -> TextureRect:
	var t := TextureRect.new()
	t.texture = icon_texture(icon_name, color)
	t.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.custom_minimum_size = Vector2(8 * px, 8 * px)
	t.size = t.custom_minimum_size
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return t


## Classic paper card style (kept for the classic look and PixelBox call sites).
static func card_box(highlight := false, shadow := SHADOW_SOFT) -> StyleBox:
	if GLASS:
		return glass_box(24, 0.74, ACCENT if highlight else Color(1, 1, 1, 0.95))
	return PixelBox.make(PAPER, ACCENT if highlight else RIM, shadow)


## Dresses a Panel / container as a card: Soft Glass surface behind its children (glass look)
## or the paper card box (classic). kind: card | card_hi | sheet | dialog | muted | photo.
static func skin(c: Control, kind := "card") -> GlassSurface:
	if not GLASS:
		var sb: StyleBox = card_box(kind == "card_hi")
		if kind == "sheet":
			sb = PixelBox.make(BG, RIM)
		elif kind == "muted":
			sb = PixelBox.make(BG, PIP_OFF)
		elif kind == "dialog":
			sb = PixelBox.make(PAPER, RIM, SHADOW)
		c.add_theme_stylebox_override("panel", sb)
		return null
	var empty := StyleBoxEmpty.new()
	for m in ["left", "right", "top", "bottom"]:
		empty.set("content_margin_" + m, 16.0)
	c.add_theme_stylebox_override("panel", empty)
	var g := GlassSurface.new(kind)
	g.show_behind_parent = true
	g.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	c.add_child(g)
	c.move_child(g, 0)
	if c is Container:
		# A container fits every child into its content margins; the glass must cover the whole
		# panel, so it is stretched back to the full rect after each sort (Phase 4 fix).
		(c as Container).sort_children.connect(func():
			g.position = Vector2.ZERO
			g.size = c.size)
	return g


## Pixel / glass button. kind: "primary" (coral), "secondary", "chip" (small).
static func px_button(text: String, cb: Callable, kind := "secondary", size := 26, icon_name := "") -> Button:
	if GLASS:
		var gk := "primary" if kind == "primary" else ("chip" if kind == "chip" else "button")
		var gb := Glass.button(text, cb, gk, icon_name, size)
		if kind == "chip":
			gb.custom_minimum_size = Vector2(0, 52)
			var e := StyleBoxEmpty.new()
			e.content_margin_left = 16
			e.content_margin_right = 16
			for st in ["normal", "hover", "pressed", "focus", "disabled", "hover_pressed"]:
				gb.add_theme_stylebox_override(st, e)
		else:
			gb.custom_minimum_size = Vector2(0, 96 if kind == "primary" else 80)
		return gb
	var b := Button.new()
	b.text = text
	b.add_theme_font_override("font", bold_font())
	b.add_theme_font_size_override("font_size", size)
	var primary := kind == "primary"
	var fg := Color.WHITE if primary else TEXT
	for c in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		b.add_theme_color_override(c, fg)
	b.add_theme_color_override("font_disabled_color", TEXT_SOFT)
	var base := ACCENT if primary else PAPER
	var lip := ACCENT_DARK if primary else Color("#f6e2d0")
	var rim := Color.TRANSPARENT if primary else RIM
	var shadow := Color("#f2b598") if primary else SHADOW_SOFT
	var lip_h := 0.0 if kind == "chip" else 8.0
	var margin := 6.0 if kind == "chip" else 10.0
	b.add_theme_stylebox_override("normal", PixelBox.make(base, rim, shadow, lip, lip_h, margin))
	b.add_theme_stylebox_override("hover", PixelBox.make(base.lightened(0.06), rim, shadow, lip, lip_h, margin))
	b.add_theme_stylebox_override("pressed", PixelBox.make(base.darkened(0.06), rim, Color.TRANSPARENT, lip, lip_h * 0.5, margin))
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	b.add_theme_stylebox_override("disabled", PixelBox.make(PIP_OFF.lightened(0.3), RIM, Color.TRANSPARENT, Color.TRANSPARENT, 0.0, margin))
	if icon_name != "":
		b.icon = icon_texture(icon_name, fg, 3 if kind != "chip" or text == "" else 2)
		b.expand_icon = false
		b.add_theme_constant_override("h_separation", 12)
	if kind != "chip":
		b.custom_minimum_size = Vector2(0, 96 if primary else 80)
	b.pressed.connect(func():
		Sfx.tap()
		cb.call())
	return b


## Marks a chip button as the selected one of a group (filter chips, album tabs, map badges).
static func select_chip(b: Button, on := true) -> void:
	if not on:
		return
	if GLASS:
		for ch in b.get_children():
			if ch is GlassSurface:
				(ch as GlassSurface).apply_kind("chip_on")
		for k in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]:
			b.add_theme_color_override(k, Color.WHITE)
		return
	b.add_theme_stylebox_override("normal", PixelBox.make(TEXT, TEXT, Color.TRANSPARENT, Color.TRANSPARENT, 0.0, 6.0))
	for k in ["font_color", "font_hover_color", "font_pressed_color"]:
		b.add_theme_color_override(k, Color.WHITE)


## Small round icon button (back, settings).
static func icon_button(icon_name: String, cb: Callable) -> Button:
	if GLASS:
		var gb := Glass.button("", cb, "button", "", 20)
		gb.icon = icon_texture(icon_name, TEXT, 3)
		gb.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		gb.custom_minimum_size = Vector2(68, 68)
		gb.size = gb.custom_minimum_size
		return gb
	var b := px_button("", cb, "chip", 20, "")
	b.icon = icon_texture(icon_name, TEXT_SOFT, 4)
	b.custom_minimum_size = Vector2(64, 60)
	b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return b


## Chip label (e.g. "★ 스탬프 2 / 100").
static func chip(text: String, icon_name := "star") -> PanelContainer:
	var p := PanelContainer.new()
	if GLASS:
		skin(p, "chip")
		var sb: StyleBoxEmpty = p.get_theme_stylebox("panel")
		sb.content_margin_top = 10
		sb.content_margin_bottom = 10
		sb.content_margin_left = 18
		sb.content_margin_right = 20
	else:
		p.add_theme_stylebox_override("panel", PixelBox.make(PAPER, RIM, Color.TRANSPARENT, Color.TRANSPARENT, 0.0, 6.0))
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 8)
	p.add_child(h)
	if icon_name != "":
		var ic := icon(icon_name, ACCENT, 3)
		ic.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		h.add_child(ic)
	h.add_child(title(text, 20))
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return p


## Progress pips (cleared stages of a destination): glass dots / pixel squares.
static func pips(cleared: int, total := 3, current := -1) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 6)
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for i in total:
		var col: Color = ACCENT if i < cleared else (ACCENT_SOFT if i == current else PIP_OFF)
		if GLASS:
			var d := Control.new()
			d.custom_minimum_size = Vector2(18, 18)
			d.mouse_filter = Control.MOUSE_FILTER_IGNORE
			var filled := i < cleared
			d.draw.connect(func():
				d.draw_circle(Vector2(9, 10), 8.0, Color(Glass.SHADOW, 0.10))
				d.draw_circle(Vector2(9, 9), 8.0, col if filled or i == current else Color(1, 1, 1, 0.75))
				d.draw_arc(Vector2(9, 9), 7.5, 0.0, TAU, 24, Color(1, 1, 1, 0.95) if filled else Color(Glass.EDGE, 0.9), 1.5, true)
				d.draw_circle(Vector2(7, 6.5), 2.2, Color(1, 1, 1, 0.65)))
			h.add_child(d)
			continue
		var r := ColorRect.new()
		r.custom_minimum_size = Vector2(18, 18)
		r.color = col
		r.mouse_filter = Control.MOUSE_FILTER_IGNORE
		h.add_child(r)
	return h


## Safe-area insets (notch / gesture bar) in viewport units (0 on desktop).
static func safe_insets(vp: Viewport) -> Vector2:
	var safe := DisplayServer.get_display_safe_area()
	var win := DisplayServer.window_get_size()
	if win.y <= 0 or safe.size.y <= 0:
		return Vector2.ZERO
	var k := vp.get_visible_rect().size.y / float(win.y)
	var top := maxf(0.0, safe.position.y * k)
	var bottom := maxf(0.0, (win.y - safe.end.y) * k)
	return Vector2(top, bottom)


## Phase 3 mobile layout: screens are laid out on the 720x1280 design canvas; with the
## "expand" stretch a taller (20:9) or wider screen gets more viewport. Shifts the direct
## children of `root` (except backgrounds, meta "bg") into the safe area: "center" splits the
## extra height above and below, "top" keeps the content under the top inset and lets every
## ScrollContainer grow to the bottom edge. Horizontal extra space centres the 720 column.
static func fit_screen(root: Control, mode := "top") -> Vector2:
	return refit_screen(root, Vector2.ZERO, mode)


## Offset of the 720x1280 design column on the current screen (see fit_screen).
static func fit_offset(root: Control, mode := "top") -> Vector2:
	var vp := root.get_viewport()
	if vp == null:
		return Vector2.ZERO
	var vs := vp.get_visible_rect().size
	var ins := safe_insets(vp)
	var dx := maxf(0.0, (vs.x - 720.0) * 0.5)
	var dy := ins.x
	if mode == "center":
		dy = maxf(ins.x, (vs.y - 1280.0) * 0.5)
	return Vector2(dx, dy)


## Phase 6: moves a screen laid out for offset `old` to the current screen's offset (window
## resized, split screen, foldable). fit_screen = refit from zero. Returns the new offset.
static func refit_screen(root: Control, old: Vector2, mode := "top") -> Vector2:
	var vp := root.get_viewport()
	if vp == null:
		return old
	var off := fit_offset(root, mode)
	var d := off - old
	var bottom := vp.get_visible_rect().size.y - safe_insets(vp).y
	for ch in root.get_children():
		if not ch is Control or ch.has_meta("bg"):
			continue
		var c := ch as Control
		c.position += d
		if c is ScrollContainer and mode == "top":
			c.size.y = maxf(c.size.y if old == Vector2.ZERO else 0.0, bottom - c.position.y)
	return off


## Full-screen background: the destination theme gradient (glass) or the paper color.
static func background(root: Control, theme := {}) -> Control:
	var bg: Control
	if GLASS:
		bg = Glass.background(theme)
	else:
		var r := ColorRect.new()
		r.color = BG
		r.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		bg = r
	bg.set_meta("bg", true)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(bg)
	return bg


## Common top bar: back button, centred title (+ optional subtitle), right chip.
static func top_bar(parent: Control, title_text: String, on_back: Callable, right: Control = null, sub := "") -> void:
	var back := icon_button("back", on_back)
	back.position = Vector2(26, 22) if GLASS else Vector2(28, 28)
	parent.add_child(back)
	var t := title(title_text, 36, TEXT, HORIZONTAL_ALIGNMENT_CENTER)
	t.position = Vector2(120, 22 if sub != "" else 30)
	t.size = Vector2(480, 50)
	parent.add_child(t)
	if sub != "":
		var s := label(sub, 15, TEXT_SOFT, HORIZONTAL_ALIGNMENT_CENTER)
		s.position = Vector2(120, 70)
		s.size = Vector2(480, 22)
		parent.add_child(s)
	if right != null:
		parent.add_child(right)
		var rw := right.get_combined_minimum_size().x
		right.position = Vector2(692 - rw, 30 if GLASS else 34)
		# Longer (translated) chips: keep the title clear of the chip, still centred on screen.
		var room := minf(480.0, 2.0 * (692.0 - rw - 12.0 - 360.0))
		if room < 480.0:
			t.position.x = 360.0 - room * 0.5
			t.size.x = room
			t.clip_text = true
			t.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS


## Postcard / photo: picture (cover crop, lazy thumbnail) in a frame and an optional caption.
## Glass: a clear glass frame with a lit bevel ("유리 액자"). Classic: white paper border.
static func postcard(path: String, img_size: Vector2, caption := "", placeholder := "", dim := false,
		pad := 14.0, caption_size := 22) -> Control:
	var cap_h := 46.0 if caption != "" else 0.0
	var root := Panel.new()
	if GLASS:
		root.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
		var g := GlassSurface.new("photo")
		g.set_param("ring", maxf(4.0, pad * 0.75))
		g.show_behind_parent = true
		g.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		root.add_child(g)
	else:
		var frame := PixelBox.make(Color.WHITE, Color.TRANSPARENT, Color("#e2c3a8"))
		frame.step = 2.0
		root.add_theme_stylebox_override("panel", frame)
	root.size = img_size + Vector2(pad * 2, pad * 2 + cap_h)
	root.custom_minimum_size = root.size
	root.pivot_offset = root.size * 0.5
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var img := PostcardImage.create(path, img_size, placeholder, dim)
	img.position = Vector2(pad, pad)
	root.add_child(img)
	if caption != "":
		var l := title(caption, caption_size, TEXT, HORIZONTAL_ALIGNMENT_CENTER)
		l.position = Vector2(0, pad + img_size.y + 4)
		l.size = Vector2(root.size.x, cap_h - 4)
		l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		root.add_child(l)
	return root


## Clickable card (a Button without text) whose content is added by the caller.
static func card_button(min_size: Vector2, cb: Callable, highlight := false) -> Button:
	if GLASS:
		var gb := Glass.button("", cb, "card_hi" if highlight else "card", "", 20)
		gb.custom_minimum_size = min_size
		gb.size = min_size
		return gb
	var b := Button.new()
	b.custom_minimum_size = min_size
	b.size = min_size
	var rim := ACCENT if highlight else RIM
	var shadow := Color("#f2b598") if highlight else SHADOW_SOFT
	b.add_theme_stylebox_override("normal", PixelBox.make(PAPER, rim, shadow))
	b.add_theme_stylebox_override("hover", PixelBox.make(PAPER.lightened(0.3), rim, shadow))
	b.add_theme_stylebox_override("pressed", PixelBox.make(PIP_OFF.lightened(0.5), rim, Color.TRANSPARENT))
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	b.pressed.connect(func():
		Sfx.tap()
		cb.call())
	return b


## Makes every descendant of `c` ignore the mouse (content placed on a card_button).
static func pass_mouse(c: Node) -> void:
	for ch in c.get_children():
		if ch is Control:
			(ch as Control).mouse_filter = Control.MOUSE_FILTER_IGNORE
		pass_mouse(ch)


## Small accent tag ("여행 중", "NEW").
static func tag(text: String, size := 15, color := ACCENT) -> Label:
	var t := title(" %s " % text, size, Color.WHITE)
	var sb := StyleBoxFlat.new()
	sb.bg_color = color
	if GLASS:
		sb.set_corner_radius_all(int(size * 0.9))
		sb.content_margin_left = 6
		sb.content_margin_right = 6
		sb.content_margin_top = 2
		sb.content_margin_bottom = 2
		sb.border_color = Color(1, 1, 1, 0.85)
		sb.set_border_width_all(1)
		sb.shadow_color = Color(color.darkened(0.3), 0.25)
		sb.shadow_size = 4
		sb.shadow_offset = Vector2(0, 2)
	t.add_theme_stylebox_override("normal", sb)
	t.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	return t


## Name label on a map (destination names): glass pill / paper tag.
static func map_label(text: String, current := false) -> Label:
	var l := title(text, 16, Color.WHITE if current else TEXT)
	if GLASS:
		var sb := glass_box(14, 0.82 if not current else 1.0, Color(1, 1, 1, 0.95), 4)
		if current:
			sb.bg_color = ACCENT
		sb.content_margin_left = 8
		sb.content_margin_right = 8
		sb.content_margin_top = 2
		sb.content_margin_bottom = 2
		l.add_theme_stylebox_override("normal", sb)
	else:
		l.add_theme_stylebox_override("normal", PixelBox.make(ACCENT if current else PAPER, RIM,
			Color.TRANSPARENT, Color.TRANSPARENT, 0.0, 2.0))
	return l


## Row of controls laid out left to right (sizes resolve once in the tree).
static func row(items: Array, gap := 10) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", gap)
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for it in items:
		(it as Control).size_flags_vertical = Control.SIZE_SHRINK_CENTER
		h.add_child(it)
	return h


## Progress bar: a glass capsule filled with accent sand (glass) / flat bar (classic).
static func bar(width: float, frac: float, fill := MINT) -> Control:
	if GLASS:
		var cap := GlassSurface.new("capsule")
		cap.custom_minimum_size = Vector2(width, 18)
		cap.size = cap.custom_minimum_size
		cap.set_param("fill_inset", 3.0)
		cap.set_fill(frac, fill)
		return cap
	var bg := ColorRect.new()
	bg.color = PIP_OFF
	bg.custom_minimum_size = Vector2(width, 10)
	bg.size = bg.custom_minimum_size
	var f := ColorRect.new()
	f.color = fill
	f.size = Vector2(maxf(0.0, width * clampf(frac, 0.0, 1.0)), 10)
	bg.add_child(f)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	f.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return bg


## Full-screen dimmer that eats input; returns it so callers can add a panel on top.
static func dimmer(parent: Control, alpha := 0.5) -> Control:
	var o := Control.new()
	o.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var dim := ColorRect.new()
	dim.color = Color(Glass.SHADOW, alpha * 0.75) if GLASS else Color(TEXT, alpha)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	o.add_child(dim)
	parent.add_child(o)
	if GLASS:
		dim.modulate.a = 0.0
		o.create_tween().tween_property(dim, "modulate:a", 1.0, 0.18)
	return o


## Centered dialog panel on a dimmer (settings, travel pass notice). Returns [overlay, panel].
## The panel is placed in the middle of the visible screen and pops in.
static func dialog(parent: Control, panel_size: Vector2, alpha := 0.5) -> Array:
	var o := dimmer(parent, alpha)
	var panel := Panel.new()
	skin(panel, "dialog")
	var vs := parent.get_viewport_rect().size if parent.is_inside_tree() else Vector2(720, 1280)
	panel.size = panel_size
	panel.position = ((vs - panel_size) * 0.5).round()
	panel.mouse_filter = Control.MOUSE_FILTER_STOP
	o.add_child(panel)
	pop_in(panel)
	as_popup(o)
	return [o, panel]


# ---------------------------------------------------------------- popups, back, confirm, toast (Phase 4)

static var _popup_seq := 0


## Registers `node` as an open popup: the Android back button (main.gd handle_back) closes the
## most recently opened one first, through `on_close` (default: free the node).
static func as_popup(node: Node, on_close: Callable = Callable()) -> void:
	_popup_seq += 1
	node.add_to_group("ui_popup")
	node.set_meta("popup_seq", _popup_seq)
	if on_close.is_valid():
		node.set_meta("on_back", on_close)


static func top_popup(tree: SceneTree) -> Node:
	var best: Node = null
	for n in tree.get_nodes_in_group("ui_popup"):
		if not is_instance_valid(n) or n.is_queued_for_deletion() or not n.is_inside_tree():
			continue
		if n is CanvasItem and not (n as CanvasItem).is_visible_in_tree():
			continue
		if best == null or int(n.get_meta("popup_seq", 0)) > int(best.get_meta("popup_seq", 0)):
			best = n
	return best


static func close_popup(n: Node) -> void:
	var cb: Variant = n.get_meta("on_back", null)
	if cb is Callable and (cb as Callable).is_valid():
		(cb as Callable).call()
	else:
		n.queue_free()


## Two-button confirmation (Soft Glass dialog). `on_ok` runs after the dialog closes.
static func confirm(parent: Control, title_text: String, body: String, ok_text: String, on_ok: Callable,
		cancel_text := "") -> Control:
	var d := dialog(parent, Vector2(580, 400), 0.45)
	var o: Control = d[0]
	var panel: Control = d[1]
	o.name = "ConfirmDialog"
	var t := title(title_text, 32, TEXT, HORIZONTAL_ALIGNMENT_CENTER)
	t.position = Vector2(20, 44)
	t.size = Vector2(540, 48)
	panel.add_child(t)
	var b := label(body, 20, TEXT_SOFT, HORIZONTAL_ALIGNMENT_CENTER)
	b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	b.position = Vector2(40, 108)
	b.size = Vector2(500, 120)
	panel.add_child(b)
	var row := HBoxContainer.new()
	row.position = Vector2(40, 270)
	row.size = Vector2(500, 88)
	row.add_theme_constant_override("separation", 18)
	panel.add_child(row)
	var cancel := px_button(cancel_text if cancel_text != "" else Loc.t("common.cancel"), func(): o.queue_free(), "secondary", 24)
	cancel.name = "ConfirmCancel"
	cancel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(cancel)
	var ok := px_button(ok_text, func():
		o.queue_free()
		on_ok.call(), "primary", 24)
	ok.name = "ConfirmOk"
	ok.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(ok)
	return o


## Short message pill near the bottom that fades out (store results, notices).
static func toast(parent: Control, text: String, seconds := 2.2) -> Control:
	var p := PanelContainer.new()
	p.name = "Toast"
	if GLASS:
		skin(p, "chip")
		var sb: StyleBoxEmpty = p.get_theme_stylebox("panel")
		sb.content_margin_left = 26
		sb.content_margin_right = 26
		sb.content_margin_top = 14
		sb.content_margin_bottom = 14
	else:
		p.add_theme_stylebox_override("panel", box(PAPER, 18, 2, RIM))
	var l := label(text, 20, TEXT, HORIZONTAL_ALIGNMENT_CENTER)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(420, 0)
	p.add_child(l)
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(p)
	var vs := parent.get_viewport_rect().size
	p.reset_size()
	p.position = Vector2((vs.x - p.size.x) * 0.5, 120.0 + safe_insets(parent.get_viewport()).x)  # top: never over buttons
	p.modulate.a = 0.0
	var tw := p.create_tween()
	tw.tween_property(p, "modulate:a", 1.0, 0.18)
	tw.tween_interval(seconds)
	tw.tween_property(p, "modulate:a", 0.0, 0.3)
	tw.tween_callback(p.queue_free)
	return p


## Popup entrance: fade + slight scale (Soft Glass only; classic appears at once).
static func pop_in(c: Control, from := 0.94) -> void:
	if not GLASS:
		return
	c.pivot_offset = c.size * 0.5
	c.scale = Vector2(from, from)
	c.modulate.a = 0.0
	var tw := c.create_tween().set_parallel(true)
	tw.tween_property(c, "scale", Vector2.ONE, 0.26).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(c, "modulate:a", 1.0, 0.16)
