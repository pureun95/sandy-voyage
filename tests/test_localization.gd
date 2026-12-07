extends SceneTree
## Phase 4: Korean / English localization.
##   godot --headless --path . -s res://tests/test_localization.gd

var failures := 0
var passes := 0


func check(cond: bool, msg: String) -> void:
	if cond:
		passes += 1
		print("  PASS ", msg)
	else:
		failures += 1
		printerr("  FAIL ", msg)


func _init() -> void:
	print("[UI keys]")
	check(Loc.missing_keys("en").is_empty(), "en has every ko key %s" % [Loc.missing_keys("en")])
	var en: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/i18n/en.json"))
	var ko: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/i18n/ko.json"))
	var extra := en.keys().filter(func(k): return not ko.has(k))
	check(extra.is_empty(), "no en-only keys %s" % [extra])
	var fmt_bad := []
	for k in ko:
		if str(k).begins_with("_"):
			continue
		for spec in ["%s", "%d"]:
			if str(ko[k]).count(spec) != str(en.get(k, "")).count(spec):
				fmt_bad.append(k)
	check(fmt_bad.is_empty(), "same %%s / %%d placeholders in both %s" % [fmt_bad])

	print("[language selection]")
	check(Loc.resolve("ko") == "ko" and Loc.resolve("en") == "en", "saved language wins")
	check(Loc.resolve("") in ["ko", "en"] and Loc.resolve("xx") in ["ko", "en"], "system / unknown -> ko or en")
	Loc.set_language("en")
	check(Loc.t("home.start") == "Start Journey" and Loc.t("home.stamps", [2, 100]) == "Stamps 2 / 100", "English texts + args")
	Loc.set_language("ko")
	check(Loc.t("home.start") == "여행 시작하기", "Korean texts")
	check(Loc.t("no.such.key") == "no.such.key", "unknown key falls back to the key")

	print("[content names]")
	Loc.set_language("en")
	var missing := []
	for d in TravelCatalog.destinations():
		if Loc.dest(d.id) == str(d.name_ko) or Loc.country(d.id) == str(d.country_ko):
			missing.append(d.id)
	check(missing.is_empty(), "all %d destinations + countries in English %s" % [TravelCatalog.destinations().size(), missing])
	for c in TravelCatalog.continents():
		check(Loc.continent(c.id) != str(c.name_ko), "continent %s in English" % c.id)
	var subj_missing := []
	for s in StageLoader.stages():
		check(Loc.stage_title(s.id) != TravelCatalog.split_stage_id(s.id).destination and not Loc.stage_title(s.id).contains("·"),
			"stage %s English title '%s'" % [s.id, Loc.stage_title(s.id)])
		for v in s.get("puzzle_variants", {}).values():
			if not v is Dictionary:
				continue
			var k := str(v.get("subject_ko", ""))
			if k != "" and Loc.subject(k) == k:
				subj_missing.append(k)
	check(subj_missing.is_empty(), "every puzzle subject in English %s" % [subj_missing])
	Loc.set_language("ko")
	check(Loc.stage_name("hawaii_01") == "하와이 1 · 첫 해변", "Korean stage name = data name")

	print("[ids and saves never depend on the language]")
	var path := "user://test_l10n_%d.json" % Time.get_ticks_usec()
	var s1 := SaveStore.new(path)
	s1.load_data()
	Loc.set_language("en")
	s1.mark_cleared("hawaii_01", "hawaii")
	Loc.set_language("ko")
	var s2 := SaveStore.new(path)
	s2.load_data()
	check(s2.is_cleared("hawaii_01") and TravelCatalog.postcard_id("hawaii_01") == "hawaii_01", "cleared in English, read in Korean")
	check(JSON.stringify(s2.data).find("Hawaii") < 0, "save holds ids, not display names")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	print("PASSED %d  FAILURES %d" % [passes, failures])
	quit(1 if failures > 0 else 0)
