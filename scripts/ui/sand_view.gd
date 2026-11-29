class_name SandView
extends Control
## Renders SandMap.cells directly: the byte array is uploaded as one R8 texture whenever
## the sand changes, and a palette shader colors it. No per-grain nodes, no per-pixel
## GDScript work, so falling sand (thousands of moved cells per step) costs one upload.
##
## game_config.json "sand_look" (all stages): sand_look.gdshader draws loose / moving sand as
## fine grains, a light shimmer on moving cells and a short dent where suction emptied a cell.
## The extra data stays cheap on the CPU: the start cells are uploaded once, two snapshots of the
## cells rotate every `snapshot_frames` frames (the shader compares them with the current cells,
## no per-cell loop here), and only cells a suction emptied are stamped. "enabled": false keeps
## the original sand_palette.gdshader path unchanged.

const PaletteShader := preload("res://scripts/ui/sand_palette.gdshader")
const LookShader := preload("res://scripts/ui/sand_look.gdshader")
const STAMP_PERIOD := 250  # hole stamps cycle 1..250 (0 = none); entries are cleared long before

var game: SandGame
var texture: ImageTexture
var look := false
## CPU time of the last _process (texture uploads + look bookkeeping), for benchmarks.
var last_update_usec := 0
var _sand: TextureRect
var _version := -1
var _mat: ShaderMaterial
var _snap_a: ImageTexture
var _snap_b: ImageTexture
var _snap_a_img: Image
var _snap_every := 6
var _snap_count := 0
var _snap_version := -1
var _snap_catchup := 0
var _hole: PackedByteArray
var _hole_tex: ImageTexture
var _hole_dirty := false
var _hole_queue := []  # [frame, stamp, PackedInt32Array]
var _dent_frames := 21
var _frame := 0


func bind(g: SandGame) -> void:
	game = g
	mouse_filter = MOUSE_FILTER_IGNORE
	var img := _cells_image()
	texture = ImageTexture.create_from_image(img)
	var cfg: Dictionary = StageLoader.config().get("sand_look", {})
	look = bool(cfg.get("enabled", false))
	_mat = ShaderMaterial.new()
	_mat.shader = LookShader if look else PaletteShader
	var pal := PackedColorArray()
	pal.resize(16)
	for i in g.map.palette.size():
		pal[i] = g.map.palette[i]
	_mat.set_shader_parameter("palette", pal)
	if look:
		_setup_look(cfg, img)
	_sand = TextureRect.new()
	_sand.texture = texture
	_sand.material = _mat
	_sand.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_sand.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_sand.stretch_mode = TextureRect.STRETCH_SCALE
	_sand.mouse_filter = MOUSE_FILTER_IGNORE
	_sand.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	add_child(_sand)
	_version = g.sand_version
	queue_redraw()


func _cells_image() -> Image:
	return Image.create_from_data(game.map.width, game.map.height, false, Image.FORMAT_R8, game.map.cells)


