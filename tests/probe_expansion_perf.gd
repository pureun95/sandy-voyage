extends SceneTree
## Phase 5: data / build cost with the released content (12 stages) vs the expansion (12 + 48).
##   godot --headless --path . -s res://tests/probe_expansion_perf.gd
## Prints PERF lines: JSON load + merge, catalog queries over all destinations (what the map,
## continent and album screens compute), building every stage at 128 (sand map + board) and the
## static memory after each step. Rendering cost is measured in the real UI runs instead.

func _ms(t0: int) -> float:
	return snappedf((Time.get_ticks_usec() - t0) / 1000.0, 0.01)


func _run(expansion: bool) -> Dictionary:
	StageLoader.set_expansion(expansion)
	StageLoader.clear_cache()
	TravelCatalog.reload()
	var mem0 := OS.get_static_memory_usage()
	var t0 := Time.get_ticks_usec()
	var n_st := StageLoader.stages().size()
	var n_dest := StageLoader.destinations().size()
	var load_ms := _ms(t0)
	var save := SaveStore.new("user://probe_perf_unused.json")
	t0 = Time.get_ticks_usec()
	var built := 0
	for c in TravelCatalog.continents():
		TravelCatalog.continent_progress(save, c.id)
	for d in TravelCatalog.destinations():
		if TravelCatalog.is_built(d.id):
			built += 1
		for i in range(1, 4):
			TravelCatalog.postcard_path(d.id, i)
		TravelCatalog.cover_path(d.id)
	TravelCatalog.total_postcards(save)
	var catalog_ms := _ms(t0)
	# Phase 6: a second pass = what each later map / continent / album open costs (caches warm),
	# including the journey card and NEW counts.
	t0 = Time.get_ticks_usec()
	for c in TravelCatalog.continents():
		TravelCatalog.continent_progress(save, c.id)
	TravelCatalog.journey(save, {"travel_pass": false})
	for d in TravelCatalog.destinations():
		TravelCatalog.cover_path(d.id)
		TravelCatalog.new_postcards(save, d.id)
	var catalog_warm_ms := _ms(t0)
	t0 = Time.get_ticks_usec()
	var worst := 0.0
	for s in StageLoader.stages():
		var t1 := Time.get_ticks_usec()
		var b := StageLoader.build(s, 128)
		worst = maxf(worst, _ms(t1))
		if b.game == null:
			push_error("probe: %s did not build" % s.id)
	var build_ms := _ms(t0)
	return {"expansion": expansion, "stages": n_st, "destinations_with_art": n_dest, "built_destinations": built,
		"load_ms": load_ms, "catalog_queries_ms": catalog_ms, "catalog_warm_ms": catalog_warm_ms, "build_all_ms": build_ms, "build_worst_ms": snappedf(worst, 0.01),
		"static_mem_mb_delta": snappedf((OS.get_static_memory_usage() - mem0) / 1048576.0, 0.01),
		"static_mem_mb": snappedf(OS.get_static_memory_usage() / 1048576.0, 0.01)}


func _init() -> void:
	for on in [false, true, false, true]:  # twice each: the second pass shows warm caches
		print("PERF ", JSON.stringify(_run(on)))
	quit()
