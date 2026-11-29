extends SceneTree
## Sand look comparison (mockup only; game render files untouched). Plays one gravity stage
## with the real SandGame (instant policy moves, fixed 1/60 s ticks) and renders the SAME game
## state side by side in SubViewports:
##   current  = the game's own SandView (sand_palette.gdshader) + GrainFx suction particles
##   A / C / C2 / H / A+C2+H = the same SandView with its material swapped for
##                       tests/sandfx/sand_fx_preview.gdshader (see that file), same particles.
## Windowed run (needs a renderer):
##   godot --path . --fixed-fps 60 -s res://tests/sand_fx_preview.gd -- --out=DIR \
##       [--stage=gyeongju_01] [--extra=res://tests/fixtures/gyeongju_test_stages.json]
##       [--windows=0-16,30-38] [--every=3]
## Writes DIR/fNNNNN.png (one row of panels per captured frame) and DIR/timing.json
## (CPU cost of the helper maps per frame).

const FxShader := preload("res://tests/sandfx/sand_fx_preview.gdshader")
const P := 384
const STRIP := 30
## [label, fx_a, fx_c, fx_h, fx_c2]
const MODES := [["current", false, false, false, false], ["A", true, false, false, false],
	["C", false, true, false, false], ["C2", false, false, false, true], ["H", false, false, true, false],
	["A+C2+H", true, false, true, true]]

var game: SandGame
var out := ""
var windows := [[0.0, 16.0], [30.0, 38.0]]
var every := 3
var views: Array[SubViewport] = []
var fxs: Array[GrainFx] = []
var _prev := PackedByteArray()
var _age := PackedFloat32Array()
var _hole := PackedFloat32Array()
var _age_tex: ImageTexture
var _hole_tex: ImageTexture
var _map_usec := 0
var _map_frames := 0


func _initialize() -> void:
	var stage_id := "gyeongju_01"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out = a.substr(6)
		elif a.begins_with("--stage="):
			stage_id = a.substr(8)
		elif a.begins_with("--extra="):
			load("res://tests/stage_fixture.gd").inject(a.substr(8))
		elif a.begins_with("--every="):
			every = int(a.substr(8))
		elif a.begins_with("--windows="):
			windows = []
			for w in a.substr(10).split(","):
				var p := w.split("-")
				windows.append([float(p[0]), float(p[1])])
	DirAccess.make_dir_recursive_absolute(out)
	game = StageLoader.build(StageLoader.get_stage(stage_id), 128).game
	_run.call_deferred()


func _make_panels() -> void:
	var n := game.map.width
	var orig := ImageTexture.create_from_image(Image.create_from_data(n, n, false, Image.FORMAT_R8, game.map.cells))
	var zeros := PackedByteArray()
	zeros.resize(n * n)
	_age_tex = ImageTexture.create_from_image(Image.create_from_data(n, n, false, Image.FORMAT_R8, zeros))
	_hole_tex = ImageTexture.create_from_image(Image.create_from_data(n, n, false, Image.FORMAT_R8, zeros))
	_prev = game.map.cells.duplicate()
	_age.resize(n * n)
	_hole.resize(n * n)
	var sfx_cfg: Dictionary = StageLoader.config().get("gravity", {}).get("suction_fx", {})
	for i in MODES.size():
		var sv := SubViewport.new()
		sv.size = Vector2i(P, P + STRIP)
		sv.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		sv.transparent_bg = false
		root.add_child(sv)
		var bg := ColorRect.new()
		bg.color = UiKit.BOARD_BG
		bg.size = Vector2(P, P + STRIP)
		sv.add_child(bg)
		var view := SandView.new()
		view.size = Vector2(P, P)
		sv.add_child(view)
		view.bind(game)
		if i > 0:
			var mat := ShaderMaterial.new()
			mat.shader = FxShader
			var pal := PackedColorArray()
			pal.resize(16)
			for k in game.map.palette.size():
				pal[k] = game.map.palette[k]
			mat.set_shader_parameter("palette", pal)
			mat.set_shader_parameter("orig_tex", orig)
			mat.set_shader_parameter("age_tex", _age_tex)
			mat.set_shader_parameter("hole_tex", _hole_tex)
			mat.set_shader_parameter("n", n)
			mat.set_shader_parameter("fx_a", MODES[i][1])
			mat.set_shader_parameter("fx_c", MODES[i][2])
			mat.set_shader_parameter("fx_h", MODES[i][3])
			mat.set_shader_parameter("fx_c2", MODES[i][4])
			(view.get_child(0) as TextureRect).material = mat
		var fx := GrainFx.new()
		fx.size = Vector2(P, P + STRIP)
		sv.add_child(fx)
		fx.grain = float(P) / n
		fx.suction_speed = float(sfx_cfg.get("cells_per_second_at_128", 70.0)) * P / 128.0
		fx.suction_min = float(sfx_cfg.get("min_seconds", 0.22))
		fx.suction_max = float(sfx_cfg.get("max_seconds", 0.8))
		fx.suction_finish_scale = float(sfx_cfg.get("finish_speed_scale", 1.6))
		views.append(sv)
		fxs.append(fx)
	game.grains_collected.connect(_on_grains)


