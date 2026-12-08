extends SceneTree
## Phase 6: 15 languages, save recovery / "new postcard" state, Sfx life cycle.
##   godot --headless --path . -s res://tests/test_phase6.gd

## Debug-only settings / legacy keys that are never shown in a release build (tools/i18n/build_i18n.py DEV_ONLY).
const DEV_ONLY := ["settings.res", "settings.res_note", "settings.art", "settings.art_landscape", "settings.set",
	"settings.set_cand", "settings.set_rel", "settings.expansion", "settings.dbg_note", "settings.sfx_cand",
	"sheet.dev_postcard", "lang.ko", "lang.en"]

var failures := 0
var passes := 0


func check(cond: bool, msg: String) -> void:
	if cond:
		passes += 1
		print("  PASS ", msg)
	else:
		failures += 1
		printerr("  FAIL ", msg)


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	await process_frame
	_languages()
	_saves()
	_sfx()
	print("PASSED %d  FAILURES %d" % [passes, failures])
	quit(1 if failures > 0 else 0)


func _languages() -> void:
	print("[15 languages]")
	check(Loc.LANGUAGES.size() == 15 and Loc.PLANNED.is_empty(), "15 supported languages, none only planned")
	var ko: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/i18n/ko.json"))
	for loc in Loc.LANGUAGES:
		check(FileAccess.file_exists("res://data/i18n/%s.json" % loc), "%s UI file" % loc)
		check(Loc.NAMES.has(loc), "%s native name" % loc)
		if loc == "ko":
			continue
		var miss: Array = Loc.missing_keys(loc).filter(func(k): return not k in DEV_ONLY)
		check(miss.is_empty(), "%s has every user-facing key %s" % [loc, miss])
		var tr: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/i18n/%s.json" % loc))
		var bad := []
		for k in tr:
			if str(k).begins_with("_") or not ko.has(k):
				continue
			for spec in ["%s", "%d"]:
				if str(tr[k]).count(spec) != str(ko[k]).count(spec):
					bad.append(k)
		check(bad.is_empty(), "%s placeholders match Korean %s" % [loc, bad])
	# Locale mapping from the device.
	var cases := {"ko_KR": "ko", "en_US": "en", "ja_JP": "ja", "zh_CN": "zh_CN", "zh_SG": "zh_CN", "zh_TW": "zh_TW",
		"zh_HK": "zh_TW", "zh_Hant_TW": "zh_TW", "pt_BR": "pt", "pt_PT": "pt", "in_ID": "id", "id": "id", "es_MX": "es",
		"fr_CA": "fr", "de_AT": "de", "ru_RU": "ru", "th_TH": "th", "vi_VN": "vi", "tr_TR": "tr", "it_IT": "it",
		"nl_NL": "en", "xx": "en"}
	var wrong := []
	for k in cases:
		if Loc.from_locale(k) != cases[k]:
			wrong.append("%s->%s" % [k, Loc.from_locale(k)])
	check(wrong.is_empty(), "device locale mapping %s" % [wrong])
	# Every language really switches text, and content names exist for all 100 destinations.
	var starts := {}
	StageLoader.set_expansion(true)
	for loc in Loc.LANGUAGES:
		Loc.set_language(loc)
		starts[Loc.t("home.start")] = true
		check(Loc.t("home.stamps", [2, 100]).contains("2") and Loc.t("home.stamps", [2, 100]).contains("100"), "%s formats args" % loc)
		var empty := []
		for d in TravelCatalog.destinations():
			if Loc.dest(d.id).strip_edges() == "" or Loc.country(d.id).strip_edges() == "" or Loc.landmark(d.id).strip_edges() == "":
				empty.append(d.id)
		check(empty.is_empty(), "%s: %d destinations have name/country/landmark %s" % [loc, TravelCatalog.destinations().size(), empty])
		var untitled := []
		for s in StageLoader.stages():
			var t := Loc.stage_title(s.id)
			if t.strip_edges() == "" or (loc != "ko" and _has_hangul(t)):
				untitled.append(s.id)
		check(untitled.is_empty(), "%s: all %d stage titles, no Korean leaking %s" % [loc, StageLoader.stages().size(), untitled])
		var leak := []
		for c in TravelCatalog.continents():
			if loc != "ko" and _has_hangul(Loc.continent(c.id)):
				leak.append(c.id)
		check(leak.is_empty(), "%s: continents translated %s" % [loc, leak])
	check(starts.size() == 15, "15 different 'Start Journey' texts (%d)" % starts.size())
	StageLoader.set_expansion(false)
	Loc.set_language("ko")


static func _has_hangul(s: String) -> bool:
	for i in s.length():
		var c := s.unicode_at(i)
		if c >= 0xAC00 and c <= 0xD7A3:
			return true
	return false


