class_name Glass
extends RefCounted
## "Crystal Sand" design system: color tokens, Soft Glass surface presets and widget factories
## shared by every screen that adopts the look (Phase 2: the puzzle screen).
##   Soft Glass   (GlassSurface, glass_surface.gdshader): panels, buttons, frame, progress.
##   Crystal Glass (CrystalBlock, crystal_block.gdshader): the sand vessels on the board.
## The look is chosen in data/game_config.json "ui_style.look" ("crystal_glass" | "classic");
## a `--ui-look=` command-line argument overrides it (comparisons, screenshots).

# Base palette (request) + the existing coral as the action / selection accent.
const CREAM := Color("#F8F5EF")
const SKY := Color("#E2EEF6")
const LAVENDER := Color("#E8E1F5")
const ROSE := Color("#F5DBE3")
const MINT := Color("#DDECE5")
const CRYSTAL := Color("#FFFFFF")
const CORAL := Color("#FF9F7A")
const CORAL_DEEP := Color("#EE8063")
# Text: deep muted indigo reads on every pastel above (contrast >= 7:1 on CREAM / LAVENDER).
const INK := Color("#463F63")
const INK_SOFT := Color("#756D93")
const EDGE := Color("#B7AED6")
const SHADOW := Color(0.30, 0.25, 0.48, 1.0)
# Board tray.
const TRAY := Color(0.965, 0.955, 0.99, 0.80)
const SLOT := Color("#E9E3F4")
const SLOT_SHADE := Color("#D9D0EA")
const WALL_TOP := Color("#F3F0FA")
const WALL_BODY := Color("#CFC6E3")

const SURFACES := {
	"panel": {
		"radius": 26.0, "body_top": Color(1, 1, 1, 0.66), "body_bottom": Color(0.96, 0.95, 1.0, 0.52),
		"edge_hi": Color(1, 1, 1, 0.95), "edge_lo": Color(0.72, 0.68, 0.86, 0.55),
		"shadow_col": Color(0.30, 0.25, 0.48, 0.14), "shadow_off": Vector2(0, 6), "shadow_blur": 16.0,
		"sheen": 0.45, "rim_w": 1.6, "fill": -1.0,
	},
	"frame": {
		"radius": 30.0, "body_top": Color(1, 1, 1, 0.55), "body_bottom": Color(0.94, 0.92, 1.0, 0.50),
		"edge_hi": Color(1, 1, 1, 1.0), "edge_lo": Color(0.66, 0.61, 0.84, 0.70),
		"shadow_col": Color(0.30, 0.25, 0.48, 0.18), "shadow_off": Vector2(0, 10), "shadow_blur": 22.0,
		"sheen": 0.35, "rim_w": 2.0, "fill": -1.0,
	},
	"button": {
		"radius": 40.0, "body_top": Color(1, 1, 1, 0.78), "body_bottom": Color(0.95, 0.94, 1.0, 0.62),
		"edge_hi": Color(1, 1, 1, 1.0), "edge_lo": Color(0.70, 0.66, 0.86, 0.60),
		"shadow_col": Color(0.30, 0.25, 0.48, 0.16), "shadow_off": Vector2(0, 6), "shadow_blur": 12.0,
		"sheen": 0.55, "rim_w": 1.6, "fill": -1.0,
	},
	"primary": {
		"radius": 40.0, "body_top": Color("#FFB89C"), "body_bottom": Color("#F48C6E"),
		"edge_hi": Color(1, 1, 1, 0.95), "edge_lo": Color(0.85, 0.42, 0.33, 0.65),
		"shadow_col": Color(0.80, 0.38, 0.30, 0.25), "shadow_off": Vector2(0, 7), "shadow_blur": 14.0,
		"sheen": 0.45, "rim_w": 1.6, "fill": -1.0,
	},
	"capsule": {
		"radius": 15.0, "body_top": Color(1, 1, 1, 0.55), "body_bottom": Color(0.93, 0.91, 0.99, 0.55),
		"edge_hi": Color(1, 1, 1, 1.0), "edge_lo": Color(0.66, 0.61, 0.84, 0.65),
		"shadow_col": Color(0.30, 0.25, 0.48, 0.10), "shadow_off": Vector2(0, 3), "shadow_blur": 6.0,
		"sheen": 0.6, "rim_w": 1.4, "fill": 0.0, "fill_col": Color("#F7A6BC"), "fill_inset": 4.0, "grain": 3.0,
	},
}

static var _look := ""
static var _bg: Texture2D


static func look() -> String:
	if _look == "":
		_look = str(StageLoader.config().get("ui_style", {}).get("look", "crystal_glass"))
		for a in OS.get_cmdline_user_args():
			if a.begins_with("--ui-look="):
				_look = a.substr(10)
	return _look


static func enabled() -> bool:
	return look() == "crystal_glass"


