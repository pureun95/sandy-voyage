extends SceneTree
## Phase 5: content expansion (data/expansion, debug builds only).
##   godot --headless --path . -s res://tests/test_expansion.gd

var failures := 0
var passes := 0
var _tmp: Array[String] = []


func check(cond: bool, msg: String) -> void:
	if cond:
		passes += 1
		print("  PASS ", msg)
	else:
		failures += 1
		printerr("  FAIL ", msg)


func _init() -> void:
	print("[expansion off (default, release)]")
	StageLoader.set_expansion(false)
	TravelCatalog.reload()
	check(StageLoader.stages().size() == 12, "12 stages without expansion (%d)" % StageLoader.stages().size())
	check(not TravelCatalog.is_built("paris") and not TravelCatalog.is_built("beijing"), "expansion destinations not built")
	var cfg := FileAccess.get_file_as_string("res://export_presets.cfg")
	check(cfg.count("data/expansion/*") >= 2 and cfg.count("assets/expansion/*") >= 2, "both export presets exclude data/expansion and assets/expansion")

	print("[expansion on]")
	StageLoader.set_expansion(true)
	TravelCatalog.reload()
	var ex: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/expansion/stages.json"))
	var ex_ids: Array = ex.stages.map(func(s): return str(s.id))
	check(StageLoader.stages().size() == 12 + ex_ids.size(), "12 + %d expansion stages" % ex_ids.size())
	check(StageLoader.get_stage("hawaii_01").get("expansion", false) == false, "released stages untouched")
	var dests := {}
	# Glass needs the Sfx autoload (not loaded in -s scripts): read the theme data directly.
	var themes: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/ui_themes.json")).destinations
	for sid in ex_ids:
		var s := StageLoader.get_stage(sid)
		var dest: String = s.destination
		dests[dest] = true
		check(s.physics == "gravity" and s.collect == "suction" and str(s.get("_status", "")).begins_with("verified"), "%s gravity + suction, verified" % sid)
		for res in [128, 64]:
			var built := StageLoader.build(s, res)
			var g: SandGame = built.game
			if g == null:
				check(false, "%s @%d builds %s" % [sid, res, built.errors])
				continue
			var counts := g.map.count_by_color()
			var cap := {}
			for b in g.board.blocks:
				cap[b.color_id] = int(cap.get(b.color_id, 0)) + b.capacity
			var ok: bool = g.map.width == res and g.total == res * res and counts.size() == 5
			for c in counts.size():
				ok = ok and counts[c] > 0 and int(cap.get(c, 0)) == counts[c]
			check(ok, "%s @%d: full canvas, 5 colors, capacity == sand" % [sid, res])
		var art := StageLoader.stage_destination(s)
		check(str(art.get("postcard_pending", "")).ends_with("%s_album_1024.png" % sid) and str(art.album_path).contains("/expansion/placeholder/"),
			"%s shows its dev placeholder until %s_album_1024.png exists" % [sid, sid])
		check(TravelCatalog.postcard_id(sid) == sid and StageLoader.reward_path(s) != str(art.puzzle_paths["128"]), "%s own postcard id, reward != puzzle" % sid)
		check(Loc.subject(str(s.puzzle_subject_ko)) != "" and themes.has(dest), "%s subject + %s theme" % [sid, dest])
	for dest in dests:
		check(TravelCatalog.is_built(dest), "%s built (playable in expansion mode)" % dest)
	Loc.set_language("en")
	var no_en := ex_ids.filter(func(sid): return Loc.stage_title(sid) == StageLoader.get_stage(sid).name_ko)
	check(no_en.is_empty(), "English titles for all expansion stages %s" % [no_en])
	Loc.set_language("ko")

	print("[saves: unique grants, no duplicates, loads without expansion]")
	if not ex_ids.is_empty():
		var path := "user://test_expansion_%d.json" % Time.get_ticks_usec()
		_tmp.append(path)
		var s1 := SaveStore.new(path)
		s1.load_data()
		var sid0: String = ex_ids[0]
		var d0: String = StageLoader.get_stage(sid0).destination
		var before := TravelCatalog.total_postcards(s1)
		s1.mark_cleared(sid0, d0)
		var at := s1.clear_time(sid0)
		s1.mark_cleared(sid0, d0)
		check(TravelCatalog.total_postcards(s1) == before + 1 and s1.clear_time(sid0) == at, "first clear grants once, replay keeps it")
		StageLoader.set_expansion(false)
		TravelCatalog.reload()
		var s2 := SaveStore.new(path)
		s2.load_data()
		check(s2.is_cleared(sid0) and TravelCatalog.total_postcards(s2) >= 0, "save with an expansion clear loads without expansion")
		check(TravelCatalog.cleared_count(s2, "hawaii") == 0, "released progress unaffected")
	for p in _tmp:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(p))
	print("PASSED %d  FAILURES %d" % [passes, failures])
	quit(1 if failures > 0 else 0)
