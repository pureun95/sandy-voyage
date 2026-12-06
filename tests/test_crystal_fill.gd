extends SceneTree
## Headless: godot --headless --path . -s res://tests/test_crystal_fill.gd
## Crystal Glass fill is by area: for every SandBlock shape and fraction f, the cavity area under
## the drawn sand surface must be f of the cavity (within 0.5%). Also checks that landing points
## lie inside the cavity, and prints how far a height-based fill (the old crate rule) would be off.

var failures := 0
var passed := 0


func check(cond: bool, msg: String) -> void:
	if cond:
		passed += 1
	else:
		failures += 1
		printerr("  FAIL ", msg)


func _init() -> void:
	await process_frame
	var CB: GDScript = load("res://scripts/ui/glass/crystal_block.gd")
	for wall: float in [7.0, 9.5]:  # Phase 2 (A, B) and crystal (C, D) wall thickness
		for cell: float in [80.0, 64.0]:
			for shape in SandBlock.SHAPES:
				var cells: Array[Vector2i] = []
				for c in SandBlock.SHAPES[shape]:
					cells.append(Vector2i(c[0], c[1]))
				var prof: Dictionary = CB.profile(cells, cell, wall)
				var area: float = prof.area
				check(area > 0.0, "%s cavity has area" % shape)
				var worst := 0.0
				var worst_h := 0.0
				for i in range(1, 20):
					var f := i / 20.0
					var y: float = CB.fill_y_for(prof, f, cell / 80.0)
					var shown: float = CB.area_below(prof, y) / area
					worst = maxf(worst, absf(shown - f))
					# Height rule: surface at f of the cavity height.
					var yh: float = prof.bottom - (prof.bottom - prof.top) * f
					worst_h = maxf(worst_h, absf(CB.area_below(prof, yh) / area - f))
				check(worst < 0.005, "%s @%d area fill error %.4f" % [shape, cell, worst])
				check(CB.fill_y_for(prof, 0.0, 1.0) >= prof.bottom, "%s 0%% shows no sand" % shape)
				check(CB.fill_y_for(prof, 1.0, 1.0) <= prof.top, "%s 100%% fills the cavity" % shape)
				# Landing points (grain targets) stay inside the cavity of every column.
				var blk = CB.new()
				blk.setup(cells, Color.WHITE, cell, 5.0, 0.0, true, {"wall": wall})
				for c in cells:
					var x: float = (c.x + 0.5) * cell
					for f in [0.0, 0.5, 1.0]:
						blk.set_fraction(f)
						var lp: Vector2 = blk.landing_point(x)
						check(Geometry2D.is_point_in_polygon(lp, prof.polygon), "%s landing %s f=%.1f inside cavity" % [shape, lp, f])
				blk.free()
				if cell == 80.0:
					print("  wall=%.1f %-4s cavity=%6.0f px²  area-fill err=%.4f  (height-fill err would be %.3f)" % [wall, shape, area, worst, worst_h])
	print("PASSED %d  FAILURES %d" % [passed, failures])
	quit(1 if failures > 0 else 0)
