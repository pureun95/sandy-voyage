class_name BoardView
extends Control
## Draws the block board and handles drag input. One drag moves a block along one
## axis (chosen from the initial drag direction); it is clamped by walls, edges and
## other blocks, then snaps to the nearest cell with a short settle animation.
##
## Two looks (Glass.look()): "crystal_glass" draws each block as a CrystalBlock child node (glass
## vessel shader) over a glass tray; "classic" keeps the pixel travel crate below. Both read the
## same state (positions, shown_progress, collecting) and never change game rules.

signal block_moved(block: SandBlock)
## Phase 6: the last vessel of the board just completed (the picture is fully collected).
signal all_collected

const AXIS_THRESHOLD := 10.0
const SETTLE_SPEED := 14.0
# Phase 6 feel (visual only: never changes move judgement, positions or collection).
const OVERSHOOT_MAX := 14.0     # rubber band past the reachable range, px at the 80 px cell
const OVERSHOOT_SOFT := 36.0    # finger px for ~63% of the rubber band
const SHAKE_SECONDS := 0.32     # refused move: a short decaying shake along the drag axis
const SHAKE_PX := 6.0
const BUMP_DECAY := 9.0         # pick-up pop / landing squash fade speed

var game: SandGame
var fx: GrainFx  # suction: fill follows landed grains
var cell := 80.0

var _drag: SandBlock
var _drag_start := Vector2.ZERO
var _drag_axis := Vector2i.ZERO
var _drag_offset := Vector2.ZERO
var _drag_min := 0.0
var _drag_max := 0.0
var _settle := {}       # block id -> Vector2 visual offset decaying to zero
var _ghosts := []       # removed-block pop animations
var _landing := []      # suction: removed blocks kept on screen until their last grains land
var _hint := PackedInt32Array()  # column_reach() snapshot while dragging
var _time := 0.0
var _font: Font
var _geo := {}  # SandBlock -> cached block-local drawing geometry (see _block_geo)
var _badge_font: FontVariation
# crystal_glass look
var glass := false
var _views := {}       # SandBlock -> CrystalBlock
var _tray: Control     # static board tray (drawn once)
var _hint_layer: Control
var _vessels: Node2D
var _over: Control     # badges
var _anim := {}        # SandBlock -> {"sel", "lift", "intake"} smoothed values
var _hq := true
var _spec := {}          # Glass.variant_spec()
var _ident := {}         # color_id -> {"rim", "id"} (Glass.identity_colors)
var _accent := Color("#F7A6BC")
var _tray_glass := false  # variant tray "glass"
var _tray_sig := ""      # board state the tray mask was drawn for
# Phase 6 feel state (visual only)
var _drag_over := Vector2.ZERO   # rubber-band offset past the reachable range while dragging
var _at_limit := false           # the finger is past the range (one light haptic per contact)
var _spring := {}                # block id -> Vector2 rubber band springing back after release
var _shake := {}                 # block id -> {"t": 0..1, "axis": Vector2}
var _bump := {}                  # block id -> signed pop: > 0 picked up (grow), < 0 landed (squash)
var _finale_sent := false


func bind(g: SandGame) -> void:
	game = g
	cell = size.x / g.board.cols
	_geo.clear()
	g.block_filled.connect(_on_block_filled)
	_font = ThemeDB.fallback_font
	glass = Glass.enabled()
	if glass:
		_setup_glass()
	queue_redraw()


func block_rect(b: SandBlock, c: Vector2i) -> Rect2:
	return Rect2(Vector2(b.pos + c) * cell + visual_offset(b), Vector2(cell, cell))


func visual_offset(b: SandBlock) -> Vector2:
	var o: Vector2 = _drag_offset + _drag_over if b == _drag else _settle.get(b.id, Vector2.ZERO)
	o += _spring.get(b.id, Vector2.ZERO)
	if _shake.has(b.id):
		var s: Dictionary = _shake[b.id]
		var t: float = s.t
		o += s.axis * SHAKE_PX * (cell / 80.0) * sin(t * TAU * 3.0) * (1.0 - t)
	o.y = maxf(o.y, -b.pos.y * cell)   # never drawn above the board top (over the sand picture)
	return o


## Local-space point where a grain should land for `b`, near sand column `px_x`.
func intake_point(b: SandBlock, sand_x: float) -> Vector2:
	var best := Vector2.ZERO
	var best_d := INF
	for c in b.cells:
		if b.pos.y + c.y != 0:
			continue
		var r := block_rect(b, c)
		var d := absf(r.get_center().x - sand_x)
		if d < best_d:
			best_d = d
			best = r.position
	if glass and _views.has(b):
		var v: CrystalBlock = _views[b]
		var cx := best.x - (Vector2(b.pos) * cell + visual_offset(b)).x  # block-local cell left
		var span := v.cavity_span_near(cx + cell * 0.5)
		var lx := randf_range(span.x, span.y)
		v.pour_x = lx
		return v.position + v.landing_point(lx)
	return best + Vector2(randf_range(0.2, 0.8) * cell, randf_range(0.25, 0.7) * cell)


func _gui_input(event: InputEvent) -> void:
	if game == null or game.cleared:
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			_press(event.position)
		else:
			_release()
		accept_event()
	elif event is InputEventMouseMotion and _drag != null:
		_motion(event.position)
		accept_event()


func _press(p: Vector2) -> void:
	if _drag != null:
		_release()  # a release was lost (e.g. focus change): never leave a block held
	var c := Vector2i(floori(p.x / cell), floori(p.y / cell))
	var b := game.board.block_at(c)
	if b == null:
		return
	# Phase 6: a block still easing into its cell can be grabbed again at once (the settle is only
	# drawing: its logical position is already final). It used to ignore touches for ~0.3 s.
	_settle.erase(b.id)
	_spring.erase(b.id)
	_drag = b
	_drag_start = p
	_drag_axis = Vector2i.ZERO
	_drag_offset = Vector2.ZERO
	_drag_over = Vector2.ZERO
	_at_limit = false
	_bump[b.id] = 1.0
	# The block keeps collecting until the drag really starts (_motion locks an axis):
	# selecting a block, or pressing without moving it, does not pause its suction.
	# Hint: which intake columns could feed this block's color right now (same rule as collection).
	_hint = game.contact_masks()
	Sfx.play("drag_start")
	Sfx.haptic("light")


