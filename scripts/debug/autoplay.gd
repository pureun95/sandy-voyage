extends Node
## Debug autopilot. Drives the real UI: drags and button clicks are injected as mouse
## events into the viewport (same path as a finger or mouse). Moves come from LevelSolver.
## Uses an isolated save file (user://autoplay_save.json); the player's save is untouched.
##
##   godot --path . -- --autoplay=hawaii_01 [--res=128] [--shots=DIR]   one stage
##   godot --path . -- --autoplay=all [--res=128] [--shots=DIR]         every stage in order: home ->
##        "여행 시작하기", "다음 스테이지" inside a destination, the destination sheet's "출발!" for
##        the next destination; then home / world map / album
##   godot --path . -- --autoplay=verify-save                           new process: check saved progress
##   godot --path . -- --autoplay=ui-shots --shots=DIR                  screenshots of every travel screen
##   godot --path . -- --autoplay=lang-shots --shots=DIR [--langs=ja,th]  Phase 6: key screens in every
##        language (seeded save) + OVERFLOW lines for one-line labels/buttons wider than their box
##        (fresh save, then a seeded mid-journey save; isolated save file)
##   ... --extra-stages=res://tests/fixtures/gyeongju_test_stages.json   test-only stages, injected in
##        memory (data/*.json untouched; save is the isolated autoplay file as always)
##   ... --probe --shots=DIR   sand render probe (single stage): every frame checks the uploaded sand
##        texture against SandMap.cells; every `probe_every` frames hides the grain fx for one frame
##        and compares the rendered screen (cell centres) with the cells; saves the landscape+board
##        area every `frame_every` frames to DIR/frames/ (for a GIF/video). Report: DIR/probe.json
##   godot --path . -- --autoplay=compare --stages=hawaii_02,fuji_02 --variants=classic,A,B,C,D --shots=DIR
##        design comparison: each stage at its start layout, game tick frozen, the same fill
##        fractions on the same blocks (COMPARE_FILL by block order) for every look/variant;
##        writes cmp_<stage>_<variant>.png. Rendering only; isolated save as always.
##   Premium destinations in autoplay=all: add `--debug-travel-pass` (App, debug builds only,
##        runtime entitlement, never saved; release builds ignore it).
##   ... --fill-shots --shots=DIR   (single stage) extra screenshots when the fullest block first
##        shows >= 30% and >= 70%, and mid-completion of the first filled block (fill_*.png)
##   ... --progress-shots --shots=DIR   (single stage, Phase 2.2) screenshots when the shown overall
##        progress first reaches 30 / 50 / 80 % (p30/p50/p80.png), the Hawaii sheet before play
##        (00_sheet) and after the clear (12_sheet), and the clear reveal (10a/10b/10_clear)
##   ... --replay   (single stage) plays the stage a second time after the album shot and checks the
##        replay keeps the first grant (no second postcard, first clear time kept)
##   ... --puzzle-art=landscape|<variant id>   puzzle art variant (App, debug builds only)
##   godot --path . -- --autoplay=starts --stages=hawaii_01,fuji_01 --shots=DIR [--puzzle-art=landscape]
##        (Phase 2.3) start screen of each stage (start_<stage>.png), nothing is played

const SAVE_PATH := "user://autoplay_save.json"

var main: Node
var stage_id := ""
var shots_dir := ""
var _frames := PackedFloat32Array()   # frame delta (ms)
var _ticks := PackedFloat32Array()    # game.tick cost (ms)
var _sv := PackedFloat32Array()       # SandView._process cost (ms)
var _gpu := PackedFloat32Array()      # viewport GPU render time (ms)
var _dc := PackedFloat32Array()       # draw calls per frame
var _prim := PackedFloat32Array()     # primitives per frame
var _gs: GameScreen
var _recording := false
var _drags := 0
var _drag_mismatch := 0
var _failures := PackedStringArray()
var probe := false
var probe_every := 30
var frame_every := 4
var _probe := {}
var _orig := PackedByteArray()
var _frame_no := 0
var _taken := {}   # cell index -> frame it was collected (refill tracking)
var fill_shots := false
var _fill_marks := [0.3, 0.7]
var _complete_shot := -1   # frames left until the completion screenshot
var progress_shots := false
var replay := false
var _progress_marks := [0.3, 0.5, 0.8]
var _progress_log := []    # [{mark, seconds, drags}] when the shown progress first reached a mark
var _play_t0 := 0


func _ready() -> void:
	var res := 0
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--shots="):
			shots_dir = a.substr(8)
		elif a.begins_with("--res="):
			res = int(a.substr(6))
		elif a.begins_with("--extra-stages="):
			print("AUTOPLAY extra stages: ", load("res://tests/stage_fixture.gd").inject(a.substr(15)))
		elif a == "--probe":
			probe = true
		elif a == "--fill-shots":
			fill_shots = true
		elif a == "--progress-shots":
			progress_shots = true
		elif a == "--replay":
			replay = true
		elif a.begins_with("--sand-look="):
			# Benchmark switch: overrides game_config.json sand_look.enabled for this run only.
			StageLoader.config().get("sand_look", {})["enabled"] = a.substr(12) == "on"
		elif a.begins_with("--probe-every="):
			probe_every = int(a.substr(14))
		elif a.begins_with("--frame-every="):
			frame_every = int(a.substr(14))
		elif a.begins_with("--lang="):
			Loc.set_language(a.substr(7))  # this run only (not saved)
	RenderingServer.viewport_set_measure_render_time(get_viewport().get_viewport_rid(), true)
	if probe and shots_dir == "":
		push_error("autoplay: --probe needs --shots=DIR (frames, diffs and probe.json go there)")
		probe = false
	if stage_id != "back-test":
		main.nav_guard_ms = 0  # the double-tap guard is tested by back-test; scripted clicks are faster than a finger
	if stage_id == "verify-save":
		_verify_save.call_deferred()
		return
	if FileAccess.file_exists(SAVE_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE_PATH))
	App.save = SaveStore.new(SAVE_PATH)
	App.save.load_data()
	if res > 0:
		App.save.data.settings.resolution = res
	if shots_dir != "":
		DirAccess.make_dir_recursive_absolute(shots_dir)
	if stage_id == "all":
		_run_all.call_deferred()
	elif stage_id == "ui-shots":
		_run_ui_shots.call_deferred()
	elif stage_id == "lang-shots":
		_run_lang_shots.call_deferred()
	elif stage_id == "compare":
		_run_compare.call_deferred()
	elif stage_id == "starts":
		_run_starts.call_deferred()
	elif stage_id == "back-test":
		_run_back_test.call_deferred()
	else:
		_run_one.call_deferred()


