class_name ContinentScreen
extends Control
## One continent (design A3): regional map with every destination of the continent, filter
## chips and a 3-column postcard grid. Tapping a postcard opens the DestinationSheet (A4).

signal back_requested
signal stage_chosen(stage_id: String)
signal album_requested(continent_id: String)

const MAP_Y := 110.0
const MAP_H := 400.0

var continent_id := ""
var open_destination := ""   # opened as a sheet right away (returning from a stage)
var _filter := "all"
var _grid: GridContainer
var _chips: HBoxContainer
var _sheet: DestinationSheet


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var c := TravelCatalog.continent(continent_id)
	var save := App.save
	var pr := TravelCatalog.continent_progress(save, continent_id)
	UiKit.background(self, Glass.theme_for("", continent_id))
	UiKit.top_bar(self, Loc.continent(continent_id), func(): back_requested.emit(),
		UiKit.chip("%d/%d" % [pr.stamps, pr.total]), Loc.t("cont.sub", [c.get("name_en", ""), pr.total]) if Loc.is_ko() else Loc.t("cont.sub", [Loc.continent(continent_id), pr.total]))

	var cur := TravelCatalog.current_destination(save)
	var map := MapView.region(c.map, Vector2(664 if UiKit.GLASS else 720, MAP_H))
	map.position = Vector2(28 if UiKit.GLASS else 0, MAP_Y)
	var list := TravelCatalog.in_continent(continent_id)
	# Premium first so free / playable pins are drawn on top.
	var ordered := list.filter(func(d): return d.access != "free" and not TravelCatalog.is_built(d.id))
	ordered.append_array(list.filter(func(d): return d.access == "free" or TravelCatalog.is_built(d.id)))
	for d in ordered:
		var style := WorldMapScreen._pin_style(d.id, cur)
		if d.access != "free" and style == "unbuilt":
			style = "premium"
		map.pins.append({"lat": d.lat, "lon": d.lon, "big": d.access == "free" or TravelCatalog.is_built(d.id), "style": style})
	if UiKit.GLASS:
		var fr := Glass.surface("photo", Rect2(map.position - Vector2(10, 10), map.size + Vector2(20, 20)))
		fr.set_param("ring", 8.0)
		add_child(fr)
		map.clip_contents = true
	add_child(map)
	_labels(map, ordered, cur)
	if not UiKit.GLASS:
		var shade := ColorRect.new()
		shade.color = UiKit.SHADOW
		shade.position = Vector2(0, MAP_Y + MAP_H)
		shade.size = Vector2(720, 6)
		add_child(shade)
	var legend := UiKit.label(Loc.t("cont.legend") if UiKit.GLASS else Loc.t("cont.legend_classic"), 14, UiKit.TEXT_SOFT)
	legend.position = Vector2(548 if UiKit.GLASS else 560, MAP_Y + MAP_H - 26)
	add_child(legend)

	# Phase 6: the chip row scrolls sideways (four filters; long names in some languages).
	var chip_scroll := ScrollContainer.new()
	chip_scroll.position = Vector2(0, MAP_Y + MAP_H + 14)
	chip_scroll.size = Vector2(720, 66)
	chip_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(chip_scroll)
	var chip_pad := MarginContainer.new()
	chip_pad.add_theme_constant_override("margin_left", 28)
	chip_pad.add_theme_constant_override("margin_right", 28)
	chip_pad.add_theme_constant_override("margin_top", 8)
	chip_scroll.add_child(chip_pad)
	_chips = HBoxContainer.new()
	_chips.add_theme_constant_override("separation", 10)
	chip_pad.add_child(_chips)

	var scroll := ScrollContainer.new()
	scroll.position = Vector2(0, MAP_Y + MAP_H + 84)
	scroll.size = Vector2(720, 1280 - scroll.position.y)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(scroll)
	var pad := MarginContainer.new()
	pad.add_theme_constant_override("margin_left", 26)
	pad.add_theme_constant_override("margin_top", 4)
	pad.add_theme_constant_override("margin_bottom", 40)
	scroll.add_child(pad)
	_grid = GridContainer.new()
	_grid.columns = 3
	_grid.add_theme_constant_override("h_separation", 14)
	_grid.add_theme_constant_override("v_separation", 22)
	pad.add_child(_grid)
	_rebuild()
	UiKit.fit_screen(self, "top")
	if open_destination != "":
		open_sheet(open_destination)


func _labels(map: MapView, list: Array, cur: String) -> void:
	var boxes: Array[Rect2] = []
	var shown := list.filter(func(d): return d.access == "free" or TravelCatalog.is_built(d.id))
	for d in shown:
		var p := map.point(d.lat, d.lon)
		var l := UiKit.map_label(Loc.dest(d.id), d.id == cur)
		var sz := l.get_combined_minimum_size()
		var r := Rect2(p + Vector2(16, -sz.y * 0.5), sz)
		if r.end.x > map.size.x - 4:
			r.position.x = p.x - 16 - sz.x
		if boxes.any(func(o): return o.intersects(r)) or not Rect2(Vector2.ZERO, map.size).encloses(r):
			l.free()  # never added to the tree: free it, or it stays an orphan node
			continue
		boxes.append(r)
		l.position = map.position + r.position
		l.mouse_filter = MOUSE_FILTER_IGNORE
		add_child(l)


