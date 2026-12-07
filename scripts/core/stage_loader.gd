class_name StageLoader
extends RefCounted
## Loads data-driven destinations and stages and builds SandGame instances.
## Image data (paths, palettes) lives in data/destinations.json; puzzle layouts in
## data/stages.json. Swapping in improved art only requires editing the JSON.

const DESTINATIONS_PATH := "res://data/destinations.json"
const STAGES_PATH := "res://data/stages.json"
const CONFIG_PATH := "res://data/game_config.json"

static var _dest_cache := {}
static var _stage_cache := []
static var _config_cache := {}
static var _stage_dest_cache := {}
static var _asset_dir := ""
## Phase 5 content expansion: data/expansion/{destinations,stages}.json are merged in only while
## this is on (App.expansion_enabled(): debug builds only). Same schemas as the main files; paths
## may be res:// absolute. Release builds never turn it on and the export filter drops the files.
const EXPANSION_DESTINATIONS := "res://data/expansion/destinations.json"
const EXPANSION_STAGES := "res://data/expansion/stages.json"
static var _expansion := false


static func set_expansion(on: bool) -> void:
	if on == _expansion:
		return
	_expansion = on
	clear_cache()


static func expansion() -> bool:
	return _expansion


static func _dest_entry(d: Dictionary, asset_dir: String) -> Dictionary:
	var dest: Dictionary = d.duplicate(true)
	var j := func(p: String) -> String: return p if p.begins_with("res://") else asset_dir + "/" + p
	dest.album_path = j.call(str(d.album))
	# Expansion destinations: until the real cover exists, a development placeholder stands in.
	if d.has("placeholder_album") and not ResourceLoader.exists(dest.album_path):
		dest.album_pending = dest.album_path
		dest.album_path = str(d.placeholder_album)
	var paths := {}
	for res in d.puzzle:
		paths[res] = j.call(str(d.puzzle[res]))
	dest.puzzle_paths = paths
	var colors: Array[Color] = []
	var keys: Array[String] = []
	for p in d.palette:
		keys.append(p.key)
		colors.append(Color.html(p.color))
	dest.palette_colors = colors
	dest.palette_keys = keys
	return dest


static func _read_json(path: String) -> Variant:
	var text := FileAccess.get_file_as_string(path)
	if text.is_empty():
		push_error("StageLoader: cannot read %s" % path)
		return null
	return JSON.parse_string(text)


static func config() -> Dictionary:
	if _config_cache.is_empty():
		var c: Variant = _read_json(CONFIG_PATH)
		_config_cache = c if c is Dictionary else {}
	return _config_cache


## id -> destination dict. Adds "palette_colors" (Array[Color]) and "palette_keys".
static func destinations() -> Dictionary:
	if _dest_cache.is_empty():
		var cfg: Dictionary = _read_json(DESTINATIONS_PATH)
		_asset_dir = cfg.asset_dir
		for d in cfg.destinations:
			_dest_cache[d.id] = _dest_entry(d, cfg.asset_dir)
		if _expansion and FileAccess.file_exists(EXPANSION_DESTINATIONS):
			var ex: Dictionary = _read_json(EXPANSION_DESTINATIONS)
			for d in ex.get("destinations", []):
				if not _dest_cache.has(d.id):  # never shadows a released destination
					var e := _dest_entry(d, str(ex.get("asset_dir", cfg.asset_dir)))
					e.expansion = true
					_dest_cache[d.id] = e
	return _dest_cache


static func destination_order() -> Array:
	var cfg: Dictionary = _read_json(DESTINATIONS_PATH)
	var out := []
	for d in cfg.destinations:
		out.append(d.id)
	return out


static func stages() -> Array:
	if _stage_cache.is_empty():
		var s: Dictionary = _read_json(STAGES_PATH)
		_stage_cache = s.stages.duplicate()
		if _expansion and FileAccess.file_exists(EXPANSION_STAGES):
			var known := {}
			for st in _stage_cache:
				known[st.id] = true
			var ex: Dictionary = _read_json(EXPANSION_STAGES)
			for st in ex.get("stages", []):
				if not known.has(st.id):
					st["expansion"] = true
					_stage_cache.append(st)
	return _stage_cache


static func get_stage(stage_id: String) -> Dictionary:
	for s in stages():
		if s.id == stage_id:
			return s
	return {}


