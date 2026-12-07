extends SceneTree
## Phase 5: postcard / cover status of every stage and destination.
##   godot --headless --path . -s res://tests/check_postcards.gd [-- --expansion] [--release]
## Each stage: final (its own postcard file exists), shared (file missing, shows the destination's
## postcard: Phase 2.3 pending six), placeholder (file missing, shows a development placeholder
## from assets/expansion/placeholder). --expansion also loads data/expansion (debug content).
## --release = release readiness: exit 1 when any stage of the RELEASE data (data/stages.json)
## lacks its final postcard or points at a development placeholder / expansion asset.

func _init() -> void:
	var args := OS.get_cmdline_user_args()
	StageLoader.set_expansion("--expansion" in args)
	TravelCatalog.reload()
	var release := "--release" in args
	var counts := {"final": 0, "shared": 0, "placeholder": 0}
	var release_fail := []
	for s in StageLoader.stages():
		var dest := StageLoader.stage_destination(s)
		var pending := str(dest.get("postcard_pending", ""))
		var shown := str(dest.get("album_path", ""))
		var status := "final"
		if pending != "":
			status = "placeholder" if shown.contains("/expansion/placeholder/") else "shared"
		counts[status] += 1
		var expansion := bool(s.get("expansion", false))
		print("POSTCARD %s %s %s%s" % [s.id, status, (pending if pending != "" else shown).get_file(), "  [expansion]" if expansion else ""])
		if not expansion and (status != "final" or JSON.stringify(s).contains("res://assets/expansion/")):
			release_fail.append(s.id)
	for id in StageLoader.destinations():
		var d: Dictionary = StageLoader.destinations()[id]
		if d.has("album_pending"):
			print("COVER %s placeholder %s" % [id, str(d.album_pending).get_file()])
	print("POSTCARDS final=%d shared=%d placeholder=%d" % [counts.final, counts.shared, counts.placeholder])
	if release:
		if release_fail.is_empty():
			print("RELEASE POSTCARDS OK")
		else:
			print("RELEASE POSTCARDS FAIL: %d release stages without their final postcard: %s" % [release_fail.size(), ", ".join(release_fail)])
	quit(1 if release and not release_fail.is_empty() else 0)
