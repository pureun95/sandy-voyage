extends SceneTree
## Puzzle art / reward separation (Phase 2.2) and the full Pop Pixel conversion (Phase 2.3):
##   godot --headless --path . -s res://tests/test_puzzle_variants.gd
## Every stage has a release Pop variant (game_config puzzle_art.release) played with gravity +
## suction; the original landscape stages stay untouched for comparison; each stage owns a
## postcard (reward); stage ids, save keys, replay rule and premium policy are unchanged.
## Postcards whose file is not made yet are listed as pending (expected: the 6 in
## art_src/postcards/POSTCARD_GUIDE.md) and must not be counted as unique yet.

var failures := 0
var passes := 0
var _tmp: Array[String] = []

const PENDING_ALLOWED := ["hawaii_02", "hawaii_03", "fuji_01", "fuji_03", "london_02", "london_03"]
const ORIGINAL_GRAVITY := ["hawaii_01", "gyeongju_01", "gyeongju_02", "gyeongju_03"]


func check(cond: bool, msg: String) -> void:
	if cond:
		passes += 1
		print("  PASS ", msg)
	else:
		failures += 1
		printerr("  FAIL ", msg)


func _init() -> void:
	test_release_variants()
	test_originals_preserved()
	test_postcards()
	test_selection()
	test_reward_and_save()
	test_candidates()
	for p in _tmp:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(p))
	print("PASSED %d  FAILURES %d" % [passes, failures])
	quit(1 if failures > 0 else 0)


func fresh_save(tag := "") -> SaveStore:
	var path := "user://test_variants_%s%d.json" % [tag, Time.get_ticks_usec()]
	_tmp.append(path)
	var s := SaveStore.new(path)
	s.load_data()
	return s


func release_map() -> Dictionary:
	return StageLoader.config().get("puzzle_art", {}).get("release", {})


func test_release_variants() -> void:
	print("[release Pop variants: every stage, gravity + suction, sand = capacity, solvable]")
	var rel := release_map()
	check(rel.size() == 12, "puzzle_art.release covers 12 stages (%d)" % rel.size())
	for s in StageLoader.stages():
		var vid := str(rel.get(s.id, ""))
		check(vid in StageLoader.variant_ids(s), "%s release variant '%s' exists" % [s.id, vid])
		var st := StageLoader.with_variant(s, vid)
		var art := StageLoader.stage_destination(st)
		check(st.id == s.id and st.get("physics", "") == "gravity" and st.get("collect", "") == "suction"
			and bool(st.get("column_wake", false)), "%s plays gravity + suction (column_wake)" % s.id)
		check(str(art.puzzle_paths.get("128", "")).begins_with("res://assets/puzzles/"), "%s puzzle = Pop art" % s.id)
		check(StageLoader.reward_path(st) != str(art.puzzle_paths["128"]), "%s reward != puzzle image" % s.id)
		for res in [128, 64]:
			var built := StageLoader.build(st, res)
			var g: SandGame = built.game
			check(g != null and built.errors.is_empty(), "%s @%d builds %s" % [s.id, res, built.errors])
			if g == null:
				continue
			var counts := g.map.count_by_color()
			var cap := {}
			for b in g.board.blocks:
				cap[b.color_id] = int(cap.get(b.color_id, 0)) + b.capacity
			var ok: bool = g.map.width == res
			var total := 0
			for c in counts.size():
				ok = ok and counts[c] > 0 and int(cap.get(c, 0)) == counts[c]
				total += counts[c]
			check(ok and total == res * res and g.total == total,
				"%s @%d: own %d image, all colors present, capacity == sand per color, full canvas" % [s.id, res, res])
			var r := LevelValidator.validate(st, res, 150000)
			check(r.ok, "%s @%d validator %s drags=%s states=%s" % [s.id, res, r.status, r.get("drags"), r.get("states_max")])