func _motion(p: Vector2) -> void:
	var d := p - _drag_start
	if _drag_axis == Vector2i.ZERO:
		if d.length() < AXIS_THRESHOLD:
			return
		_drag_axis = Vector2i.RIGHT if absf(d.x) >= absf(d.y) else Vector2i.DOWN
		game.set_held(_drag, true)  # lifted: stops collecting until it lands again
		if glass and _views.has(_drag):
			(_views[_drag] as CrystalBlock).play_sweep()
		_drag_min = -game.board.max_steps(_drag, -_drag_axis) * cell
		_drag_max = game.board.max_steps(_drag, _drag_axis) * cell
		if _drag_min == 0.0 and _drag_max == 0.0:
			refuse(_drag, Vector2(_drag_axis))
	var raw := d.x if _drag_axis == Vector2i.RIGHT else d.y
	var along := clampf(raw, _drag_min, _drag_max)
	_drag_offset = Vector2(_drag_axis) * along
	# Rubber band past the reachable range (drawing only; the move uses _drag_offset).
	var over := raw - along
	var k := cell / 80.0
	_drag_over = Vector2(_drag_axis) * signf(over) * OVERSHOOT_MAX * k * (1.0 - exp(-absf(over) / OVERSHOOT_SOFT))
	var at_limit := absf(over) > 4.0
	if at_limit and not _at_limit and (_drag_min != 0.0 or _drag_max != 0.0):
		Sfx.haptic("light")
	_at_limit = at_limit
	queue_redraw()


## Refused move feedback: the vessel shakes along the axis, a muted tap and a medium haptic.
func refuse(b: SandBlock, axis: Vector2) -> void:
	_shake[b.id] = {"t": 0.0, "axis": axis}
	Sfx.play("blocked")
	Sfx.haptic("medium")


## App switch / screen lock during a drag (Phase 6): the held block goes back to where it was;
## nothing moves. Same as releasing without a step.
func cancel_drag() -> void:
	if _drag == null:
		return
	var b := _drag
	_drag = null
	_hint = PackedInt32Array()
	_drag_offset = Vector2.ZERO
	_drag_over = Vector2.ZERO
	game.set_held(b, false)
	queue_redraw()


func is_dragging() -> bool:
	return _drag != null


func _release() -> void:
	if _drag == null:
		return
	var b := _drag
	_drag = null
	_hint = PackedInt32Array()
	var along := _drag_offset.x if _drag_axis == Vector2i.RIGHT else _drag_offset.y
	var steps := roundi(along / cell)
	if steps != 0:
		var dir := _drag_axis * signi(steps)
		if game.try_move(b, dir, absi(steps)):
			_drag_offset -= Vector2(dir * absi(steps)) * cell
			block_moved.emit(b)
			_bump[b.id] = -1.0   # landing squash
			Sfx.play("block_land")
			Sfx.haptic("light")
	if _drag_over.length() > 0.5:
		_spring[b.id] = _drag_over  # rubber band springs back (drawing only)
	_drag_over = Vector2.ZERO
	if _drag_offset.length() > 0.5:
		_settle[b.id] = _drag_offset
	else:
		game.set_held(b, false)
	_drag_offset = Vector2.ZERO
	queue_redraw()


## Fill shown in the block: suction grains count when they arrive.
func shown_progress(b: SandBlock) -> float:
	if b.capacity <= 0:
		return 1.0
	var flying := fx.pending(b.id) if fx != null and game.is_suction() else 0
	return clampf(float(b.collected - flying) / b.capacity, 0.0, 1.0)


func _on_block_filled(b: SandBlock) -> void:
	if fx != null and game.is_suction() and fx.pending(b.id) > 0:
		# Logic already freed the cells; keep drawing the block until the last grain lands.
		_landing.append(b)
		return
	_pop(b)


func _pop(b: SandBlock) -> void:
	var last := _is_last(b)
	if last:
		Sfx.play("last_block")
		Sfx.haptic("success")
	else:
		Sfx.play("block_full")
		Sfx.haptic("medium")
	if glass:
		var v: CrystalBlock = _views.get(b)
		if v != null:
			v.set_fraction(1.0)
			v.play_complete()
			_views.erase(b)
			_anim.erase(b)
		if last:
			_send_finale()
		return
	# The pop starts as the block's exact crate outline and expands/fades from its centre.
	var g := _block_geo(b)
	var box: Rect2 = g.outer_box
	var centre := box.get_center()
	_ghosts.append({
		"poly": _shift(g.outer, -centre),
		"at": Vector2(b.pos) * cell + centre,
		"color": g.c_shine, "rim": g.c_rim_light, "t": 0.0,
	})
	if last:
		_send_finale()


## True when `b` is the board's last vessel to complete (every other block removed and landed).
func _is_last(b: SandBlock) -> bool:
	for o in game.board.blocks:
		if o != b and not o.removed:
			return false
	for o in _landing:
		if o != b:
			return false
	return true


func _send_finale() -> void:
	if _finale_sent:
		return
	_finale_sent = true
	all_collected.emit()


