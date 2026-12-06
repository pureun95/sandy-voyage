class_name GameScreen
extends Control
## Layout (720x1280): top info / sand landscape / block board / controls.
## The board's top edge is placed exactly on the landscape's bottom edge, matching
## the logical contact rule (board row 0 touches the landscape's bottom pixel row).

signal exit_requested
signal next_requested(stage_id: String)

const LAND_POS := Vector2(40, 116)
const LAND_SIZE := 640.0

var stage_id := ""
var game: SandGame
var sand_view: SandView
var board_view: BoardView
var fx: GrainFx
var _title: Label
var _progress: ProgressBar
var _glass_progress: GlassSurface
var _shown_pct := -1
var _pct: Label
var _overlay: Control
var _clear_pending := -1.0
var _first_clear := false
var _settings: Control
var last_tick_usec := 0


func start(p_stage_id: String) -> void:
	stage_id = p_stage_id
	for c in get_children():
		c.queue_free()
	# Puzzle art variant (Phase 2.2): same stage id and save keys, only the played puzzle differs.
	var stage := StageLoader.with_variant(StageLoader.get_stage(stage_id), App.puzzle_variant(stage_id))
	var built := StageLoader.build(stage, App.resolution())
	if built.game == null:
		push_error("GameScreen: %s" % [built.errors])
		add_child(UiKit.label("스테이지를 불러오지 못했어요\n%s" % "\n".join(built.errors)))
		return
	game = built.game
	_clear_pending = -1.0
	App.save.set_last_played(stage_id)
	_build()


func _build() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_glass_progress = null
	_shown_pct = -1
	if Glass.enabled():
		_build_glass_chrome()
	else:
		_build_classic_chrome()
	_build_play_area()
	if Glass.enabled():
		_build_glass_controls()
	else:
		_build_classic_controls()


func _build_classic_chrome() -> void:
	var bg := ColorRect.new()
	bg.color = UiKit.BG
	bg.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	bg.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(bg)

	# Top info
	_title = UiKit.label(str(game.stage.get("name_ko", stage_id)), 30)
	_title.position = Vector2(40, 18)
	_title.size = Vector2(520, 40)
	add_child(_title)
	var res := UiKit.label("%s · %d×%d" % [game.destination.get("name_ko", ""), game.map.width, game.map.height], 20, UiKit.TEXT_SOFT)
	res.position = Vector2(40, 60)
	add_child(res)
	_progress = ProgressBar.new()
	_progress.show_percentage = false
	_progress.position = Vector2(300, 66)
	_progress.size = Vector2(300, 22)
	_progress.max_value = 1.0
	add_child(_progress)
	_pct = UiKit.label("0%", 22, UiKit.TEXT, HORIZONTAL_ALIGNMENT_RIGHT)
	_pct.position = Vector2(600, 58)
	_pct.size = Vector2(80, 30)
	add_child(_pct)

	# Frame around landscape + board (one physical column).
	var frame := Panel.new()
	frame.add_theme_stylebox_override("panel", UiKit.box(UiKit.PANEL_DARK, 22))
	frame.position = LAND_POS - Vector2(10, 10)
	frame.size = Vector2(LAND_SIZE + 20, LAND_SIZE + _board_h() + 20)
	frame.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(frame)


func _board_h() -> float:
	return LAND_SIZE / game.board.cols * game.board.rows