func test_originals_preserved() -> void:
	print("[original landscape stages kept for comparison]")
	for s in StageLoader.stages():
		var art := StageLoader.stage_destination(s)
		check(not str(art.puzzle_paths.get("128", "")).begins_with("res://assets/puzzles/"), "%s base still the landscape puzzle" % s.id)
		var want := "gravity" if s.id in ORIGINAL_GRAVITY else "channel"
		check(str(s.get("physics", "channel")) == want, "%s base keeps its original rule (%s)" % [s.id, want])
		for res in art.puzzle_paths:
			check(ResourceLoader.exists(art.puzzle_paths[res]), "%s landscape @%s asset kept" % [s.id, res])


func test_postcards() -> void:
	print("[12 postcards: unique ids, unique images when made, pending list]")
	var ids := {}
	var images := {}
	var pending := []
	for s in StageLoader.stages():
		var pid := TravelCatalog.postcard_id(s.id)
		ids[pid] = true
		var p := TravelCatalog.postcard_path(s.destination, int(TravelCatalog.split_stage_id(s.id).n))
		check(p != "" and ResourceLoader.exists(p), "%s shows a postcard %s" % [s.id, p.get_file()])
		if TravelCatalog.postcard_pending(s.id) != "":
			pending.append(s.id)
		else:
			check(not images.has(p), "%s postcard image is its own (%s)" % [s.id, p.get_file()])
			images[p] = s.id
	check(ids.size() == 12, "12 distinct postcard ids (%d)" % ids.size())
	check(pending.all(func(x): return x in PENDING_ALLOWED), "pending postcards only the planned ones")
	print("  INFO postcards pending (file not made yet): %s" % [pending])
	print("  INFO unique postcard images now: %d / 12" % images.size())
	for d in ["hawaii", "fuji", "london", "gyeongju"]:
		check(TravelCatalog.cover_path(d) == str(StageLoader.destinations()[d].album_path), "%s cover = destination album (kept)" % d)


func test_selection() -> void:
	print("[variant selection: release vs debug]")
	var none := PackedStringArray()
	var rel := release_map()
	for sid in rel:
		check(StageLoader.effective_puzzle_variant(sid, false, none, {}) == rel[sid], "release %s -> %s" % [sid, rel[sid]])
	check(StageLoader.effective_puzzle_variant("hawaii_01", false, PackedStringArray(["--puzzle-art=landscape"]), {"hawaii_01": "pop_palm"}) == rel.hawaii_01,
		"release ignores --puzzle-art and the saved debug switch")
	check(StageLoader.effective_puzzle_variant("fuji_02", true, none, {}) == rel.fuji_02, "debug default = release")
	check(StageLoader.effective_puzzle_variant("fuji_02", true, PackedStringArray(["--puzzle-art=landscape"]), {}) == "",
		"debug --puzzle-art=landscape -> original")
	check(StageLoader.effective_puzzle_variant("hawaii_01", true, none, {"hawaii_01": "pop_surf"}) == "pop_surf", "debug switch -> Phase 2.2 surf")