func _process(delta: float) -> void:
	if _recording and is_instance_valid(_gs):
		_frames.append(delta * 1000.0)
		_ticks.append(_gs.last_tick_usec / 1000.0)
		if is_instance_valid(_gs.sand_view):
			_sv.append(_gs.sand_view.last_update_usec / 1000.0)
		_gpu.append(RenderingServer.viewport_get_measured_render_time_gpu(get_viewport().get_viewport_rid()))
		_dc.append(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
		_prim.append(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME))
	if fill_shots and _recording and is_instance_valid(_gs):
		_fill_shot_check()
	if _recording and is_instance_valid(_gs) and not _progress_marks.is_empty() 			and _gs.shown_progress() >= float(_progress_marks[0]):
		var m: float = _progress_marks.pop_front()
		_progress_log.append({"mark": m, "seconds": snappedf((Time.get_ticks_msec() - _play_t0) / 1000.0, 0.1), "drags": _drags})
		if progress_shots:
			_shot("p%02d" % roundi(m * 100))


func _fill_shot_check() -> void:
	if not _gs.game.block_filled.is_connected(_on_fill_shot_block):
		_gs.game.block_filled.connect(_on_fill_shot_block)
	if not _fill_marks.is_empty():
		var best := 0.0
		for b in _gs.game.board.blocks:
			if not b.removed:
				best = maxf(best, _gs.board_view.shown_progress(b))
		if best >= _fill_marks[0]:
			_shot("fill_%02d" % int(_fill_marks.pop_front() * 100))
	if _complete_shot > 0:
		_complete_shot -= 1
		if _complete_shot == 0:
			_shot("fill_complete")


func _on_fill_shot_block(_b: SandBlock) -> void:
	if _complete_shot < 0:
		_complete_shot = 12  # ~0.2 s into the completion flash (after the last grains land)


func _frames_wait(n: int) -> void:
	for i in n:
		await get_tree().process_frame


func _shot(shot_name: String) -> void:
	if shots_dir == "":
		return
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	img.save_png(shots_dir.path_join(shot_name + ".png"))


func _fail(msg: String) -> void:
	_failures.append(msg)
	printerr("AUTOPLAY FAIL: ", msg)


# ---------------------------------------------------------------- single stage

func _run_one() -> void:
	main.show_home()
	await _frames_wait(20)
	await _shot("00_home")
	var dest := str(TravelCatalog.split_stage_id(stage_id).get("destination", ""))
	if progress_shots and dest != "":
		main.show_destination(dest)
		await _frames_wait(40)
		await _shot("00_sheet")
	_gs = main.show_game(stage_id)
	await _frames_wait(30)
	await _shot("01_start")
	if probe:
		_probe_begin()
		await _probe_screen("start")
	var t0 := Time.get_ticks_msec()
	_play_t0 = t0
	await _play_current(true)
	var play_s := (Time.get_ticks_msec() - t0) / 1000.0
	var reward := ""
	var puzzle := ""
	if progress_shots:
		var w := 0
		while not is_instance_valid(_gs._overlay) and w < 400:
			await get_tree().process_frame
			w += 1
		await _frames_wait(50)
		await _shot("10a_reveal_puzzle")
		await _frames_wait(37)
		await _shot("10b_reveal_flip")
		await _frames_wait(110)
	else:
		await _frames_wait(90)
	await _shot("10_clear")
	reward = _gs.reward_path()
	puzzle = _gs.puzzle_path()
	print("AUTOPLAY RESULT stage=%s variant=%s res=%d cleared=%s drags=%d drag_mismatch=%d play_time=%.1fs remaining=%d saved_album=%s postcards=%d" % [
		stage_id, App.puzzle_variant(stage_id), _gs.game.map.width, _gs.game.cleared, _drags, _drag_mismatch, play_s,
		_gs.game.remaining, App.save.is_unlocked(_gs.game.destination.id), TravelCatalog.total_postcards(App.save)])
	print("AUTOPLAY REWARD puzzle=%s reward=%s postcard_path=%s distinct=%s" % [puzzle, reward,
		TravelCatalog.postcard_path(dest, int(TravelCatalog.split_stage_id(stage_id).get("n", 0))), puzzle != reward])
	print("AUTOPLAY PROGRESS ", JSON.stringify(_progress_log))
	if reward == "" or reward == puzzle and App.puzzle_variant(stage_id) != "":
		_fail("reward image missing or equal to the puzzle image")
	_report()
	if probe:
		_probe_report()
	var ok := _gs.game.cleared and _failures.is_empty()
	main.show_album()
	await _frames_wait(30)
	await _shot("11_album")
	if progress_shots and dest != "":
		main.show_destination(dest)
		await _frames_wait(40)
		await _shot("12_sheet")
	if replay:
		var at := App.save.clear_time(stage_id)
		var cards := TravelCatalog.total_postcards(App.save)
		_gs = main.show_game(stage_id)
		await _frames_wait(30)
		_progress_marks = []
		await _play_current(false)
		var w2 := 0
		while not is_instance_valid(_gs._overlay) and w2 < 400:
			await get_tree().process_frame
			w2 += 1
		await _frames_wait(200)
		await _shot("20_replay_clear")
		var same := App.save.clear_time(stage_id) == at and TravelCatalog.total_postcards(App.save) == cards
		print("AUTOPLAY REPLAY cleared=%s postcards=%d->%d clear_time_kept=%s" % [_gs.game.cleared, cards,
			TravelCatalog.total_postcards(App.save), App.save.clear_time(stage_id) == at])
		if not same or not _gs.game.cleared:
			_fail("replay changed the grant or did not clear")
		ok = ok and same and _gs.game.cleared
	get_tree().quit(0 if ok else 1)


