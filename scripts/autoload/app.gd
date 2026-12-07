extends Node
## Autoload "App": persistent save + settings shared by all screens.

var save := SaveStore.new()
## Lazily made postcard thumbnails (see ThumbLoader).
var thumbs: ThumbLoader
## Store purchases. Not saved locally: a store integration (not implemented yet) will fill these
## from the platform's purchase records. Separate from content readiness (TravelCatalog).
var entitlements := {"travel_pass": false, "no_ads": false}
## Purchase service (Phase 4): fills `entitlements` from the platform store. Release builds have no
## billing backend yet (Store.NoneBackend): nothing is sold and nothing unlocks.
var store: Store


func _ready() -> void:
	# Debug builds only: `-- --debug-travel-pass` grants the travel pass for this run so premium
	# stages can be play-tested before the store exists. Release builds ignore it; nothing is saved.
	if OS.is_debug_build() and "--debug-travel-pass" in OS.get_cmdline_user_args():
		entitlements.travel_pass = true
	save.load_data()
	Loc.setup(str(save.get_setting("language", "")))
	store = Store.for_build(entitlements, OS.is_debug_build(), OS.get_cmdline_user_args())
	if store.available():
		store.restore()
	StageLoader.set_expansion(expansion_enabled())
	thumbs = ThumbLoader.new()
	thumbs.name = "Thumbs"
	add_child(thumbs)


## Puzzle art variant a stage is played with (Phase 2.2 Pop Pixel prototype). "" = the stage's
## original landscape puzzle. Release builds use only game_config.json puzzle_art.release
## (empty for now: release keeps every original puzzle). Debug builds: `-- --puzzle-art=<id>`
## (for every stage that has it; "landscape" = original) > the debug switch saved in settings
## ("puzzle_art" {stage_id: id}) > puzzle_art.debug_default. Never changes stage ids or saves.
func puzzle_variant(stage_id: String) -> String:
	return StageLoader.effective_puzzle_variant(stage_id, OS.is_debug_build(), OS.get_cmdline_user_args(),
		save.get_setting("puzzle_art", {}))


## Debug comparison switch: cycles landscape -> each variant for `stage_id`; returns the new id.
func cycle_puzzle_variant(stage_id: String) -> String:
	var order := ["landscape"] + StageLoader.variant_ids(StageLoader.get_stage(stage_id))
	var cur := puzzle_variant(stage_id)
	var next: String = order[(order.find(cur if cur != "" else "landscape") + 1) % order.size()]
	var saved: Variant = save.get_setting("puzzle_art", {})
	var d: Dictionary = saved.duplicate() if saved is Dictionary else {}
	d[stage_id] = next
	save.set_setting("puzzle_art", d)
	return next


## Debug comparison (Phase 2.5): whole puzzle set release <-> candidate (game_config
## puzzle_art.candidate). Clears the per-stage switches so the set applies to every stage.
func puzzle_set() -> String:
	var saved: Variant = save.get_setting("puzzle_art", {})
	return str(saved.get("_set", "release")) if saved is Dictionary else "release"


func toggle_puzzle_set() -> String:
	var next := "release" if puzzle_set() == "candidate" else "candidate"
	save.set_setting("puzzle_art", {"_set": next})
	return next


## Sand resolution used to build stages (see effective_resolution). Reads the save, never writes it.
func resolution() -> int:
	return effective_resolution(save.get_setting("resolution", StageLoader.config().get("default_resolution", 128)),
		OS.is_debug_build())


## Release builds always run 128: the 64/128 comparison switch is debug-only (SettingsPanel),
## so a 64 saved by an earlier build must not strand a player there. The saved value itself is
## kept as is. Debug builds honour a saved 64 or 128; anything else falls back to 128.
const RELEASE_RESOLUTION := 128


static func effective_resolution(saved: Variant, debug_build: bool) -> int:
	if not debug_build:
		return RELEASE_RESOLUTION
	var r := int(saved) if (saved is int or saved is float or saved is String) else 0
	return r if r in [64, 128] else RELEASE_RESOLUTION


## Language: "" follows the device (Korean devices ko, others en); "ko" / "en" fixed. Saved.
func set_language(code: String) -> void:
	save.set_setting("language", code)
	Loc.set_language(Loc.resolve(code))


## Phase 5 content expansion (16 destinations, 48 stages in data/expansion/). Debug builds only:
## `-- --expansion` or the settings switch. Release builds never load it (and the export filter
## leaves data/expansion and assets/expansion out of the package).
func expansion_enabled() -> bool:
	if not OS.is_debug_build():
		return false
	return "--expansion" in OS.get_cmdline_user_args() or bool(save.get_setting("expansion", false))


func toggle_expansion() -> bool:
	save.set_setting("expansion", not bool(save.get_setting("expansion", false)))
	StageLoader.set_expansion(expansion_enabled())
	TravelCatalog.reload()
	return expansion_enabled()