func _on_grains(_b: SandBlock, indices: PackedInt32Array) -> void:
	var n := game.map.width
	var g := float(P) / n
	var d: SuctionDrain = game.collector
	var t := d.last_targets
	for k in range(0, t.size(), 2):
		var from := Vector2((t[k] % n + 0.5) * g, (t[k] / n + 0.5) * g)
		var via := Vector2((t[k + 1] % n + 0.5) * g, (t[k + 1] / n + 0.5) * g)
		var to := Vector2(via.x, P + STRIP * 0.6)
		for fx in fxs:
			fx.spawn_suction(from, via, to, game.map.palette[_b.color_id], _b.id, d.last_finishing)
	for i in indices:
		_hole[i] = 1.0


## CPU helper maps (mockup). On a device these would be a GPU ping-pong pass (see report).
func _update_maps(dt: float) -> void:
	var t0 := Time.get_ticks_usec()
	var n := game.map.width
	var cells := game.map.cells
	var ab := PackedByteArray()
	ab.resize(n * n)
	var hb := PackedByteArray()
	hb.resize(n * n)
	var da := dt / 0.25
	var dh := dt / 0.35
	for i in n * n:
		var a := _age[i]
		if cells[i] != _prev[i]:
			a = 1.0
		else:
			a = maxf(0.0, a - da)
		_age[i] = a
		ab[i] = int(a * 255.0)
		var h := maxf(0.0, _hole[i] - dh)
		_hole[i] = h
		hb[i] = int(h * 255.0)
	_prev = cells.duplicate()
	_age_tex.update(Image.create_from_data(n, n, false, Image.FORMAT_R8, ab))
	_hole_tex.update(Image.create_from_data(n, n, false, Image.FORMAT_R8, hb))
	_map_usec += Time.get_ticks_usec() - t0
	_map_frames += 1


func _in_window(t: float) -> bool:
	for w in windows:
		if t >= w[0] and t <= w[1]:
			return true
	return false


func _run() -> void:
	_make_panels()
	for i in 10:
		await process_frame
	var dt := 1.0 / 60.0
	var frame := 0
	var end_t: float = windows[-1][1]
	var started := false
	var t := 0.0
	while game.remaining > 0 and t <= end_t:
		if game.is_idle():
			var r := LevelSolver.find_next_tiered(game.board, game.collector)
			if r.status != "found":
				break
			for m in r.moves:
				game.try_move(game.board.get_block(m.id), m.dir, m.steps)
			started = true
		game.tick(dt)
		_update_maps(dt)
		await process_frame
		if started:
			t += dt
			frame += 1
			if _in_window(t) and frame % every == 0:
				await RenderingServer.frame_post_draw
				var img := Image.create(P * MODES.size() + 4 * (MODES.size() - 1), P + STRIP, false, Image.FORMAT_RGBA8)
				img.fill(Color.WHITE)
				for i in views.size():
					var vi := views[i].get_texture().get_image()
					vi.convert(Image.FORMAT_RGBA8)
					img.blit_rect(vi, Rect2i(Vector2i.ZERO, vi.get_size()), Vector2i(i * (P + 4), 0))
				img.save_png(out.path_join("f%05d.png" % frame))
	var f := FileAccess.open(out.path_join("timing.json"), FileAccess.WRITE)
	f.store_string(JSON.stringify({"frames": _map_frames, "helper_maps_cpu_ms_avg": _map_usec / 1000.0 / maxi(_map_frames, 1),
		"modes": MODES.map(func(m): return m[0])}))
	print("SANDFX done frames=%d remaining=%d" % [frame, game.remaining])
	quit()