func _process(delta: float) -> void:
	_time += delta
	for id in _settle.keys():
		var o: Vector2 = _settle[id]
		o = o.lerp(Vector2.ZERO, 1.0 - exp(-SETTLE_SPEED * delta))
		if o.length() < 0.5:
			_settle.erase(id)
			var b := game.board.get_block(id)
			if b:
				game.set_held(b, false)
		else:
			_settle[id] = o
	for id in _spring.keys():
		var sp: Vector2 = _spring[id]
		sp = sp.lerp(Vector2.ZERO, 1.0 - exp(-18.0 * delta))
		if sp.length() < 0.3:
			_spring.erase(id)
		else:
			_spring[id] = sp
	for id in _shake.keys():
		_shake[id].t += delta / SHAKE_SECONDS
		if _shake[id].t >= 1.0:
			_shake.erase(id)
	for id in _bump.keys():
		var v: float = _bump[id]
		v = move_toward(v, 0.0, delta * BUMP_DECAY * maxf(0.15, absf(v)))
		if absf(v) < 0.01:
			_bump.erase(id)
		else:
			_bump[id] = v
	for b in _landing.duplicate():
		if fx == null or fx.pending(b.id) == 0:
			_landing.erase(b)
			_pop(b)
	for g in _ghosts:
		g.t += delta / 0.55
	_ghosts = _ghosts.filter(func(g): return g.t < 1.0)
	if glass:
		_update_glass(delta)
		return
	queue_redraw()


func _draw() -> void:
	if game == null or glass:
		return
	var bd := game.board
	draw_rect(Rect2(Vector2.ZERO, size), UiKit.BOARD_BG)
	for y in bd.rows:
		for x in bd.cols:
			var r := Rect2(Vector2(x, y) * cell, Vector2(cell, cell)).grow(-3)
			if bd.walls.has(Vector2i(x, y)):
				draw_rect(r, UiKit.WALL)
				draw_rect(Rect2(r.position + Vector2(8, 8), Vector2(r.size.x - 16, 6)), UiKit.WALL.lightened(0.2))
			else:
				draw_rect(r, UiKit.BOARD_CELL)
	# Intake strip: board row 0 touches the landscape.
	draw_rect(Rect2(0, 0, size.x, 4), UiKit.ACCENT.lerp(UiKit.BOARD_BG, 0.4))
	if _drag != null and not _hint.is_empty():
		var hc: Color = game.map.palette[_drag.color_id]
		var pulse := 0.3 + 0.15 * sin(_time * 6.0)
		# Columns the dragged block already feeds from where it stands are not new targets.
		var here := _drag.contact_columns()
		for x in bd.cols:
			if here.has(x):
				continue
			if (_hint[x] >> _drag.color_id) & 1 and not bd.walls.has(Vector2i(x, 0)):
				var r := Rect2(Vector2(x, 0) * cell, Vector2(cell, cell)).grow(-3)
				draw_rect(r, Color(hc, pulse))
				draw_rect(Rect2(r.position.x, 0, r.size.x, 8), Color(hc, 0.9))

	for b in bd.blocks:
		if not b.removed and b != _drag:
			_draw_block(b)
	if _drag != null:
		_draw_block(_drag)
	for b in _landing:
		_draw_block(b)
	var k := cell / 80.0
	for g in _ghosts:
		var t: float = g.t
		var e := 1.0 - pow(1.0 - t, 3.0)  # ease-out
		var poly: PackedVector2Array = g.poly
		draw_set_transform(g.at, 0.0, Vector2.ONE * (1.0 + 0.16 * e))
		draw_colored_polygon(poly, Color(g.color, (1.0 - t) * 0.85))
		var ring := poly.duplicate()
		ring.append(poly[0])
		draw_polyline(ring, Color(1, 1, 1, (1.0 - t) * 0.95), 4.0 * k * (1.0 - t * 0.6))
		# Pixel bits fly off the crate corners.
		var bit := 5.0 * k
		for p in poly:
			var q := p * (1.0 + 0.35 * e)
			draw_rect(Rect2(q - Vector2(bit, bit) * 0.5, Vector2(bit, bit)), Color(g.rim, 1.0 - t))
		draw_set_transform(Vector2.ZERO)


# ---------------------------------------------------------------- block look: "pixel travel crate"
# Pure drawing. Each block's shape is turned into block-local polygons once (_block_geo) and
# reused every frame; only the sand level, lift/offset and pulses change per frame.
# Sizes are authored for the 80px reference cell and scaled by k = cell / 80.

const CRATE_INSET := 3.0     # gap between the crate and its board cells
const CRATE_CHAMFER := 6.0   # cut corners (pixel-art step)
const CRATE_DEPTH := 5.0     # dark side band under the rim
const CRATE_RIM := 8.0       # rim thickness
const CRATE_WALL := 7.0      # shaded back wall at the top of the well
const CRATE_LIFT := 5.0      # rise while dragged
# Percent badge. The game is 720 logical px wide, so 1 px ≈ 0.57dp on a 411dp phone and
# 0.5dp on a 360dp one: 18 px digits ≈ 10.3 / 9dp. Digits are bold and large, "%" is small so
# "100%" still fits a 1-cell crate. The badge sits on the rim corner, over little of the sand.
const BADGE_FONT := 18
const BADGE_PCT_FONT := 12
const BADGE_EMBOLDEN := 0.6
const BADGE_H := 23.0
const BADGE_PAD := 5.0


