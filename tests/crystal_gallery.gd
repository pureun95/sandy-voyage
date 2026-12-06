extends SceneTree
## Crystal Glass gallery (needs rendering, not headless):
##   godot --path . -s res://tests/crystal_gallery.gd -- --shots=DIR
## Renders CrystalBlock standalone (no SandGame, no rules) into fixed-size SubViewports, so the
## images do not depend on the window size:
##   gallery_shapes_empty.png / gallery_shapes_filled.png  every SandBlock.SHAPES shape, 0% / 45%
##   gallery_fill.png      L, J, Lr, Jr, T, O, I3h at 0 / 30 / 70 % and the completion flash
##   gallery_states.png    idle, selected, dragging (lift + shine sweep), collecting, complete
##   gallery_zoom.png      gallery_states at 2x for detail review
## Colors are the real palettes of london_02 and hawaii_02. `--glass-variant=A|B|C|D` picks the
## preset (default: game_config); variants with the glass tray draw it behind the vessels.

var out := ""
var CB: GDScript
var palette: Array[Color] = []


func _init() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--shots="):
			out = a.substr(8)
	if out == "":
		printerr("crystal_gallery: --shots=DIR required")
		quit(1)
		return
	DirAccess.make_dir_recursive_absolute(out)
	await process_frame
	CB = load("res://scripts/ui/glass/crystal_block.gd")
	var SL: GDScript = load("res://scripts/core/stage_loader.gd")
	for sid in ["london_02", "hawaii_02"]:
		var built: Dictionary = SL.build(SL.get_stage(sid), 128)
		for c in built.game.map.palette:
			palette.append(c)
	await _sheet_shapes(0.0, "gallery_shapes_empty")
	await _sheet_shapes(0.45, "gallery_shapes_filled")
	await _sheet_fill()
	await _sheet_states(1.0, "gallery_states")
	await _sheet_states(2.0, "gallery_zoom")
	print("CRYSTAL GALLERY: saved to ", out)
	quit(0)


func _viewport(sz: Vector2i) -> SubViewport:
	var vp := SubViewport.new()
	vp.size = sz
	vp.transparent_bg = false
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	vp.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	root.add_child(vp)
	var bg: Control = load("res://scripts/ui/glass/glass.gd").background()
	bg.size = Vector2(sz)
	vp.add_child(bg)
	return vp


func _save(vp: SubViewport, file: String) -> void:
	for i in 4:
		await process_frame
	await RenderingServer.frame_post_draw
	vp.get_texture().get_image().save_png(out.path_join(file + ".png"))
	vp.queue_free()
	await process_frame


## Board-like tray behind the vessels: slots for every cell of `cells_rect` (in cells).
func _tray(parent: Node, origin: Vector2, cells_rect: Vector2i, cell: float) -> void:
	var G: GDScript = load("res://scripts/ui/glass/glass.gd")
	var glass_tray: bool = G.variant_spec().get("tray", "slots") == "glass"
	if glass_tray:
		var gs: Control = G.surface("tray", Rect2(origin - Vector2(6, 6), Vector2(cells_rect) * cell + Vector2(12, 12)))
		gs.set_param("radius_top", -1.0)
		parent.add_child(gs)
	var t := Slots.new()
	t.position = origin
	t.size = Vector2(cells_rect) * cell
	t.cell = cell
	t.glass = glass_tray
	parent.add_child(t)


func _block(parent: Node, shape_cells: Array, color: Color, at: Vector2, cell: float, frac: float) -> Node2D:
	var b: Node2D = CB.new()
	parent.add_child(b)
	b.setup(shape_cells, color, cell, 5.0 * cell / 80.0, randf())
	b.position = at
	b.set_fraction(frac)
	b.preview_state()
	return b


func _label(parent: Node, text: String, at: Vector2, size := 22) -> void:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", Color("#463F63"))
	l.position = at
	parent.add_child(l)


func _sheet_shapes(frac: float, file: String) -> void:
	var cell := 80.0
	var names: Array = SandBlock.SHAPES.keys()
	var wrap := 15
	var places := []
	var x := 0
	var y := 0
	var row_h := 0
	for n in names:
		var cells: Array = SandBlock.SHAPES[n]
		var w := 0
		var h := 0
		for c in cells:
			w = maxi(w, int(c[0]) + 1)
			h = maxi(h, int(c[1]) + 1)
		if x + w > wrap:
			x = 0
			y += row_h + 1
			row_h = 0
		places.append([n, cells, Vector2i(x, y)])
		x += w + 1
		row_h = maxi(row_h, h)
	var grid := Vector2i(wrap, y + row_h)
	var origin := Vector2(40, 86)
	var vp := _viewport(Vector2i(int(grid.x * cell + 80), int(grid.y * cell + 140)))
	_tray(vp, origin, grid, cell)
	_label(vp, "Crystal Glass — all shapes at %d%%" % int(frac * 100), Vector2(40, 12), 26)
	for i in places.size():
		var p: Array = places[i]
		_block(vp, p[1], palette[i % palette.size()], origin + Vector2(p[2]) * cell, cell, frac)
		_label(vp, str(p[0]), origin + Vector2(p[2]) * cell + Vector2(4, -26), 18)
	await _save(vp, file)