func test_reward_and_save() -> void:
	print("[reward grants, save compatibility, premium]")
	var s := fresh_save()
	for sid in ["hawaii_01", "hawaii_02"]:
		s.mark_cleared(sid, "hawaii")
	var at := s.clear_time("hawaii_02")
	check(TravelCatalog.cleared_count(s, "hawaii") == 2 and TravelCatalog.total_postcards(s) == 2, "two clears = two postcards")
	var again := SaveStore.new(s.path)
	again.load_data()
	again.mark_cleared("hawaii_02", "hawaii")
	check(again.clear_time("hawaii_02") == at and TravelCatalog.total_postcards(again) == 2, "replay: no second grant, first time kept (after reload)")
	# Phase 2.1/2.2 save where hawaii_02 was cleared while it still showed the shared Hawaii postcard:
	# the record is per stage, so it simply becomes the hawaii_02 postcard (no migration needed).
	var old_path := "user://test_variants_old_%d.json" % Time.get_ticks_usec()
	_tmp.append(old_path)
	var f := FileAccess.open(old_path, FileAccess.WRITE)
	f.store_string(JSON.stringify({"version": 1, "cleared": {"hawaii_01": {"at": 5}, "hawaii_02": {"at": 6}, "london_01": {"at": 7}},
		"album": {"hawaii": {"at": 5, "first_stage": "hawaii_01"}, "london": {"at": 7, "first_stage": "london_01"}},
		"last_played": "hawaii_02", "settings": {"resolution": 128, "sound": false, "puzzle_art": {"hawaii_01": "pop_surf"}}}))
	f.close()
	var old := SaveStore.new(old_path)
	old.load_data()
	check(old.is_cleared("hawaii_02") and TravelCatalog.cleared_count(old, "hawaii") == 2 and TravelCatalog.total_postcards(old) == 3
		and old.last_played() == "hawaii_02" and old.get_setting("sound") == false, "old save loads: 3 postcards, settings kept")
	check(TravelCatalog.postcard_id("hawaii_02") == "hawaii_02" and TravelCatalog.can_play(old, "hawaii_03", {"travel_pass": false}),
		"old clear maps to its own postcard id; progress unlocks as before")
	check(not TravelCatalog.can_play(old, "gyeongju_01", {"travel_pass": false, "no_ads": false})
		and TravelCatalog.can_play(old, "gyeongju_01", {"travel_pass": true, "no_ads": false}), "premium lock unchanged")


## Phase 2.5: the redrawn release-candidate set (game_config puzzle_art.candidate). Debug-only
## selection; every candidate must be a complete, solvable gravity stage like the release set.
func test_candidates() -> void:
	print("[release candidates: 12 redrawn puzzles, debug-only selection]")
	var cand: Dictionary = StageLoader.config().get("puzzle_art", {}).get("candidate", {})
	var rel := release_map()
	check(cand.size() == 12, "puzzle_art.candidate covers 12 stages (%d)" % cand.size())
	var none := PackedStringArray()
	for sid in cand:
		var s := StageLoader.get_stage(sid)
		var vid := str(cand[sid])
		check(vid in StageLoader.variant_ids(s) and vid != str(rel.get(sid, "")), "%s candidate '%s' exists, differs from release" % [sid, vid])
		check(StageLoader.effective_puzzle_variant(sid, false, PackedStringArray(["--puzzle-art=candidate"]), {"_set": "candidate"}) == rel[sid],
			"%s release build ignores the candidate set" % sid)
		check(StageLoader.effective_puzzle_variant(sid, true, PackedStringArray(["--puzzle-art=candidate"]), {}) == vid
			and StageLoader.effective_puzzle_variant(sid, true, none, {"_set": "candidate"}) == vid, "%s debug: candidate via arg and settings" % sid)
		var st := StageLoader.with_variant(s, vid)
		check(st.get("physics", "") == "gravity" and st.get("collect", "") == "suction", "%s candidate plays gravity + suction" % sid)
		for res in [128, 64]:
			var built := StageLoader.build(st, res)
			var g: SandGame = built.game
			if g == null:
				check(false, "%s candidate @%d builds %s" % [sid, res, built.errors])
				continue
			var counts := g.map.count_by_color()
			var cap := {}
			for b in g.board.blocks:
				cap[b.color_id] = int(cap.get(b.color_id, 0)) + b.capacity
			var ok: bool = g.map.width == res and g.total == res * res
			for c in counts.size():
				ok = ok and counts[c] > 0 and int(cap.get(c, 0)) == counts[c]
			check(ok, "%s candidate @%d: full canvas, 5 colors, capacity == sand" % [sid, res])
			var r := LevelValidator.validate(st, res, 150000)
			check(r.ok, "%s candidate @%d validator %s drags=%s" % [sid, res, r.status, r.get("drags")])
	for sid in ["london_01", "gyeongju_03"]:
		var kept := StageLoader.variant_ids(StageLoader.get_stage(sid))
		check(("pop_booth" in kept) if sid == "london_01" else ("pop_crown" in kept), "%s previous subject kept as a variant" % sid)
