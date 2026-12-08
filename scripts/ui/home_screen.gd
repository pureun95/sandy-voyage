class_name HomeScreen
extends Control
## Home (design A1): title, three overlapping postcards (current destination in front),
## "now travelling" card, continue / world map / album, settings.

signal stage_chosen(stage_id: String)
signal map_requested
signal album_requested

var continue_id := ""


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var save := App.save
	var ent := App.entitlements
	continue_id = TravelCatalog.continue_stage(save, ent)
	var cur := TravelCatalog.current_destination(save)
	var fresh: bool = save.data.cleared.is_empty() and cur == ""
	var front := cur
	if front == "" and continue_id != "":
		front = TravelCatalog.split_stage_id(continue_id).destination

	UiKit.background(self, Glass.destination_theme(front) if front != "" else {})
	# Depth layer 1: a faint map behind the postcards.
	var map := MapView.world(720.0)
	map.set_palette(MapView.PAL_GLASS_FAINT if UiKit.GLASS else MapView.PAL_FAINT)
	map.position = Vector2(0, 470)
	add_child(map)

	var stamps := UiKit.chip(Loc.t("home.stamps", [TravelCatalog.total_stamps(save), TravelCatalog.destinations().size()]))
	stamps.position = Vector2(28, 30)
	add_child(stamps)
	var gear := UiKit.icon_button("gear", func(): add_child(SettingsPanel.create()))
	gear.position = Vector2(628, 28)
	add_child(gear)

	var t := UiKit.title(Loc.t("home.title"), 66, UiKit.TEXT, HORIZONTAL_ALIGNMENT_CENTER)
	if UiKit.GLASS:  # soft light under the title instead of the paper drop shadow
		t.add_theme_color_override("font_shadow_color", Color(1, 1, 1, 0.9))
		t.add_theme_constant_override("shadow_offset_x", 0)
		t.add_theme_constant_override("shadow_offset_y", 4)
		t.add_theme_constant_override("shadow_outline_size", 10)
	else:
		t.add_theme_color_override("font_shadow_color", UiKit.PIP_OFF)
		t.add_theme_constant_override("shadow_offset_x", 4)
		t.add_theme_constant_override("shadow_offset_y", 4)
	t.position = Vector2(0, 112)
	t.size = Vector2(720, 90)
	UiKit.fit_font(t, 660, 34)   # Phase 6: long titles in some languages (vi, ru, fr ...)
	add_child(t)
	var sub := UiKit.title("S A N D Y   V O Y A G E", 18, UiKit.TEXT_SOFT, HORIZONTAL_ALIGNMENT_CENTER)
	sub.position = Vector2(0, 200)
	sub.size = Vector2(720, 30)
	add_child(sub)

	if UiKit.GLASS:
		_crystal_row(front if front != "" else "hawaii")
	_postcards(front)
	_now_card(cur, fresh)

	var main_btn: Button
	if continue_id != "":
		var label := Loc.t("home.start") if fresh else Loc.t("home.continue")
		main_btn = UiKit.px_button(label, func(): stage_chosen.emit(continue_id), "primary", 32, "plane")
	else:
		main_btn = UiKit.px_button(Loc.t("home.see_map"), func(): map_requested.emit(), "primary", 32, "map")
	main_btn.position = Vector2(60, 960)
	main_btn.size = Vector2(600, 96)
	add_child(main_btn)
	var row := HBoxContainer.new()
	row.position = Vector2(60, 1086)
	row.size = Vector2(600, 80)
	row.add_theme_constant_override("separation", 20)
	add_child(row)
	var m := UiKit.px_button(Loc.t("home.map"), func(): map_requested.emit(), "secondary", 26, "map")
	m.size_flags_horizontal = SIZE_EXPAND_FILL
	row.add_child(m)
	var a := UiKit.px_button(Loc.t("home.album", TravelCatalog.total_postcards(save)), func(): album_requested.emit(), "secondary", 26, "book")
	a.size_flags_horizontal = SIZE_EXPAND_FILL
	row.add_child(a)
	var new_n := save.new_postcard_count()
	if new_n > 0:   # Phase 6: new postcards waiting in the album
		var nt := UiKit.tag("NEW %d" % new_n, 14)
		nt.name = "AlbumNew"
		nt.position = Vector2(600 - 96, 1078)
		add_child(nt)
	UiKit.fit_screen(self, "center")


