class_name Glass
extends RefCounted
## "Crystal Sand" design system: color tokens, Soft Glass surface presets and widget factories.
## Phase 2: the puzzle screen. Phase 3: every screen, through UiKit (whose helpers draw these
## surfaces when the look is crystal_glass): cards, chips, sheets, dialogs, photo frames.
##   Soft Glass   (GlassSurface, glass_surface.gdshader): panels, buttons, frame, progress.
##   Crystal Glass (CrystalBlock, crystal_block.gdshader): the sand vessels on the board.
## The look is chosen in data/game_config.json "ui_style.look" ("crystal_glass" | "classic");
## a `--ui-look=` command-line argument overrides it (comparisons, screenshots).
## ui_style.glass_variant picks a preset of the same shaders (VARIANTS, `--glass-variant=`).
## Destination themes (background gradient + accent) come from data/ui_themes.json (theme_for).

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
		"radius": 28.0, "body_top": Color(1, 1, 1, 0.70), "body_bottom": Color(0.96, 0.95, 1.0, 0.52),
		"edge_hi": Color(1, 1, 1, 1.0), "edge_lo": Color(0.66, 0.61, 0.84, 0.60),
		"shadow_col": Color(0.30, 0.25, 0.48, 0.16), "shadow_off": Vector2(0, 8), "shadow_blur": 18.0,
		"sheen": 0.50, "rim_w": 1.6, "fill": -1.0, "depth": 1.0,
	},
	"frame": {
		"radius": 30.0, "body_top": Color(1, 1, 1, 0.62), "body_bottom": Color(0.94, 0.92, 1.0, 0.55),
		"edge_hi": Color(1, 1, 1, 1.0), "edge_lo": Color(0.60, 0.55, 0.80, 0.75),
		"shadow_col": Color(0.30, 0.25, 0.48, 0.20), "shadow_off": Vector2(0, 12), "shadow_blur": 26.0,
		"sheen": 0.35, "rim_w": 2.0, "fill": -1.0, "ring": 12.0,
	},
	"tray": {
		"radius": 20.0, "radius_top": 0.0, "body_top": Color(1, 1, 1, 0.46), "body_bottom": Color(0.97, 0.96, 1.0, 0.34),
		"edge_hi": Color(1, 1, 1, 0.0), "edge_lo": Color(0.66, 0.61, 0.84, 0.35),
		"shadow_col": Color(0.30, 0.25, 0.48, 0.0), "shadow_off": Vector2(0, 0), "shadow_blur": 1.0,
		"sheen": 0.25, "rim_w": 1.2, "fill": -1.0,
	},
	"button": {
		"radius": 40.0, "body_top": Color(1, 1, 1, 0.84), "body_bottom": Color(0.95, 0.94, 1.0, 0.62),
		"edge_hi": Color(1, 1, 1, 1.0), "edge_lo": Color(0.64, 0.60, 0.84, 0.65),
		"shadow_col": Color(0.30, 0.25, 0.48, 0.18), "shadow_off": Vector2(0, 7), "shadow_blur": 14.0,
		"sheen": 0.60, "rim_w": 1.6, "fill": -1.0, "depth": 1.0,
	},
	"primary": {
		"radius": 40.0, "body_top": Color("#FFB89C"), "body_bottom": Color("#F48C6E"),
		"edge_hi": Color(1, 1, 1, 0.95), "edge_lo": Color(0.85, 0.42, 0.33, 0.65),
		"shadow_col": Color(0.80, 0.38, 0.30, 0.25), "shadow_off": Vector2(0, 7), "shadow_blur": 14.0,
		"sheen": 0.45, "rim_w": 1.6, "fill": -1.0, "depth": 1.0,
	},
	# Phase 3: every other screen (cards, chips, sheets, dialogs, photo frames).
	"card": {
		"radius": 24.0, "body_top": Color(1, 1, 1, 0.74), "body_bottom": Color(0.97, 0.96, 1.0, 0.56),
		"edge_hi": Color(1, 1, 1, 1.0), "edge_lo": Color(0.66, 0.61, 0.84, 0.55),
		"shadow_col": Color(0.30, 0.25, 0.48, 0.14), "shadow_off": Vector2(0, 7), "shadow_blur": 16.0,
		"sheen": 0.45, "rim_w": 1.6, "fill": -1.0, "depth": 1.0,
	},
	"card_hi": {
		"radius": 24.0, "body_top": Color(1, 0.99, 0.98, 0.86), "body_bottom": Color(1.0, 0.95, 0.93, 0.66),
		"edge_hi": Color(1, 1, 1, 1.0), "edge_lo": Color(0.93, 0.50, 0.39, 0.85),
		"shadow_col": Color(0.80, 0.38, 0.30, 0.20), "shadow_off": Vector2(0, 8), "shadow_blur": 18.0,
		"sheen": 0.5, "rim_w": 2.2, "fill": -1.0, "depth": 1.0,
	},
	"muted": {
		"radius": 20.0, "body_top": Color(1, 1, 1, 0.40), "body_bottom": Color(0.96, 0.95, 1.0, 0.30),
		"edge_hi": Color(1, 1, 1, 0.85), "edge_lo": Color(0.66, 0.61, 0.84, 0.35),
		"shadow_col": Color(0.30, 0.25, 0.48, 0.0), "shadow_off": Vector2(0, 0), "shadow_blur": 1.0,
		"sheen": 0.3, "rim_w": 1.4, "fill": -1.0,
	},
	"chip": {
		"radius": 26.0, "body_top": Color(1, 1, 1, 0.82), "body_bottom": Color(0.96, 0.95, 1.0, 0.62),
		"edge_hi": Color(1, 1, 1, 1.0), "edge_lo": Color(0.64, 0.60, 0.84, 0.55),
		"shadow_col": Color(0.30, 0.25, 0.48, 0.12), "shadow_off": Vector2(0, 4), "shadow_blur": 8.0,
		"sheen": 0.55, "rim_w": 1.4, "fill": -1.0,
	},
	"chip_on": {
		"radius": 26.0, "body_top": Color("#8A80B8"), "body_bottom": Color("#5E5490"),
		"edge_hi": Color(1, 1, 1, 0.85), "edge_lo": Color(0.22, 0.18, 0.40, 0.6),
		"shadow_col": Color(0.30, 0.25, 0.48, 0.22), "shadow_off": Vector2(0, 4), "shadow_blur": 8.0,
		"sheen": 0.4, "rim_w": 1.4, "fill": -1.0,
	},
	"sheet": {
		"radius": 40.0, "radius_top": 40.0, "body_top": Color(1, 1, 1, 0.80), "body_bottom": Color(0.98, 0.97, 1.0, 0.72),
		"edge_hi": Color(1, 1, 1, 1.0), "edge_lo": Color(0.66, 0.61, 0.84, 0.45),
		"shadow_col": Color(0.30, 0.25, 0.48, 0.18), "shadow_off": Vector2(0, -6), "shadow_blur": 22.0,
		"sheen": 0.35, "rim_w": 1.8, "fill": -1.0,
	},
	"dialog": {
		"radius": 34.0, "body_top": Color(1, 1, 1, 0.90), "body_bottom": Color(0.97, 0.96, 1.0, 0.80),
		"edge_hi": Color(1, 1, 1, 1.0), "edge_lo": Color(0.62, 0.57, 0.82, 0.65),
		"shadow_col": Color(0.30, 0.25, 0.48, 0.24), "shadow_off": Vector2(0, 14), "shadow_blur": 28.0,
		"sheen": 0.45, "rim_w": 2.0, "fill": -1.0, "depth": 1.0,
	},
	"photo": {
		"radius": 18.0, "body_top": Color(1, 1, 1, 0.70), "body_bottom": Color(0.95, 0.94, 1.0, 0.60),
		"edge_hi": Color(1, 1, 1, 1.0), "edge_lo": Color(0.58, 0.53, 0.80, 0.70),
		"shadow_col": Color(0.30, 0.25, 0.48, 0.20), "shadow_off": Vector2(0, 8), "shadow_blur": 16.0,
		"sheen": 0.35, "rim_w": 1.8, "fill": -1.0, "ring": 10.0,
	},
	"capsule": {
		"radius": 15.0, "body_top": Color(1, 1, 1, 0.50), "body_bottom": Color(0.90, 0.88, 0.98, 0.60),
		"edge_hi": Color(1, 1, 1, 1.0), "edge_lo": Color(0.58, 0.53, 0.80, 0.75),
		"shadow_col": Color(0.30, 0.25, 0.48, 0.12), "shadow_off": Vector2(0, 3), "shadow_blur": 6.0,
		"sheen": 0.3, "rim_w": 1.5, "fill": 0.0, "fill_col": Color("#F7A6BC"), "fill_inset": 4.0, "grain": 2.5,
		"tube": 1.0,
	},
}

