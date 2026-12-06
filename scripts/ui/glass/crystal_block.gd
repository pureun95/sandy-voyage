class_name CrystalBlock
extends Node2D
## Crystal Glass vessel for one sand block (crystal_block.gdshader). Rendering only: it is given
## the block's cells, its sand color and the fill fraction to show, and never reads or changes
## game state. BoardView drives it; tests/crystal_gallery.gd uses it standalone.
##
## Fill by area: the shown fraction becomes a sand surface height from the vessel's real cavity
## cross-section (rounded corners included), so 30% is 30% of the inside of an L, T or O, not 30%
## of its height. Profiles are cached per shape and cell size.
##
## The node draws one rect (block bounds + MARGIN) once; per frame only shader uniforms change.

signal completed

const VesselShader := preload("res://scripts/ui/glass/crystal_block.gdshader")
const REF_CELL := 80.0
const INSET := 3.0
const WALL := 7.0
const RADIUS := 17.0
const FILLET := 7.0
const MARGIN := 18.0
const COMPLETE_SECONDS := 0.6
const SWEEP_SECONDS := 0.55

static var _profiles := {}

var cells: Array[Vector2i] = []
var cell := 80.0
var grid := Vector2i.ONE
var sand_color := Color.WHITE
var fraction := 0.0          # shown fill 0..1 (set_fraction)
var sel := 0.0               # 0..1 highlight (selected / dragged)
var lift := 0.0              # px raised above the board
var intake := 0.0            # 0..1 collecting glow
var pour := 0.0              # 0..1 heap under the landing point
var pour_x := 0.0
var rim := Color.BLACK       # identity rim actually used (badges reuse it)
var wall_px := WALL           # wall thickness at the 80 px reference cell
var _mat: ShaderMaterial
var _prof: Dictionary
var _pivot := Vector2.ZERO
var _done := -1.0
var _sweep := -1.0
var _base_pos := Vector2.ZERO
var _sent := {}


## `look`: a Glass.VARIANTS preset (shader parameters + wall thickness); empty = Glass.variant_spec().
## `ident`: identity colors {"rim", "id"} from Glass.identity_colors (empty = derived from `color`).
func setup(p_cells: Array, color: Color, p_cell: float, grain_px: float, seed := 0.0, hq := true,
		look := {}, ident := {}) -> void:
	cells.clear()
	grid = Vector2i.ONE
	var bits := 0
	for c in p_cells:
		var v: Vector2i = c if c is Vector2i else Vector2i(int(c[0]), int(c[1]))
		cells.append(v)
		grid = Vector2i(maxi(grid.x, v.x + 1), maxi(grid.y, v.y + 1))
		assert(v.x < 4 and v.y < 4, "CrystalBlock: shapes are at most 4x4")
		bits |= 1 << (v.y * 4 + v.x)
	cell = p_cell
	sand_color = color
	var k := cell / REF_CELL
	if look.is_empty():
		look = Glass.variant_spec()
	wall_px = float(look.get("wall", WALL))
	_prof = profile(cells, cell, wall_px)
	_mat = ShaderMaterial.new()
	_mat.shader = VesselShader
	material = _mat
	_mat.set_shader_parameter("mask", bits)
	_mat.set_shader_parameter("grid", grid)
	_mat.set_shader_parameter("cell", cell)
	_mat.set_shader_parameter("k", k)
	_mat.set_shader_parameter("inset", INSET * k)
	_mat.set_shader_parameter("wall", wall_px * k)
	for key in ["crystal", "cav_a", "cav_tint", "gloss", "contour", "id_inner"]:
		_mat.set_shader_parameter(key, float(look.get(key, 0.0)))
	_mat.set_shader_parameter("radius", RADIUS * k)
	_mat.set_shader_parameter("fillet", FILLET * k)
	_mat.set_shader_parameter("tint", color)
	rim = ident.get("rim", rim_color(color))
	_mat.set_shader_parameter("rim", rim)
	_mat.set_shader_parameter("id_col", ident.get("id", Glass.vivid(color)))
	_mat.set_shader_parameter("shadow_col", Glass.SHADOW)
	# Fine sand: half a landscape grain, so the vessel reads as fine colored sand, not pixels.
	_mat.set_shader_parameter("grain", clampf(grain_px * 0.5, 2.0 * k, 3.5 * k))
	_mat.set_shader_parameter("seed", seed)
	_mat.set_shader_parameter("hq", hq)
	_sent.clear()
	set_fraction(fraction)
	queue_redraw()


## Identity rim: the sand color pulled toward deep ink; light sands are pulled further so cream,
## foam and snow vessels still read on the pale board.
static func rim_color(sand: Color) -> Color:
	var amt := clampf((sand.get_luminance() - 0.25) * 0.9, 0.18, 0.55)
	return sand.lerp(Glass.INK, amt)