func _draw_block(b: SandBlock) -> void:
	var g := _block_geo(b)
	var k := cell / 80.0
	var lifted := b == _drag
	var lift := CRATE_LIFT * k if lifted else 0.0
	var origin := Vector2(b.pos) * cell + visual_offset(b)

	# Pre-triangulated static layers (draw_colored_polygon would re-triangulate every frame).
	var ci := get_canvas_item()
	# Shadow stays on the board; it softens while the crate is lifted.
	draw_set_transform(origin + Vector2(0, lift + 4.0 * k if lifted else 5.0 * k))
	RenderingServer.canvas_item_add_triangle_array(ci, g.shadow_idx, g.outer,
		g.shadow_cols_lift if lifted else g.shadow_cols)

	draw_set_transform(origin - Vector2(0, lift))
	# Rim (dark side band, lit top band, mid tone), well back wall and floor: one call.
	RenderingServer.canvas_item_add_triangle_array(ci, g.body_idx, g.body_pts, g.body_cols)

	# Sand: one level across the whole shape, drawn from cached horizontal strips.
	var shown := shown_progress(b)
	var box: Rect2 = g.well_box
	var fill_top := box.end.y - box.size.y * shown
	if shown > 0.0:
		for s in g.strips:
			if s.y1 <= fill_top:
				continue
			var y0 := maxf(s.y0, fill_top)
			for sp in s.spans:
				draw_rect(Rect2(sp.x, y0, sp.y - sp.x, s.y1 - y0), g.c_sand)
		# Grain-sized speckle, cached bottom-up: stop at the first one above the level.
		var pos: PackedVector2Array = g.speck_pos
		var tone: PackedByteArray = g.speck_tone
		var gs := Vector2(g.speck_size, g.speck_size)
		for i in pos.size():
			if pos[i].y < fill_top:
				break
			draw_rect(Rect2(pos[i], gs), g.c_speck_lo if tone[i] == 0 else g.c_speck_hi)
		if shown < 1.0:
			var spans := _spans_at(g.strips, minf(fill_top + 2.0 * k, box.end.y - 0.01))
			var line_h := minf(2.5 * k, box.end.y - fill_top + 1.0 * k)
			for sp in spans:
				draw_rect(Rect2(sp.x, fill_top - 1.0 * k, sp.y - sp.x, line_h), g.c_surface)
				if fill_top + 4.0 * k < box.end.y:
					draw_rect(Rect2(sp.x, fill_top + 1.5 * k, sp.y - sp.x, 2.5 * k), g.c_shine)

	# Contact pulse along the top rim while actually collecting.
	if b.pos.y == 0 and game.collector.is_collecting(b) and not game.is_held(b):
		var a := 0.55 + 0.35 * sin(_time * 10.0)
		_fill_polys(g.glow, Color(1, 1, 1, a))

	# Percent badge: bottom-right cell corner, on the rim; hidden at 0%.
	var pct_i := int(floor(shown * 100.0))
	if pct_i > 0:
		_draw_badge(g, pct_i, k)
	draw_set_transform(Vector2.ZERO)