# ---------------------------------------------------------------- design comparison

const COMPARE_FILL := [0.0, 0.3, 0.7, 0.45, 0.0, 0.85, 0.15, 0.55]


func _run_compare() -> void:
	var stages := ["hawaii_02"]
	var variants := ["classic", "A", "B", "C", "D"]
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--stages="):
			stages = Array(a.substr(9).split(","))
		elif a.begins_with("--variants="):
			variants = Array(a.substr(11).split(","))
	for sid in stages:
		for v in variants:
			if v == "classic":
				Glass.override_look("classic")
			else:
				Glass.override_look("crystal_glass", v)
			_gs = main.show_game(sid)
			await _frames_wait(5)
			_gs.set_process(false)  # freeze the game: no tick, no clear
			var blocks: Array = _gs.game.board.blocks.duplicate()
			blocks.sort_custom(func(x, y): return x.id < y.id)
			for i in blocks.size():
				var b: SandBlock = blocks[i]
				b.collected = roundi(b.capacity * float(COMPARE_FILL[i % COMPARE_FILL.size()]))
			_gs._glass_progress_set(0.42)
			await _frames_wait(40)
			await _shot("cmp_%s_%s" % [sid, v])
	print("COMPARE: stages=%s variants=%s" % [stages, variants])
	get_tree().quit(0)


func _run_starts() -> void:
	var stages: Array = StageLoader.stages().map(func(s): return s.id)
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--stages="):
			stages = Array(a.substr(9).split(","))
	for sid in stages:
		_gs = main.show_game(sid)
		await _frames_wait(30)
		await _shot("start_%s" % sid)
		print("START %s variant=%s puzzle=%s" % [sid, App.puzzle_variant(sid), _gs.puzzle_path()])
	get_tree().quit(0)


# ---------------------------------------------------------------- all stages via UI

func _run_all() -> void:
	var stages := StageLoader.stages()
	main.show_home()
	await _frames_wait(20)
	await _shot("00_home")
	if not await _click_button(main, Loc.t("home.start")):
		_fail("home start button not found")
	for i in stages.size():
		await _frames_wait(20)
		_gs = main._screen as GameScreen
		if _gs == null or _gs.stage_id != stages[i].id:
			_fail("expected game screen for %s, got %s" % [stages[i].id, _gs.stage_id if _gs else "none"])
			break
		var drags_before := _drags
		var t0 := Time.get_ticks_msec()
		await _play_current(false)
		var play_s := (Time.get_ticks_msec() - t0) / 1000.0
		# Wait for the clear overlay.
		var w := 0
		while not is_instance_valid(_gs._overlay) and w < 300:
			await get_tree().process_frame
			w += 1
		await _frames_wait(10)
		await _shot("%02d_%s_clear" % [i + 1, stages[i].id])
		print("STAGE %d %s cleared=%s drags=%d play=%.1fs saved=%s album[%s]=%s last_played=%s" % [i + 1, stages[i].id,
			_gs.game.cleared, _drags - drags_before, play_s, App.save.is_cleared(stages[i].id),
			stages[i].destination, App.save.is_unlocked(stages[i].destination), App.save.last_played()])
		if not _gs.game.cleared or not App.save.is_cleared(stages[i].id):
			_fail("stage %s not cleared/saved" % stages[i].id)
			break
		if i + 1 >= stages.size():
			break
		if stages[i + 1].destination == stages[i].destination:
			if not await _click_button(_gs, Loc.t("game.next")):
				_fail("'다음 스테이지' not found after %s" % stages[i].id)
				break
			continue
		# Last stage of a destination: no cross-destination "next"; go back to the sheet,
		# then open the next destination and start it from its sheet.
		if _find_button(_gs, Loc.t("game.next")) != null:
			_fail("'다음 스테이지' offered across destinations after %s" % stages[i].id)
		if not await _click_button(_gs, Loc.t("game.back_to_dest")):
			_fail("'여행지로 돌아가기' not found after %s" % stages[i].id)
			break
		await _frames_wait(20)
		await _shot("%02d_%s_sheet" % [i + 1, stages[i].destination])
		main.show_destination(str(stages[i + 1].destination))
		await _frames_wait(20)
		if not await _click_button(main, Loc.t("sheet.go")):
			_fail("'출발!' not found on %s sheet" % stages[i + 1].destination)
			break
	await _frames_wait(20)
	main.show_home()
	await _frames_wait(30)
	await _shot("20_home_after")
	var stamps := TravelCatalog.total_stamps(App.save)
	var cards := TravelCatalog.total_postcards(App.save)
	print("TRAVEL: stamps=%d postcards=%d continue=%s" % [stamps, cards, TravelCatalog.continue_stage(App.save, App.entitlements)])
	var built_dests := {}
	for st in stages:
		built_dests[st.destination] = true
	if stamps != built_dests.size() or cards != stages.size():
		_fail("expected %d stamps / %d postcards, got %d / %d" % [built_dests.size(), stages.size(), stamps, cards])
	if not await _click_button(main, Loc.t("home.map")):
		_fail("world map button not found")
	await _frames_wait(30)
	await _shot("21_world_map")
	main.show_home()
	await _frames_wait(20)
	if not await _click_button(main, Loc.t("home.album", 0).trim_suffix("0").strip_edges()):
		_fail("album button not found")
	await _frames_wait(40)
	await _shot("22_album")
	var fresh := SaveStore.new(SAVE_PATH)
	fresh.load_data()
	var unlocked := []
	for d in StageLoader.destination_order():
		if fresh.is_unlocked(d):
			unlocked.append(d)
	print("SAVE ON DISK: cleared=%d unlocked=%s last_played=%s" % [fresh.data.cleared.size(), unlocked, fresh.last_played()])
	print("AUTOPLAY ALL: stages=%d drags=%d drag_mismatch=%d failures=%d" % [stages.size(), _drags, _drag_mismatch, _failures.size()])
	_report()
	get_tree().quit(0 if _failures.is_empty() else 1)


