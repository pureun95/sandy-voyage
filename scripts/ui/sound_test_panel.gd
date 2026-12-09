class_name SoundTestPanel
extends RefCounted
## Phase 7, debug builds only (settings "소리 테스트"): every sound event and the music loop can be
## played one by one, with the mapped file, its length and the event's limits. Plays through Sfx
## exactly as the game does (same volume offsets, voice limits, settings). Never in release builds.

const EVENTS := ["ui_tap", "drag_start", "block_land", "blocked", "collect_grain", "block_full", "last_block",
	"stage_clear", "postcard_new"]


static func open(parent: Control) -> Control:
	var d := UiKit.dialog(parent, Vector2(640, 1000), 0.45)
	var o: Control = d[0]
	var panel: Control = d[1]
	o.name = "SoundTestPanel"
	var t := UiKit.title("Sound test (debug)", 30, UiKit.TEXT, HORIZONTAL_ALIGNMENT_CENTER)
	t.position = Vector2(20, 24)
	t.size = Vector2(600, 44)
	panel.add_child(t)
	var src := UiKit.label("%s · effects %s · music %s" % ["candidates (dev WAV)" if Sfx.using_candidates else "release mapping",
		Loc.t("common.on") if Sfx.enabled() else Loc.t("common.off"),
		Loc.t("common.on") if Sfx.music_enabled() else Loc.t("common.off")], 16, UiKit.TEXT_SOFT, HORIZONTAL_ALIGNMENT_CENTER)
	src.position = Vector2(20, 70)
	src.size = Vector2(600, 24)
	panel.add_child(src)
	var grid := GridContainer.new()
	grid.columns = 2
	grid.position = Vector2(30, 108)
	grid.size = Vector2(580, 640)
	grid.add_theme_constant_override("h_separation", 14)
	grid.add_theme_constant_override("v_separation", 12)
	panel.add_child(grid)
	for ev in EVENTS:
		var info: Dictionary = Sfx.event_info(ev)
		var label := "%s\n%s" % [ev, ("%.2f s" % info.seconds) if info.has_stream else "— silent —"]
		var b := UiKit.button(label, func(): Sfx.play(ev), 18)
		b.name = "Play_" + ev
		b.custom_minimum_size = Vector2(283, 110)
		b.disabled = not info.has_stream
		grid.add_child(b)
	var mus := UiKit.button("", func(): pass, 20)
	mus.name = "MusicTest"
	mus.custom_minimum_size = Vector2(580, 84)
	mus.position = Vector2(30, 770)
	mus.size = Vector2(580, 84)
	var upd := func(): mus.text = "Music loop: %s (%.1f s, loop %s)" % [
		"playing" if Sfx.is_music_playing() else "stopped", Sfx.music_seconds(), "on" if Sfx.music_loops() else "off"]
	mus.pressed.connect(func():
		Sfx.test_music(not Sfx.is_music_playing())
		upd.call())
	upd.call()
	panel.add_child(mus)
	var close := UiKit.px_button(Loc.t("common.close"), func():
		Sfx.test_music(false)
		Sfx.refresh_music()
		o.queue_free(), "primary", 24)
	close.position = Vector2(170, 880)
	close.size = Vector2(300, 84)
	panel.add_child(close)
	return o
