extends Control
## Root: switches between home, world map, continent (+ destination sheet), album and game.
## Debug: `-- --autoplay=<stage_id> --shots=<dir>` plays the stage via simulated drags.

var _screen: Control
## Phase 4: navigation guard. A second screen change within NAV_GUARD_MS of the last one (double
## tap, back pressed during a transition) is ignored so two screens are never built at once.
const NAV_GUARD_MS := 350
var nav_guard_ms := NAV_GUARD_MS   # autoplay (debug) sets 0: scripted clicks come faster than fingers
var _last_nav_ms := -100000
var last_back := ""   # what the last back press did (tests / autoplay)


func _ready() -> void:
	theme = UiKit.theme()
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	add_to_group("main_root")
	_last_size = get_viewport().get_visible_rect().size
	get_viewport().size_changed.connect(_on_viewport_resized)
	var auto := ""
	# Debug builds only: release builds never start the autopilot (Phase 2.3 release check).
	for a in (OS.get_cmdline_user_args() if OS.is_debug_build() else PackedStringArray()):
		if a.begins_with("--autoplay="):
			auto = a.substr(11)
	if auto != "":
		var pilot := preload("res://scripts/debug/autoplay.gd").new()
		pilot.main = self
		pilot.stage_id = auto
		add_child(pilot)
	else:
		show_home()


## Android back button / Esc (Phase 4). Order: the newest popup closes first (dialogs, settings,
## destination sheet, postcard view, confirmations); then the screen's own go_back() (game: leave
## confirmation; map / continent / album: previous screen); only the home screen quits the app.
## project.godot sets application/config/quit_on_go_back = false so Godot no longer quits by itself.
func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		handle_back()
	# Phase 6 life cycle: home button, app switch, screen lock, focus loss. Audio pauses in Sfx; the
	# game cancels a held drag. Progress is saved at each clear (SaveStore writes atomically), so
	# nothing else has to be flushed here.
	elif what in [NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_APPLICATION_FOCUS_OUT]:
		app_paused()


func app_paused() -> void:
	if is_instance_valid(_screen) and _screen.has_method("on_app_paused"):
		_screen.on_app_paused()


## Window / screen size changed: the game shifts its layout in place (keeps the puzzle); other
## screens are rebuilt for the new size (same screen, same place). Debounced.
var _resize_pending := false
var _last_size := Vector2.ZERO


func _on_viewport_resized() -> void:
	if _resize_pending:
		return
	_resize_pending = true
	await get_tree().create_timer(0.15).timeout
	_resize_pending = false
	var vs := get_viewport().get_visible_rect().size
	if vs == _last_size or not is_instance_valid(_screen):
		return
	_last_size = vs
	if _screen is GameScreen:
		(_screen as GameScreen).refit()
	elif _screen.has_method("go_back"):
		refresh_screen()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE:
		handle_back()
		get_viewport().set_input_as_handled()


func handle_back() -> String:
	if Time.get_ticks_msec() - _last_nav_ms < nav_guard_ms:
		last_back = "busy"
		return last_back
	var p := UiKit.top_popup(get_tree())
	if p != null:
		UiKit.close_popup(p)
		last_back = "popup"
		return last_back
	if is_instance_valid(_screen) and _screen.has_method("go_back"):
		last_back = str(_screen.go_back())
		return last_back
	last_back = "quit"
	get_tree().quit()
	return last_back


## Runs a navigation callable unless another one ran within NAV_GUARD_MS.
func nav(cb: Callable) -> void:
	if Time.get_ticks_msec() - _last_nav_ms < nav_guard_ms:
		return
	cb.call()


func _swap(c: Control) -> void:
	_last_nav_ms = Time.get_ticks_msec()
	if is_instance_valid(_screen):
		_screen.queue_free()
	_screen = c
	add_child(c)
	move_child(c, 0)
	# Phase 3 screen transition: a short fade-in of the new screen (no input lock, no delay).
	if UiKit.GLASS:
		c.modulate.a = 0.0
		c.create_tween().tween_property(c, "modulate:a", 1.0, 0.2).set_trans(Tween.TRANS_SINE)


func show_home() -> HomeScreen:
	var h := HomeScreen.new()
	h.stage_chosen.connect(func(sid): nav(func(): show_game(sid)))
	h.map_requested.connect(func(): nav(show_world_map))
	h.album_requested.connect(func(): nav(func(): show_album()))
	_swap(h)
	# Phase 6: the save was unreadable and came back from its backup; say so once.
	if App.save != null and App.save.recovered_from != "":
		App.save.recovered_from = ""
		UiKit.toast(h, Loc.t("save.recovered"), 3.2)
	return h


func show_world_map() -> WorldMapScreen:
	var w := WorldMapScreen.new()
	w.back_requested.connect(func(): nav(show_home))
	w.continent_chosen.connect(func(cid): nav(func(): show_continent(cid)))
	w.stage_chosen.connect(func(sid): nav(func(): show_game(sid)))
	_swap(w)
	return w


## `open_destination` opens that destination's sheet on top (e.g. returning from a stage).
func show_continent(continent_id: String, open_destination := "") -> ContinentScreen:
	var c := ContinentScreen.new()
	c.continent_id = continent_id
	c.open_destination = open_destination
	c.back_requested.connect(func(): nav(show_world_map))
	c.stage_chosen.connect(func(sid): nav(func(): show_game(sid)))
	c.album_requested.connect(func(cid): nav(func(): show_album(cid)))
	_swap(c)
	return c


func show_destination(destination_id: String) -> ContinentScreen:
	var d := TravelCatalog.destination(destination_id)
	return show_continent(str(d.get("continent", "")), destination_id)


func show_game(stage_id: String) -> GameScreen:
	var g := GameScreen.new()
	g.exit_requested.connect(func(): nav(func(): show_destination(str(TravelCatalog.split_stage_id(g.stage_id).get("destination", "")))))
	g.next_requested.connect(func(sid): nav(func(): show_game(sid)))
	_swap(g)
	g.start(stage_id)
	return g


func show_album(continent_id := "") -> AlbumScreen:
	var a := AlbumScreen.new()
	a.continent_id = continent_id
	a.back_requested.connect(func(): nav(show_home))
	_swap(a)
	return a


## Rebuilds the current screen (language change): same screen type, same place.
func refresh_screen() -> void:
	theme = UiKit.theme()
	if _screen is GameScreen:
		var g := _screen as GameScreen
		show_game(g.stage_id)
	elif _screen is ContinentScreen:
		show_continent((_screen as ContinentScreen).continent_id)
	elif _screen is AlbumScreen:
		show_album((_screen as AlbumScreen).continent_id)
	elif _screen is WorldMapScreen:
		show_world_map()
	else:
		show_home()