## Screenshots of the travel screens: fresh save first, then a seeded mid-journey save
## (Hawaii 3/3, Fuji 3/3, London 1/3, last played london_01). Writes only SAVE_PATH.
func _run_ui_shots() -> void:
	main.show_home()
	await _frames_wait(30)
	await _shot("01_home_fresh")
	var s := App.save
	var t := int(Time.get_unix_time_from_system()) - 86400 * 3
	for sid in ["hawaii_01", "hawaii_02", "hawaii_03", "fuji_01", "fuji_02", "fuji_03", "london_01"]:
		t += 3600
		s.data.cleared[sid] = {"at": t}
		var dest: String = TravelCatalog.split_stage_id(sid).destination
		if not s.data.album.has(dest):
			s.data.album[dest] = {"at": t, "first_stage": sid}
	s.data.last_played = "london_01"
	s.save_data()
	var steps := [
		["02_home", func(): main.show_home()],
		["03_world_map", func(): main.show_world_map()],
		["04_continent_europe", func(): main.show_continent("europe")],
		["05_sheet_london", func(): main.show_destination("london")],
		["06_sheet_paris_unbuilt_free", func(): main.show_destination("paris")],
		["07_sheet_edinburgh_premium", func(): main.show_destination("edinburgh")],
		["09_continent_asia", func(): main.show_continent("asia")],
		["10_sheet_fuji_visited", func(): main.show_destination("fuji")],
		["11_continent_north_america", func(): main.show_continent("north_america")],
		["12_continent_south_america", func(): main.show_continent("south_america")],
		["13_continent_africa", func(): main.show_continent("africa")],
		["14_continent_oceania", func(): main.show_continent("oceania")],
		["15_album_europe", func(): main.show_album("europe")],
		["17_album_asia", func(): main.show_album("asia")],
		["18_sheet_gyeongju", func(): main.show_destination("gyeongju")],
	]
	for st in steps:
		st[1].call()
		await _frames_wait(45)
		await _shot(st[0])
		if st[0] == "07_sheet_edinburgh_premium" and not App.entitlements.travel_pass:
			if not await _click_button(main, Loc.t("sheet.pass_info")):
				_fail("pass info button not found")
			await _frames_wait(10)
			await _shot("08_pass_info")
		if st[0] == "15_album_europe":
			var a := main._screen as AlbumScreen
			a._full(TravelCatalog.destination("london"), 1)
			await _frames_wait(20)
			await _shot("16_album_full_view")
		if st[0] == "05_sheet_london":
			_gs = main.show_game("london_02")
			await _frames_wait(30)
			await _shot("05b_game_london_02")
	# Phase 3 inventory: popups, the puzzle screen per destination theme, clear (first / replay).
	main.show_home()
	await _frames_wait(20)
	main._screen.add_child(SettingsPanel.create())
	await _frames_wait(20)
	await _shot("19_home_settings")
	for sid in ["hawaii_01", "fuji_02", "gyeongju_01"]:
		_gs = main.show_game(sid)
		await _frames_wait(30)
		await _shot("20_game_" + sid)
	_gs._toggle_settings()
	await _frames_wait(20)
	await _shot("21_game_settings")
	_gs._toggle_settings()
	_gs._first_clear = true
	_gs._show_clear()
	await _frames_wait(40)
	await _shot("22_clear_first_puzzle")
	await _frames_wait(170)
	await _shot("23_clear_first_postcard")
	_gs = main.show_game("hawaii_02")
	await _frames_wait(20)
	_gs._first_clear = false
	_gs._show_clear()
	await _frames_wait(210)
	await _shot("24_clear_replay")
	# Phase 4: help, store restore message (with --debug-store), expansion screens (with --expansion)
	main.show_home()
	await _frames_wait(20)
	HelpPanel.open(main._screen)
	await _frames_wait(20)
	await _shot("25_help")
	main.show_home()
	await _frames_wait(20)
	var sp := SettingsPanel.create()
	main._screen.add_child(sp)
	await _frames_wait(20)
	if App.store.available():
		var rb := sp.find_child("RestoreButton", true, false) as Button
		if rb != null:
			rb.pressed.emit()
	await _frames_wait(12)
	await _shot("26_settings_restore")
	if StageLoader.expansion():
		for spec in [["27_x_map", func(): main.show_world_map()], ["28_x_continent_europe", func(): main.show_continent("europe")],
				["29_x_sheet_paris", func(): main.show_destination("paris")], ["30_x_sheet_beijing", func(): main.show_destination("beijing")],
				["31_x_continent_africa", func(): main.show_continent("africa")]]:
			spec[1].call()
			await _frames_wait(40)
			await _shot(spec[0])
	print("UI SHOTS: thumbs cached=%d failures=%d static_mb=%.1f video_mb=%.1f texture_mb=%.1f fps=%d" % [App.thumbs.cached_count(), _failures.size(),
		Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0, Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576.0,
		Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED) / 1048576.0, int(Performance.get_monitor(Performance.TIME_FPS))])
	get_tree().quit(0 if _failures.is_empty() else 1)


