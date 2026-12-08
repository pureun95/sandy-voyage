class_name AlbumScreen
extends Control
## Travel album (design A): one page per continent. Each destination shows its three stage
## postcards (a postcard is collected by clearing that stage, read from save.cleared) and a
## visit stamp once all three are collected. Pictures are lazy thumbnails (PostcardImage);
## the original image is loaded only for the single full view.
## The older per-destination record (save.album, first clear) is kept and unchanged.

signal back_requested

var continent_id := ""
var _list: VBoxContainer
var _tabs: HBoxContainer
var _scroll: ScrollContainer


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var save := App.save
	if continent_id == "":
		var cur := TravelCatalog.current_destination(save)
		continent_id = str(TravelCatalog.destination(cur).get("continent", "")) if cur != "" else str(TravelCatalog.continents()[0].id)
	UiKit.background(self, Glass.theme_for("", continent_id))
	# Phase 6: counts are over the postcards that exist now (built stages), not the 100-place plan.
	var j := TravelCatalog.journey(save, App.entitlements)
	UiKit.top_bar(self, Loc.t("album.title"), func(): back_requested.emit(),
		UiKit.chip(Loc.t("album.count", [j.postcards, j.built_postcards]), "book"))
	var stamps := UiKit.label(Loc.t("album.stamps", [j.visited, j.built_dests]),
		17, UiKit.TEXT_SOFT)
	stamps.position = Vector2(28, 96)
	stamps.size = Vector2(340, 26)
	stamps.clip_text = true
	add_child(stamps)
	var bar := UiKit.bar(300, float(j.postcards) / maxf(1.0, j.built_postcards))
	bar.position = Vector2(392, 101)
	bar.name = "AlbumProgress"
	add_child(bar)

	var tab_scroll := ScrollContainer.new()
	tab_scroll.position = Vector2(0, 134)
	tab_scroll.size = Vector2(720, 70)
	tab_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(tab_scroll)
	var tab_pad := MarginContainer.new()
	tab_pad.add_theme_constant_override("margin_left", 24)
	tab_pad.add_theme_constant_override("margin_right", 24)
	tab_pad.add_theme_constant_override("margin_top", 6)
	tab_scroll.add_child(tab_pad)
	_tabs = HBoxContainer.new()
	_tabs.add_theme_constant_override("separation", 10)
	tab_pad.add_child(_tabs)

	_scroll = ScrollContainer.new()
	_scroll.position = Vector2(0, 210)
	_scroll.size = Vector2(720, 1070)
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(_scroll)
	var pad := MarginContainer.new()
	pad.add_theme_constant_override("margin_left", 28)
	pad.add_theme_constant_override("margin_top", 6)
	pad.add_theme_constant_override("margin_bottom", 40)
	_scroll.add_child(pad)
	_list = VBoxContainer.new()
	_list.add_theme_constant_override("separation", 20)
	pad.add_child(_list)
	_show(continent_id)
	UiKit.fit_screen(self, "top")


func _show(cid: String) -> void:
	continent_id = cid
	for ch in _tabs.get_children():
		ch.queue_free()
	for c in TravelCatalog.continents():
		var pr := TravelCatalog.continent_progress(App.save, c.id)
		var id: String = c.id
		var b := UiKit.px_button("%s %d/%d%s" % [Loc.continent(c.id), pr.postcards, pr.built_postcards, " •" if pr.new > 0 else ""],
			func(): _show(id), "chip", 18)
		UiKit.select_chip(b, id == cid)
		_tabs.add_child(b)
	for ch in _list.get_children():
		ch.queue_free()
	_scroll.scroll_vertical = 0
	var list := TravelCatalog.in_continent(cid)
	var ready_list := list.filter(func(d): return TravelCatalog.is_built(d.id))
	var later := list.filter(func(d): return not TravelCatalog.is_built(d.id))
	for d in ready_list:
		_list.add_child(_page(d))
	if not later.is_empty():
		var h := UiKit.title(Loc.t("album.later", later.size()), 20, UiKit.TEXT_SOFT)
		_list.add_child(h)
		for d in later:
			_list.add_child(_later_row(d))


func _page(d: Dictionary) -> Control:
	var save := App.save
	var card := Panel.new()
	UiKit.skin(card, "card")
	card.custom_minimum_size = Vector2(664, 300)
	var n := TravelCatalog.cleared_count(save, d.id)
	var total := TravelCatalog.stages_per_destination()
	var head := UiKit.row([UiKit.title(Loc.dest(d.id), 28),
		UiKit.label(Loc.t("album.page", [Loc.country(d.id), n, total]) + ("" if d.access == "free" else Loc.t("album.page_pass")), 16, UiKit.TEXT_SOFT)], 12)
	head.position = Vector2(22, 16)
	card.add_child(head)
	var stamp: StampMark
	if TravelCatalog.is_visited(save, d.id):
		stamp = StampMark.create("VISITED\n%s" % Loc.dest(d.id), 84, -10.0)
	else:
		stamp = StampMark.create(Loc.t("album.not_visited"), 72, -10.0, UiKit.LOCKED, true)
	stamp.position = Vector2(664 - stamp.size.x - 14, 4)
	card.add_child(stamp)
	for i in total:
		var k := i + 1
		var sid := TravelCatalog.stage_id(d.id, k)
		var built := TravelCatalog.is_stage_built(sid)
		var got := save.is_cleared(sid)
		var slot := Button.new()
		slot.flat = true
		slot.focus_mode = Control.FOCUS_NONE
		slot.position = Vector2(20 + i * 212, 72)
		slot.size = Vector2(200, 214)
		card.add_child(slot)
		var pc := UiKit.postcard(TravelCatalog.postcard_path(d.id, k) if built else "", Vector2(188, 140), "", Loc.t("common.coming_soon") if not built else "", not got, 6.0)
		slot.add_child(pc)
		if built and not got:
			var lock := UiKit.icon("lock", UiKit.LOCKED, 5)
			lock.position = Vector2(84, 54)
			slot.add_child(lock)
		if save.is_new_postcard(sid):
			var nt := UiKit.tag("NEW", 13)
			nt.name = "New_%s" % sid
			nt.position = Vector2(8, 8)
			slot.add_child(nt)
		var cap := UiKit.title("%d. %s" % [k, TravelCatalog.stage_title(sid)] if built else Loc.t("album.soon_n", k), 17,
			UiKit.TEXT if got else UiKit.TEXT_SOFT)
		cap.position = Vector2(2, 158)
		cap.size = Vector2(196, 26)
		cap.clip_text = true
		slot.add_child(cap)
		var when := ""
		if got:
			var at := save.clear_time(sid)
			when = Time.get_date_string_from_unix_time(at) if at > 0 else Loc.t("album.got")
		elif built:
			when = Loc.t("album.not_got")
		var w := UiKit.label(when, 14, UiKit.TEXT_SOFT)
		w.position = Vector2(2, 184)
		slot.add_child(w)
		UiKit.pass_mouse(slot)
		if got:
			slot.pressed.connect(func(): _full(d, k))
	return card


