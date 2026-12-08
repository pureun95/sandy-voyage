extends SceneTree
## Phase 2.2: readability / sand distribution metrics of puzzle art (headless, real SandGame ticks).
##   godot --headless --path . -s res://tests/pop_puzzle_metrics.gd -- \
##       --stages=hawaii_01,hawaii_01:pop_palm,hawaii_01:pop_surf [--runs=4] [--out=DIR] [--extra=FIXTURE.json]
## --extra= injects test-only stages (tests/stage_fixture.gd), e.g. art staged by art_src/pop/puzzle_art_pipeline.py.
## "stage:variant" plays a puzzle_variants entry. Per stage: palette (min pairwise CIE76 delta E),
## sand per color vs block capacities, then `runs` plays (run 0 = validator policy, others =
## randomised policy as in compare_layouts.gd) with snapshots at 0 / 30 / 50 / 80 % collected:
##   components  - 4-connected same-color regions (all colors),
##   small_share - share of grains in regions smaller than SMALL cells (scattered sand),
##   speckle     - share of grains with >= 2 of 4 neighbours of another sand color,
##   largest     - mean over colors of (largest region / that color's remaining grains),
##   intake_runs - same-color runs along the bottom row (fewer, longer = easier to read targets),
##   intake_colors - distinct colors on the bottom row, ready - blocks that can reach their color
##                 by moving alone (from LevelSolver._solo_path), original - grains still where
##                 the picture put them.
## With --out=DIR the cell grids are also written as PNG (palette colors, 4x) for inspection.
## Numbers come from policies, not from players: they compare pictures, they do not prove fun.

const SMALL := 24
const MARKS := [0.0, 0.3, 0.5, 0.8]

var out_dir := ""


func _init() -> void:
	var ids := PackedStringArray()
	var runs := 4
	# --expansion first: set_expansion() clears the stage cache, which would drop --extra fixtures.
	if OS.get_cmdline_user_args().has("--expansion"):
		StageLoader.set_expansion(true)
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--extra="):
			load("res://tests/stage_fixture.gd").inject(a.substr(8))
		elif a.begins_with("--stages="):
			ids = a.substr(9).split(",")
		elif a.begins_with("--runs="):
			runs = int(a.substr(7))
		elif a.begins_with("--out="):
			out_dir = a.substr(6)
	if out_dir != "":
		DirAccess.make_dir_recursive_absolute(out_dir)
	var all := {}
	for id in ids:
		var parts := id.split(":")
		var stage := StageLoader.get_stage(parts[0])
		if parts.size() > 1:
			stage = StageLoader.with_variant(stage, parts[1])
		var res := {"id": id, "static": _static(stage), "runs": []}
		for r in runs:
			res.runs.append(_play(stage, r - 1, id.replace(":", "_")))
		res["summary"] = _summary(res.runs)
		all[id] = res
		print("METRICS ", id, " ", JSON.stringify({"static": res.static, "summary": res.summary}))
	if out_dir != "":
		FileAccess.open(out_dir.path_join("metrics.json"), FileAccess.WRITE).store_string(JSON.stringify(all, "\t"))
	quit()


func _static(stage: Dictionary) -> Dictionary:
	var built := StageLoader.build(stage, 128)
	var g: SandGame = built.game
	var counts := g.map.count_by_color()
	var pal: Array[Color] = g.map.palette
	var keys: Array = g.destination.palette_keys
	var min_de := 999.0
	var min_pair := ""
	for i in pal.size():
		for j in range(i + 1, pal.size()):
			var de := _lab(pal[i]).distance_to(_lab(pal[j]))
			if de < min_de:
				min_de = de
				min_pair = "%s/%s" % [keys[i], keys[j]]
	var per := {}
	var cap := {}
	for i in pal.size():
		per[keys[i]] = counts[i]
		cap[keys[i]] = 0
	for b in g.board.blocks:
		cap[keys[b.color_id]] += b.capacity
	var cap_ok := true
	for k in per:
		cap_ok = cap_ok and per[k] == cap[k]
	return {"errors": built.errors, "total": g.total, "sand": per, "capacity": cap, "capacity_equals_sand": cap_ok,
		"min_delta_e": snappedf(min_de, 0.1), "min_pair": min_pair, "colors": pal.size(),
		"album": g.destination.album_path, "puzzle": g.destination.puzzle_paths.get("128", "")}


func _play(stage: Dictionary, seed: int, tag: String) -> Dictionary:
	var g: SandGame = StageLoader.build(stage, 128).game
	var orig := g.map.cells.duplicate()
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var dt := 1.0 / 60.0
	var drags := 0
	var ticks := 0
	var snaps := {}
	var marks := MARKS.duplicate()
	var status := "cleared"
	var t0 := Time.get_ticks_usec()
	var tick_us := 0
	while true:
		while g.remaining > 0 and ticks < 400000:
			var t1 := Time.get_ticks_usec()
			g.tick(dt)
			tick_us += Time.get_ticks_usec() - t1
			ticks += 1
			_mark(g, orig, marks, snaps, drags, ticks * dt, seed, tag)
			if g.is_idle():
				break
		if g.remaining == 0:
			break
		if drags >= 300:
			status = "cap"
			break
		var board := g.board
		var masks: PackedInt32Array = g.collector.contact_masks()
		var opts := []
		for b in board.active_blocks():
			if not b.is_full():
				var path: Array = LevelSolver._solo_path(board, b, masks)
				if not path.is_empty():
					opts.append(path)
		var moves := []
		if seed >= 0 and not opts.is_empty():
			moves = LevelSolver._compress(opts[rng.randi() % opts.size()])
		else:
			var r := LevelSolver.find_next_tiered(board, g.collector)
			if r.status != "found":
				status = "stuck:" + str(r.status)
				break
			moves = r.moves
		for m in moves:
			if not g.try_move(board.get_block(m.id), m.dir, m.steps):
				status = "error"
				break
		if status == "error":
			break
		drags += moves.size()
		var wait := 0
		g.tick(dt)
		ticks += 1
		while g.collected_last_tick == 0 and g.collector_busy() and wait < 120:
			g.tick(dt)
			ticks += 1
			wait += 1
	return {"seed": seed, "status": status, "drags": drags, "seconds": snappedf(ticks * dt, 0.1),
		"tick_ms_avg": snappedf(tick_us / 1000.0 / maxi(ticks, 1), 0.001),
		"wall_ms": (Time.get_ticks_usec() - t0) / 1000, "snaps": snaps}