## Phase 6: the main screens in each language, for glyph / truncation review. Seeds a mid-journey
## save with one unopened postcard. Prints "OVERFLOW <lang> <shot> clipped|spills <node> ..." for every
## visible one-line Label / Button whose text is wider than its box (cut off, or drawn past it), and "LANG SHOTS: ..." at the end.
func _run_lang_shots() -> void:
	var langs: Array = Loc.LANGUAGES.duplicate()
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--langs="):
			langs = Array(a.substr(8).split(","))
	var s := App.save
	var t := int(Time.get_unix_time_from_system()) - 86400 * 3
	for sid in ["hawaii_01", "hawaii_02", "hawaii_03", "fuji_01", "london_01"]:
		t += 3600
		s.data.cleared[sid] = {"at": t}
		s.data.seen[sid] = true
		var dest: String = TravelCatalog.split_stage_id(sid).destination
		if not s.data.album.has(dest):
			s.data.album[dest] = {"at": t, "first_stage": sid}
	s.data.seen.erase("london_01")
	s.data.last_played = "london_01"
	s.save_data()
	var overflow := 0
	for lang in langs:
		Loc.set_language(lang)
		var steps := [
			["a_home", func(): main.show_home()],
			["b_map", func(): main.show_world_map()],
			["c_continent", func(): main.show_continent("europe")],
			["d_sheet", func(): main.show_destination("london")],
			["e_album", func(): main.show_album("europe")],
			["f_game", func(): _gs = main.show_game("london_02")],
		]
		for st in steps:
			st[1].call()
			await _frames_wait(40)
			if st[0] == "a_home":
				main._screen.add_child(SettingsPanel.create())
				await _frames_wait(20)
			if st[0] == "f_game":
				_gs._toggle_settings()
				await _frames_wait(20)
			overflow += _report_overflow(lang, st[0])
			await _shot("%s_%s" % [lang, st[0]])
			if st[0] == "f_game":
				_gs._toggle_settings()
		main.show_home()
		await _frames_wait(10)
		_gs = main.show_game("hawaii_02")
		await _frames_wait(20)
		_gs._first_clear = true
		_gs._show_clear()
		await _frames_wait(200)
		overflow += _report_overflow(lang, "g_clear")
		await _shot("%s_g_clear" % lang)
	Loc.set_language("ko")
	main.show_home()
	await _frames_wait(20)
	SettingsPanel.language_picker(main._screen, func(_l): pass)
	await _frames_wait(20)
	await _shot("zz_language_picker")
	print("LANG SHOTS: langs=%d overflow=%d failures=%d" % [langs.size(), overflow, _failures.size()])
	get_tree().quit(0 if _failures.is_empty() else 1)