## Crystal Sand identity (Phase 3): five small glass capsules holding the sand colors of the
## destination's puzzle, like the collection vessels in play.
func _crystal_row(dest_id: String) -> void:
	var sid := TravelCatalog.stage_id(dest_id, 1)
	var st := StageLoader.with_variant(StageLoader.get_stage(sid), App.puzzle_variant(sid))
	var cols: Array = StageLoader.stage_destination(st).get("palette_colors", [])
	var levels := [0.86, 0.62, 0.74, 0.5, 0.92]
	var n := mini(5, cols.size())
	var w := 66.0
	var gap := 12.0
	var x0 := (720.0 - (n * w + (n - 1) * gap)) * 0.5
	for i in n:
		var cap := GlassSurface.new("capsule")
		cap.position = Vector2(x0 + i * (w + gap), 238)
		cap.size = Vector2(w, 24)
		cap.set_param("fill_inset", 3.5)
		cap.set_fill(levels[i], cols[i])
		add_child(cap)


## Front: the current destination. Behind: two other built destinations, most recent first.
func _postcards(front: String) -> void:
	var others: Array = TravelCatalog.visit_route(App.save)
	others.reverse()
	for d in TravelCatalog.free_order():
		others.append(d)
	for d in TravelCatalog.destinations():
		others.append(d.id)
	var sides: Array = []
	for d in others:
		if d != front and not sides.has(d) and TravelCatalog.cover_path(d) != "":
			sides.append(d)
		if sides.size() == 2:
			break
	var specs := [[Vector2(42, 332), -9.0, 250.0], [Vector2(428, 318), 8.0, 250.0]]
	for i in sides.size():
		var d: String = sides[i]
		var pc := UiKit.postcard(TravelCatalog.cover_path(d), Vector2(specs[i][2], specs[i][2]), _name(d), "", false, 12.0, 20)
		pc.position = specs[i][0]
		pc.rotation_degrees = specs[i][1]
		add_child(pc)
		if TravelCatalog.is_visited(App.save, d):
			var st := StampMark.create("VISITED\n%s" % _short(d), 88, -18.0, Color(UiKit.STAMP, 0.85))
			st.position = pc.position + Vector2(-6 if i == 0 else 190, -26)
			add_child(st)
	if front == "":
		return
	var main_pc := UiKit.postcard(TravelCatalog.cover_path(front), Vector2(410, 410), _caption(front), "", false, 14.0, 22)
	main_pc.position = Vector2(141, 286)
	main_pc.rotation_degrees = -2.0
	add_child(main_pc)
	var n := TravelCatalog.cleared_count(App.save, front)
	var st2 := StampMark.create("%d/%d\n%s" % [n, TravelCatalog.stages_per_destination(), _short(front)], 108, 12.0)
	st2.position = Vector2(520, 600)
	add_child(st2)


func _now_card(cur: String, fresh: bool) -> void:
	var card := Panel.new()
	UiKit.skin(card, "card")
	card.position = Vector2(60, 806)
	card.size = Vector2(600, 122)
	add_child(card)
	var head := Loc.t("home.now")
	var line := ""
	var dest := cur
	var sid := App.save.last_played()
	if cur != "" and continue_id.begins_with(cur + "_"):
		sid = continue_id  # show the stage that "continue" opens
	if fresh and continue_id != "":
		head = Loc.t("home.first")
		sid = continue_id
		dest = TravelCatalog.split_stage_id(sid).destination
	elif continue_id == "" and cur == "":
		head = Loc.t("home.record")
		line = Loc.t("home.all_done")
	if line == "" and dest != "":
		var n := int(TravelCatalog.split_stage_id(sid).n)
		line = "%s  ·  %d. %s" % [_name(dest), n, TravelCatalog.stage_title(sid)]
	var h := UiKit.title(head, 18, UiKit.TEXT_SOFT)
	h.position = Vector2(26, 16)
	card.add_child(h)
	var l := UiKit.title(line, 30)
	l.position = Vector2(26, 52)
	l.size = Vector2(548, 44)
	l.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	card.add_child(l)
	if dest != "":
		var p := UiKit.pips(TravelCatalog.cleared_count(App.save, dest), TravelCatalog.stages_per_destination(),
			int(TravelCatalog.split_stage_id(continue_id).n) - 1 if continue_id.begins_with(dest + "_") else -1)
		p.position = Vector2(500, 18)
		card.add_child(p)


static func _name(dest_id: String) -> String:
	return Loc.dest(dest_id)


static func _short(dest_id: String) -> String:
	var en := str(StageLoader.destinations().get(dest_id, {}).get("name_en", ""))
	return en.to_upper() if en != "" else _name(dest_id)


static func _caption(dest_id: String) -> String:
	var en := str(StageLoader.destinations().get(dest_id, {}).get("name_en", ""))
	return "%s · %s" % [_name(dest_id), en.to_upper()] if en != "" and Loc.is_ko() else _name(dest_id)