## Art + palette used by `stage`: its destination, with the stage's optional own landscape
## laid over it. A stage without "landscape" gets the destination dict itself (unchanged
## behaviour for the existing stages). Optional stage key (paths relative to asset_dir or res://):
##   "landscape": { "puzzle": {"64": "...", "128": "..."}, "album": "...",
##                  "palette": [ {"key", "name_ko", "color"} ... ] }
## Missing parts fall back to the destination's. Returns {} for an unknown destination.
static func stage_destination(stage: Dictionary) -> Dictionary:
	var dest: Dictionary = destinations().get(stage.get("destination", ""), {})
	if dest.is_empty() or not (stage.has("landscape") or stage.has("reward")):
		return dest
	var sid := str(stage.get("id", ""))
	if stage.has("puzzle_variant"):
		sid += "#" + str(stage.puzzle_variant)  # a variant's art never shadows the stage's own
	if _stage_dest_cache.has(sid):
		return _stage_dest_cache[sid]
	var ls: Dictionary = stage.get("landscape", {})
	var out := dest.duplicate(true)
	if ls.has("puzzle"):
		var paths := {}
		for res in ls.puzzle:
			paths[res] = _asset_path(str(ls.puzzle[res]))
		out.puzzle_paths = paths
	if ls.has("album"):
		out.album_path = _asset_path(str(ls.album))
	if ls.has("palette"):
		out.palette = ls.palette
		var colors: Array[Color] = []
		var keys: Array[String] = []
		for p in ls.palette:
			keys.append(p.key)
			colors.append(Color.html(p.color))
		out.palette_colors = colors
		out.palette_keys = keys
	_apply_reward(stage, out)
	_stage_dest_cache[sid] = out
	return out


## Puzzle art variants (Phase 2.2). A stage may carry
##   "puzzle_variants": { "<variant id>": { "subject_ko", "puzzle": {"64","128"}, "palette": [...],
##                         "board", "walls", "blocks" (+ optional rule keys) } }
## A variant replaces only what is played: the sand image, its palette and the board layout.
## The reward (postcard / album image) stays the stage's own: its "landscape.album" or the
## destination album. Stage id, save keys and clear rules are unchanged, so clearing a variant
## records the same stage and grants the same postcard.
const VARIANT_KEYS := ["board", "walls", "blocks", "physics", "collect", "diagonal_needs_side_gap", "column_wake"]


static func variant_ids(stage: Dictionary) -> Array:
	return stage.get("puzzle_variants", {}).keys().filter(func(k): return not str(k).begins_with("_"))


## The stage as played with puzzle art `variant` ("" or "landscape" or an unknown id = the stage
## itself). The returned dict keeps the stage id and gains "puzzle_variant" and
## "puzzle_subject_ko"; its "landscape" holds the variant's puzzle + palette and the original
## album, so stage_destination() gives puzzle_paths from the variant and album_path from the stage.
static func with_variant(stage: Dictionary, variant: String) -> Dictionary:
	var vs: Dictionary = stage.get("puzzle_variants", {})
	if variant == "" or variant == "landscape" or not vs.has(variant):
		return stage
	var v: Dictionary = vs[variant]
	var out := stage.duplicate(true)
	out.erase("puzzle_variants")
	for k in VARIANT_KEYS:
		if v.has(k):
			out[k] = v[k].duplicate(true) if v[k] is Dictionary or v[k] is Array else v[k]
	var ls := {"puzzle": v.puzzle, "palette": v.palette}
	var album := str(stage.get("landscape", {}).get("album", ""))
	if album != "":
		ls.album = album
	out.landscape = ls
	out.puzzle_variant = variant
	out.puzzle_subject_ko = str(v.get("subject_ko", ""))
	return out


## Variant id a stage is played with (see App.puzzle_variant): release builds read only
## game_config puzzle_art.release; debug builds: --puzzle-art= > saved per-stage switch >
## saved candidate set ("_set": "candidate") > puzzle_art.debug_default.
## puzzle_art.candidate (Phase 2.5) is the release-candidate set (all 12 redrawn puzzles), only
## reachable in debug builds: --puzzle-art=candidate or the settings "퍼즐 세트" switch.
static func effective_puzzle_variant(stage_id: String, debug_build: bool, args: PackedStringArray,
		saved: Variant) -> String:
	var ids := variant_ids(get_stage(stage_id))
	var cfg: Dictionary = config().get("puzzle_art", {})
	var pick := str(cfg.get("release", {}).get(stage_id, ""))
	if debug_build:
		var cand := str(cfg.get("candidate", {}).get(stage_id, ""))
		pick = str(cfg.get("debug_default", {}).get(stage_id, pick))
		if saved is Dictionary and str(saved.get("_set", "")) == "candidate" and cand != "":
			pick = cand
		if saved is Dictionary and saved.has(stage_id):
			pick = str(saved[stage_id])
		for a in args:
			if a.begins_with("--puzzle-art="):
				var want := a.substr(13)
				if want == "candidate" and cand != "":
					pick = cand
				elif want == "release":
					pick = str(cfg.get("release", {}).get(stage_id, ""))
				elif want == "landscape" or want in ids:
					pick = want
	return pick if pick in ids else ""