func _draw_badge(g: Dictionary, pct_i: int, k: float) -> void:
	if _badge_font == null:
		_badge_font = FontVariation.new()
		_badge_font.base_font = _font
		_badge_font.variation_embolden = BADGE_EMBOLDEN
	var num := str(pct_i)
	var fs := maxi(10, roundi(BADGE_FONT * k))
	var ps := maxi(8, roundi(BADGE_PCT_FONT * k))
	var nw := _badge_font.get_string_size(num, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	var pw := _badge_font.get_string_size("%", HORIZONTAL_ALIGNMENT_LEFT, -1, ps).x
	var bh := BADGE_H * k
	var bw := nw + pw + (BADGE_PAD * 2.0 + 1.0) * k
	var cr: Rect2 = g.badge_cell
	# Right edge just inside the crate's outer edge (over the rim); bottom 1px into the gap
	# below the crate, so it covers the rim and only the lowest few px of the well.
	var badge := Rect2(cr.end.x - (CRATE_INSET + 1.0) * k - bw, cr.end.y - (CRATE_INSET - 1.0) * k - bh, bw, bh)
	draw_style_box(g.badge_box, badge)
	draw_rect(Rect2(badge.position.x + 2.0 * k, badge.position.y + 1.0 * k, badge.size.x - 4.0 * k, 1.5 * k), g.c_badge_hi)
	var asc := _badge_font.get_ascent(fs)
	var base_y := badge.position.y + (bh - (asc + _badge_font.get_descent(fs))) * 0.5 + asc
	var x := badge.position.x + BADGE_PAD * k
	draw_string(_badge_font, Vector2(x, base_y), num, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color.WHITE)
	draw_string(_badge_font, Vector2(x + nw + 1.0 * k, base_y), "%", HORIZONTAL_ALIGNMENT_LEFT, -1, ps, Color(1, 1, 1, 0.9))


## Rim tone: the sand color pulled toward the UI's cocoa text color; light sands are pulled
## further so foam / snow crates still read on the beige board.
static func _rim_color(sand: Color) -> Color:
	var amt := clampf((sand.get_luminance() - 0.3) * 0.85, 0.14, 0.5)
	return sand.lerp(UiKit.TEXT, amt).darkened(0.06)


## Block-local geometry and colors, built once per block (cells and color never change).
func _block_geo(b: SandBlock) -> Dictionary:
	var g: Dictionary = _geo.get(b, {})
	if not g.is_empty():
		return g
	var k := cell / 80.0
	var sand: Color = game.map.palette[b.color_id]
	var rim := _rim_color(sand)
	var depth := CRATE_DEPTH * k
	var outer := _chamfer(_cell_union(b), CRATE_INSET * k, CRATE_CHAMFER * k)
	var top_face := _clip([outer], _shift(outer, Vector2(0, -depth)))
	var well := _offset(_shift(outer, Vector2(0, -depth * 0.5)), -CRATE_RIM * k, Geometry2D.JOIN_MITER)
	var strips := _strips(well)
	var floor_c := UiKit.BG.lerp(sand, 0.3)

	var glow := []
	var corner := b.cells[0]
	for c in b.cells:
		if c.y == 0:
			glow.append_array(_clip([outer], _rect_poly(Rect2(Vector2(c) * cell, Vector2(cell, 6.0 * k)))))
		if c.y > corner.y or (c.y == corner.y and c.x > corner.x):
			corner = c

	var badge_box := StyleBoxFlat.new()
	badge_box.bg_color = rim.darkened(0.25)
	badge_box.set_corner_radius_all(maxi(1, roundi(3.0 * k)))

	g = {
		"outer": outer, "outer_box": _bounds(outer),
		"top_face": top_face,
		"top_mid": _clip(top_face, _shift(outer, Vector2(0, 3.0 * k))),
		"well": well, "well_box": _bounds(well),
		"floor": _clip([well], _shift(well, Vector2(0, CRATE_WALL * k))),
		"strips": strips, "glow": glow,
		"badge_cell": Rect2(Vector2(corner) * cell, Vector2(cell, cell)), "badge_box": badge_box,
		"c_sand": sand, "c_rim": rim,
		"c_rim_dark": rim.darkened(0.28), "c_rim_light": rim.lightened(0.32),
		"c_floor": floor_c, "c_wall": floor_c.lerp(rim, 0.3),
		"c_surface": sand.lerp(rim, 0.55), "c_shine": sand.lerp(Color.WHITE, 0.35),
		"c_speck_lo": sand.darkened(0.07), "c_speck_hi": sand.lightened(0.09),
		"c_shadow": Color(UiKit.TEXT, 0.22), "c_shadow_lift": Color(UiKit.TEXT, 0.14),
		"c_badge_hi": Color(rim.lightened(0.25), 0.55),
	}
	_build_speckle(g, well, b)
	# Static layers, triangulated once, back to front.
	var pts := PackedVector2Array()
	var cols := PackedColorArray()
	var idx := PackedInt32Array()
	_add_tris(pts, cols, idx, [outer], g.c_rim_dark)
	_add_tris(pts, cols, idx, top_face, g.c_rim_light)
	_add_tris(pts, cols, idx, g.top_mid, g.c_rim)
	_add_tris(pts, cols, idx, [well], g.c_wall)
	_add_tris(pts, cols, idx, g.floor, g.c_floor)
	g.body_pts = pts
	g.body_cols = cols
	g.body_idx = idx
	g.shadow_idx = Geometry2D.triangulate_polygon(outer)
	var sc := PackedColorArray()
	var scl := PackedColorArray()
	sc.resize(outer.size())
	scl.resize(outer.size())
	sc.fill(g.c_shadow)
	scl.fill(g.c_shadow_lift)
	g.shadow_cols = sc
	g.shadow_cols_lift = scl
	_geo[b] = g
	return g


static func _add_tris(pts: PackedVector2Array, cols: PackedColorArray, idx: PackedInt32Array, polys: Array, col: Color) -> void:
	for p in polys:
		if p.size() < 3:
			continue
		var tri := Geometry2D.triangulate_polygon(p)
		if tri.is_empty():
			continue
		var base := pts.size()
		pts.append_array(p)
		for i in p.size():
			cols.append(col)
		for t in tri:
			idx.append(base + t)


## Speckle squares the size of one landscape grain, fully inside the well, sorted bottom-up.
func _build_speckle(g: Dictionary, well: PackedVector2Array, b: SandBlock) -> void:
	var k := cell / 80.0
	var size_px := clampf(fx.grain if fx != null else 5.0 * k, 3.0 * k, 7.0 * k)
	var box: Rect2 = g.well_box
	var seed := absi(hash(b.id))
	var pos := PackedVector2Array()
	var tone := PackedByteArray()
	var row := 0
	var y := box.end.y - size_px
	while y >= box.position.y:
		var col := 0
		var x := box.position.x
		while x + size_px <= box.end.x:
			var m := absi((col * 73856093) ^ (row * 19349663) ^ seed) % 7
			if m <= 1:
				var r := Rect2(x, y, size_px, size_px).grow(-0.01)
				if Geometry2D.is_point_in_polygon(r.position, well) and Geometry2D.is_point_in_polygon(r.end, well) \
						and Geometry2D.is_point_in_polygon(Vector2(r.end.x, r.position.y), well) \
						and Geometry2D.is_point_in_polygon(Vector2(r.position.x, r.end.y), well):
					pos.append(Vector2(x, y))
					tone.append(m)
			x += size_px
			col += 1
		y -= size_px
		row += 1
	g.speck_pos = pos
	g.speck_tone = tone
	g.speck_size = size_px


func _fill_polys(polys: Array, col: Color) -> void:
	for p in polys:
		if p.size() >= 3:
			draw_colored_polygon(p, col)


# ---------------------------------------------------------------- geometry helpers (block-local)

## Union of the block's cells. Cells are merged in edge-adjacent order: merging a cell that only
## touches the shape at a corner (J, Td start that way) would split the union in two.
func _cell_union(b: SandBlock) -> PackedVector2Array:
	var todo: Array[Vector2i] = b.cells.duplicate()
	var first: Vector2i = todo.pop_front()
	var done := {first: true}
	var acc := _rect_poly(Rect2(Vector2(first) * cell, Vector2(cell, cell)))
	while not todo.is_empty():
		var merged := false
		for i in todo.size():
			var c: Vector2i = todo[i]
			if done.has(c + Vector2i.UP) or done.has(c + Vector2i.DOWN) or done.has(c + Vector2i.LEFT) or done.has(c + Vector2i.RIGHT):
				acc = _largest(Geometry2D.merge_polygons(acc, _rect_poly(Rect2(Vector2(c) * cell, Vector2(cell, cell)))))
				done[c] = true
				todo.remove_at(i)
				merged = true
				break
		if not merged:
			break  # disconnected shape (none exist): draw the connected part
	return acc


## The well as horizontal strips of constant spans (1px sampling, equal rows merged), so the
## sand level is a handful of draw_rect calls instead of a polygon clip per frame.
static func _strips(well: PackedVector2Array) -> Array:
	var box := _bounds(well)
	var out := []
	var y := floorf(box.position.y)
	while y < box.end.y:
		var y0 := maxf(y, box.position.y)
		var y1 := minf(y + 1.0, box.end.y)
		var mid := (y0 + y1) * 0.5
		var spans: Array[Vector2] = []
		for seg in Geometry2D.intersect_polyline_with_polygon(
				PackedVector2Array([Vector2(box.position.x - 1.0, mid), Vector2(box.end.x + 1.0, mid)]), well):
			var a := minf(seg[0].x, seg[seg.size() - 1].x)
			var c := maxf(seg[0].x, seg[seg.size() - 1].x)
			spans.append(Vector2(snappedf(a, 0.01), snappedf(c, 0.01)))
		spans.sort_custom(func(p, q): return p.x < q.x)
		if not out.is_empty() and out[-1].spans == spans:
			out[-1].y1 = y1
		elif not spans.is_empty():
			out.append({"y0": y0, "y1": y1, "spans": spans})
		y += 1.0
	return out


static func _spans_at(strips: Array, y: float) -> Array:
	for s in strips:
		if y >= s.y0 and y < s.y1:
			return s.spans
	return []


static func _chamfer(base: PackedVector2Array, inset: float, c: float) -> PackedVector2Array:
	var p := _offset(base, -inset, Geometry2D.JOIN_MITER)
	return _offset(_offset(p, -c, Geometry2D.JOIN_MITER), c, Geometry2D.JOIN_SQUARE)


static func _offset(p: PackedVector2Array, d: float, join: int) -> PackedVector2Array:
	return _largest(Geometry2D.offset_polygon(p, d, join))


static func _largest(arr: Array) -> PackedVector2Array:
	var best := PackedVector2Array()
	var best_a := 0.0
	for p in arr:
		var s := 0.0
		for i in p.size():
			var a: Vector2 = p[i]
			var c: Vector2 = p[(i + 1) % p.size()]
			s += a.x * c.y - c.x * a.y
		if absf(s) > best_a:
			best_a = absf(s)
			best = p
	return best


static func _shift(p: PackedVector2Array, v: Vector2) -> PackedVector2Array:
	return Transform2D(0.0, v) * p


static func _clip(polys: Array, mask: PackedVector2Array) -> Array:
	var out := []
	for p in polys:
		if p.size() >= 3 and mask.size() >= 3:
			out.append_array(Geometry2D.intersect_polygons(p, mask))
	return out


static func _rect_poly(r: Rect2) -> PackedVector2Array:
	return PackedVector2Array([r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)])


