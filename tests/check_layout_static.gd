extends SceneTree
## Phase 2.3 layout search: the static gravity validator conditions (every block can reach the intake
## row and put an intake cell under every column, walls only) for test-only fixture candidates:
##   godot --headless --path . -s res://tests/check_layout_static.gd -- --extra=FIXTURE.json ...
## Breaking them predicted most dead ends in the Phase 2.3 search; passing them is necessary, not sufficient.
func _init() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--extra="):
			for id in load("res://tests/stage_fixture.gd").inject(a.substr(8)):
				var built := StageLoader.build(StageLoader.get_stage(id), 128)
				var g: SandGame = built.game
				var bad := []
				for b in g.board.blocks:
					if not LevelValidator._can_reach_intake_alone(g.board, b) or not LevelValidator._unreachable_intake_columns(g.board, b).is_empty():
						bad.append(b.id)
				print("STATIC %s %s" % [id, "ok" if bad.is_empty() else "bad:" + ",".join(bad)])
	quit()