## "high" (default) or "low": low drops the per-pixel normal samples and corner glints of the
## vessel shader (screen-derivative normals instead): a lighter path for weak GPUs.
static func high_quality() -> bool:
	return str(StageLoader.config().get("ui_style", {}).get("glass_quality", "high")) != "low"


static func surface(kind: String, rect := Rect2()) -> GlassSurface:
	var s := GlassSurface.new(kind)
	if rect.has_area():
		s.position = rect.position
		s.size = rect.size
	return s


## Pastel sky gradient with a few soft light pools, baked once into a small texture and
## stretched with linear filtering (no per-frame shader, no full-screen blur).
static func background_texture() -> Texture2D:
	if _bg != null:
		return _bg
	var w := 72
	var h := 128
	var img := Image.create(w, h, false, Image.FORMAT_RGBA8)
	var stops := [[0.0, SKY.lerp(CRYSTAL, 0.15)], [0.38, LAVENDER], [0.72, ROSE.lerp(LAVENDER, 0.35)], [1.0, CREAM]]
	var lights := [[Vector2(0.12, 0.10), 0.30, 0.55], [Vector2(0.92, 0.30), 0.26, 0.40],
		[Vector2(0.08, 0.78), 0.28, 0.35], [Vector2(0.85, 0.95), 0.30, 0.45]]
	for y in h:
		var v := float(y) / (h - 1)
		var base: Color = stops[0][1]
		for i in range(1, stops.size()):
			if v <= stops[i][0]:
				var a: float = (v - stops[i - 1][0]) / (stops[i][0] - stops[i - 1][0])
				base = (stops[i - 1][1] as Color).lerp(stops[i][1], smoothstep(0.0, 1.0, a))
				break
		for x in w:
			var c := base
			var uv := Vector2(float(x) / (w - 1), v * 16.0 / 9.0)
			for l in lights:
				var lp: Vector2 = l[0]
				var d := uv.distance_to(Vector2(lp.x, lp.y * 16.0 / 9.0))
				c = c.lerp(CRYSTAL, float(l[2]) * exp(-pow(d / float(l[1]), 2.0)))
			img.set_pixel(x, y, c)
	_bg = ImageTexture.create_from_image(img)
	return _bg


static func background() -> TextureRect:
	var t := TextureRect.new()
	t.texture = background_texture()
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_SCALE
	t.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	t.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	return t


static func label(text: String, size := 26, color := INK, bold := false, align := HORIZONTAL_ALIGNMENT_LEFT) -> Label:
	var l := UiKit.title(text, size, color, align) if bold else UiKit.label(text, size, color, align)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


## Soft Glass button: a Button with empty styleboxes over a GlassSurface drawn behind it.
## kind: "button" (clear glass) or "primary" (coral glass). Press / hover animate the glass and
## scale the button slightly. Touch target stays >= 72 px tall (≈ 41dp on a 411dp phone).
static func button(text: String, cb: Callable, kind := "button", icon_name := "", size := 24) -> Button:
	var b := Button.new()
	b.text = text
	b.add_theme_font_override("font", UiKit.bold_font())
	b.add_theme_font_size_override("font_size", size)
	var fg := Color.WHITE if kind == "primary" else INK
	for c in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]:
		b.add_theme_color_override(c, fg)
	b.add_theme_color_override("font_disabled_color", INK_SOFT)
	var empty := StyleBoxEmpty.new()
	empty.content_margin_left = 18
	empty.content_margin_right = 18
	for st in ["normal", "hover", "pressed", "focus", "disabled", "hover_pressed"]:
		b.add_theme_stylebox_override(st, empty)
	if icon_name != "":
		b.icon = UiKit.icon_texture(icon_name, fg, 3)
		b.add_theme_constant_override("h_separation", 10)
		b.add_theme_color_override("icon_normal_color", fg)
	b.custom_minimum_size = Vector2(0, 76)
	var glass := GlassSurface.new(kind)
	glass.show_behind_parent = true
	glass.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	b.add_child(glass)
	b.button_down.connect(func():
		glass.set_pressed_look(true)
		_pop(b, 0.965))
	b.button_up.connect(func():
		glass.set_pressed_look(false)
		_pop(b, 1.0))
	b.mouse_entered.connect(func(): glass.set_glow(true))
	b.mouse_exited.connect(func(): glass.set_glow(false))
	b.resized.connect(func(): b.pivot_offset = b.size * 0.5)
	b.pressed.connect(func():
		Sfx.play("ui_tap")
		cb.call())
	return b


static func _pop(c: Control, to: float) -> void:
	var tw := c.create_tween()
	tw.tween_property(c, "scale", Vector2(to, to), 0.09 if to < 1.0 else 0.16) \
		.set_trans(Tween.TRANS_SINE if to < 1.0 else Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