func box_size() -> Vector2:
	return Vector2(grid) * cell


func set_fraction(f: float) -> void:
	fraction = clampf(f, 0.0, 1.0)
	_uni("fill_y", fill_y_for(_prof, fraction, cell / REF_CELL))


## Sand surface y (block-local) for a fill fraction, from the cavity area profile.
static func fill_y_for(prof: Dictionary, f: float, k := 1.0) -> float:
	var top: float = prof.top
	var bottom: float = prof.bottom
	if f <= 0.0:
		return bottom + 4.0 * k
	if f >= 1.0:
		return top - 4.0 * k
	var target: float = f * float(prof.area)
	var ys: PackedFloat32Array = prof.ys
	var ws: PackedFloat32Array = prof.ws
	var acc := 0.0
	for i in range(ys.size() - 1, -1, -1):   # rows bottom-up, 1 px each
		var w := ws[i]
		if acc + w >= target:
			return ys[i] + 1.0 - (target - acc) / maxf(w, 0.0001)
		acc += w
	return top


## Cavity area of the part below y (tests: shown area vs fraction).
static func area_below(prof: Dictionary, y: float) -> float:
	var ys: PackedFloat32Array = prof.ys
	var ws: PackedFloat32Array = prof.ws
	var a := 0.0
	for i in ys.size():
		var y0 := ys[i]
		if y0 + 1.0 <= y:
			continue
		a += ws[i] * clampf(y0 + 1.0 - maxf(y0, y), 0.0, 1.0)
	return a


## Where a grain arriving above local x should land: on the sand surface in that column.
func landing_point(local_x: float) -> Vector2:
	var xs: PackedFloat32Array = _prof.col_top
	var i := clampi(int(local_x), 0, xs.size() - 1)
	var top: float = _prof.col_top[i]
	var bottom: float = _prof.col_bottom[i]
	if bottom <= top:  # x outside the cavity (on a wall): nudge toward its cell centre
		var cx := (floorf(local_x / cell) + 0.5) * cell
		i = clampi(int(cx), 0, xs.size() - 1)
		top = _prof.col_top[i]
		bottom = _prof.col_bottom[i]
		local_x = cx
	var k := cell / REF_CELL
	var surf := fill_y_for(_prof, fraction, k)
	return Vector2(local_x, clampf(surf - 2.0 * k, top + 3.0 * k, bottom - 3.0 * k))


## Cavity x-range of the column under local x (for spreading landing points).
func cavity_span_near(local_x: float) -> Vector2:
	var c := floorf(local_x / cell)
	var k := cell / REF_CELL
	var m := (INSET + wall_px + 3.0) * k
	return Vector2(c * cell + m, (c + 1.0) * cell - m)


func play_sweep() -> void:
	if _done < 0.0:
		_sweep = 0.0


## Completion flash + sparkle, then `completed` and the node frees itself.
func play_complete() -> void:
	if _done >= 0.0:
		return
	_done = 0.0
	_sweep = 0.0
	_base_pos = position
	# Grow from the centre, except a vessel touching the board top grows from its top edge, so the
	# expanding flash never covers the landscape (probe: 2-4 px over sand row 127 otherwise).
	_pivot = box_size() * Vector2(0.5, 0.5)
	if position.y <= INSET * cell / REF_CELL + 0.5:
		_pivot.y = 0.0
	intake = 0.0
	pour = 0.0


## Gallery / screenshots: freeze an animation state (no processing afterwards).
func preview_state(done := -1.0, sweep := -1.0) -> void:
	_done = done
	_sweep = sweep
	set_process(false)
	_uni("sel", sel)
	_uni("lift", lift)
	_uni("intake", intake)
	_uni("pour", pour)
	_uni("pour_x", pour_x)
	_uni("done", _done)
	_uni("sweep", _sweep)


func is_completing() -> bool:
	return _done >= 0.0


func _process(delta: float) -> void:
	if _sweep >= 0.0:
		_sweep += delta / SWEEP_SECONDS
		if _sweep >= 1.0:
			_sweep = -1.0
	if _done >= 0.0:
		_done += delta / COMPLETE_SECONDS
		var e := 1.0 - pow(1.0 - minf(_done, 1.0), 3.0)
		var s := 1.0 + 0.07 * e
		scale = Vector2(s, s)
		position = _base_pos + _pivot * (1.0 - s)
		if _done >= 1.0:
			completed.emit()
			queue_free()
			return
	_uni("sel", sel)
	_uni("lift", lift)
	_uni("intake", intake)
	_uni("pour", pour)
	_uni("pour_x", pour_x)
	_uni("done", _done)
	_uni("sweep", _sweep)
	_uni("clip_top", -position.y / maxf(scale.y, 0.001))


