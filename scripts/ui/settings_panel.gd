class_name SettingsPanel
extends RefCounted
## Settings popup: sound on/off and, in debug builds only, the 64/128 sand resolution
## comparison switch (hidden in release builds; a saved "resolution" value is left untouched).
## Debug builds also get the puzzle art switch (Phase 2.2) for a stage that has puzzle_variants:
## original landscape <-> Pop Pixel candidates. Release builds never show it (App ignores it there).


static func resolution_switch_visible() -> bool:
	return OS.is_debug_build()


static func puzzle_art_switch_visible(stage_id: String) -> bool:
	return OS.is_debug_build() and stage_id != "" and not StageLoader.variant_ids(StageLoader.get_stage(stage_id)).is_empty()


const ART_NAMES := {"landscape": "기존 풍경"}


static func art_name(stage_id: String, variant: String) -> String:
	if variant == "" or variant == "landscape":
		return ART_NAMES.landscape
	return str(StageLoader.get_stage(stage_id).get("puzzle_variants", {}).get(variant, {}).get("subject_ko", variant))


static func create(on_resolution_changed: Callable = Callable(),
		show_resolution_switch := resolution_switch_visible(), stage_id := "") -> Control:
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.25)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_child(dim)
	var panel := PanelContainer.new()
	panel.position = Vector2(80, 380)
	panel.size = Vector2(560, 420)
	root.add_child(panel)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 16)
	panel.add_child(v)
	v.add_child(UiKit.label("설정", 34, UiKit.TEXT, HORIZONTAL_ALIGNMENT_CENTER))

	var sound := UiKit.button("", func(): pass)
	var res: Button = UiKit.button("", func(): pass) if show_resolution_switch else null
	var art: Button = UiKit.button("", func(): pass) if puzzle_art_switch_visible(stage_id) else null
	var refresh := func():
		sound.text = "소리: %s" % ("켜짐" if App.save.get_setting("sound", true) else "꺼짐")
		if res != null:
			res.text = "모래 해상도: %d×%d (비교용)" % [App.resolution(), App.resolution()]
		if art != null:
			art.text = "퍼즐 이미지: %s (비교용)" % art_name(stage_id, App.puzzle_variant(stage_id))
	refresh.call()
	sound.pressed.connect(func():
		App.save.set_setting("sound", not bool(App.save.get_setting("sound", true)))
		refresh.call())
	v.add_child(sound)
	if res != null:
		res.name = "ResolutionSwitch"
		res.pressed.connect(func():
			App.save.set_setting("resolution", 64 if App.resolution() == 128 else 128)
			refresh.call()
			if on_resolution_changed.is_valid():
				on_resolution_changed.call())
		v.add_child(res)
		v.add_child(UiKit.label("해상도를 바꾸면 현재 스테이지가 처음부터 다시 시작돼요.", 20, UiKit.TEXT_SOFT))
	if art != null:
		art.name = "PuzzleArtSwitch"
		art.pressed.connect(func():
			App.cycle_puzzle_variant(stage_id)
			refresh.call()
			if on_resolution_changed.is_valid():
				on_resolution_changed.call())
		v.add_child(art)
	v.add_child(UiKit.button("닫기", func(): root.queue_free()))
	return root