func _report_overflow(lang: String, shot: String) -> int:
	var n := 0
	var stack: Array[Node] = [get_tree().root]
	while not stack.is_empty():
		var nd: Node = stack.pop_back()
		stack.append_array(nd.get_children())
		if not (nd is Label or nd is Button) or not (nd as Control).is_visible_in_tree():
			continue
		var c := nd as Control
		var text := str(c.get("text"))
		if text == "" or text.contains("
"):
			continue
		if nd is Label and (nd as Label).autowrap_mode != TextServer.AUTOWRAP_OFF:
			continue
		if nd is Button and (nd as Button).autowrap_mode != TextServer.AUTOWRAP_OFF:
			continue
		var clipped: bool = c.get("clip_text") == true
		var font := c.get_theme_font("font")
		var fs := c.get_theme_font_size("font_size")
		var w := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		if nd is Button:
			var sb := c.get_theme_stylebox("normal")
			w += sb.get_margin(SIDE_LEFT) + sb.get_margin(SIDE_RIGHT) if sb != null else 0.0
			if (nd as Button).icon != null:
				w += (nd as Button).icon.get_width()
		if w > c.size.x + 2.0:
			n += 1
			print("OVERFLOW %s %s %s %s w=%d box=%d \"%s\"" % [lang, shot, "clipped" if clipped else "spills", c.get_path(), int(w), int(c.size.x), text])
	return n


## Phase 4: Android back / confirmation rules in the real UI (main.handle_back = what the back key
## does). Prints BACK lines and AUTOPLAY BACK RESULT; exit code 1 on any failure.
func _expect(what: String, got: Variant, want: Variant) -> void:
	var ok: bool = got == want
	print("BACK %s %s: got=%s want=%s" % ["PASS" if ok else "FAIL", what, got, want])
	if not ok:
		_fail("back-test: %s" % what)


func _back() -> String:
	await _frames_wait(25)  # past the navigation guard (350 ms)
	var r: String = main.handle_back()
	await _frames_wait(20)
	return r


func _popup_name() -> String:
	var p := UiKit.top_popup(get_tree())
	return str(p.name) if p != null else ""


func _run_back_test() -> void:
	main.show_home()
	await _frames_wait(30)
	_expect("home: no screen back handler (platform quit)", main._screen.has_method("go_back"), false)
	main._screen.add_child(SettingsPanel.create())
	await _frames_wait(10)
	_expect("settings open is top popup", _popup_name(), "SettingsPanel")
	_expect("back closes settings", await _back(), "popup")
	_expect("settings gone", _popup_name(), "")
	await _shot("b01_home")
	main.show_world_map()
	_expect("map: back -> home", await _back(), "screen")
	_expect("map: now home", main._screen is HomeScreen, true)
	main.show_destination("london")
	await _frames_wait(30)
	_expect("sheet over continent is top popup", main._screen is ContinentScreen and _popup_name() != "", true)
	await _shot("b02_sheet")
	_expect("back closes the sheet first", await _back(), "popup")
	_expect("still on the continent", main._screen is ContinentScreen, true)
	_expect("continent: back -> world map", await _back(), "screen")
	_expect("now world map", main._screen is WorldMapScreen, true)
	main.show_album("europe")
	await _frames_wait(20)
	(main._screen as AlbumScreen)._full(TravelCatalog.destination("london"), 1)
	await _frames_wait(10)
	_expect("postcard view is top popup", _popup_name(), "PostcardView")
	_expect("back closes postcard view", await _back(), "popup")
	_expect("album: back -> home", await _back(), "screen")
	_expect("now home", main._screen is HomeScreen, true)
	# game: untouched puzzle leaves at once
	_gs = main.show_game("hawaii_02")
	await _frames_wait(30)
	_expect("untouched game: back leaves", await _back(), "screen")
	_expect("now destination sheet", main._screen is ContinentScreen, true)
	# game: in progress -> confirmation, back closes it, buttons confirm
	_gs = main.show_game("hawaii_02")
	await _frames_wait(30)
	var r := LevelSolver.find_next_tiered(_gs.game.board, _gs.game.collector)
	await _drag(r.moves[0])
	await _frames_wait(10)
	_expect("moved block -> in progress", _gs.in_progress(), true)
	_expect("in progress: back asks", await _back(), "confirm")
	_expect("confirm dialog open", _popup_name(), "ConfirmDialog")
	await _shot("b03_leave_confirm")
	_expect("back closes the confirmation", await _back(), "popup")
	_expect("still playing", main._screen == _gs and _gs.in_progress(), true)
	var restart := _find_button(_gs, Loc.t("game.btn_restart"))
	restart.pressed.emit()
	await _frames_wait(15)
	_expect("restart in progress asks", _popup_name(), "ConfirmDialog")
	await _shot("b04_restart_confirm")
	var cancel := get_tree().root.find_child("ConfirmCancel", true, false) as Button
	cancel.pressed.emit()
	await _frames_wait(10)
	_expect("cancel keeps the puzzle", _gs.in_progress(), true)
	restart.pressed.emit()
	await _frames_wait(10)
	(get_tree().root.find_child("ConfirmOk", true, false) as Button).pressed.emit()
	await _frames_wait(20)
	_expect("restart ok -> fresh puzzle", _gs.in_progress(), false)
	# double back inside the guard window
	await _frames_wait(25)
	main.show_world_map()
	var first: String = main.handle_back()
	var _second: String = main.handle_back()
	_expect("back right after a screen change is ignored", first, "busy")
	await _frames_wait(25)
	var a1: String = main.handle_back()
	var a2: String = main.handle_back()
	_expect("double back: first goes back", a1, "screen")
	_expect("double back: second ignored", a2, "busy")
	print("AUTOPLAY BACK RESULT failures=%d" % _failures.size())
	get_tree().quit(0 if _failures.is_empty() else 1)


func _verify_save() -> void:
	var s := SaveStore.new(SAVE_PATH)
	s.load_data()
	App.save = s
	main.show_album()
	await _frames_wait(20)
	var unlocked := []
	for d in StageLoader.destination_order():
		if s.is_unlocked(d):
			unlocked.append(d)
	print("VERIFY SAVE (new process): cleared=%s unlocked=%s resolution=%s" % [
		s.data.cleared.keys(), unlocked, s.get_setting("resolution")])
	await _shot("30_album_after_restart")
	get_tree().quit()


# ---------------------------------------------------------------- helpers

func _play_current(take_shots: bool) -> void:
	_recording = true
	var shot_n := 2
	var next_shot_t := 0.0
	var t0 := Time.get_ticks_msec()
	var guard := 0
	while not _gs.game.cleared and guard < 5000:
		guard += 1
		var r := LevelSolver.find_next_tiered(_gs.game.board, _gs.game.collector) if _gs.game.is_gravity() 			else LevelSolver.find_next(_gs.game.board, _gs.game.collector)
		if r.status != "found":
			_fail("%s: no further collectible layout (%s); remaining=%d" % [_gs.stage_id, r.status, _gs.game.remaining])
			break
		for m in r.moves:
			await _drag(m)
		var idle := 0
		while idle < 25 and not _gs.game.cleared:
			await get_tree().process_frame
			if probe:
				await _probe_frame()
			var busy := _gs.fx.count() > 0 or not _gs.game.is_idle()
			idle = 0 if busy else idle + 1
			var t := (Time.get_ticks_msec() - t0) / 1000.0
			if take_shots and busy and t >= next_shot_t and shot_n < 9:
				await _shot("%02d_play" % shot_n)
				shot_n += 1
				next_shot_t = t + 3.0
	_recording = false


func _drag(m: Dictionary) -> void:
	var bv := _gs.board_view
	var w := 0
	while not bv._settle.is_empty() and w < 120:
		await get_tree().process_frame
		w += 1
	var b := _gs.game.board.get_block(m.id)
	var expected: Vector2i = b.pos + m.dir * int(m.steps)
	var start := bv.global_position + (Vector2(b.pos + b.cells[0]) + Vector2(0.5, 0.5)) * bv.cell
	var delta: Vector2 = Vector2(m.dir * int(m.steps)) * bv.cell
	_mouse_button(start, true)
	await get_tree().process_frame
	var n: int = 6 + int(m.steps) * 3
	for i in range(1, n + 1):
		_mouse_motion(start + delta * (float(i) / n))
		await get_tree().process_frame
		if probe:
			await _probe_frame()
	_mouse_button(start + delta, false)
	await get_tree().process_frame
	_drags += 1
	if b.pos != expected:
		_drag_mismatch += 1
		_fail("%s: drag of %s ended at %s, expected %s" % [_gs.stage_id, m.id, b.pos, expected])


func _find_button(root: Node, prefix: String) -> Button:
	for c in root.get_children():
		if c is Button and c.is_visible_in_tree() and (c as Button).text.begins_with(prefix):
			return c
		var f := _find_button(c, prefix)
		if f:
			return f
	return null


func _count_buttons_with(root: Node, needle: String) -> int:
	var n := 0
	for c in root.get_children():
		if c is Button and (c as Button).text.contains(needle):
			n += 1
		n += _count_buttons_with(c, needle)
	return n


func _click_button(root: Node, prefix: String) -> bool:
	var b := _find_button(root, prefix)
	if b == null:
		return false
	var p := b.get_global_rect().get_center()
	_mouse_motion(p, false)
	await get_tree().process_frame
	_mouse_button(p, true)
	await get_tree().process_frame
	_mouse_button(p, false)
	await get_tree().process_frame
	return true


func _mouse_button(p: Vector2, pressed: bool) -> void:
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = pressed
	e.position = p
	e.global_position = p
	if pressed:
		e.button_mask = MOUSE_BUTTON_MASK_LEFT
	get_viewport().push_input(e, true)


func _mouse_motion(p: Vector2, held := true) -> void:
	var e := InputEventMouseMotion.new()
	e.position = p
	e.global_position = p
	if held:
		e.button_mask = MOUSE_BUTTON_MASK_LEFT
	get_viewport().push_input(e, true)


static func _stats(a: PackedFloat32Array) -> Dictionary:
	if a.is_empty():
		return {}
	var s := Array(a)
	s.sort()
	var sum := 0.0
	for x in s:
		sum += x
	@warning_ignore("integer_division")
	return {"avg": sum / s.size(), "p50": s[s.size() / 2], "p99": s[int(s.size() * 0.99)], "max": s[-1], "n": s.size()}


func _report() -> void:
	var over := 0
	for f in _frames:
		if f > 17.5:
			over += 1
	var rep := {"stage": stage_id, "frame_ms": _stats(_frames), "tick_ms": _stats(_ticks),
		"sand_view_ms": _stats(_sv), "gpu_ms": _stats(_gpu),
		"draw_calls": _stats(_dc), "primitives": _stats(_prim),
		"ui_look": Glass.look(), "glass_variant": Glass.variant(), "glass_hq": Glass.high_quality(),
		"sand_look": bool(StageLoader.config().get("sand_look", {}).get("enabled", false)),
		"frames_over_17_5ms": over, "puzzle_variant": App.puzzle_variant(stage_id), "progress": _progress_log, "drags": _drags, "drag_mismatch": _drag_mismatch, "failures": _failures}
	print("AUTOPLAY STATS ", JSON.stringify(rep))
	if shots_dir != "":
		var f := FileAccess.open(shots_dir.path_join("stats.json"), FileAccess.WRITE)
		f.store_string(JSON.stringify(rep, "\t"))


# ---------------------------------------------------------------- sand render probe

func _probe_begin() -> void:
	var g := _gs.game
	_orig = g.map.cells.duplicate()
	if shots_dir != "":
		DirAccess.make_dir_recursive_absolute(shots_dir.path_join("probe"))
		FileAccess.open(shots_dir.path_join("probe/cells_00000.bin"), FileAccess.WRITE).store_buffer(_orig)
	_frame_no = 0
	_probe = {"stage": stage_id, "res": g.map.width, "frames": 0, "tex_checks": 0, "tex_mismatch_frames": 0,
		"tex_mismatch_cells_max": 0, "screen_checks": 0, "screen_mismatch_max": 0, "screen_mismatch_total": 0,
		"screen_ghost_total": 0, "screen_hole_total": 0, "float_idle_frames": 0, "float_idle_max": 0,
		"timeline": [], "taken": 0, "taken_buried": 0, "refill_within_5f": 0, "refill_within_30f": 0,
		"still_empty_after_30f": 0}
	g.grains_collected.connect(_on_probe_grains)
	DirAccess.make_dir_recursive_absolute(shots_dir.path_join("frames"))
	DirAccess.make_dir_recursive_absolute(shots_dir.path_join("probe"))


## Called right after process_frame: last frame's tick + texture upload are both done, so the
## uploaded texture must equal map.cells exactly.
func _probe_frame() -> void:
	var g := _gs.game
	_frame_no += 1
	_probe.frames += 1
	var tex_cells := _gs.sand_view.texture.get_image().get_data()
	_probe.tex_checks += 1
	if tex_cells != g.map.cells:
		var diff := 0
		for i in tex_cells.size():
			if tex_cells[i] != g.map.cells[i]:
				diff += 1
		_probe.tex_mismatch_frames += 1
		_probe.tex_mismatch_cells_max = maxi(_probe.tex_mismatch_cells_max, diff)
	# Grains resting on an empty cell while the simulation is asleep would be stuck in the air.
	if g.sim != null and not g.sim.is_active():
		var fl := _floating(g)
		if fl > 0:
			_probe.float_idle_frames += 1
			_probe.float_idle_max = maxi(_probe.float_idle_max, fl)
	_track_refill(g)
	if _frame_no % 10 == 0:
		_probe.timeline.append(_timeline_row(g))
	if _frame_no % 60 == 0 and shots_dir != "":
		var f := FileAccess.open(shots_dir.path_join("probe/cells_%05d.bin" % _frame_no), FileAccess.WRITE)
		f.store_buffer(g.map.cells)
	if _frame_no % probe_every == 0:
		await _probe_screen("f%05d" % _frame_no)
	elif shots_dir != "" and _frame_no % frame_every == 0:
		await RenderingServer.frame_post_draw
		_save_frame()


## Grains the simulation rule would still move (empty below, or an empty diagonal-below cell
## that the stage's slide rule allows) - should be 0 whenever the simulation is asleep.
func _floating(g: SandGame) -> int:
	var w := g.map.width
	var c := g.map.cells
	var gap := g.sim.diagonal_needs_side_gap
	var n := 0
	for i in range(0, c.size() - w):
		if c[i] == SandMap.EMPTY:
			continue
		var b := i + w
		if c[b] == SandMap.EMPTY:
			n += 1
			continue
		var x := i % w
		if x > 0 and c[b - 1] == SandMap.EMPTY and (not gap or c[i - 1] == SandMap.EMPTY):
			n += 1
		elif x < w - 1 and c[b + 1] == SandMap.EMPTY and (not gap or c[i + 1] == SandMap.EMPTY):
			n += 1
	return n


## A collected grain was "buried" when the cell above it still held sand at that moment: the
## column above then drops into the hole, so the spot looks full again while the grain flies off.
func _on_probe_grains(_b: SandBlock, indices: PackedInt32Array) -> void:
	var g := _gs.game
	var w := g.map.width
	for i in indices:
		_probe.taken += 1
		if i >= w and g.map.cells[i - w] != SandMap.EMPTY:
			_probe.taken_buried += 1
		_taken[i] = _frame_no


func _track_refill(g: SandGame) -> void:
	var done := []
	for i in _taken:
		var age: int = _frame_no - int(_taken[i])
		if g.map.cells[i] != SandMap.EMPTY:
			if age <= 5:
				_probe.refill_within_5f += 1
			if age <= 30:
				_probe.refill_within_30f += 1
			done.append(i)
		elif age > 30:
			_probe.still_empty_after_30f += 1
			done.append(i)
	for i in done:
		_taken.erase(i)


func _timeline_row(g: SandGame) -> Dictionary:
	var c := g.map.cells
	var same := 0
	var empty := 0
	for i in c.size():
		if c[i] == SandMap.EMPTY:
			empty += 1
		elif c[i] == _orig[i]:
			same += 1
	return {"frame": _frame_no, "remaining": g.remaining, "empty": empty,
		"same_as_original": same, "sim_active_chunks": g.sim.active_chunks() if g.sim else 0,
		"fx": _gs.fx.count()}


func _land_rect_px() -> Dictionary:
	var sv := _gs.sand_view
	var xf := get_viewport().get_final_transform() * sv.get_global_transform_with_canvas()
	return {"xf": xf, "size": sv.size}


func _save_frame() -> void:
	var img := get_viewport().get_texture().get_image()
	var r := _land_rect_px()
	var xf: Transform2D = r.xf
	var bv := _gs.board_view
	var p0: Vector2 = xf * Vector2.ZERO
	var p1: Vector2 = xf * Vector2(r.size.x, r.size.y + bv.size.y)
	var rect := Rect2i(Vector2i(p0), Vector2i(p1 - p0)).intersection(Rect2i(Vector2i.ZERO, img.get_size()))
	img.get_region(rect).save_png(shots_dir.path_join("frames/%05d.png" % _frame_no))


## Hides the flying grains for one frame, then compares every cell centre on screen with
## map.cells: "ghost" = screen shows sand where the cell is empty, "hole" = screen shows empty
## where there is sand, "wrong" = another sand color.
func _probe_screen(tag: String) -> void:
	var g := _gs.game
	_gs.fx.visible = false
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	_gs.fx.visible = true
	var r := _land_rect_px()
	var xf: Transform2D = r.xf
	var w := g.map.width
	var gs: float = r.size.x / w
	var pal: Array[Color] = g.map.palette
	var empty_col := UiKit.EMPTY_SAND
	var ghost := 0
	var hole := 0
	var wrong := 0
	var cells := g.map.cells
	var look := _gs.sand_view.look
	var diff := Image.create(w, g.map.height, false, Image.FORMAT_RGBA8)
	for y in g.map.height:
		for x in w:
			var p: Vector2 = xf * Vector2((x + 0.5) * gs, (y + 0.5) * gs)
			var c := img.get_pixelv(Vector2i(p))
			var best := -1
			var bd := SandMap.color_distance(c, empty_col)
			for k in pal.size():
				var d := SandMap.color_distance(c, pal[k])
				if d < bd:
					bd = d
					best = k
			var want := int(cells[y * w + x])
			var want_id := -1 if want == SandMap.EMPTY else want
			# sand_look draws loose sand (not its start color) with colors borrowed from neighbours
			# on purpose; only untouched cells must match their palette color exactly.
			if look and want_id >= 0 and want != _orig[y * w + x]:
				continue
			if best == want_id:
				diff.set_pixel(x, y, Color(pal[want_id], 0.35) if want_id >= 0 else Color(0, 0, 0, 0))
				continue
			if want_id < 0:
				ghost += 1
				diff.set_pixel(x, y, Color.RED)
			elif best < 0:
				hole += 1
				diff.set_pixel(x, y, Color.BLUE)
			else:
				wrong += 1
				diff.set_pixel(x, y, Color.MAGENTA)
	var total := ghost + hole + wrong
	_probe.screen_checks += 1
	_probe.screen_mismatch_max = maxi(_probe.screen_mismatch_max, total)
	_probe.screen_mismatch_total += total
	_probe.screen_ghost_total += ghost
	_probe.screen_hole_total += hole
	if total > 0 or tag == "start" or _probe.screen_checks % 10 == 0:
		diff.save_png(shots_dir.path_join("probe/%s_diff_%d.png" % [tag, total]))
		img.save_png(shots_dir.path_join("probe/%s_screen.png" % tag))
	if total > 0:
		printerr("PROBE %s: screen != cells: ghost=%d hole=%d wrong=%d" % [tag, ghost, hole, wrong])
		_probe_explain(diff)


## Where the mismatching cells are and what the board was drawing at that moment (glass look):
## vessels that are lifted, selected or completing are the usual suspects near the board edge.
func _probe_explain(diff: Image) -> void:
	var cells := []
	for y in diff.get_height():
		for x in diff.get_width():
			var c := diff.get_pixel(x, y)
			if c == Color.RED or c == Color.BLUE or c == Color.MAGENTA:
				cells.append(Vector2i(x, y))
	var bv := _gs.board_view
	var views := []
	for b in bv._views:
		var v: CrystalBlock = bv._views[b]
		views.append("%s pos=%s y=%.1f lift=%.1f sel=%.2f scale=%.3f done=%s" % [b.id, b.pos, v.position.y, v.lift, v.sel, v.scale.y, v.is_completing()])
	if bv.glass and bv._vessels != null:
		for v in bv._vessels.get_children():
			if (v as CrystalBlock).is_completing():
				views.append("COMPLETING y=%.1f scale=%.3f box=%s" % [v.position.y, v.scale.y, (v as CrystalBlock).box_size()])
	printerr("PROBE cells=%s drag=%s views=%s" % [cells.slice(0, 40), bv._drag.id if bv._drag else "-", views])


func _probe_report() -> void:
	_probe.viewport = str(get_viewport().get_texture().get_size())
	print("PROBE ", JSON.stringify({"frames": _probe.frames, "tex_mismatch_frames": _probe.tex_mismatch_frames,
		"screen_checks": _probe.screen_checks, "screen_mismatch_total": _probe.screen_mismatch_total,
		"screen_mismatch_max": _probe.screen_mismatch_max, "float_idle_frames": _probe.float_idle_frames,
		"float_idle_max": _probe.float_idle_max, "taken": _probe.taken, "taken_buried": _probe.taken_buried,
		"refill_within_5f": _probe.refill_within_5f, "refill_within_30f": _probe.refill_within_30f,
		"still_empty_after_30f": _probe.still_empty_after_30f}))
	var f := FileAccess.open(shots_dir.path_join("probe.json"), FileAccess.WRITE)
	f.store_string(JSON.stringify(_probe, "\t"))