## Crystal Sand chrome: pastel background, a Soft Glass header (stage name, destination, sand
## progress capsule) and a crystal frame around landscape + board. Same layout box as classic:
## the landscape and board keep their exact positions and sizes.
func _build_glass_chrome() -> void:
	# Destination theme: background gradient + accent only (data/ui_themes.json). Variant A keeps
	# the Phase 2 background for comparisons.
	var theme := {}
	if Glass.variant_spec().get("chrome", "") != "p2":
		theme = Glass.destination_theme(str(game.destination.get("id", "")))
	add_child(Glass.background(theme))
	var head := Glass.surface("panel", Rect2(24, 12, 672, 84))
	add_child(head)
	_title = Glass.label(str(game.stage.get("name_ko", stage_id)), 28, Glass.INK, true)
	_title.position = Vector2(48, 20)
	_title.size = Vector2(380, 38)
	_title.clip_text = true
	_title.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	add_child(_title)
	var res := Glass.label("%s · %d×%d" % [game.destination.get("name_ko", ""), game.map.width, game.map.height], 18, Glass.INK_SOFT)
	res.position = Vector2(48, 58)
	add_child(res)
	_glass_progress = Glass.surface("capsule", Rect2(440, 54, 176, 28))
	add_child(_glass_progress)
	if not theme.is_empty():
		_glass_progress.set_fill(0.0, Glass.theme_accent(theme))
	_pct = Glass.label("0%", 24, Glass.INK, true, HORIZONTAL_ALIGNMENT_RIGHT)
	_pct.position = Vector2(600, 50)
	_pct.size = Vector2(80, 34)
	add_child(_pct)
	add_child(Glass.surface("frame", Rect2(LAND_POS - Vector2(12, 12), Vector2(LAND_SIZE + 24, LAND_SIZE + _board_h() + 24))))


func _build_play_area() -> void:
	var board_h := _board_h()
	sand_view = SandView.new()
	sand_view.position = LAND_POS
	sand_view.size = Vector2(LAND_SIZE, LAND_SIZE)
	add_child(sand_view)
	sand_view.bind(game)

	board_view = BoardView.new()
	board_view.position = LAND_POS + Vector2(0, LAND_SIZE)
	board_view.size = Vector2(LAND_SIZE, board_h)
	add_child(board_view)
	board_view.bind(game)

	fx = GrainFx.new()
	fx.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	fx.grain = sand_view.grain_size()
	var sfx_cfg: Dictionary = StageLoader.config().get("gravity", {}).get("suction_fx", {})
	# Speed is given in sand cells per second of the 128 grid; same screen speed at any resolution.
	fx.suction_speed = float(sfx_cfg.get("cells_per_second_at_128", 70.0)) * LAND_SIZE / 128.0
	fx.suction_min = float(sfx_cfg.get("min_seconds", 0.22))
	fx.suction_max = float(sfx_cfg.get("max_seconds", 0.8))
	fx.suction_finish_scale = float(sfx_cfg.get("finish_speed_scale", 1.6))
	fx.suction_grain_scale = float(sfx_cfg.get("grain_scale", 1.0))
	fx.suction_rim_alpha = float(sfx_cfg.get("rim_alpha", 1.0))
	add_child(fx)
	board_view.fx = fx

	game.grains_collected.connect(_on_grains)
	game.stage_cleared.connect(_on_cleared)


func _controls() -> Array:
	return [["여행지", func(): exit_requested.emit(), "back"], ["다시 하기", func(): start(stage_id), "retry"],
		["설정", func(): _toggle_settings(), "gear"]]


func _build_glass_controls() -> void:
	var bar := HBoxContainer.new()
	bar.position = Vector2(40, 1182)
	bar.size = Vector2(640, 76)
	bar.add_theme_constant_override("separation", 18)
	add_child(bar)
	for spec in _controls():
		var b := Glass.button(spec[0], spec[1], "button", spec[2])
		b.size_flags_horizontal = SIZE_EXPAND_FILL
		bar.add_child(b)


func _build_classic_controls() -> void:
	var bar := HBoxContainer.new()
	bar.position = Vector2(40, 1170)
	bar.size = Vector2(640, 80)
	bar.add_theme_constant_override("separation", 16)
	add_child(bar)
	for spec in _controls():
		var b := UiKit.button(spec[0], spec[1])
		b.size_flags_horizontal = SIZE_EXPAND_FILL
		bar.add_child(b)