## Phase 2 surfaces as shipped (variant A keeps them for an exact comparison).
const SURFACES_P2 := {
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

## Phase 2 / 2.1 comparison presets. One vessel shader, one surface shader: only parameters
## differ. A = Phase 2 as shipped. B = clearer inside, softer gloss. C = clear inside + crystal
## wall model + identity correction. D = C + glass tray (subtle grid, masked behind vessels).
const VARIANTS := {
	"A": {"crystal": 0.0, "cav_a": 0.85, "cav_tint": 0.50, "gloss": 1.0, "contour": 0.60, "id_inner": 0.0,
		"wall": 7.0, "tray": "slots", "ident": false, "badge": "pill", "chrome": "p2"},
	"B": {"crystal": 0.0, "cav_a": 0.26, "cav_tint": 0.42, "gloss": 0.25, "contour": 0.45, "id_inner": 0.0,
		"wall": 7.0, "tray": "slots", "ident": false, "badge": "pill"},
	"C": {"crystal": 1.0, "cav_a": 0.10, "cav_tint": 0.35, "gloss": 0.10, "contour": 0.50, "id_inner": 0.85,
		"wall": 9.5, "tray": "slots", "ident": true, "badge": "chip"},
	"D": {"crystal": 1.0, "cav_a": 0.10, "cav_tint": 0.35, "gloss": 0.10, "contour": 0.50, "id_inner": 0.85,
		"wall": 9.5, "tray": "glass", "ident": true, "badge": "chip"},
}
## Two block colors closer than this (CIE76 ΔE) get separated identity rims.
const NEAR_DELTA_E := 25.0
## Phase 2.3: a sand color this close to an empty tray slot (white snow, pale cream) gets the
## "pale" identity: an inked rim and inner glow, so a pale vessel never reads as an empty slot.
const PALE_DELTA_E := 30.0

static var _look := ""
static var _variant := ""
static var _bg := {}
static var _themes := {}


## Command-line comparison switches (--ui-look, --glass-variant, --glass-quality) apply to debug
## builds only; release builds always use data/game_config.json ui_style (Phase 2.3 release check).
static func _debug_args() -> PackedStringArray:
	return OS.get_cmdline_user_args() if OS.is_debug_build() else PackedStringArray()


static func look() -> String:
	if _look == "":
		_look = str(StageLoader.config().get("ui_style", {}).get("look", "crystal_glass"))
		for a in _debug_args():
			if a.begins_with("--ui-look="):
				_look = a.substr(10)
	return _look


static func enabled() -> bool:
	return look() == "crystal_glass"


## Comparison / screenshot tools switch looks at runtime (the next built screen uses them).
static func override_look(p_look: String, p_variant := "") -> void:
	_look = p_look
	if p_variant != "":
		_variant = p_variant
	UiKit.refresh_look()


static func variant() -> String:
	if _variant == "":
		_variant = str(StageLoader.config().get("ui_style", {}).get("glass_variant", "D"))
		for a in _debug_args():
			if a.begins_with("--glass-variant="):
				_variant = a.substr(16)
		if not VARIANTS.has(_variant):
			_variant = "D"
	return _variant


static func variant_spec() -> Dictionary:
	return VARIANTS[variant()]


# ---------------------------------------------------------------- block identity colors

## The sand color made more saturated (identity lines, badge dots). Never used for sand itself.
static func vivid(c: Color, amt := 0.3) -> Color:
	return Color.from_hsv(c.h, minf(1.0, c.s * 1.5 + amt), c.v * 0.92, 1.0)


## CIE76 color difference (sRGB -> Lab, D65).
static func delta_e(a: Color, b: Color) -> float:
	var la := _lab(a)
	var lb := _lab(b)
	return la.distance_to(lb)


static func _lab(c: Color) -> Vector3:
	var lin := func(v: float) -> float: return v / 12.92 if v <= 0.04045 else pow((v + 0.055) / 1.055, 2.4)
	var r: float = lin.call(c.r)
	var g: float = lin.call(c.g)
	var b: float = lin.call(c.b)
	var x := (0.4124 * r + 0.3576 * g + 0.1805 * b) / 0.95047
	var y := 0.2126 * r + 0.7152 * g + 0.0722 * b
	var z := (0.0193 * r + 0.1192 * g + 0.9505 * b) / 1.08883
	var f := func(t: float) -> float: return pow(t, 1.0 / 3.0) if t > 0.008856 else 7.787 * t + 16.0 / 116.0
	var fx: float = f.call(x)
	var fy: float = f.call(y)
	var fz: float = f.call(z)
	return Vector3(116.0 * fy - 16.0, 500.0 * (fx - fy), 200.0 * (fy - fz))


## Identity colors for the block colors in play: {"rim", "id", "near", "role"} per input color,
## same order. Rims normally follow CrystalBlock.rim_color. When `separate`, color pairs closer
## than NEAR_DELTA_E are pulled apart by lightness, closest pairs first: the darker sand gets a
## deep inked rim ("deep"), the lighter one a vivid rim of its own hue ("vivid"). A color whose
## partner already has a role takes the opposite one, so a chain of similar colors alternates
## instead of ending with two equal rims. Colors within PALE_DELTA_E of an empty slot become "pale"
## (inked rim + inner glow) whatever their pairs. The sand palette itself is never changed.
static func identity_colors(colors: Array, separate := true) -> Array:
	var out := []
	for c in colors:
		out.append({"rim": CrystalBlock.rim_color(c), "id": vivid(c), "near": -1.0, "role": ""})
	if not separate:
		return out
	var pairs := []
	for i in colors.size():
		for j in range(i + 1, colors.size()):
			var de := delta_e(colors[i], colors[j])
			if de < NEAR_DELTA_E:
				pairs.append([de, i, j])
	pairs.sort_custom(func(x, y): return x[0] < y[0])
	for pr in pairs:
		var i: int = pr[1]
		var j: int = pr[2]
		var ri: String = out[i].role
		var rj: String = out[j].role
		if ri != "" and rj != "":
			continue
		if ri == "" and rj == "":
			var i_dark: bool = (colors[i] as Color).get_luminance() <= (colors[j] as Color).get_luminance()
			out[i].role = "deep" if i_dark else "vivid"
			out[j].role = "vivid" if i_dark else "deep"
		elif ri == "":
			out[i].role = "deep" if rj == "vivid" else "vivid"
		else:
			out[j].role = "deep" if ri == "vivid" else "vivid"
		if out[i].near < 0.0:
			out[i].near = pr[0]
		if out[j].near < 0.0:
			out[j].near = pr[0]
	var pale_on := not (OS.is_debug_build() and "--no-pale-ident" in OS.get_cmdline_user_args())  # comparison shots
	for n in colors.size():
		if pale_on and delta_e(colors[n], SLOT) < PALE_DELTA_E:
			out[n].role = "pale"
	for n in colors.size():
		var c: Color = colors[n]
		if out[n].role == "pale":
			out[n].rim = c.lerp(INK, 0.80)
			out[n].id = INK_SOFT.lerp(c, 0.15)
		elif out[n].role == "deep":
			out[n].rim = vivid(c).lerp(INK, 0.62)
			out[n].id = vivid(c, 0.35).darkened(0.30)
		elif out[n].role == "vivid":
			out[n].rim = vivid(c, 0.4).darkened(0.15)
			out[n].id = vivid(c, 0.5)
	return out


# ---------------------------------------------------------------- destination themes

## Theme for a destination: data/ui_themes.json "destinations"[id], else "continents"[continent],
## else "default". Missing keys fall back to "default", so a theme may set only what differs.
static func theme_for(destination_id: String, continent := "") -> Dictionary:
	if _themes.is_empty():
		var f := FileAccess.open("res://data/ui_themes.json", FileAccess.READ)
		_themes = JSON.parse_string(f.get_as_text()) if f != null else {}
		if _themes == null or not _themes is Dictionary:
			_themes = {}
	var base: Dictionary = _themes.get("default", {})
	var spec: Dictionary = _themes.get("destinations", {}).get(destination_id,
		_themes.get("continents", {}).get(continent, {}))
	var t := base.duplicate()
	t.merge(spec, true)
	t["id"] = destination_id if _themes.get("destinations", {}).has(destination_id) else \
		(continent if _themes.get("continents", {}).has(continent) else "default")
	return t


## Theme for a destination id, its continent taken from the travel catalog.
static func destination_theme(destination_id: String) -> Dictionary:
	var d: Dictionary = TravelCatalog.destination(destination_id)
	return theme_for(destination_id, str(d.get("continent", "")))


static func theme_colors(theme: Dictionary) -> Array[Color]:
	var out: Array[Color] = []
	for h in theme.get("bg", []):
		out.append(Color(str(h)))
	if out.size() < 2:
		out = [SKY.lerp(CRYSTAL, 0.15), LAVENDER, ROSE.lerp(LAVENDER, 0.35), CREAM]
	return out


static func theme_accent(theme: Dictionary) -> Color:
	return Color(str(theme.get("accent", "#F7A6BC")))


## "high" (default) or "low": low drops the per-pixel normal samples and corner glints of the
## vessel shader (screen-derivative normals instead): a lighter path for weak GPUs.
static func high_quality() -> bool:
	var q := str(StageLoader.config().get("ui_style", {}).get("glass_quality", "high"))
	for a in _debug_args():
		if a.begins_with("--glass-quality="):
			q = a.substr(16)
	return q != "low"


## Surface preset for the current variant (A keeps the Phase 2 presets).
static func surface_spec(kind: String) -> Dictionary:
	var set_: Dictionary = SURFACES_P2 if (enabled() and variant_spec().get("chrome", "") == "p2") else SURFACES
	return set_.get(kind, SURFACES.get(kind, SURFACES.panel))


static func surface(kind: String, rect := Rect2()) -> GlassSurface:
	var s := GlassSurface.new(kind)
	if rect.has_area():
		s.position = rect.position
		s.size = rect.size
	return s


## Pastel sky gradient with a few soft light pools, baked once into a small texture and
## stretched with linear filtering (no per-frame shader, no full-screen blur).
static func background_texture(theme := {}) -> Texture2D:
	var key := str(theme.get("id", "default")) + str(theme.get("bg", []))
	if _bg.has(key):
		return _bg[key]
	var w := 72
	var h := 128
	var img := Image.create(w, h, false, Image.FORMAT_RGBA8)
	var cs := theme_colors(theme)
	var stops := []
	for i in cs.size():
		stops.append([float(i) / (cs.size() - 1), cs[i]])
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
	var tex := ImageTexture.create_from_image(img)
	_bg[key] = tex
	return tex


static func background(theme := {}) -> TextureRect:
	var t := TextureRect.new()
	t.texture = background_texture(theme)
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
	# Disabled look (Phase 3): the glass fades; label color comes from font_disabled_color.
	b.draw.connect(func(): glass.modulate.a = 0.5 if b.disabled else 1.0)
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