func _setup_look(cfg: Dictionary, start: Image) -> void:
	var n := game.map.width
	var grain: Dictionary = cfg.get("grain", {})
	var motion: Dictionary = cfg.get("motion", {})
	var dent: Dictionary = cfg.get("dent", {})
	_snap_every = maxi(1, int(cfg.get("snapshot_frames", 6)))
	_dent_frames = clampi(int(dent.get("frames", 21)), 1, STAMP_PERIOD - 10)
	_snap_a_img = start.duplicate()
	_snap_a = ImageTexture.create_from_image(_snap_a_img)
	_snap_b = ImageTexture.create_from_image(start.duplicate())
	_hole = PackedByteArray()
	_hole.resize(n * game.map.height)
	_hole_tex = ImageTexture.create_from_image(Image.create_from_data(n, game.map.height, false, Image.FORMAT_R8, _hole))
	_snap_version = game.sand_version
	_mat.set_shader_parameter("n", n)
	_mat.set_shader_parameter("orig_tex", ImageTexture.create_from_image(start.duplicate()))
	_mat.set_shader_parameter("snap_a", _snap_a)
	_mat.set_shader_parameter("snap_b", _snap_b)
	_mat.set_shader_parameter("hole_tex", _hole_tex)
	_mat.set_shader_parameter("grain_on", bool(grain.get("enabled", true)))
	_mat.set_shader_parameter("micro", float(grain.get("micro", 3)))
	_mat.set_shader_parameter("jitter", float(grain.get("jitter", 1.4)))
	_mat.set_shader_parameter("grain_shade", float(grain.get("shade", 0.12)))
	_mat.set_shader_parameter("motion_strength", float(motion.get("strength", 0.5)) if bool(motion.get("enabled", true)) else 0.0)
	_mat.set_shader_parameter("motion_speed", float(motion.get("speed", 30.0)))
	_mat.set_shader_parameter("dent_strength", float(dent.get("strength", 0.25)) if bool(dent.get("enabled", true)) else 0.0)
	_mat.set_shader_parameter("dent_frames", float(_dent_frames))
	game.grains_collected.connect(_on_grains)


func grain_size() -> float:
	return size.x / game.map.width


## Local-space center of sand pixel `index`.
func grain_center(index: int) -> Vector2:
	var w := game.map.width
	var g := grain_size()
	@warning_ignore("integer_division")
	return Vector2((index % w + 0.5) * g, (index / w + 0.5) * g)


func _stamp() -> int:
	return _frame % STAMP_PERIOD + 1


func _on_grains(_block: SandBlock, indices: PackedInt32Array) -> void:
	if indices.is_empty():
		return
	var st := _stamp()
	for i in indices:
		_hole[i] = st
	_hole_queue.append([_frame, st, indices])
	_hole_dirty = true


func _process(_delta: float) -> void:
	if game == null:
		return
	var t0 := Time.get_ticks_usec()
	var cells_img: Image = null
	if game.sand_version != _version:
		_version = game.sand_version
		cells_img = _cells_image()
		texture.update(cells_img)
	if look:
		_update_look(cells_img)
	last_update_usec = Time.get_ticks_usec() - t0


func _update_look(cells_img: Image) -> void:
	_frame += 1
	_mat.set_shader_parameter("now_stamp", float(_stamp()))
	# Snapshots: rotate while the sand changes, then once more so both catch up and the
	# shader sees no motion at rest.
	_snap_count += 1
	if _snap_count >= _snap_every:
		_snap_count = 0
		if game.sand_version != _snap_version or _snap_catchup > 0:
			var cur := cells_img if cells_img != null else _cells_image()
			_snap_b.update(_snap_a_img)
			_snap_a_img = cur
			_snap_a.update(cur)
			_snap_catchup = 1 if game.sand_version != _snap_version else 0
			_snap_version = game.sand_version
	# Dent stamps: clear entries older than the fade (only if not re-stamped since).
	while not _hole_queue.is_empty() and _frame - int(_hole_queue[0][0]) > _dent_frames:
		var e: Array = _hole_queue.pop_front()
		var st: int = e[1]
		for i in e[2]:
			if _hole[i] == st:
				_hole[i] = 0
		_hole_dirty = true
	if _hole_dirty:
		_hole_dirty = false
		_hole_tex.update(Image.create_from_data(game.map.width, game.map.height, false, Image.FORMAT_R8, _hole))


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), UiKit.EMPTY_SAND)
	# Faint dot pattern so emptied areas read as an empty glass, not a missing image.
	var step := 20.0
	var dot := UiKit.EMPTY_SAND.darkened(0.05)
	var y := step * 0.5
	while y < size.y:
		var x := step * 0.5
		while x < size.x:
			draw_rect(Rect2(x - 1.5, y - 1.5, 3, 3), dot)
			x += step
		y += step
