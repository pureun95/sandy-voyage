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


static func art_name(stage_id: String, variant: String) -> String:
	if variant == "" or variant == "landscape":
		return Loc.t("settings.art_landscape")
	return Loc.subject(str(StageLoader.get_stage(stage_id).get("puzzle_variants", {}).get(variant, {}).get("subject_ko", variant)))


static func create(on_resolution_changed: Callable = Callable(),
		show_resolution_switch := resolution_switch_visible(), stage_id := "") -> Control:
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var dim := ColorRect.new()
	dim.color = Color(Glass.SHADOW, 0.30) if UiKit.GLASS else Color(0, 0, 0, 0.25)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.gui_input.connect(func(e):  # tap outside closes (glass dialogs)
		if UiKit.GLASS and e is InputEventMouseButton and e.pressed:
			root.queue_free())
	root.add_child(dim)
	var panel := PanelContainer.new()
	UiKit.skin(panel, "dialog")
	if UiKit.GLASS:
		var sb: StyleBoxEmpty = panel.get_theme_stylebox("panel")
		for m in ["left", "right"]:
			sb.set("content_margin_" + m, 40.0)
		sb.content_margin_top = 36
		sb.content_margin_bottom = 36
	panel.position = Vector2(80, 380)
	panel.size = Vector2(560, 420)
	panel.custom_minimum_size = Vector2(560, 0)
	root.add_child(panel)
	# Centre on the visible screen once sizes are known; glass pops in.
	root.ready.connect(func():
		await root.get_tree().process_frame
		if not is_instance_valid(panel):
			return
		var vs := root.get_viewport_rect().size
		panel.size = panel.get_combined_minimum_size().max(Vector2(560, 0))
		panel.position = ((vs - panel.size) * 0.5).round()
		UiKit.pop_in(panel))
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 16)
	panel.add_child(v)
	v.add_child(UiKit.title(Loc.t("settings.title"), 34, UiKit.TEXT, HORIZONTAL_ALIGNMENT_CENTER) if UiKit.GLASS
		else UiKit.label(Loc.t("settings.title"), 34, UiKit.TEXT, HORIZONTAL_ALIGNMENT_CENTER))

	# Phase 6: effects / music / haptics, each on its own (one compact row).
	var sound := UiKit.button("", func(): pass, 20)
	sound.name = "SoundSwitch"
	var music := UiKit.button("", func(): pass, 20)
	music.name = "MusicSwitch"
	var haptic := UiKit.button("", func(): pass, 20)
	haptic.name = "HapticSwitch"
	var sfx_cand: Button = UiKit.button("", func(): pass) if OS.is_debug_build() else null
	var lang := UiKit.button("", func(): pass)
	lang.name = "LanguageSwitch"
	var tut := UiKit.button("", func(): pass)
	tut.name = "TutorialSwitch"
	var res: Button = UiKit.button("", func(): pass) if show_resolution_switch else null
	var art: Button = UiKit.button("", func(): pass) if puzzle_art_switch_visible(stage_id) else null
	var pset: Button = UiKit.button("", func(): pass) if OS.is_debug_build() else null
	var expn: Button = UiKit.button("", func(): pass) if OS.is_debug_build() else null
	var refresh := func():
		if pset != null:
			pset.text = Loc.t("settings.set", Loc.t("settings.set_cand") if App.puzzle_set() == "candidate" else Loc.t("settings.set_rel"))
		if expn != null:
			expn.text = Loc.t("settings.expansion", Loc.t("common.on") if App.expansion_enabled() else Loc.t("common.off"))
		var on := bool(App.save.get_setting("sound", true))
		sound.text = Loc.t("settings.sfx", Loc.t("common.on") if on else Loc.t("common.off"))
		music.text = Loc.t("settings.music", Loc.t("common.on") if Sfx.music_enabled() else Loc.t("common.off"))
		haptic.text = Loc.t("settings.haptic", Loc.t("common.on") if Sfx.haptic_enabled() else Loc.t("common.off"))
		if sfx_cand != null:
			sfx_cand.text = Loc.t("settings.sfx_cand", Loc.t("common.on") if Sfx.using_candidates else Loc.t("common.off"))
		lang.text = Loc.t("settings.language", Loc.NAMES.get(Loc.lang(), Loc.lang()))
		tut.text = Loc.t("settings.tutorial_reset", Loc.t("common.off") if bool(App.save.get_setting("tutorial_done", false)) else Loc.t("common.on"))
		if UiKit.GLASS:
			sound.icon = UiKit.icon_texture("sound" if on else "mute", UiKit.TEXT, 3)
		if res != null:
			res.text = Loc.t("settings.res", [App.resolution(), App.resolution()])
		if art != null:
			art.text = Loc.t("settings.art", art_name(stage_id, App.puzzle_variant(stage_id)))
	refresh.call()
	sound.pressed.connect(func():
		App.save.set_setting("sound", not bool(App.save.get_setting("sound", true)))
		refresh.call())
	music.pressed.connect(func():
		App.save.set_setting("music", not Sfx.music_enabled())
		Sfx.refresh_music()
		refresh.call())
	haptic.pressed.connect(func():
		App.save.set_setting("haptic", not Sfx.haptic_enabled())
		Sfx.haptic("medium")
		refresh.call())
	var audio_row := HBoxContainer.new()
	audio_row.add_theme_constant_override("separation", 10)
	for b in [sound, music, haptic]:
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.clip_text = true
		b.custom_minimum_size = Vector2(150, 0)
		audio_row.add_child(b)
	v.add_child(audio_row)
	# Language (Phase 4, 15 languages in Phase 6): a picker; saved; the screens are rebuilt in the
	# new language (inside a puzzle only this panel changes: the running puzzle never restarts for it).
	lang.pressed.connect(func():
		language_picker(root, func(code: String):
			App.set_language(code)
			refresh.call()
			if stage_id == "":
				root.queue_free()
				root.get_tree().call_group("main_root", "refresh_screen")))
	v.add_child(lang)
	var help := UiKit.button(Loc.t("settings.help"), func(): HelpPanel.open(root))
	help.name = "HelpButton"
	v.add_child(help)
	# First-stage guide (Phase 4): On = shown again the next time Hawaii 1 is played.
	tut.pressed.connect(func():
		App.save.set_setting("tutorial_done", not bool(App.save.get_setting("tutorial_done", false)))
		refresh.call())
	v.add_child(tut)
	if App.store != null and App.store.available():
		var restore := UiKit.button(Loc.t("settings.restore"), func():
			var r: Dictionary = App.store.restore()
			UiKit.toast(root, Loc.t(str(r.message_key))))
		restore.name = "RestoreButton"
		v.add_child(restore)
	if res != null:
		res.name = "ResolutionSwitch"
		res.pressed.connect(func():
			App.save.set_setting("resolution", 64 if App.resolution() == 128 else 128)
			refresh.call()
			if on_resolution_changed.is_valid():
				on_resolution_changed.call())
		v.add_child(res)
		var note := UiKit.label(Loc.t("settings.res_note"), 18, UiKit.TEXT_SOFT, HORIZONTAL_ALIGNMENT_CENTER)
		note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		note.custom_minimum_size = Vector2(480, 0)
		v.add_child(note)
	if art != null:
		art.name = "PuzzleArtSwitch"
		art.pressed.connect(func():
			App.cycle_puzzle_variant(stage_id)
			refresh.call()
			if on_resolution_changed.is_valid():
				on_resolution_changed.call())
		v.add_child(art)
	if pset != null:
		pset.name = "PuzzleSetSwitch"
		pset.pressed.connect(func():
			App.toggle_puzzle_set()
			refresh.call()
			if on_resolution_changed.is_valid() and stage_id != "":
				on_resolution_changed.call())
		v.add_child(pset)
	if expn != null:
		expn.name = "ExpansionSwitch"
		expn.pressed.connect(func():
			App.toggle_expansion()
			refresh.call()
			if stage_id == "":
				root.queue_free()
				root.get_tree().call_group("main_root", "refresh_screen"))
		v.add_child(expn)
	if sfx_cand != null:
		sfx_cand.name = "SfxCandidateSwitch"
		sfx_cand.pressed.connect(func():
			App.save.set_setting("sfx_candidates", not Sfx.using_candidates)
			Sfx.reload()
			refresh.call())
		v.add_child(sfx_cand)
	if OS.is_debug_build():
		var dbg := UiKit.label(Loc.t("settings.dbg_note"), 15, UiKit.TEXT_SOFT, HORIZONTAL_ALIGNMENT_CENTER)
		v.add_child(dbg)
	var close := UiKit.px_button(Loc.t("common.close"), func(): root.queue_free(), "primary", 26) if UiKit.GLASS 		else UiKit.button(Loc.t("common.close"), func(): root.queue_free())
	close.name = "CloseButton"
	v.add_child(close)
	root.name = "SettingsPanel"
	UiKit.as_popup(root)
	return root