func _later_row(d: Dictionary) -> Control:
	var card := Panel.new()
	UiKit.skin(card, "muted")
	card.custom_minimum_size = Vector2(664, 74)
	var sub := UiKit.label("%s · %s" % [Loc.country(d.id), Loc.landmark(d.id)], 15, UiKit.TEXT_SOFT)
	sub.clip_text = true
	sub.custom_minimum_size = Vector2(10, 0)
	sub.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var head := UiKit.row([UiKit.title(Loc.dest(d.id), 22, UiKit.TEXT_SOFT), sub], 10)
	head.position = Vector2(22, 18)
	head.size = Vector2(430, 40)
	card.add_child(head)
	for i in TravelCatalog.stages_per_destination():
		var r := ReferenceRect.new()
		r.border_color = UiKit.PIP_OFF
		r.border_width = 3.0
		r.editor_only = false
		r.position = Vector2(470 + i * 62, 14)
		r.size = Vector2(52, 46)
		card.add_child(r)
	return card


func _full(d: Dictionary, k: int) -> void:
	var sid := TravelCatalog.stage_id(d.id, k)
	var was_new := App.save.is_new_postcard(sid)
	App.save.mark_seen(sid)   # Phase 6: NEW goes away once the postcard has been looked at
	var vs := get_viewport_rect().size
	var o := UiKit.dimmer(self, 0.0)
	var dim: ColorRect = o.get_child(0)
	dim.color = Color(UiKit.BG, 0.96) if not UiKit.GLASS else Color(Glass.SHADOW, 0.55)
	var box := Control.new()  # 720x1280 design column, centred on the screen
	box.size = Vector2(720, 1280)
	box.position = ((vs - box.size) * 0.5).round()
	box.mouse_filter = MOUSE_FILTER_IGNORE
	o.add_child(box)
	if UiKit.GLASS:
		var frame := Glass.surface("photo", Rect2(6, 256, 708, 708))
		frame.set_param("ring", 12.0)
		box.add_child(frame)
	var t := UiKit.title("%s · %d. %s" % [Loc.dest(d.id), k, TravelCatalog.stage_title(sid)], 34,
		Color.WHITE if UiKit.GLASS else UiKit.TEXT, HORIZONTAL_ALIGNMENT_CENTER)
	t.position = Vector2(0, 176)
	t.size = Vector2(720, 56)
	box.add_child(t)
	var img := PostcardImage.new()
	img.path = TravelCatalog.postcard_path(d.id, k)
	img.full_res = true
	img.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	img.position = Vector2(20, 270)
	img.size = Vector2(680, 680)
	img.mouse_filter = MOUSE_FILTER_IGNORE
	box.add_child(img)
	var played := StageLoader.with_variant(StageLoader.get_stage(sid), App.puzzle_variant(sid))
	var subject := Loc.subject(str(played.get("puzzle_subject_ko", "")))
	var at := App.save.clear_time(sid)
	var line := Time.get_date_string_from_unix_time(at) if at > 0 else ""
	if subject != "":
		line = ("%s · %s" % [line, Loc.t("album.puzzle", subject)]) if line != "" else Loc.t("album.puzzle", subject)
	var soft := Color(1, 1, 1, 0.92) if UiKit.GLASS else UiKit.TEXT_SOFT
	var when := UiKit.label(line, 20, soft, HORIZONTAL_ALIGNMENT_CENTER)
	when.position = Vector2(0, 980)
	when.size = Vector2(720, 30)
	box.add_child(when)
	var close := UiKit.label(Loc.t("album.tap_close"), 18, soft, HORIZONTAL_ALIGNMENT_CENTER)
	close.position = Vector2(0, 1020)
	close.size = Vector2(720, 30)
	box.add_child(close)
	UiKit.pop_in(box, 0.96)
	o.name = "PostcardView"
	UiKit.as_popup(o)
	dim.gui_input.connect(func(e):
		if e is InputEventMouseButton and e.pressed:
			o.queue_free())
	if was_new:
		Sfx.play("postcard_new", -4.0)
		o.tree_exited.connect(func():
			if is_inside_tree():
				_show(continent_id), CONNECT_ONE_SHOT)


## Android back (main.handle_back, after popups): previous screen.
func go_back() -> String:
	back_requested.emit()
	return "screen"
