class_name DestinationSheet
extends Control
## Destination bottom sheet (design A4): big postcard, visit stamp, the three stage postcards
## with their state (cleared / open / locked / not built yet / needs the travel pass).

signal stage_chosen(stage_id: String)
signal album_requested

const TOP := 150.0

var destination_id := ""


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var save := App.save
	var ent := App.entitlements
	var d := TravelCatalog.destination(destination_id)
	var vs := get_viewport_rect().size
	var ins := UiKit.safe_insets(get_viewport())
	var top := TOP + ins.x
	var dim := ColorRect.new()
	dim.color = Color(Glass.SHADOW, 0.42) if UiKit.GLASS else Color(UiKit.TEXT, 0.55)
	dim.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	dim.set_meta("bg", true)
	dim.gui_input.connect(func(e):
		if e is InputEventMouseButton and e.pressed and e.position.y < top:
			queue_free())
	add_child(dim)
	if UiKit.GLASS:  # the destination's own theme fills the sheet (Soft Glass over it)
		var tbg := Glass.background(Glass.destination_theme(destination_id))
		tbg.set_anchors_preset(PRESET_TOP_LEFT)
		tbg.position = Vector2(0, top + 24)
		tbg.size = Vector2(vs.x, vs.y - top)
		tbg.set_meta("bg", true)
		add_child(tbg)
	var sheet := Panel.new()
	UiKit.skin(sheet, "sheet")
	sheet.position = Vector2(0, TOP)
	sheet.size = Vector2(720, maxf(1280.0, vs.y) - TOP + 40)
	add_child(sheet)
	var handle := Panel.new()
	var hb := UiKit.box(UiKit.RIM if not UiKit.GLASS else Color(Glass.EDGE, 0.8), 4)
	handle.add_theme_stylebox_override("panel", hb)
	handle.position = Vector2(315, 18)
	handle.size = Vector2(90, 8)
	sheet.add_child(handle)

	var cover := TravelCatalog.cover_path(destination_id)
	var pc := UiKit.postcard(cover, Vector2(632, 286), "", Loc.landmark(destination_id), false, 14.0)
	pc.position = Vector2(30, 40)
	pc.rotation_degrees = -1.0
	sheet.add_child(pc)

	var en := str(StageLoader.destinations().get(destination_id, {}).get("name_en", ""))
	var name_l := UiKit.title(Loc.dest(destination_id), 40)
	name_l.position = Vector2(30, 368)
	sheet.add_child(name_l)
	if en != "":
		var en_l := UiKit.title(en.to_upper(), 16, UiKit.TEXT_SOFT)
		en_l.position = Vector2(42 + name_l.get_combined_minimum_size().x, 388)
		sheet.add_child(en_l)
	var cont := TravelCatalog.continent(str(d.get("continent", "")))
	var premium := TravelCatalog.is_premium(destination_id)
	var info := UiKit.label("%s · %s · %s" % [Loc.country(destination_id), Loc.continent(str(d.get("continent", ""))),
		Loc.t("sheet.premium") if premium else Loc.t("sheet.free")], 19, UiKit.TEXT_SOFT)
	info.position = Vector2(32, 424)
	sheet.add_child(info)
	var cleared := TravelCatalog.cleared_count(save, destination_id)
	var total := TravelCatalog.stages_per_destination()
	var stamp: StampMark
	if TravelCatalog.is_visited(save, destination_id):
		stamp = StampMark.create("VISITED\n%s" % (en.to_upper() if en != "" else d.get("name_ko", "")), 104, 10.0)
	else:
		stamp = StampMark.create("%d/%d" % [cleared, total], 96, 10.0, UiKit.STAMP if cleared > 0 else UiKit.LOCKED, cleared == 0)
	stamp.position = Vector2(588 - stamp.size.x * 0.5 + 20, 352)
	sheet.add_child(stamp)

	var built := TravelCatalog.is_built(destination_id)
	var access := TravelCatalog.has_access(destination_id, ent)
	var y := 466.0
	if not built or not access:
		var text := Loc.t("sheet.unbuilt")
		if not access:
			text = Loc.t("sheet.pass_built") if built else Loc.t("sheet.pass_unbuilt")
		var note := UiKit.label(text, 19 if Loc.is_ko() else 16, UiKit.TEXT)
		note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART  # English runs longer (Phase 4); before size
		note.position = Vector2(32, y - 4)
		note.size = Vector2(450 if not access else 640, 44)
		note.max_lines_visible = 2
		sheet.add_child(note)
		if not access:
			var info_b := UiKit.px_button(Loc.t("sheet.pass_info"), func(): PassInfo.open(self), "chip", 17, "lock")
			info_b.position = Vector2(500, y - 6)
			sheet.add_child(info_b)
		y += 42.0
	var q := UiKit.title(Loc.t("sheet.where"), 22)
	q.position = Vector2(30, y)
	sheet.add_child(q)
	y += 44.0
	for i in total:
		var card := _stage_card(i + 1)
		card.position = Vector2(30 + i * 222, y)
		sheet.add_child(card)

	var row := HBoxContainer.new()
	row.position = Vector2(30, y + 340)
	row.size = Vector2(660, 80)
	row.add_theme_constant_override("separation", 16)
	sheet.add_child(row)
	var alb := UiKit.px_button(Loc.t("sheet.album", Loc.dest(destination_id)), func(): album_requested.emit(), "secondary", 22, "book")
	alb.size_flags_horizontal = SIZE_EXPAND_FILL
	alb.size_flags_stretch_ratio = 2.0
	row.add_child(alb)
	var close := UiKit.px_button(Loc.t("common.close"), func(): queue_free(), "secondary", 22)
	close.size_flags_horizontal = SIZE_EXPAND_FILL
	row.add_child(close)
	UiKit.fit_screen(self, "top")
	UiKit.as_popup(self)  # Android back closes the sheet first (back to the continent)
	if UiKit.GLASS:  # slide up
		var to := sheet.position.y
		sheet.position.y += 80.0
		sheet.modulate.a = 0.0
		var tw := create_tween().set_parallel(true)
		tw.tween_property(sheet, "position:y", to, 0.24).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		tw.tween_property(sheet, "modulate:a", 1.0, 0.16)