func _on_grains(block: SandBlock, indices: PackedInt32Array) -> void:
	var color: Color = game.map.palette[block.color_id]
	var land_to_screen := sand_view.position
	var board_to_screen := board_view.position
	if game.is_suction():
		# One particle per removed grain, starting at the exact cell that was just emptied.
		var d: SuctionDrain = game.collector
		var t := d.last_targets
		for k in range(0, t.size(), 2):
			var from := land_to_screen + sand_view.grain_center(t[k])
			var via_local := sand_view.grain_center(t[k + 1])
			var to := board_to_screen + board_view.intake_point(block, via_local.x)
			fx.spawn_suction(from, land_to_screen + via_local, to, color, block.id, d.last_finishing)
		Sfx.play("collect_grain", -6.0, 0.06)
		return
	if game.is_gravity():
		# Each grain streams along its same-color path (cell -> intake pixel), then into the block.
		for path: PackedInt32Array in game.collector.last_paths:
			var pts := PackedVector2Array()
			for c in path:
				pts.append(land_to_screen + sand_view.grain_center(c))
			var intake := sand_view.grain_center(path[path.size() - 1]).x
			pts.append(board_to_screen + board_view.intake_point(block, intake))
			fx.spawn_path(pts, color)
		Sfx.play("collect_grain", -6.0, 0.06)
		return
	for i in indices:
		var from := land_to_screen + sand_view.grain_center(i)
		var to := board_to_screen + board_view.intake_point(block, sand_view.grain_center(i).x)
		fx.spawn(from, to, color)
	Sfx.play("collect_grain", -6.0, 0.06)


## Debug comparisons (game frozen): show a fixed overall progress.
func _glass_progress_set(v: float) -> void:
	if _glass_progress != null:
		_glass_progress.set_fill(v)
	elif _progress != null:
		_progress.value = v
	_pct.text = "%d%%" % int(v * 100.0)


## Progress as shown: suction grains count once they have landed in their block.
func shown_progress() -> float:
	if game.total == 0:
		return 0.0
	var flying := fx.in_flight_total() if game.is_suction() else 0
	return 1.0 - float(game.remaining + flying) / game.total


func _on_cleared() -> void:
	_first_clear = not App.save.is_cleared(stage_id)
	App.save.mark_cleared(stage_id, str(game.destination.id))
	_clear_pending = 0.9  # let the last grains land first


func _process(delta: float) -> void:
	if game == null:
		return
	var t0 := Time.get_ticks_usec()
	game.tick(delta)
	last_tick_usec = Time.get_ticks_usec() - t0
	var shown := shown_progress()
	if _glass_progress != null:
		_glass_progress.set_fill(shown)
	else:
		_progress.value = shown
	var pct := int(floor(shown * 100.0))
	if pct != _shown_pct:
		_shown_pct = pct
		_pct.text = "%d%%" % pct
	if _clear_pending > 0.0 and fx.in_flight_total() == 0:  # wait for the last grains to land
		_clear_pending -= delta
		if _clear_pending <= 0.0:
			_show_clear()