func _saves() -> void:
	print("[save recovery + new postcards]")
	var path := "user://test_p6_%d.json" % Time.get_ticks_usec()
	var s := SaveStore.new(path)
	s.load_data()
	s.mark_cleared("hawaii_01", "hawaii")
	check(FileAccess.file_exists(path) and not FileAccess.file_exists(path + ".tmp"), "atomic write leaves no .tmp")
	check(s.is_new_postcard("hawaii_01") and s.new_postcard_count() == 1, "first clear is a NEW postcard")
	s.mark_cleared("hawaii_02", "hawaii")
	check(FileAccess.file_exists(path + ".bak"), "previous save kept as .bak")
	s.mark_seen("hawaii_01")
	check(not s.is_new_postcard("hawaii_01") and s.new_postcard_count() == 1, "opened postcard is no longer new")
	s.mark_seen("fuji_01")
	check(not s.data.seen.has("fuji_01"), "uncollected postcard cannot be marked seen")
	var r := SaveStore.new(path)
	r.load_data()
	check(r.recovered_from == "" and r.is_cleared("hawaii_02") and r.data.seen.has("hawaii_01"), "reload keeps clears + seen")
	# Corrupt the main file: load falls back to .bak (one write behind), never to an empty save.
	var f := FileAccess.open(path, FileAccess.WRITE)
	f.store_string("{\"cleared\": {\"hawa")
	f.close()
	var c := SaveStore.new(path)
	c.load_data()
	check(c.recovered_from == "bak" and c.is_cleared("hawaii_01"), "corrupt save recovered from .bak (%s)" % c.recovered_from)
	# Empty main file (crash at write time) is treated the same way.
	f = FileAccess.open(path, FileAccess.WRITE)
	f.close()
	var e := SaveStore.new(path)
	e.load_data()
	check(e.recovered_from == "bak" and e.is_cleared("hawaii_01"), "empty save recovered from .bak")
	# A save from before Phase 6 (no "seen"): collected postcards are not shown as new.
	f = FileAccess.open(path, FileAccess.WRITE)
	f.store_string(JSON.stringify({"version": 1, "cleared": {"fuji_01": {"at": 1}, "fuji_02": {"at": 2}}, "album": {"fuji": {"at": 1}},
		"last_played": "fuji_02", "settings": {"resolution": 128, "sound": false}}))
	f.close()
	var o := SaveStore.new(path)
	o.load_data()
	check(o.new_postcard_count() == 0 and o.is_cleared("fuji_02") and o.last_played() == "fuji_02", "old save: no NEW flood, data kept")
	check(o.get_setting("sound", true) == false and o.get_setting("music", true) == true, "old save: sound kept, new toggles default on")
	check(int(o.data.version) == SaveStore.VERSION and SaveStore.VERSION == 1, "save version unchanged")
	for ext in ["", ".bak", ".tmp"]:
		if FileAccess.file_exists(path + ext):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path + ext))


func _sfx() -> void:
	print("[sound / haptics]")
	var sfx: Node = root.get_node_or_null("Sfx")
	check(sfx != null, "Sfx autoload present")
	if sfx == null:
		return
	var cfg: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/sounds.json"))
	var rel: Dictionary = cfg.get("events", {})
	check(rel.values().all(func(v): return str(v) == "") and str(cfg.get("music", "")) == "", "release mapping still empty (no unapproved audio)")
	var events := ["ui_tap", "drag_start", "block_land", "blocked", "collect_grain", "block_full", "last_block", "stage_clear", "postcard_new"]
	var cand: Dictionary = cfg.get("candidates", {}).get("events", {})
	var missing := events.filter(func(e): return not cand.has(e) or not ResourceLoader.exists(str(cand[e])))
	check(missing.is_empty(), "dev candidate for every event %s" % [missing])
	check(ResourceLoader.exists(str(cfg.get("candidates", {}).get("music", ""))), "dev music loop imported")
	# The test runs a debug build, so candidates are mapped.
	check(sfx.using_candidates and sfx.has_event("block_land") and sfx.has_music(), "debug build maps candidates")
	for e in events:
		sfx.play(e)
	sfx.haptic("success")   # desktop: no-op, must not error
	sfx.set_app_paused(true)
	check(sfx.is_paused() and not sfx.is_music_playing(), "background: music paused")
	var playing := 0
	for p in sfx._players:
		playing += 1 if p.playing else 0
	check(playing == 0, "background: effects stopped")
	sfx.play("block_land")
	playing = 0
	for p in sfx._players:
		playing += 1 if p.playing else 0
	check(playing == 0, "no sound while in background")
	sfx.set_app_paused(false)
	check(not sfx.is_paused(), "resumed")
	# Voice cap: a burst of one event never takes the whole pool.
	for i in 20:
		sfx._last_play.erase("block_land")
		sfx.play("block_land")
	var busy := 0
	for i in sfx._players.size():
		if sfx._player_event[i] == "block_land" and sfx._players[i].playing:
			busy += 1
	var cap := int(cfg.get("limits", {}).get("block_land", {}).get("voices", 3))
	check(busy <= cap, "voice cap %d holds (%d playing)" % [cap, busy])