static func _bounds(p: PackedVector2Array) -> Rect2:
	var r := Rect2(p[0], Vector2.ZERO)
	for v in p:
		r = r.expand(v)
	return r


# ---------------------------------------------------------------- crystal_glass look
# Layers (children, back to front): tray (drawn once), drag hint, vessels (CrystalBlock nodes),
# percent badges. Per frame the vessels only get new uniforms; nothing is re-triangulated.

const GLASS_LIFT_SELECT := 2.0
const GLASS_LIFT_DRAG := 7.0


func _setup_glass() -> void:
	_hq = Glass.high_quality()
	_spec = Glass.variant_spec()
	var theme := Glass.destination_theme(str(game.destination.get("id", "")))
	_accent = Glass.theme_accent(theme)
	# Identity colors for the colors actually on this board (similar pairs pulled apart).
	var ids: Array[int] = []
	for b in game.board.blocks:
		if not ids.has(b.color_id):
			ids.append(b.color_id)
	var cols := []
	for i in ids:
		cols.append(game.map.palette[i])
	var idc := Glass.identity_colors(cols, bool(_spec.get("ident", false)))
	for n in ids.size():
		_ident[ids[n]] = idc[n]
	if _spec.get("tray", "slots") == "glass":
		_tray_glass = true
	_tray = _layer(_draw_tray)
	_hint_layer = _layer(_draw_hint)
	_vessels = Node2D.new()
	add_child(_vessels)
	_over = _layer(_draw_badges)
	_over.z_index = 10
	for b in game.board.blocks:
		if not b.removed:
			_view(b)
	_update_glass(0.0)


func _layer(painter: Callable) -> Control:
	var c := _PaintLayer.new()
	c.painter = painter
	c.mouse_filter = MOUSE_FILTER_IGNORE
	c.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	add_child(c)
	return c


func _view(b: SandBlock) -> CrystalBlock:
	var v: CrystalBlock = _views.get(b)
	if v != null:
		return v
	v = CrystalBlock.new()
	var grain := fx.grain if fx != null else 5.0 * cell / 80.0
	v.setup(b.cells, game.map.palette[b.color_id], cell, grain, float(absi(hash(b.id)) % 1000) / 1000.0, _hq,
		_spec, _ident.get(b.color_id, {}) if bool(_spec.get("ident", false)) else {})
	_vessels.add_child(v)
	_views[b] = v
	_anim[b] = {"sel": 0.0, "lift": 0.0, "intake": 0.0}
	return v


func _update_glass(delta: float) -> void:
	var k := cell / 80.0
	var a := 1.0 - exp(-delta * 16.0) if delta > 0.0 else 1.0
	var live: Array[SandBlock] = []
	for b in game.board.blocks:
		if not b.removed:
			live.append(b)
	for b in _landing:
		if not live.has(b):
			live.append(b)
	for b in live:
		var v := _view(b)
		var st: Dictionary = _anim[b]
		var held := b == _drag
		var dragging := held and _drag_axis != Vector2i.ZERO
		var lift_to := (GLASS_LIFT_DRAG if dragging else (GLASS_LIFT_SELECT if held else 0.0)) * k
		st.sel = lerpf(st.sel, 1.0 if held else 0.0, a)
		st.lift = lerpf(st.lift, lift_to, a)
		var collecting: bool = not b.removed and b.pos.y == 0 and game.collector.is_collecting(b) and not game.is_held(b)
		st.intake = lerpf(st.intake, 1.0 if collecting else 0.0, 1.0 - exp(-delta * 8.0) if delta > 0.0 else 1.0)
		var rest := Vector2(b.pos) * cell + visual_offset(b)
		# Never lift the glass over the landscape: a vessel on row 0 may rise only into its inset.
		var lift := minf(st.lift, maxf(0.0, rest.y + CrystalBlock.INSET * k))
		v.sel = st.sel
		v.lift = lift
		v.intake = st.intake
		v.pour = st.intake
		v.position = rest - Vector2(0, lift)
		if not v.is_completing():
			# Pick-up pop (grow 3%) / landing squash (wider, lower), about the vessel's centre.
			var bm: float = _bump.get(b.id, 0.0)
			var s := Vector2(1.0 + 0.03 * bm, 1.0 + 0.03 * bm) if bm >= 0.0 else Vector2(1.0 - 0.035 * bm, 1.0 + 0.03 * bm)
			v.scale = s
			var pivot := v.box_size() * 0.5
			if v.position.y <= CrystalBlock.INSET * k + 0.5:
				pivot.y = 0.0   # a vessel touching the landscape grows downward only (never over the sand)
			v.position += pivot * (Vector2.ONE - s)
		v.z_index = 5 if held else 0
		v.set_fraction(shown_progress(b))
	if _tray_glass:
		# The glass tray hides the grid behind resting vessels: redraw when the board changes.
		var sig := _drag.id if _drag != null else ""
		for b in game.board.blocks:
			if not b.removed:
				sig += "%s%d,%d;" % [b.id, b.pos.x, b.pos.y]
		if sig != _tray_sig:
			_tray_sig = sig
			_tray.queue_redraw()
	if _drag != null:
		_hint_layer.queue_redraw()
	elif _hint_layer.get_meta("drawn", false):
		_hint_layer.set_meta("drawn", false)
		_hint_layer.queue_redraw()
	_over.queue_redraw()