func _rebuild() -> void:
	for ch in _chips.get_children():
		ch.queue_free()
	var list := TravelCatalog.in_continent(continent_id)
	var counts := {
		"all": list.size(),
		"free": list.filter(func(d): return d.access == "free").size(),
		"playable": list.filter(func(d): return _playable(d.id)).size(),
		"done": list.filter(func(d): return TravelCatalog.is_visited(App.save, d.id)).size(),
	}
	for spec in [["all", Loc.t("cont.all")], ["free", Loc.t("cont.free")], ["playable", Loc.t("cont.playable")], ["done", Loc.t("cont.done")]]:
		var key: String = spec[0]
		var b := UiKit.px_button("%s %d" % [spec[1], counts[key]], func():
			_filter = key
			_rebuild(), "chip", 18)
		UiKit.select_chip(b, key == _filter)
		_chips.add_child(b)
	for ch in _grid.get_children():
		ch.queue_free()
	var shown := list
	if _filter == "free":
		shown = list.filter(func(d): return d.access == "free")
	elif _filter == "playable":
		shown = list.filter(func(d): return _playable(d.id))
	elif _filter == "done":
		shown = list.filter(func(d): return TravelCatalog.is_visited(App.save, d.id))
	# Phase 6: the destination being travelled first, then the playable ones, then the rest.
	var cur := TravelCatalog.current_destination(App.save)
	var rank := func(d: Dictionary) -> int:
		return 0 if d.id == cur else (1 if _playable(d.id) and not TravelCatalog.is_visited(App.save, d.id) else (2 if _playable(d.id) else 3))
	shown = shown.duplicate()
	var order := {}
	for i in shown.size():
		order[shown[i].id] = i
	shown.sort_custom(func(a, b): return rank.call(a) < rank.call(b) or (rank.call(a) == rank.call(b) and order[a.id] < order[b.id]))
	if shown.is_empty():
		_grid.add_child(UiKit.label(Loc.t("cont.empty"), 20, UiKit.TEXT_SOFT))
	for d in shown:
		_grid.add_child(_card(d))


static func _playable(dest_id: String) -> bool:
	return TravelCatalog.is_built(dest_id) and TravelCatalog.has_access(dest_id, App.entitlements)


func _card(d: Dictionary) -> Control:
	var save := App.save
	var cur := TravelCatalog.current_destination(save)
	var built := TravelCatalog.is_built(d.id)
	var access := TravelCatalog.has_access(d.id, App.entitlements)
	var card := UiKit.card_button(Vector2(212, 204), func(): open_sheet(d.id), d.id == cur)
	# Premium cards show only the lock; free cards still to be made show their landmark.
	var img := PostcardImage.create(TravelCatalog.cover_path(d.id), Vector2(188, 118),
		Loc.landmark(d.id) if access else "", not (built and access))
	img.position = Vector2(12, 12)
	card.add_child(img)
	if not access:
		var lock := UiKit.icon("lock", UiKit.LOCKED, 5)
		lock.position = Vector2(86, 50)
		card.add_child(lock)
	if d.id == cur:
		var tag := UiKit.tag(Loc.t("common.traveling"), 14)
		tag.position = Vector2(18, 18)
		card.add_child(tag)
	if TravelCatalog.is_visited(save, d.id):
		var st := StampMark.create("VISITED", 64, -14.0)
		st.position = Vector2(136, 68)
		card.add_child(st)
	var fresh := TravelCatalog.new_postcards(save, d.id)
	if fresh > 0:
		var nt := UiKit.tag("NEW", 13)
		nt.position = Vector2(150, 16)
		card.add_child(nt)
	var nm := UiKit.title(Loc.dest(d.id), 20, UiKit.TEXT if built and access else UiKit.TEXT_SOFT)
	nm.position = Vector2(14, 136)
	nm.size = Vector2(184, 30)
	nm.clip_text = true
	nm.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	UiKit.fit_font(nm, 184, 15)
	card.add_child(nm)
	var status: Control
	if not access:
		status = UiKit.title(Loc.t("common.travel_pass"), 13, UiKit.LOCKED.darkened(0.15))
	elif not built:
		status = UiKit.title(Loc.t("common.coming_soon"), 13, UiKit.TEXT_SOFT)
	else:
		status = UiKit.pips(TravelCatalog.cleared_count(save, d.id))
	if status is Label:
		UiKit.fit_font(status as Label, 92, 10)   # long "Travel Pass" in some languages
	var country := UiKit.label(Loc.country(d.id), 14, UiKit.TEXT_SOFT)
	country.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	var room := 184.0 - 6.0 - status.get_combined_minimum_size().x
	UiKit.fit_font(country, room, 11)
	country.clip_text = true
	country.custom_minimum_size = Vector2(10, 0)
	country.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var bottom := UiKit.row([country, status], 6)
	bottom.position = Vector2(14, 168)
	bottom.size = Vector2(184, 26)
	card.add_child(bottom)
	UiKit.pass_mouse(card)
	return card


func open_sheet(dest_id: String) -> void:
	if is_instance_valid(_sheet):
		_sheet.queue_free()
	_sheet = DestinationSheet.new()
	_sheet.destination_id = dest_id
	_sheet.stage_chosen.connect(func(sid): stage_chosen.emit(sid))
	_sheet.album_requested.connect(func(): album_requested.emit(continent_id))
	add_child(_sheet)


## Android back (main.handle_back, after popups): previous screen.
func go_back() -> String:
	back_requested.emit()
	return "screen"