## Phase 6: language picker (15 languages + device setting). `on_pick` gets the saved code
## ("" = follow the device).
static func language_picker(parent: Control, on_pick: Callable) -> Control:
	var o := UiKit.dimmer(parent, 0.0)
	o.name = "LanguagePicker"
	var panel := PanelContainer.new()
	UiKit.skin(panel, "dialog")
	if UiKit.GLASS:
		var sb: StyleBoxEmpty = panel.get_theme_stylebox("panel")
		for m in ["left", "right", "top", "bottom"]:
			sb.set("content_margin_" + m, 28.0)
	o.add_child(panel)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 14)
	panel.add_child(v)
	v.add_child(UiKit.title(Loc.t("settings.choose_language"), 30, UiKit.TEXT, HORIZONTAL_ALIGNMENT_CENTER))
	var grid := GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 10)
	v.add_child(grid)
	var saved := str(App.save.get_setting("language", ""))
	var codes: Array = [""] + Loc.LANGUAGES
	for code in codes:
		var label: String = Loc.t("lang.system") if code == "" else str(Loc.NAMES.get(code, code))
		var c: String = code
		var b := UiKit.px_button(label, func():
			o.queue_free()
			on_pick.call(c), "chip", 20)
		b.name = "Lang_%s" % (code if code != "" else "system")
		b.custom_minimum_size = Vector2(176, 56)
		b.clip_text = true
		UiKit.select_chip(b, code == saved)
		grid.add_child(b)
	v.add_child(UiKit.px_button(Loc.t("common.close"), func(): o.queue_free(), "secondary", 22))
	panel.modulate.a = 0.0
	_place_centered.call_deferred(panel)
	UiKit.as_popup(o)
	return o


static func _place_centered(panel: Control) -> void:
	if not is_instance_valid(panel) or not panel.is_inside_tree():
		return
	var vs := panel.get_viewport_rect().size
	panel.size = panel.get_combined_minimum_size()
	panel.position = ((vs - panel.size) * 0.5).round()
	panel.modulate.a = 1.0
	UiKit.pop_in(panel)