func _draw_tray(c: Control) -> void:
	if _tray_glass:
		_draw_tray_glass(c)
		return
	var bd := game.board
	var k := cell / 80.0
	var tray := StyleBoxFlat.new()
	tray.bg_color = Glass.TRAY
	tray.corner_radius_bottom_left = roundi(20 * k)
	tray.corner_radius_bottom_right = roundi(20 * k)
	c.draw_style_box(tray, Rect2(Vector2.ZERO, size))
	var slot := StyleBoxFlat.new()
	slot.bg_color = Glass.SLOT
	slot.set_corner_radius_all(roundi(13 * k))
	slot.border_width_top = maxi(1, roundi(3 * k))
	slot.border_color = Glass.SLOT_SHADE
	var wall := StyleBoxFlat.new()
	wall.bg_color = Glass.WALL_BODY
	wall.set_corner_radius_all(roundi(14 * k))
	wall.border_width_top = maxi(1, roundi(7 * k))
	wall.border_width_bottom = maxi(1, roundi(3 * k))
	wall.border_color = Glass.WALL_TOP
	wall.shadow_color = Color(Glass.SHADOW, 0.16)
	wall.shadow_size = roundi(5 * k)
	wall.shadow_offset = Vector2(0, 3 * k)
	var wall_lo := StyleBoxFlat.new()
	wall_lo.bg_color = Color(0, 0, 0, 0)
	wall_lo.set_corner_radius_all(roundi(14 * k))
	wall_lo.border_width_bottom = maxi(1, roundi(4 * k))
	wall_lo.border_color = Glass.WALL_BODY.darkened(0.12)
	for y in bd.rows:
		for x in bd.cols:
			var r := Rect2(Vector2(x, y) * cell, Vector2(cell, cell))
			if bd.walls.has(Vector2i(x, y)):
				c.draw_style_box(wall, r.grow(-4 * k))
				c.draw_style_box(wall_lo, r.grow(-4 * k))
			else:
				c.draw_style_box(slot, r.grow(-5 * k))
	# Intake edge: board row 0 touches the landscape.
	c.draw_rect(Rect2(0, 0, size.x, 3 * k), Color(Glass.CORAL, 0.55))


func _draw_hint(c: Control) -> void:
	if _drag == null or _hint.is_empty():
		return
	c.set_meta("drawn", true)
	if _tray_glass and _drag_axis != Vector2i.ZERO:
		_draw_move_range(c)
	var bd := game.board
	var k := cell / 80.0
	var hc: Color = game.map.palette[_drag.color_id]
	var pulse := 0.28 + 0.14 * sin(_time * 6.0)
	var here := _drag.contact_columns()
	var sb := StyleBoxFlat.new()
	sb.set_corner_radius_all(roundi(13 * k))
	sb.bg_color = Color(hc, pulse)
	sb.border_width_top = maxi(2, roundi(6 * k))
	sb.border_color = Color(hc.lerp(Color.WHITE, 0.2), 0.95)
	for x in bd.cols:
		if here.has(x):
			continue
		if (_hint[x] >> _drag.color_id) & 1 and not bd.walls.has(Vector2i(x, 0)):
			c.draw_style_box(sb, Rect2(Vector2(x, 0) * cell, Vector2(cell, cell)).grow(-5 * k))


