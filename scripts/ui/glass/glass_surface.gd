class_name GlassSurface
extends Control
## One Soft Glass surface (glass_surface.gdshader) filling this control's rect. Presets live in
## Glass.SURFACES; set `kind` before adding it to the tree, or call apply_kind().
## Children draw on top normally; for a button background use Glass.button() (show_behind_parent).

const SurfaceShader := preload("res://scripts/ui/glass/glass_surface.gdshader")

var kind := "panel"
var _mat: ShaderMaterial
var _pad := 0.0
var _press := 0.0
var _press_to := 0.0
var _glow := 0.0
var _glow_to := 0.0


func _init(p_kind := "panel") -> void:
	kind = p_kind
	mouse_filter = MOUSE_FILTER_IGNORE
	_mat = ShaderMaterial.new()
	_mat.shader = SurfaceShader
	material = _mat
	apply_kind(kind)
	resized.connect(_on_resized)


func apply_kind(p_kind: String) -> void:
	kind = p_kind
	var spec: Dictionary = Glass.SURFACES.get(kind, Glass.SURFACES.panel)
	for key in spec:
		_mat.set_shader_parameter(key, spec[key])
	var off: Vector2 = spec.get("shadow_off", Vector2(0, 6))
	_pad = float(spec.get("shadow_blur", 14.0)) + off.length() + 2.0
	_on_resized()


func set_param(param: String, v: Variant) -> void:
	_mat.set_shader_parameter(param, v)


## Progress capsule fill (0..1); colored sand under the glass sheen.
func set_fill(f: float, col := Color(-1, 0, 0)) -> void:
	_mat.set_shader_parameter("fill", clampf(f, 0.0, 1.0))
	if col.r >= 0.0:
		_mat.set_shader_parameter("fill_col", col)


## Animated touch feedback (Glass.button wires these).
func set_pressed_look(on: bool) -> void:
	_press_to = 1.0 if on else 0.0
	set_process(true)


func set_glow(on: bool) -> void:
	_glow_to = 1.0 if on else 0.0
	set_process(true)


func _process(delta: float) -> void:
	var a := 1.0 - exp(-delta * 18.0)
	_press = lerpf(_press, _press_to, a)
	_glow = lerpf(_glow, _glow_to, a)
	if absf(_press - _press_to) < 0.01 and absf(_glow - _glow_to) < 0.01:
		_press = _press_to
		_glow = _glow_to
		set_process(false)
	_mat.set_shader_parameter("press", _press)
	_mat.set_shader_parameter("glow", _glow)


func _ready() -> void:
	set_process(false)


func _on_resized() -> void:
	_mat.set_shader_parameter("size", size)
	queue_redraw()


func _draw() -> void:
	_mat.set_shader_parameter("size", size)  # resized is not emitted before entering the tree
	draw_rect(Rect2(Vector2(-_pad, -_pad), size + Vector2(_pad, _pad) * 2.0), Color.WHITE)
