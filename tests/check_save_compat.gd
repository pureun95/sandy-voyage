extends SceneTree
## Save compatibility check: loads a COPY of an existing save file with the current code and data.
## The source file is only read; the copy lives in user:// and is deleted afterwards.
##   godot --headless --path . -s res://tests/check_save_compat.gd -- <path to save.json>
## Without a path it uses a built-in save in the pre-Gyeongju format (hawaii/fuji/london only).

const LEGACY := '{"version": 1, "cleared": {"hawaii_01": {"at": 1763100000}, "hawaii_02": {"at": 1763100100}, "hawaii_03": {"at": 1763100200}, "fuji_01": {"at": 1763100300}}, "album": {"hawaii": {"at": 1763100000, "first_stage": "hawaii_01"}}, "last_played": "fuji_01", "settings": {"resolution": 64, "sound": false}}'

var failures := 0


func check(cond: bool, msg: String) -> void:
	if cond:
		print("  PASS ", msg)
	else:
		failures += 1
		printerr("  FAIL ", msg)


func _init() -> void:
	var args := OS.get_cmdline_user_args()
	var text := LEGACY
	var label := "built-in legacy save"
	if not args.is_empty():
		text = FileAccess.get_file_as_string(args[0])
		label = args[0]
	print("[save compat] ", label)
	var before: Variant = JSON.parse_string(text)
	check(before is Dictionary, "source parses as JSON")
	var tmp := "user://save_compat_%d.json" % Time.get_ticks_usec()
	var f := FileAccess.open(tmp, FileAccess.WRITE)
	f.store_string(text)
	f.close()
	var s := SaveStore.new(tmp)
	s.load_data()
	var src: Dictionary = before if before is Dictionary else {}
	for sid in src.get("cleared", {}):
		check(s.is_cleared(sid), "cleared %s kept" % sid)
	for d in src.get("album", {}):
		check(s.is_unlocked(d), "album %s kept" % d)
	check(s.last_played() == str(src.get("last_played", "")), "last_played kept (%s)" % s.last_played())
	for k in src.get("settings", {}):
		check(str(s.get_setting(k)) == str(src.settings[k]), "setting %s kept (%s)" % [k, s.get_setting(k)])
	var none := {"travel_pass": false}
	check(TravelCatalog.stage_state(s, "gyeongju", 1, none) == "pass", "gyeongju needs the travel pass (policy unchanged)")
	check(TravelCatalog.stage_state(s, "gyeongju", 1, {"travel_pass": true}) in ["open", "cleared"], "gyeongju 1 open with the pass")
	var cont := TravelCatalog.continue_stage(s, none)
	check(cont == "" or not cont.begins_with("gyeongju"), "continue never points to gyeongju without the pass (%s)" % cont)
	print("    stamps=%d postcards=%d continue=%s" % [TravelCatalog.total_stamps(s), TravelCatalog.total_postcards(s), cont])
	DirAccess.remove_absolute(ProjectSettings.globalize_path(tmp))
	print("FAILURES: %d" % failures)
	quit(1 if failures > 0 else 0)