## Percent badge: a small frosted pill on the bottom-right cell of the vessel; hidden at 0%.
func _draw_badges(c: Control) -> void:
	var k := cell / 80.0
	if _badge_font == null:
		_badge_font = FontVariation.new()
		_badge_font.base_font = _font
		_badge_font.variation_embolden = BADGE_EMBOLDEN
	for b in _views:
		var v: CrystalBlock = _views[b]
		var pct_i := int(floor(shown_progress(b) * 100.0))
		if pct_i <= 0 or v.is_completing():
			continue
		var corner: Vector2i = b.cells[0]
		for q in b.cells:
			if q.y > corner.y or (q.y == corner.y and q.x > corner.x):
				corner = q
		var num := str(pct_i)
		var fs := maxi(10, roundi(BADGE_FONT * k))
		var ps := maxi(8, roundi(BADGE_PCT_FONT * k))
		var nw := _badge_font.get_string_size(num, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		var pw := _badge_font.get_string_size("%", HORIZONTAL_ALIGNMENT_LEFT, -1, ps).x
		var bh := BADGE_H * k
		var bw := nw + pw + (BADGE_PAD * 2.0 + 1.0) * k
		var cr := Rect2(v.position + Vector2(corner) * cell, Vector2(cell, cell))
		var r := Rect2(cr.end.x - 5.0 * k - bw, cr.end.y - 4.0 * k - bh, bw, bh)
		var chip: bool = _spec.get("badge", "pill") == "chip"
		var dot := 9.0 * k if chip else 0.0
		if chip:
			r = Rect2(r.position.x - dot - 3.0 * k, r.position.y, r.size.x + dot + 3.0 * k, r.size.y)
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(1, 1, 1, 0.92 if chip else 0.88)
		sb.set_corner_radius_all(roundi(bh * 0.5))
		sb.set_border_width_all(maxi(1, roundi(1.5 * k)))
		sb.border_color = v.rim
		if chip:
			sb.shadow_color = Color(Glass.SHADOW, 0.18)
			sb.shadow_size = roundi(3 * k)
			sb.shadow_offset = Vector2(0, 1.5 * k)
		c.draw_style_box(sb, r)
		var asc := _badge_font.get_ascent(fs)
		var base_y := r.position.y + (bh - (asc + _badge_font.get_descent(fs))) * 0.5 + asc
		var x := r.position.x + BADGE_PAD * k
		if chip:
			# Color chip: the exact sand color with its identity ring (which color this vessel takes).
			var cc := Vector2(x + dot * 0.5, r.position.y + bh * 0.5)
			c.draw_circle(cc, dot * 0.5 + 1.2 * k, v.rim)
			c.draw_circle(cc, dot * 0.5 - 0.3 * k, v.sand_color)
			c.draw_circle(cc + Vector2(-1.5, -1.5) * k, 1.4 * k, Color(1, 1, 1, 0.8))
			x += dot + 3.0 * k
		c.draw_string(_badge_font, Vector2(x, base_y), num, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Glass.INK)
		c.draw_string(_badge_font, Vector2(x + nw + 1.0 * k, base_y), "%", HORIZONTAL_ALIGNMENT_LEFT, -1, ps, Glass.INK_SOFT)


class _PaintLayer extends Control:
	var painter: Callable

	func _draw() -> void:
		if painter.is_valid():
			painter.call(self)


## Glass tray (variant D): one soft glass sheet (GlassSurface "tray" behind this layer). The grid
## stays readable but quiet: faint rounded slot outlines on free cells only, none behind resting
## vessels (so clear glass shows a clean tray), walls as raised frosted blocks.
func _draw_tray_glass(c: Control) -> void:
	var bd := game.board
	var k := cell / 80.0
	# The glass sheet: a flat stylebox is enough here (a shader quad cost ~0.1 ms GPU for a
	# near-flat gradient): translucent white, a hairline lit top edge, rounded bottom corners.
	var sheet := StyleBoxFlat.new()
	sheet.bg_color = Color(1, 1, 1, 0.40)
	sheet.corner_radius_bottom_left = roundi(20 * k)
	sheet.corner_radius_bottom_right = roundi(20 * k)
	sheet.border_width_bottom = maxi(1, roundi(1.5 * k))
	sheet.border_color = Color(Glass.EDGE, 0.45)
	sheet.anti_aliasing = true
	c.draw_style_box(sheet, Rect2(Vector2.ZERO, size))
	var taken := {}
	for b in bd.blocks:
		if b.removed or b == _drag:
			continue
		for q in b.occupied():
			taken[q] = true
	var slot := StyleBoxFlat.new()
	slot.bg_color = Color(1, 1, 1, 0.22)
	slot.set_corner_radius_all(roundi(14 * k))
	slot.set_border_width_all(maxi(1, roundi(1.2 * k)))
	slot.border_color = Color(Glass.EDGE, 0.42)
	slot.anti_aliasing = true
	var wall := StyleBoxFlat.new()
	wall.bg_color = Color(Glass.WALL_BODY, 0.92)
	wall.set_corner_radius_all(roundi(14 * k))
	wall.border_width_top = maxi(1, roundi(6 * k))
	wall.border_width_bottom = maxi(1, roundi(3 * k))
	wall.border_color = Color(Glass.WALL_TOP, 0.95)
	wall.shadow_color = Color(Glass.SHADOW, 0.20)
	wall.shadow_size = roundi(6 * k)
	wall.shadow_offset = Vector2(0, 3 * k)
	var wall_lo := StyleBoxFlat.new()
	wall_lo.bg_color = Color(0, 0, 0, 0)
	wall_lo.set_corner_radius_all(roundi(14 * k))
	wall_lo.border_width_bottom = maxi(1, roundi(4 * k))
	wall_lo.border_color = Glass.WALL_BODY.darkened(0.18)
	for y in bd.rows:
		for x in bd.cols:
			var q := Vector2i(x, y)
			var r := Rect2(Vector2(x, y) * cell, Vector2(cell, cell))
			if bd.walls.has(q):
				c.draw_style_box(wall, r.grow(-4 * k))
				c.draw_style_box(wall_lo, r.grow(-4 * k))
			elif not taken.has(q):
				c.draw_style_box(slot, r.grow(-6 * k))
	# Intake edge: board row 0 touches the landscape (theme accent).
	c.draw_rect(Rect2(0, 0, size.x, 3 * k), Color(_accent, 0.65))


## While dragging (glass tray): the cells the vessel can reach along the locked axis glow softly.
func _draw_move_range(c: Control) -> void:
	var k := cell / 80.0
	var lo := roundi(_drag_min / cell)
	var hi := roundi(_drag_max / cell)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(1, 1, 1, 0.38)
	sb.set_corner_radius_all(roundi(14 * k))
	sb.set_border_width_all(maxi(1, roundi(1.5 * k)))
	sb.border_color = Color(_accent, 0.55)
	var seen := {}
	for step in range(lo, hi + 1):
		if step == 0:
			continue
		for q in _drag.cells:
			var cellp: Vector2i = _drag.pos + q + _drag_axis * step
			if not seen.has(cellp):
				seen[cellp] = true
				c.draw_style_box(sb, Rect2(Vector2(cellp) * cell, Vector2(cell, cell)).grow(-6 * k))
