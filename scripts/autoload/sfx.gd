extends Node
## Autoload "Sfx": sound effects, background music and haptics, decoupled from game code.
## Game code only calls Sfx.play("event") / Sfx.haptic("kind"). Which file plays for an event is set
## in data/sounds.json, so sounds can be added or swapped without touching gameplay.
##
## Phase 6:
## - Events: ui_tap, drag_start (block picked up), block_land (move done), blocked (move refused),
##   collect_grain, block_full, last_block, stage_clear, postcard_new.
## - "events" in sounds.json = release mapping (empty: no licensed/approved audio yet). Debug builds
##   use "candidates" instead (sounds synthesized in-house by tools/make_dev_sounds.py, no outside
##   material) while the debug setting "sfx_candidates" is on (default on); release builds never do.
## - Settings (saved): sound (effects), music, haptic. Each is independent.
## - Overlap: per-event voice limit + minimum interval; a fixed pool of players.
## - App life cycle: paused/backgrounded -> music paused and effects stopped; resumed -> music
##   continues where it was. Haptics need the VIBRATE permission in the Android export preset
##   (not enabled yet: an owner decision, see the Phase 6 report) and a device to verify.

const SOUNDS_PATH := "res://data/sounds.json"
const POOL_SIZE := 8
## Haptic patterns: duration ms, amplitude 0..1 (Input.vibrate_handheld; amplitude needs Android 8+).
const HAPTICS := {"light": [12, 0.35], "medium": [22, 0.6], "heavy": [40, 0.9], "success": [60, 0.7]}

var _streams := {}
var _limits := {}        # event -> {"voices": int, "interval": float}
var _players: Array[AudioStreamPlayer] = []
var _player_event: Array[String] = []
var _next := 0
var _last_play := {}
var _music: AudioStreamPlayer
var _music_stream: AudioStream
var _paused := false
var _last_haptic := -1.0
var using_candidates := false   # debug: the in-house candidate sounds are mapped


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(SOUNDS_PATH))
	var cfg: Dictionary = parsed if parsed is Dictionary else {}
	_limits = cfg.get("limits", {})
	_load_streams(cfg)
	for i in POOL_SIZE:
		var p := AudioStreamPlayer.new()
		add_child(p)
		_players.append(p)
		_player_event.append("")
	_music = AudioStreamPlayer.new()
	_music.volume_db = float(cfg.get("music_volume_db", -14.0))
	add_child(_music)
	_music.finished.connect(func():
		if music_enabled() and not _paused:
			_music.play())
	refresh_music.call_deferred()


func _load_streams(cfg: Dictionary) -> void:
	_streams.clear()
	var events: Dictionary = cfg.get("events", {})
	var music_path := str(cfg.get("music", ""))
	using_candidates = OS.is_debug_build() and _setting("sfx_candidates", true)
	if using_candidates:
		var cand: Dictionary = cfg.get("candidates", {})
		events = cand.get("events", events)
		music_path = str(cand.get("music", music_path))
	for ev in events:
		var path := str(events[ev])
		if path != "" and ResourceLoader.exists(path):
			_streams[ev] = load(path)
	_music_stream = load(music_path) if music_path != "" and ResourceLoader.exists(music_path) else null
	if _music_stream is AudioStreamWAV:
		(_music_stream as AudioStreamWAV).loop_mode = AudioStreamWAV.LOOP_FORWARD
		(_music_stream as AudioStreamWAV).loop_end = int((_music_stream as AudioStreamWAV).get_length() * (_music_stream as AudioStreamWAV).mix_rate)


## Debug: switch between the release mapping and the in-house candidate sounds.
func reload() -> void:
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(SOUNDS_PATH))
	_load_streams(parsed if parsed is Dictionary else {})
	if _music != null:
		_music.stop()
		refresh_music()


func _setting(key: String, default: bool) -> bool:
	if not is_instance_valid(App) or App.save == null:
		return default
	return bool(App.save.get_setting(key, default))


func enabled() -> bool:
	return _setting("sound", true)


func music_enabled() -> bool:
	return _setting("music", true)


func haptic_enabled() -> bool:
	return _setting("haptic", true)


func has_event(event: String) -> bool:
	return _streams.has(event)


func has_music() -> bool:
	return _music_stream != null


## `min_interval` throttles rapid repeats (e.g. per-grain events); sounds.json "limits" can raise it
## and cap how many voices of one event play at once. `pitch` 0 = slight random variation.
func play(event: String, volume_db := 0.0, min_interval := 0.0, pitch := 0.0) -> void:
	if _paused or not enabled() or not _streams.has(event):
		return
	var lim: Dictionary = _limits.get(event, {})
	var interval := maxf(min_interval, float(lim.get("interval", 0.0)))
	var now := Time.get_ticks_msec() / 1000.0
	if interval > 0.0 and now - float(_last_play.get(event, -99.0)) < interval:
		return
	var voices := int(lim.get("voices", 3))
	var busy := 0
	for i in _players.size():
		if _player_event[i] == event and _players[i].playing:
			busy += 1
	if busy >= voices:
		return
	_last_play[event] = now
	# Prefer an idle player; otherwise take the next one round-robin.
	var p: AudioStreamPlayer = null
	for i in _players.size():
		var j := (_next + i) % _players.size()
		if not _players[j].playing:
			p = _players[j]
			_next = (j + 1) % _players.size()
			_player_event[j] = event
			break
	if p == null:
		p = _players[_next]
		_player_event[_next] = event
		_next = (_next + 1) % _players.size()
	p.stream = _streams[event]
	p.volume_db = volume_db + float(lim.get("volume_db", 0.0))
	p.pitch_scale = pitch if pitch > 0.0 else randf_range(0.96, 1.04)
	p.play()


## Light / medium / heavy / success vibration on phones (no-op on desktop or when switched off).
func haptic(kind := "light") -> void:
	if _paused or not haptic_enabled() or not OS.has_feature("mobile"):
		return
	var now := Time.get_ticks_msec() / 1000.0
	if now - _last_haptic < 0.05:   # never buzz continuously
		return
	_last_haptic = now
	var h: Array = HAPTICS.get(kind, HAPTICS.light)
	Input.vibrate_handheld(int(h[0]), float(h[1]))


## Starts / stops the music to match the setting (call after changing it).
func refresh_music() -> void:
	if _music == null:
		return
	if music_enabled() and _music_stream != null and not _paused:
		if _music.stream != _music_stream:
			_music.stream = _music_stream
		if not _music.playing:
			_music.play()
		_music.stream_paused = false
	elif _music.playing:
		_music.stop()


func is_music_playing() -> bool:
	return _music != null and _music.playing and not _music.stream_paused


func is_paused() -> bool:
	return _paused


## App life cycle (also driven by tests through set_app_paused).
func _notification(what: int) -> void:
	match what:
		NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_APPLICATION_FOCUS_OUT:
			set_app_paused(true)
		NOTIFICATION_APPLICATION_RESUMED, NOTIFICATION_APPLICATION_FOCUS_IN:
			set_app_paused(false)


func set_app_paused(on: bool) -> void:
	if on == _paused:
		return
	_paused = on
	if on:
		for p in _players:
			p.stop()
		if _music != null and _music.playing:
			_music.stream_paused = true
	else:
		if _music != null and _music.stream_paused:
			_music.stream_paused = false
		refresh_music()


## Button / chip / card tap: the UI tick and a light haptic.
func tap() -> void:
	play("ui_tap")
	haptic("light")
