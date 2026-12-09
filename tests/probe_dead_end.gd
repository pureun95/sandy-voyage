extends SceneTree
## Phase 2.4 analysis: can a dead end (no sequence of block moves lets any block collect again)
## be detected cheaply while playing? Headless, real SandGame ticks, randomised policy as in
## compare_layouts.gd. Nothing here is used by the game.
##   godot --headless --path . -s res://tests/probe_dead_end.gd -- [--extra=FIXTURE.json ...] \
##       --stages=fuji_01_c12,hawaii_02:pop_palm [--runs=24]
## At every decision (sand idle) it times three checks of increasing cost:
##   solo  - some unfilled block can reach its color by moving alone (LevelSolver tier 1),
##   aside - ... after first sliding one other block somewhere (tier 2),
##   full  - LevelSolver.find_next_tiered (tiers 1-3 + layout BFS up to MAX_STATES).
## "solo"/"aside" finding a move proves "not stuck"; finding none only means "maybe stuck".
## full == none is a real dead end (the sand cannot move until something is collected);
## full == limit is the search giving up (unknown).

const MAX_STATES := 100000

var cap := 300
var res := 128


func _init() -> void:
	var ids := PackedStringArray()
	var runs := 24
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
		elif a.begins_with("--res="):
			res = int(a.substr(6))
	for id in ids:
		var parts := id.split(":")
		var stage := StageLoader.get_stage(parts[0])
		if parts.size() > 1:
			stage = StageLoader.with_variant(stage, parts[1])
		if stage.is_empty():
			printerr("unknown stage ", id)
			continue
		var agg := {"plays": 0, "ends": {}, "decisions": 0, "solo_none": 0, "aside_none": 0,
			"full_none": 0, "full_limit": 0, "solo_ms_max": 0.0, "aside_ms_max": 0.0,
			"full_ms_max": 0.0, "none_ms": [], "none_states": []}
		for r in runs:
			_play(stage, r, agg)
		agg.none_ms = _range(agg.none_ms)
		agg.none_states = _range(agg.none_states)
		for k in ["solo_ms_max", "aside_ms_max", "full_ms_max"]:
			agg[k] = snappedf(agg[k], 0.01)
		print("DEADEND ", id, " ", JSON.stringify(agg))
	quit()


func _range(a: Array) -> String:
	if a.is_empty():
		return "-"
	a.sort()
	return "%s..%s" % [a[0], a[-1]]


func _play(stage: Dictionary, seed: int, agg: Dictionary) -> void:
	var g: SandGame = StageLoader.build(stage, res).game
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var dt := 1.0 / 60.0
	var drags := 0
	var end := "cleared"
	agg.plays += 1
	while true:
		var ticks := 0
		while g.remaining > 0 and ticks < 400000:
			g.tick(dt)
			ticks += 1
			if g.is_idle():
				break
		if g.remaining == 0:
			break
		if drags >= cap:
			end = "cap"
			break
		var board := g.board
		var masks: PackedInt32Array = g.collector.contact_masks()
		agg.decisions += 1
		# 1) solo
		var t0 := Time.get_ticks_usec()
		var opts := []
		for b in board.active_blocks():
			if not b.is_full():
				var path: Array = LevelSolver._solo_path(board, b, masks)
				if not path.is_empty():
					opts.append(path)
		agg.solo_ms_max = maxf(agg.solo_ms_max, (Time.get_ticks_usec() - t0) / 1000.0)
		var moves := []
		if not opts.is_empty():
			moves = LevelSolver._compress(opts[rng.randi() % opts.size()])
		else:
			agg.solo_none += 1
			t0 = Time.get_ticks_usec()
			var aside := _aside(board, masks)
			agg.aside_ms_max = maxf(agg.aside_ms_max, (Time.get_ticks_usec() - t0) / 1000.0)
			if not aside:
				agg.aside_none += 1
			t0 = Time.get_ticks_usec()
			var r := LevelSolver.find_next_tiered(board, g.collector, MAX_STATES)
			var ms := (Time.get_ticks_usec() - t0) / 1000.0
			agg.full_ms_max = maxf(agg.full_ms_max, ms)
			if r.status != "found":
				if r.status == "none":
					agg.full_none += 1
					agg.none_ms.append(snappedf(ms, 0.1))
					agg.none_states.append(int(r.get("states", 0)))
				else:
					agg.full_limit += 1
				end = "stuck:" + str(r.status)
				break
			moves = r.moves
		for m in moves:
			if not g.try_move(board.get_block(m.id), m.dir, m.steps):
				end = "error"
				break
		if end == "error":
			break
		drags += moves.size()
		var wait := 0
		g.tick(dt)
		while g.collected_last_tick == 0 and g.collector_busy() and wait < 120:
			g.tick(dt)
			wait += 1
	agg.ends[end] = int(agg.ends.get(end, 0)) + 1


## Tier 2 of LevelSolver.find_next_tiered: slide one block to any spot it reaches alone, then
## some other unfilled block reaches its color alone. Board restored before returning.
func _aside(board: PuzzleBoard, masks: PackedInt32Array) -> bool:
	var blocks := board.active_blocks()
	for c in blocks:
		var start := c.pos
		for spot in LevelSolver._solo_reachable(board, c):
			c.pos = spot.pos
			for b in blocks:
				if b != c and not b.is_full() and not LevelSolver._solo_path(board, b, masks).is_empty():
					c.pos = start
					return true
		c.pos = start
	return false