## Phase 2.3 postcards: optional stage key  "reward": { "postcard": "<id>", "album": "<file>" }.
## The album file (relative to asset_dir or res://) becomes the stage's postcard image when it
## exists; until then the stage keeps its previous postcard (landscape.album or the destination
## album) and "postcard_pending" names the missing file. "postcard_id" defaults to the stage id.
static func _apply_reward(stage: Dictionary, out: Dictionary) -> void:
	out.postcard_id = str(stage.get("id", ""))
	out.postcard_pending = ""
	var rw: Dictionary = stage.get("reward", {})
	if rw.is_empty():
		return
	out.postcard_id = str(rw.get("postcard", out.postcard_id))
	var file := str(rw.get("album", ""))
	if file == "":
		return
	var path := _asset_path(file)
	if ResourceLoader.exists(path):
		out.album_path = path
	else:
		out.postcard_pending = path


## Reward image (postcard / album picture) of a stage: never the puzzle art of a variant.
static func reward_path(stage: Dictionary) -> String:
	var base := stage
	if stage.has("puzzle_variant"):
		base = get_stage(str(stage.id))
	return str(stage_destination(base).get("album_path", ""))


static func _asset_path(p: String) -> String:
	return p if p.begins_with("res://") else _asset_dir + "/" + p


## Clears cached JSON (tests that swap stage data).
static func clear_cache() -> void:
	_dest_cache = {}
	_stage_cache = []
	_stage_dest_cache = {}


## Strict: loads exactly the `resolution` image (no fallback). Null + error when it is missing.
static func load_map(dest: Dictionary, resolution: int) -> SandMap:
	var path: String = dest.puzzle_paths.get(str(resolution), "")
	if path.is_empty():
		push_error("StageLoader: %s has no %d puzzle image" % [dest.id, resolution])
		return null
	var tex := load(path) as Texture2D
	if tex == null:
		push_error("StageLoader: %s %d puzzle image cannot be loaded: %s" % [dest.id, resolution, path])
		return null
	return SandMap.from_image_with_palette(tex.get_image(), dest.palette_colors)


## New landscapes ship a 128 puzzle image only.
const FALLBACK_RESOLUTION := 128


## Resolution whose image `build` loads for a `requested` one: the requested image when the
## stage has it (existing 64/128 stages unchanged), else 128 when only 128 exists. When 128 is
## missing too, `requested` is returned so the missing image is reported, never hidden.
static func puzzle_resolution(dest: Dictionary, requested: int) -> int:
	var paths: Dictionary = dest.get("puzzle_paths", {})
	if paths.has(str(requested)):
		return requested
	if paths.has(str(FALLBACK_RESOLUTION)):
		return FALLBACK_RESOLUTION
	return requested