func _sheet_fill() -> void:
	var cell := 80.0
	var shapes := ["L", "J", "Lr", "Jr", "T", "O", "I3h"]
	var fracs := [0.0, 0.3, 0.7, 1.0]
	var col_w := 4
	var origin := Vector2(150, 70)
	var vp := _viewport(Vector2i(int(150 + fracs.size() * col_w * cell + 20), int(70 + shapes.size() * 3 * cell + 20)))
	_tray(vp, origin, Vector2i(fracs.size() * col_w, shapes.size() * 3), cell)
	for j in fracs.size():
		_label(vp, ["0%", "30%", "70%", "완료(반짝임)"][j], origin + Vector2(j * col_w * cell + 10, -48), 26)
	for i in shapes.size():
		var cells: Array = SandBlock.SHAPES[shapes[i]]
		_label(vp, shapes[i], Vector2(40, origin.y + i * 3 * cell + 60), 30)
		for j in fracs.size():
			var at := origin + Vector2(j * col_w * cell + cell * 0.5, i * 3 * cell + cell * 0.5)
			var b := _block(vp, cells, palette[(i * 2 + 1) % palette.size()], at, cell, fracs[j])
			if fracs[j] >= 1.0:
				b.preview_state(0.3, 0.5)
	await _sheet_save_wait(vp, "gallery_fill")


func _sheet_save_wait(vp: SubViewport, file: String) -> void:
	await _save(vp, file)


func _sheet_states(zoom: float, file: String) -> void:
	var cell := 80.0 * zoom
	var states := ["기본", "선택", "드래그", "수집 중", "완료"]
	var col_w := 4
	var origin := Vector2(40, 70 * zoom)
	var vp := _viewport(Vector2i(int(origin.x + states.size() * col_w * cell + 20), int(origin.y + 7 * cell)))
	_tray(vp, origin, Vector2i(states.size() * col_w, 7), cell)
	for j in states.size():
		_label(vp, states[j], origin + Vector2(j * col_w * cell + 10, -44 * zoom), int(26 * zoom))
	var rows := [["L", palette[4 % palette.size()], 0.0], ["O", palette[2 % palette.size()], 0.45]]
	for i in rows.size():
		var cells: Array = SandBlock.SHAPES[rows[i][0]]
		for j in states.size():
			var at := origin + Vector2(j * col_w * cell + cell * 0.5, (i * 3 + 0.5) * cell)
			var frac: float = rows[i][2]
			if states[j] == "수집 중":
				frac = maxf(frac, 0.3)
			var b := _block(vp, cells, rows[i][1], at, cell, frac)
			match states[j]:
				"선택":
					b.sel = 1.0
					b.lift = 2.0 * zoom
					b.position.y -= b.lift
				"드래그":
					b.sel = 1.0
					b.lift = 7.0 * zoom
					b.position += Vector2(18, 0) * zoom - Vector2(0, b.lift)
				"수집 중":
					b.intake = 1.0
					b.pour = 1.0
					b.pour_x = cell * 0.5
			b.preview_state(0.3 if states[j] == "완료" else -1.0, 0.45 if states[j] == "드래그" else (0.5 if states[j] == "완료" else -1.0))
			b.set_fraction(frac if states[j] != "완료" else 1.0)
	await _save(vp, file)


class Slots extends Control:
	var cell := 80.0
	var glass := false

	func _draw() -> void:
		var k := cell / 80.0
		if glass:
			var sl := StyleBoxFlat.new()
			sl.bg_color = Color(1, 1, 1, 0.22)
			sl.set_corner_radius_all(roundi(14 * k))
			sl.set_border_width_all(maxi(1, roundi(1.2 * k)))
			sl.border_color = Color("#B7AED6", 0.42)
			var yy := 0.0
			while yy < size.y - 1.0:
				var xx := 0.0
				while xx < size.x - 1.0:
					draw_style_box(sl, Rect2(xx, yy, cell, cell).grow(-6 * k))
					xx += cell
				yy += cell
			return
		var tray := StyleBoxFlat.new()
		tray.bg_color = Color(0.965, 0.955, 0.99, 0.80)
		tray.set_corner_radius_all(roundi(20 * k))
		draw_style_box(tray, Rect2(Vector2.ZERO, size).grow(6))
		var slot := StyleBoxFlat.new()
		slot.bg_color = Color("#E9E3F4")
		slot.set_corner_radius_all(roundi(13 * k))
		slot.border_width_top = maxi(1, roundi(3 * k))
		slot.border_color = Color("#D9D0EA")
		var y := 0.0
		while y < size.y - 1.0:
			var x := 0.0
			while x < size.x - 1.0:
				draw_style_box(slot, Rect2(x, y, cell, cell).grow(-5 * k))
				x += cell
			y += cell
