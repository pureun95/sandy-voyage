class_name TutorialCoach
extends Control
## First-stage guide (Phase 4). Shown on Hawaii 1 until it is cleared or skipped (save setting
## "tutorial_done"; Settings can turn it back on). It never blocks play: the overlay ignores input
## except its skip button. Steps advance from what the player actually does:
##   0 drag      - a touch dot demonstrates one real first move (LevelSolver) until a block moves
##   1 color     - until sand is first collected
##   2 gravity   - a few seconds after the first collection
##   3 full      - until a block is full (or a few seconds)
##   4 restart   - points at the Restart button for a few seconds
##   5 postcard  - a few seconds, then the guide ends (marked done when the stage is cleared)

const STEPS := ["tut.drag", "tut.color", "tut.gravity", "tut.full", "tut.restart", "tut.postcard"]

var gs: GameScreen
var step := -1
var _bubble: PanelContainer
var _text: Label
var _count: Label
var _dot: Control
var _timer := 0.0
var _demo := []   # [from, to] global positions of the demonstrated drag
var _demo_t := 0.0


static func should_show(stage_id: String) -> bool:
	if stage_id != "hawaii_01" or bool(App.save.get_setting("tutorial_done", false)):
		return false
	var args := OS.get_cmdline_user_args()
	var auto := false
	for a in args:
		auto = auto or a.begins_with("--autoplay=")
	return not auto or "--tutorial" in args


static func attach(p_gs: GameScreen) -> TutorialCoach:
	var c := TutorialCoach.new()
	c.name = "TutorialCoach"
	c.gs = p_gs
	c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.set_meta("bg", true)  # full-screen layer: fit_screen never shifts it
	p_gs.add_child(c)
	return c


func _ready() -> void:
	_bubble = PanelContainer.new()
	_bubble.name = "TutorialBubble"
	UiKit.skin(_bubble, "dialog")
	_bubble.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_bubble)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bubble.add_child(v)
	var top := HBoxContainer.new()
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(top)
	_count = UiKit.label("", 15, UiKit.TEXT_SOFT)
	_count.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(_count)
	var skip := UiKit.px_button(Loc.t("tut.skip"), func(): finish(true), "chip", 16)
	skip.name = "TutorialSkip"
	top.add_child(skip)
	_text = UiKit.title("", 24, UiKit.TEXT, HORIZONTAL_ALIGNMENT_CENTER)
	_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_text.custom_minimum_size = Vector2(560, 0)
	v.add_child(_text)
	_dot = Control.new()
	_dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_dot.size = Vector2(56, 56)
	_dot.draw.connect(func():
		_dot.draw_circle(Vector2(28, 30), 24.0, Color(Glass.SHADOW, 0.18))
		_dot.draw_circle(Vector2(28, 28), 22.0, Color(1, 1, 1, 0.55))
		_dot.draw_arc(Vector2(28, 28), 21.0, 0.0, TAU, 40, UiKit.ACCENT, 4.0, true)
		_dot.draw_circle(Vector2(28, 28), 9.0, UiKit.ACCENT))
	add_child(_dot)
	gs.board_view.block_moved.connect(func(_b): _on_event("moved"))
	gs.game.grains_collected.connect(func(_b, _i): _on_event("grains"))
	gs.game.block_filled.connect(func(_b): _on_event("filled"))
	gs.game.stage_cleared.connect(func(): finish(false))
	_go(0)


func _go(n: int) -> void:
	step = n
	if step >= STEPS.size():
		_bubble.visible = false
		_dot.visible = false
		set_process(false)
		return
	_text.text = Loc.t(STEPS[step])
	_count.text = Loc.t("tut.step", [step + 1, STEPS.size()])
	_timer = 0.0
	_bubble.reset_size()
	var fit := gs._fit
	_bubble.position = fit + Vector2((720.0 - _bubble.size.x) * 0.5, 118.0)
	UiKit.pop_in(_bubble, 0.96)
	_demo = []
	_dot.visible = false
	if step == 0:
		_plan_demo()
	elif step == 4:
		_point_restart()
	set_process(true)


func _plan_demo() -> void:
	var r := LevelSolver.find_next_tiered(gs.game.board, gs.game.collector)
	if r.get("status", "") != "found" or (r.moves as Array).is_empty():
		return
	var m: Dictionary = r.moves[0]
	var b := gs.game.board.get_block(m.id)
	var bv := gs.board_view
	var from: Vector2 = bv.global_position + (Vector2(b.pos + b.cells[0]) + Vector2(0.5, 0.5)) * bv.cell
	_demo = [from, from + Vector2(m.dir) * float(m.steps) * bv.cell]
	_dot.visible = true


func _point_restart() -> void:
	for b in gs.find_children("*", "Button", true, false):
		if str(b.text) == Loc.t("game.btn_restart"):
			var c: Vector2 = (b as Button).global_position + (b as Button).size * 0.5
			_demo = [c + Vector2(0, -70), c + Vector2(0, -10)]
			_dot.visible = true
			return


func _process(delta: float) -> void:
	_timer += delta
	if not _demo.is_empty():
		_demo_t = fmod(_demo_t + delta / 1.6, 1.0)
		var k := clampf((_demo_t - 0.15) / 0.6, 0.0, 1.0)
		k = k * k * (3.0 - 2.0 * k)
		_dot.global_position = (_demo[0] as Vector2).lerp(_demo[1], k) - _dot.size * 0.5
		_dot.modulate.a = clampf(1.0 - absf(_demo_t - 0.5) * 2.2 + 0.6, 0.0, 1.0)
	# timed steps
	if step == 2 and _timer > 4.5:
		_go(3)
	elif step == 3 and _timer > 7.0:
		_go(4)
	elif step == 4 and _timer > 5.0:
		_go(5)
	elif step == 5 and _timer > 5.0:
		_go(STEPS.size())


func _on_event(kind: String) -> void:
	if step == 0 and kind == "moved":
		_go(1)
	elif step == 1 and kind == "grains":
		_go(2)
	elif step == 3 and kind == "filled":
		_go(4)


## Skip (true) or stage cleared: the guide does not come back unless Settings turns it on.
func finish(skipped: bool) -> void:
	App.save.set_setting("tutorial_done", true)
	if skipped or is_inside_tree():
		queue_free()