func _mark(g: SandGame, orig: PackedByteArray, marks: Array, snaps: Dictionary, drags: int, secs: float, seed: int, tag: String) -> void:
	if marks.is_empty() or g.total == 0:
		return
	var p := 1.0 - float(g.remaining) / g.total
	if p + 1e-6 < float(marks[0]):
		return
	var m: float = marks.pop_front()
	var s := _snapshot(g, orig)
	s.drags = drags
	s.seconds = snappedf(secs, 0.1)
	snaps["%d" % roundi(m * 100)] = s
	if out_dir != "" and seed == -1:
		_save_png(g, "%s_%02d.png" % [tag, roundi(m * 100)])


func _snapshot(g: SandGame, orig: PackedByteArray) -> Dictionary:
	var w := g.map.width
	var h := g.map.height
	var c := g.map.cells
	var seen := PackedByteArray()
	seen.resize(c.size())
	var comps := 0
	var small := 0
	var grains := 0
	var largest := {}
	var per := {}
	var stack := PackedInt32Array()
	for i in c.size():
		if c[i] == SandMap.EMPTY or seen[i] == 1:
			continue
		var col := c[i]
		comps += 1
		var size := 0
		stack.append(i)
		seen[i] = 1
		while not stack.is_empty():
			var k := stack[stack.size() - 1]
			stack.remove_at(stack.size() - 1)
			size += 1
			var x := k % w
			for n in [k - 1 if x > 0 else -1, k + 1 if x < w - 1 else -1, k - w, k + w]:
				if n >= 0 and n < c.size() and seen[n] == 0 and c[n] == col:
					seen[n] = 1
					stack.append(n)
		grains += size
		if size < SMALL:
			small += size
		largest[col] = maxi(int(largest.get(col, 0)), size)
		per[col] = int(per.get(col, 0)) + size
	var speck := 0
	var same := 0
	for i in c.size():
		if c[i] == SandMap.EMPTY:
			continue
		if c[i] == orig[i]:
			same += 1
		var x := i % w
		var diff := 0
		for n in [i - 1 if x > 0 else -1, i + 1 if x < w - 1 else -1, i - w, i + w]:
			if n >= 0 and n < c.size() and c[n] != SandMap.EMPTY and c[n] != c[i]:
				diff += 1
		if diff >= 2:
			speck += 1
	var lsum := 0.0
	for col in per:
		lsum += float(largest[col]) / per[col]
	var runs := 0
	var prev := -1
	var cols_seen := {}
	for x in w:
		var v := int(c[(h - 1) * w + x])
		if v != SandMap.EMPTY:
			cols_seen[v] = true
		if v != prev:
			runs += 1
			prev = v
	var masks: PackedInt32Array = g.collector.contact_masks()
	var ready := 0
	for b in g.board.active_blocks():
		if not b.is_full() and not LevelSolver._solo_path(g.board, b, masks).is_empty():
			ready += 1
	return {"collected": snappedf(1.0 - float(g.remaining) / g.total, 0.001), "grains": grains,
		"components": comps, "small_share": snappedf(float(small) / maxi(grains, 1), 0.001),
		"speckle": snappedf(float(speck) / maxi(grains, 1), 0.001),
		"largest": snappedf(lsum / maxi(per.size(), 1), 0.001), "intake_runs": runs,
		"intake_colors": cols_seen.size(), "ready_blocks": ready,
		"original": snappedf(float(same) / maxi(grains, 1), 0.001)}


## CIE76 Lab (same as Glass.delta_e; Glass itself needs the UI autoloads).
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


func _save_png(g: SandGame, file: String) -> void:
	var w := g.map.width
	var img := Image.create(w, g.map.height, false, Image.FORMAT_RGBA8)
	for i in g.map.cells.size():
		var v := g.map.cells[i]
		@warning_ignore("integer_division")
		img.set_pixel(i % w, i / w, Color(0.93, 0.92, 0.96) if v == SandMap.EMPTY else g.map.palette[v])
	img.resize(w * 4, g.map.height * 4, Image.INTERPOLATE_NEAREST)
	img.save_png(out_dir.path_join(file))


func _summary(runs: Array) -> Dictionary:
	var out := {"runs": runs.size(), "cleared": 0, "drags": [], "seconds": []}
	var agg := {}
	for r in runs:
		if r.status == "cleared":
			out.cleared += 1
		out.drags.append(r.drags)
		out.seconds.append(r.seconds)
		for m in r.snaps:
			if not agg.has(m):
				agg[m] = {}
			for k in r.snaps[m]:
				var v: Variant = r.snaps[m][k]
				if v is float or v is int:
					agg[m][k] = float(agg[m].get(k, 0.0)) + float(v) / runs.size()
	for m in agg:
		for k in agg[m]:
			agg[m][k] = snappedf(agg[m][k], 0.001)
	out["at"] = agg
	return out
