extends SceneTree
## Compares gravity-stage layout candidates (headless, real SandGame ticks, no rendering).
##   godot --headless --path . -s res://tests/compare_layouts.gd -- \
##       --extra=res://tests/fixtures/gyeongju_test_stages.json \
##       --extra=res://tests/fixtures/gyeongju_01_layout_candidates.json \
##       --stages=gyeongju_01,gyeongju_01_wide,gyeongju_01_8x4 [--runs=12] [--cap=400]
##   A stage id may name a puzzle art variant: --stages=hawaii_01,hawaii_01:pop_palm
##   --res=64 plays the 64 sand grid (default 128; Phase 7 difficulty candidates are checked at both).
## Per stage: one run with the validator policy (LevelSolver.find_next_tiered), then `runs` runs
## with a randomised policy (a random block among those that can reach their color alone; the
## tiered search only when none can). Per decision it records
##   choices  - blocks that can reach their own color by moving alone (strategy / freedom),
##   blocked  - decisions where no block can, so another block must be moved aside first,
##   mobility - legal one-cell moves on the board (movement space),
##   isolated - blocks that cannot move at all at that moment (boxed in by walls/blocks).
## Drag counts come from policies, not from an optimal solver: compare them between layouts only.

var cap := 400
var res := 128


func _init() -> void:
	var ids := PackedStringArray()
	var runs := 12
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
		elif a.begins_with("--cap="):
			cap = int(a.substr(6))
		elif a.begins_with("--res="):
			res = int(a.substr(6))
	var out := {}
	for id in ids:
		# "stage_id:variant" plays a puzzle art variant (Phase 2.2), e.g. hawaii_01:pop_palm.
		var parts := id.split(":")
		var stage := StageLoader.get_stage(parts[0])
		if parts.size() > 1:
			stage = StageLoader.with_variant(stage, parts[1])
		if stage.is_empty():
			printerr("unknown stage ", id)
			continue
		var rows := []
		rows.append(_play(stage, -1))
		for seed in runs:
			rows.append(_play(stage, seed))
		out[id] = _summarize(stage, rows)
		print("LAYOUT ", id, " ", JSON.stringify(out[id]))
	quit()


func _play(stage: Dictionary, seed: int) -> Dictionary:
	var built := StageLoader.build(stage, res)
	var game: SandGame = built.game
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var dt := 1.0 / 60.0
	var drags := 0
	var decisions := 0
	var blocked := 0
	var choices := 0
	var mobility := 0
	var min_mob := 999
	var isolated := 0
	var isolated_max := 0
	var ticks := 0
	var status := "cleared"
	while game.remaining > 0:
		while game.remaining > 0 and ticks < 400000:
			game.tick(dt)
			ticks += 1
			if game.is_idle():
				break
		if game.remaining == 0:
			break
		if drags >= cap:
			status = "cap"
			break
		var board := game.board
		var masks: PackedInt32Array = game.collector.contact_masks()
		var opts := []
		for b in board.active_blocks():
			if b.is_full():
				continue
			var path: Array = LevelSolver._solo_path(board, b, masks)
			if not path.is_empty():
				opts.append(path)
		var mob := 0
		var iso := 0
		for b in board.active_blocks():
			var bm := 0
			for d in PuzzleBoard.DIRS:
				if board.can_place(b, b.pos + d):
					bm += 1
			mob += bm
			if bm == 0:
				iso += 1
		isolated += iso
		isolated_max = maxi(isolated_max, iso)
		decisions += 1
		choices += opts.size()
		mobility += mob
		min_mob = mini(min_mob, mob)
		var moves := []
		if opts.is_empty():
			blocked += 1
		if seed >= 0 and not opts.is_empty():
			moves = LevelSolver._compress(opts[rng.randi() % opts.size()])
		else:
			var r := LevelSolver.find_next_tiered(board, game.collector)
			if r.status != "found":
				# "stuck:none" = proved no layout lets any block collect (a real dead end);
				# "stuck:limit" = the search hit its state bound (solver limit, not proof).
				status = "stuck:" + str(r.status)
				break
			moves = r.moves
		for m in moves:
			if not game.try_move(board.get_block(m.id), m.dir, m.steps):
				status = "error"
				break
		if status == "error":
			break
		drags += moves.size()
		game.tick(dt)
		ticks += 1
		var wait := 0
		while game.collected_last_tick == 0 and game.collector_busy() and wait < 120:
			game.tick(dt)
			ticks += 1
			wait += 1
	return {"status": status, "drags": drags, "decisions": decisions, "blocked": blocked,
		"choices": choices, "mobility": mobility, "min_mobility": min_mob, "isolated": isolated,
		"isolated_max": isolated_max, "seconds": ticks * dt}


func _summarize(stage: Dictionary, rows: Array) -> Dictionary:
	var free: int = int(stage.board.cols) * int(stage.board.rows) - stage.get("walls", []).size()
	for b in stage.blocks:
		free -= (b.cells if b.has("cells") else SandBlock.shape_cells(str(b.shape))).size()
	var rnd := rows.slice(1)
	var cleared := 0
	var d := []
	var dec := 0
	var blk := 0
	var ch := 0
	var mob := 0
	var minm := 999
	var iso := 0
	var iso_max := 0
	var secs := []
	for r in rnd:
		if r.status == "cleared":
			cleared += 1
			d.append(r.drags)
			secs.append(r.seconds)
		dec += r.decisions
		blk += r.blocked
		ch += r.choices
		mob += r.mobility
		minm = mini(minm, r.min_mobility)
		iso += r.isolated
		iso_max = maxi(iso_max, r.isolated_max)
	d.sort()
	secs.sort()
	var stuck := {}
	for r in rnd:
		if str(r.status).begins_with("stuck") or r.status == "cap":
			stuck[r.status] = int(stuck.get(r.status, 0)) + 1
	return {"board": "%dx%d" % [stage.board.cols, stage.board.rows], "res": res, "free_cells": free, "not_cleared": stuck,
		"policy": rows[0],
		"random_runs": rnd.size(), "random_cleared": cleared,
		"random_drags_min_med_max": [d[0], d[d.size() / 2], d[-1]] if not d.is_empty() else [],
		"random_seconds_med": secs[secs.size() / 2] if not secs.is_empty() else -1,
		"avg_choices_per_decision": snappedf(float(ch) / maxi(dec, 1), 0.01),
		"blocked_decision_ratio": snappedf(float(blk) / maxi(dec, 1), 0.001),
		"avg_mobility": snappedf(float(mob) / maxi(dec, 1), 0.1), "min_mobility": minm,
		"avg_isolated_blocks": snappedf(float(iso) / maxi(dec, 1), 0.01), "max_isolated_blocks": iso_max}