func _show_clear() -> void:
	if Glass.enabled():
		_show_clear_glass()
		return
	Sfx.play("stage_clear")
	_overlay = Control.new()
	_overlay.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	add_child(_overlay)
	var dim := ColorRect.new()
	dim.color = Color(UiKit.BG, 0.85)
	dim.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_overlay.add_child(dim)
	var panel := PanelContainer.new()
	panel.position = Vector2(40, 120)
	panel.size = Vector2(640, 1000)
	_overlay.add_child(panel)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 18)
	panel.add_child(v)
	var dest_id := str(game.destination.id)
	var visited := TravelCatalog.is_visited(App.save, dest_id)
	v.add_child(UiKit.label("%s 도착!" % game.destination.get("name_ko", ""), 40, UiKit.TEXT, HORIZONTAL_ALIGNMENT_CENTER))
	var holder := Control.new()
	holder.custom_minimum_size = Vector2(580, 560)
	v.add_child(holder)
	var img := TextureRect.new()
	# This stage's postcard (stage landscape or destination art); 256 px art is pre-scaled x4.
	img.texture = PostcardImage.display_texture(load(game.destination.album_path))
	img.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	img.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	img.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	img.size = Vector2(580, 560)
	holder.add_child(img)
	if visited:
		var st := StampMark.create("VISITED
%s" % game.destination.get("name_ko", ""), 150, -12.0)
		st.position = Vector2(420, 400)
		holder.add_child(st)
	var n := int(TravelCatalog.split_stage_id(stage_id).get("n", 0))
	var msg := "%s 엽서를 얻었어요" % TravelCatalog.stage_title(stage_id) if n > 0 else "여행 앨범에 기록되었어요"
	if visited:
		msg = "엽서 3장을 모두 모았어요! 방문 완료 스탬프"
	v.add_child(UiKit.label(msg, 24, UiKit.TEXT_SOFT, HORIZONTAL_ALIGNMENT_CENTER))
	var next_id := _next_stage_id()
	if next_id != "":
		v.add_child(UiKit.button("다음 스테이지", func(): next_requested.emit(next_id)))
	v.add_child(UiKit.button("여행지로 돌아가기", func(): exit_requested.emit()))


## Reward image of this clear: the stage's postcard (album art), never the puzzle art of a variant.
func reward_path() -> String:
	return str(game.destination.get("album_path", ""))


## Puzzle image that was just played (variant art or the original landscape puzzle).
func puzzle_path() -> String:
	return str(game.destination.get("puzzle_paths", {}).get(str(game.resolution), ""))


## Crystal Sand clear (Phase 2.2 PoC, not the Phase 3 renewal): Soft Glass panel on the
## destination theme. With a puzzle art variant the card first shows the solved pixel object,
## flips and reveals the landscape postcard (the reward). The original landscape puzzles show
## the postcard directly (it is the same picture). Buttons keep the classic labels and actions.
func _show_clear_glass() -> void:
	Sfx.play("stage_clear")
	_overlay = Control.new()
	_overlay.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	add_child(_overlay)
	var dest_id := str(game.destination.id)
	var theme := Glass.destination_theme(dest_id)
	var bg := Glass.background(theme)
	bg.mouse_filter = MOUSE_FILTER_STOP  # the board underneath takes no input any more
	bg.modulate.a = 0.0
	_overlay.add_child(bg)
	var visited := TravelCatalog.is_visited(App.save, dest_id)
	var subject := str(game.stage.get("puzzle_subject_ko", ""))
	var reveal := subject != "" and puzzle_path() != "" and puzzle_path() != reward_path()
	var body := Control.new()
	body.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	body.mouse_filter = MOUSE_FILTER_IGNORE
	body.modulate.a = 0.0
	_overlay.add_child(body)
	body.add_child(Glass.surface("panel", Rect2(32, 92, 656, 1092)))
	var head := Glass.label("새 여행 엽서 발견!" if _first_clear else "여행 엽서", 40, Glass.INK, true, HORIZONTAL_ALIGNMENT_CENTER)
	head.position = Vector2(32, 122)
	head.size = Vector2(656, 56)
	body.add_child(head)
	var sub := Glass.label("%s · %s" % [game.destination.get("name_ko", ""), TravelCatalog.stage_title(stage_id)], 24,
		Glass.INK_SOFT, false, HORIZONTAL_ALIGNMENT_CENTER)
	sub.position = Vector2(32, 182)
	sub.size = Vector2(656, 34)
	body.add_child(sub)

	# Postcard card: white paper, picture, a light sweep after the reveal.
	var card := Panel.new()
	var paper := StyleBoxFlat.new()
	paper.bg_color = Color("#FFFDF8")
	paper.set_corner_radius_all(18)
	paper.shadow_color = Color(Glass.SHADOW, 0.22)
	paper.shadow_size = 16
	paper.shadow_offset = Vector2(0, 8)
	card.add_theme_stylebox_override("panel", paper)
	card.position = Vector2(84, 240)
	card.size = Vector2(552, 552)
	card.pivot_offset = card.size * 0.5
	card.mouse_filter = MOUSE_FILTER_IGNORE
	body.add_child(card)
	var clip := Control.new()
	clip.clip_contents = true
	clip.position = Vector2(16, 16)
	clip.size = Vector2(520, 520)
	clip.mouse_filter = MOUSE_FILTER_IGNORE
	card.add_child(clip)
	var img := TextureRect.new()
	img.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	img.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	img.size = clip.size
	img.mouse_filter = MOUSE_FILTER_IGNORE
	clip.add_child(img)
	var post_tex := PostcardImage.display_texture(load(reward_path()) as Texture2D)
	if reveal:
		img.texture = PostcardImage.display_texture(load(puzzle_path()) as Texture2D)
		img.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	else:
		img.texture = post_tex
		img.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	var shine := TextureRect.new()
	var grad := Gradient.new()
	grad.set_color(0, Color(1, 1, 1, 0))
	grad.set_color(1, Color(1, 1, 1, 0))
	grad.add_point(0.5, Color(1, 1, 1, 0.55))
	var gt := GradientTexture2D.new()
	gt.gradient = grad
	gt.width = 64
	gt.height = 8
	shine.texture = gt
	shine.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	shine.stretch_mode = TextureRect.STRETCH_SCALE
	shine.size = Vector2(150, 900)
	shine.rotation = 0.38
	shine.position = Vector2(-420, -200)
	shine.mouse_filter = MOUSE_FILTER_IGNORE
	clip.add_child(shine)

	var cap := Glass.label("완성한 퍼즐 · %s" % subject if reveal else "", 26, Glass.INK, true, HORIZONTAL_ALIGNMENT_CENTER)
	cap.position = Vector2(32, 818)
	cap.size = Vector2(656, 40)
	body.add_child(cap)
	var n := int(TravelCatalog.split_stage_id(stage_id).get("n", 0))
	var msg := "%s 엽서를 얻었어요" % TravelCatalog.stage_title(stage_id) if n > 0 else "여행 앨범에 기록되었어요"
	if not _first_clear:
		msg = "이미 앨범에 있는 엽서예요"
	elif visited:
		msg = "엽서 3장을 모두 모았어요! 방문 완료 스탬프"
	var note := Glass.label("" if reveal else msg, 22, Glass.INK_SOFT, false, HORIZONTAL_ALIGNMENT_CENTER)
	note.position = Vector2(32, 862)
	note.size = Vector2(656, 32)
	body.add_child(note)
	var badge: Control = null
	if _first_clear:
		badge = Glass.surface("primary", Rect2(548, 222, 112, 48))
		var nl := Glass.label("NEW", 24, Color.WHITE, true, HORIZONTAL_ALIGNMENT_CENTER)
		nl.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
		nl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		badge.add_child(nl)
		badge.pivot_offset = Vector2(56, 24)
		badge.scale = Vector2.ZERO
		body.add_child(badge)
	var stamp: Control = null
	if visited:
		stamp = StampMark.create("VISITED\n%s" % game.destination.get("name_ko", ""), 150, -12.0)
		stamp.position = Vector2(470, 640)
		stamp.modulate.a = 0.0
		body.add_child(stamp)

	var col := VBoxContainer.new()
	col.position = Vector2(80, 924)
	col.size = Vector2(560, 236)
	col.add_theme_constant_override("separation", 14)
	body.add_child(col)
	var next_id := _next_stage_id()
	if next_id != "":
		col.add_child(Glass.button("다음 스테이지", func(): next_requested.emit(next_id), "primary", "", 26))
	col.add_child(Glass.button("여행지로 돌아가기", func(): exit_requested.emit(), "button", "back", 24))

	var tw := _overlay.create_tween()
	tw.tween_property(bg, "modulate:a", 1.0, 0.3)
	tw.tween_property(body, "modulate:a", 1.0, 0.25)
	if reveal:
		tw.tween_interval(0.8)
		tw.tween_property(card, "scale:x", 0.0, 0.18).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
		tw.tween_callback(func():
			img.texture = post_tex
			img.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
			cap.text = "%s 엽서" % game.destination.get("name_ko", "")
			note.text = msg
			Sfx.play("collect_grain", -2.0))
		tw.tween_property(card, "scale:x", 1.0, 0.32).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	else:
		card.scale = Vector2(0.94, 0.94)
		tw.tween_property(card, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(shine, "position:x", 640.0, 0.7).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	if badge != null:
		tw.parallel().tween_property(badge, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if stamp != null:
		tw.tween_property(stamp, "modulate:a", 1.0, 0.25)


## Next stage of the same destination, if it is built and now playable ("" otherwise).
## Destinations are chosen freely, so a clear never jumps to another destination.
func _next_stage_id() -> String:
	var p := TravelCatalog.split_stage_id(stage_id)
	if p.is_empty():
		return ""
	var sid := TravelCatalog.stage_id(p.destination, p.n + 1)
	return sid if TravelCatalog.can_play(App.save, sid, App.entitlements) else ""


func _toggle_settings() -> void:
	if is_instance_valid(_settings):
		_settings.queue_free()
		return
	_settings = SettingsPanel.create(func(): start(stage_id), SettingsPanel.resolution_switch_visible(), stage_id)
	add_child(_settings)