func _uni(param: String, v: Variant) -> bool:
	if _mat == null:
		return false
	if _sent.get(param) != v:
		_sent[param] = v
		_mat.set_shader_parameter(param, v)
	return true


func _draw() -> void:
	var m := MARGIN * cell / REF_CELL
	draw_rect(Rect2(Vector2(-m, -m), box_size() + Vector2(m, m) * 2.0), Color.WHITE)


# ---------------------------------------------------------------- cavity profile (cached)

## Cavity of the vessel as 1 px rows: ys[i] = row top, ws[i] = cavity width in that row; plus the
## cavity top/bottom per integer x. Same geometry as the shader: cell union, convex corners
## rounded by RADIUS, concave ones by FILLET, shrunk by INSET + WALL.
static func profile(p_cells: Array[Vector2i], p_cell: float, wall := WALL) -> Dictionary:
	var key := "%s|%.2f|%.2f" % [str(p_cells), p_cell, wall]
	if _profiles.has(key):
		return _profiles[key]
	var k := p_cell / REF_CELL
	var shape := _cell_union(p_cells, p_cell)
	shape = _off(_off(shape, -RADIUS * k, Geometry2D.JOIN_MITER), RADIUS * k, Geometry2D.JOIN_ROUND)
	shape = _off(_off(shape, FILLET * k, Geometry2D.JOIN_MITER), -FILLET * k, Geometry2D.JOIN_ROUND)
	var cav := _off(shape, -(INSET + wall) * k, Geometry2D.JOIN_ROUND)
	var bb := Rect2(cav[0], Vector2.ZERO)
	for v in cav:
		bb = bb.expand(v)
	var gw := 0
	for c in p_cells:
		gw = maxi(gw, c.x + 1)
	var width_px := int(ceil(gw * p_cell)) + 1
	var col_top := PackedFloat32Array()
	var col_bottom := PackedFloat32Array()
	col_top.resize(width_px)
	col_bottom.resize(width_px)
	col_top.fill(INF)
	col_bottom.fill(-INF)
	var ys := PackedFloat32Array()
	var ws := PackedFloat32Array()
	var area := 0.0
	var y := floorf(bb.position.y)
	while y < bb.end.y:
		var mid := y + 0.5
		var w := 0.0
		for seg in Geometry2D.intersect_polyline_with_polygon(
				PackedVector2Array([Vector2(bb.position.x - 1.0, mid), Vector2(bb.end.x + 1.0, mid)]), cav):
			var a := minf(seg[0].x, seg[seg.size() - 1].x)
			var b := maxf(seg[0].x, seg[seg.size() - 1].x)
			w += b - a
			for x in range(maxi(0, ceili(a)), mini(width_px, floori(b) + 1)):
				col_top[x] = minf(col_top[x], y)
				col_bottom[x] = maxf(col_bottom[x], y + 1.0)
		ys.append(y)
		ws.append(w)
		area += w
		y += 1.0
	var prof := {"ys": ys, "ws": ws, "area": area, "top": bb.position.y, "bottom": bb.end.y,
		"col_top": col_top, "col_bottom": col_bottom, "polygon": cav}
	_profiles[key] = prof
	return prof


## Union of the cells in edge-adjacent order (a cell touching only at a corner would split it).
static func _cell_union(p_cells: Array[Vector2i], c: float) -> PackedVector2Array:
	var todo: Array[Vector2i] = p_cells.duplicate()
	var first: Vector2i = todo.pop_front()
	var done := {first: true}
	var acc := _rect(first, c)
	while not todo.is_empty():
		var merged := false
		for i in todo.size():
			var q: Vector2i = todo[i]
			if done.has(q + Vector2i.UP) or done.has(q + Vector2i.DOWN) or done.has(q + Vector2i.LEFT) or done.has(q + Vector2i.RIGHT):
				acc = _largest(Geometry2D.merge_polygons(acc, _rect(q, c)))
				done[q] = true
				todo.remove_at(i)
				merged = true
				break
		if not merged:
			break
	return acc


static func _rect(q: Vector2i, c: float) -> PackedVector2Array:
	var p := Vector2(q) * c
	return PackedVector2Array([p, p + Vector2(c, 0), p + Vector2(c, c), p + Vector2(0, c)])


static func _off(p: PackedVector2Array, d: float, join: int) -> PackedVector2Array:
	return _largest(Geometry2D.offset_polygon(p, d, join))


static func _largest(arr: Array) -> PackedVector2Array:
	var best := PackedVector2Array()
	var best_a := 0.0
	for p in arr:
		var s := 0.0
		for i in p.size():
			var a: Vector2 = p[i]
			var b: Vector2 = p[(i + 1) % p.size()]
			s += a.x * b.y - b.x * a.y
		if absf(s) > best_a:
			best_a = absf(s)
			best = p
	return best