## Builds a stage. Returns { game: SandGame or null, errors: PackedStringArray }.
## Pass `map` to reuse an already-loaded SandMap (it is copied). Without `map`, a request for a
## resolution the stage has no image for falls back to 128 (see puzzle_resolution);
## game.resolution is then 128 and game.requested_resolution the original request.
static func build(stage: Dictionary, resolution := 128, map: SandMap = null) -> Dictionary:
	var errors := PackedStringArray()
	var dest := stage_destination(stage)
	if dest.is_empty():
		errors.append("unknown destination '%s'" % stage.get("destination", ""))
		return {"game": null, "errors": errors}
	var loaded := resolution if map != null else puzzle_resolution(dest, resolution)
	var m := map.duplicate_map() if map != null else load_map(dest, loaded)
	if m == null:
		errors.append("puzzle image for %s @%d could not be converted to sand%s" % [dest.id, loaded,
			"" if loaded == resolution else " (fallback for @%d)" % resolution])
		return {"game": null, "errors": errors}
	if map == null and (m.width != loaded or m.height != loaded):
		errors.append("puzzle image for %s @%d is %dx%d, expected %dx%d" % [dest.id, loaded, m.width,
			m.height, loaded, loaded])

	var board := PuzzleBoard.new()
	board.cols = int(stage.board.cols)
	board.rows = int(stage.board.rows)
	if m.width % board.cols != 0:
		errors.append("sand width %d is not divisible by %d board columns" % [m.width, board.cols])
	for wpos in stage.get("walls", []):
		board.walls[Vector2i(int(wpos[0]), int(wpos[1]))] = true

	var keys: Array[String] = dest.palette_keys
	for bd in stage.blocks:
		var color := keys.find(str(bd.color))
		if color < 0:
			errors.append("block '%s' uses unknown color '%s'" % [bd.id, bd.color])
			color = 0
		var cells: Array = bd.cells if bd.has("cells") else SandBlock.shape_cells(str(bd.get("shape", "")))
		if cells.is_empty():
			errors.append("block '%s' has unknown shape '%s'" % [bd.id, bd.get("shape", "")])
		var b := SandBlock.create(str(bd.id), color, cells, Vector2i(int(bd.pos[0]), int(bd.pos[1])))
		b.capacity = int(bd.capacity) if bd.has("capacity") and not (bd.capacity is String) else -1
		board.blocks.append(b)
	_assign_capacities(board, m, stage)

	var game := SandGame.new()
	game.stage = stage
	game.destination = dest
	game.resolution = m.width if map == null else resolution
	game.requested_resolution = resolution
	game.setup(m, board, str(stage.get("physics", "channel")), str(stage.get("collect", "drain")))
	var cfg := config()
	var base: float = float(cfg.get("grains_per_second_at_128", 800.0))
	game.grains_per_second = base * float(m.width * m.height) / 16384.0
	game.max_visits_per_tick = int(cfg.get("max_visits_per_tick", 2000))
	if game.is_gravity():
		var gc: Dictionary = cfg.get("gravity", {})
		var area := float(m.width * m.height) / 16384.0
		game.grains_per_second = float(gc.get("collect_per_second_at_128", 600.0)) * area
		# Same on-screen fall speed at any resolution: cells per second scale with width.
		game.fall_steps_per_second = float(gc.get("fall_cells_per_second_at_128", 60.0)) * m.width / 128.0
		game.max_fall_steps_per_frame = int(gc.get("max_fall_steps_per_frame", 4))
		# Diagonal slide rule: stage value wins, else the gravity default (false = original rule).
		game.sim.diagonal_needs_side_gap = bool(stage.get("diagonal_needs_side_gap",
			gc.get("diagonal_needs_side_gap", false)))
		# Wake the whole column above a removed grain: stage value wins, else the gravity default.
		game.sim.column_wake = bool(stage.get("column_wake", gc.get("column_wake", false)))
		if game.is_suction():
			_configure_suction(game, gc.get("suction", {}), m, area)
	return {"game": game, "errors": errors}


## Rule B-2 settings. Distances are given in cells of the 128x128 sand grid and scaled by
## width/128 here (64x64: link 3 -> 2 (rounded, min 1), reach 48 -> 24).
static func _configure_suction(game: SandGame, sc: Dictionary, m: SandMap, area: float) -> void:
	var d: SuctionDrain = game.collector
	var scale := float(m.width) / 128.0
	d.link = maxi(1, roundi(float(sc.get("link_cells_at_128", 3)) * scale))
	d.reach = float(sc.get("reach_cells_at_128", 48)) * scale
	d.finish_at = float(sc.get("finish_at", 0.9))
	d.finish_speed_scale = float(sc.get("finish_speed_scale", 3.0))
	d.scan_visits_per_frame = int(sc.get("scan_visits_per_frame", 15000))
	if sc.has("collect_per_second_at_128"):
		game.grains_per_second = float(sc.collect_per_second_at_128) * area


## Capacity "auto" (or absent): each color's sand count is split across that color's
## blocks in proportion to their weight (default = cell count). Explicit integer
## capacities are kept as-is and checked by the validator.
static func _assign_capacities(board: PuzzleBoard, map: SandMap, stage: Dictionary) -> void:
	var counts := map.count_by_color()
	var by_color := {}
	for i in board.blocks.size():
		var b := board.blocks[i]
		if b.capacity < 0:
			if not by_color.has(b.color_id):
				by_color[b.color_id] = []
			by_color[b.color_id].append(i)
	for color in by_color:
		var idxs: Array = by_color[color]
		var fixed := 0
		for b in board.blocks:
			if b.color_id == color and b.capacity >= 0:
				fixed += b.capacity
		var pool := maxi(0, counts[color] - fixed)
		var weights := []
		var wsum := 0.0
		for i in idxs:
			var bd: Dictionary = stage.blocks[i]
			var wgt := float(bd.get("weight", board.blocks[i].cells.size()))
			weights.append(wgt)
			wsum += wgt
		var given := 0
		for k in idxs.size():
			var cap := int(floor(pool * weights[k] / wsum))
			board.blocks[idxs[k]].capacity = cap
			given += cap
		board.blocks[idxs[0]].capacity += pool - given