func _stage_card(n: int) -> Control:
	var sid := TravelCatalog.stage_id(destination_id, n)
	var state := TravelCatalog.stage_state(App.save, destination_id, n, App.entitlements)
	var open := state == "open"
	var card := Panel.new()
	if UiKit.GLASS:
		UiKit.skin(card, "card_hi" if open else "card")
	else:
		card.add_theme_stylebox_override("panel", UiKit.card_box(open, Color("#f2b598") if open else UiKit.SHADOW_SOFT))
	card.size = Vector2(208, 318)
	var built := state != "unbuilt"
	var path := TravelCatalog.postcard_path(destination_id, n) if built else ""
	# Puzzle object vs reward (Phase 2.2 / Phase 3): until a stage is cleared its card shows the
	# Pop Pixel puzzle you will build; after the clear it shows the postcard you earned, with the
	# puzzle as a small badge so it stays clear which puzzle it was.
	var puzzle_art := ""
	var subject := ""
	if built:
		var played := StageLoader.with_variant(StageLoader.get_stage(sid), App.puzzle_variant(sid))
		# Pop puzzle stages: a puzzle_variants entry, or (Phase 5 expansion) the stage's own subject.
		if played.has("puzzle_variant") or played.has("puzzle_subject_ko"):
			puzzle_art = str(StageLoader.stage_destination(played).puzzle_paths.get("128", ""))
			subject = Loc.subject(str(played.get("puzzle_subject_ko", "")))
	var show_puzzle := puzzle_art != "" and state != "cleared"
	var img := PostcardImage.create(puzzle_art if show_puzzle else path, Vector2(184, 124),
		Loc.t("sheet.postcard_soon") if not built else "", state in ["locked", "pass"])
	if show_puzzle:
		img.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	img.position = Vector2(12, 12)
	card.add_child(img)
	if state == "cleared" and puzzle_art != "":
		var badge := Panel.new()
		if UiKit.GLASS:
			UiKit.skin(badge, "photo")
		else:
			badge.add_theme_stylebox_override("panel", UiKit.box(Color.WHITE, 4))
		badge.position = Vector2(14, 84)
		badge.size = Vector2(50, 50)
		card.add_child(badge)
		var mini := PostcardImage.create(puzzle_art, Vector2(38, 38))
		mini.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		mini.position = Vector2(6, 6)
		badge.add_child(mini)
	var num := UiKit.title(" %d " % n, 16)
	if UiKit.GLASS:
		num = UiKit.tag("%d" % n, 15, UiKit.ACCENT if open else Glass.INK_SOFT)
	else:
		var sb := StyleBoxFlat.new()
		sb.bg_color = UiKit.PAPER
		num.add_theme_stylebox_override("normal", sb)
	num.position = Vector2(18, 18)
	card.add_child(num)
	if state == "cleared":
		var st := StampMark.create("CLEAR", 70, -12.0)
		st.position = Vector2(118, 58)
		card.add_child(st)
	elif state in ["locked", "pass"]:
		var lock := UiKit.icon("lock", UiKit.LOCKED, 5)
		lock.position = Vector2(84, 52)
		card.add_child(lock)
	if subject != "" and built:
		var role := UiKit.label(Loc.t("sheet.role_puzzle", subject) if state != "cleared" else Loc.t("sheet.role_done", subject), 13, UiKit.TEXT_SOFT)
		role.position = Vector2(14, 200)
		role.size = Vector2(184, 20)
		role.clip_text = true
		role.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		card.add_child(role)
	var t := UiKit.title(TravelCatalog.stage_title(sid) if built else Loc.t("common.coming_soon"), 19,
		UiKit.TEXT if built else UiKit.TEXT_SOFT)
	t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	t.position = Vector2(14, 144)
	t.size = Vector2(180, 54)
	t.max_lines_visible = 2
	card.add_child(t)
	var btn: Button
	match state:
		"cleared":
			btn = UiKit.px_button(Loc.t("sheet.replay"), func(): stage_chosen.emit(sid), "secondary", 20)
		"open":
			btn = UiKit.px_button(Loc.t("sheet.go"), func(): stage_chosen.emit(sid), "primary", 22)
		"locked":
			btn = UiKit.px_button(Loc.t("sheet.locked"), func(): pass, "secondary", 17)
			btn.disabled = true
		"pass":
			btn = UiKit.px_button(Loc.t("common.travel_pass"), func(): pass, "secondary", 18)
			btn.disabled = true
		_:
			btn = UiKit.px_button(Loc.t("common.coming_soon"), func(): pass, "secondary", 18)
			btn.disabled = true
	btn.custom_minimum_size = Vector2(0, 0)
	btn.position = Vector2(12, 228)
	btn.size = Vector2(184, 70)
	card.add_child(btn)
	return card
