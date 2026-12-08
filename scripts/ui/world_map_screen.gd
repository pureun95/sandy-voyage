class_name WorldMapScreen
extends Control
## World map (design A2): the map shows only the free destinations, the travel route and one
## progress badge per continent; continents are chosen from the badges or the cards below.
## Destinations are never picked from the world map itself (100 pins would not be tappable).

signal back_requested
signal continent_chosen(continent_id: String)
signal stage_chosen(stage_id: String)

const MAP_Y := 110.0


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var save := App.save
	UiKit.background(self, {})
	UiKit.top_bar(self, Loc.t("map.title"), func(): back_requested.emit(),
		UiKit.chip("%d/%d" % [TravelCatalog.total_stamps(save), TravelCatalog.destinations().size()]))

	var cur := TravelCatalog.current_destination(save)
	# Glass: the map sits in a glass frame inset from the screen edges.
	var map := MapView.world(664.0 if UiKit.GLASS else 720.0)
	map.position = Vector2(28 if UiKit.GLASS else 0, MAP_Y)
	for d in TravelCatalog.destinations():
		if d.access == "free":
			map.pins.append({"lat": d.lat, "lon": d.lon, "big": true, "style": _pin_style(d.id, cur)})
	for id in TravelCatalog.visit_route(save):
		var d := TravelCatalog.destination(id)
		map.route.append(Vector2(d.lat, d.lon))
	if UiKit.GLASS:
		var fr := Glass.surface("photo", Rect2(map.position - Vector2(10, 10), map.size + Vector2(20, 20)))
		fr.set_param("ring", 8.0)
		add_child(fr)
		map.clip_contents = true
	add_child(map)
	if not UiKit.GLASS:
		var shade := ColorRect.new()
		shade.color = UiKit.SHADOW
		shade.position = Vector2(0, MAP_Y + map.size.y)
		shade.size = Vector2(720, 6)
		add_child(shade)
	var cur_cont := str(TravelCatalog.destination(cur).get("continent", ""))
	for c in TravelCatalog.continents():
		var badge := _badge(c, map, c.id == cur_cont)
		add_child(badge)

	var hint := UiKit.title(Loc.t("map.hint"), 22)
	hint.position = Vector2(30, MAP_Y + map.size.y + 24)
	add_child(hint)
	var hint2 := UiKit.label(Loc.t("map.hint2"), 16, UiKit.TEXT_SOFT)
	hint2.position = Vector2(30, MAP_Y + map.size.y + 56)
	add_child(hint2)

	var scroll := ScrollContainer.new()
	scroll.position = Vector2(0, MAP_Y + map.size.y + 90)
	scroll.size = Vector2(720, 1280 - scroll.position.y)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(scroll)
	var pad := MarginContainer.new()
	for side in ["left", "right"]:
		pad.add_theme_constant_override("margin_" + side, 28)
	pad.add_theme_constant_override("margin_top", 6)
	pad.add_theme_constant_override("margin_bottom", 30)
	pad.custom_minimum_size = Vector2(720, 0)
	scroll.add_child(pad)
	var list := VBoxContainer.new()
	list.add_theme_constant_override("separation", 22)
	pad.add_child(list)
	list.add_child(_journey_card())
	for c in TravelCatalog.continents():
		list.add_child(_card(c, c.id == cur_cont, cur))
	UiKit.fit_screen(self, "top")


## Phase 6: the whole journey at a glance (built content only): postcards, completed destinations,
## where the player is travelling and the next stage, one tap away.
func _journey_card() -> Control:
	var j := TravelCatalog.journey(App.save, App.entitlements)
	var card := Panel.new()
	UiKit.skin(card, "card_hi" if UiKit.GLASS else "card")
	card.custom_minimum_size = Vector2(664, 150)
	card.name = "JourneyCard"
	var head := UiKit.title(Loc.t("map.journey"), 22)
	head.position = Vector2(24, 14)
	card.add_child(head)
	var pct := int(floor(100.0 * j.postcards / maxf(1.0, j.built_postcards)))
	var nums := UiKit.label(Loc.t("map.journey_line", [j.postcards, j.built_postcards, j.visited, j.built_dests]), 16, UiKit.TEXT_SOFT)
	nums.position = Vector2(24, 48)
	nums.size = Vector2(500, 24)
	nums.clip_text = true
	card.add_child(nums)
	var p := UiKit.label("%d%%" % pct, 22, UiKit.TEXT, HORIZONTAL_ALIGNMENT_RIGHT)
	p.position = Vector2(540, 14)
	p.size = Vector2(100, 30)
	card.add_child(p)
	var bar := UiKit.bar(616, float(j.postcards) / maxf(1.0, j.built_postcards))
	bar.position = Vector2(24, 78)
	card.add_child(bar)
	var next: String = j.next
	if next != "":
		var go := UiKit.px_button(Loc.t("map.next_stage", Loc.stage_name(next)), func(): stage_chosen.emit(next), "primary", 18, "plane")
		go.name = "NextStageButton"
		go.position = Vector2(24, 96)
		go.clip_text = true
		card.add_child(go)
		var h := maxf(44.0, go.get_combined_minimum_size().y)
		go.size = Vector2(616, h)
		card.custom_minimum_size.y = maxf(150.0, 96.0 + h + 16.0)   # the button stays inside the card
	else:
		var done := UiKit.label(Loc.t("home.all_done"), 16, UiKit.TEXT_SOFT)
		done.position = Vector2(24, 106)
		card.add_child(done)
	return card


static func _pin_style(dest_id: String, cur: String) -> String:
	if dest_id == cur:
		return "current"
	if TravelCatalog.is_visited(App.save, dest_id):
		return "done"
	return "open" if TravelCatalog.is_built(dest_id) else "unbuilt"


func _badge(c: Dictionary, map: MapView, highlight: bool) -> Button:
	var pr := TravelCatalog.continent_progress(App.save, c.id)
	var sum := Vector2.ZERO
	var list := TravelCatalog.in_continent(c.id)
	for d in list:
		sum += map.point(d.lat, d.lon)
	var ce := sum / maxf(1.0, list.size())
	var b := UiKit.px_button("%s %d/%d" % [Loc.continent(c.id), pr.stamps, pr.total], func(): continent_chosen.emit(c.id), "chip", 17)
	if highlight and UiKit.GLASS:
		for ch in b.get_children():
			if ch is GlassSurface:
				(ch as GlassSurface).apply_kind("primary")
		for k in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]:
			b.add_theme_color_override(k, Color.WHITE)
	elif highlight:
		b.add_theme_stylebox_override("normal", PixelBox.make(UiKit.ACCENT, UiKit.ACCENT_DARK, Color.TRANSPARENT, Color.TRANSPARENT, 0.0, 6.0))
		for k in ["font_color", "font_hover_color", "font_pressed_color"]:
			b.add_theme_color_override(k, Color.WHITE)
	if UiKit.GLASS:
		b.custom_minimum_size = Vector2(0, 44)
	var w := b.get_combined_minimum_size().x
	var y := ce.y - 46.0 if c.id == "europe" else ce.y + 14.0
	b.position = Vector2(map.position.x + clampf(ce.x - w * 0.5, 4.0, map.size.x - 4.0 - w), MAP_Y + clampf(y, 4.0, map.size.y - 40.0))
	return b


func _card(c: Dictionary, highlight: bool, cur: String) -> Control:
	var pr := TravelCatalog.continent_progress(App.save, c.id)
	var card := UiKit.card_button(Vector2(664, 184), func(): continent_chosen.emit(c.id), highlight)
	# Representative picture: the current / first built destination's postcard, else the
	# continent's own pixel map.
	var built: Array = TravelCatalog.in_continent(c.id).filter(func(d): return TravelCatalog.is_built(d.id))
	built.sort_custom(func(a, b): return a.id == cur and b.id != cur)
	var art: Control
	if not built.is_empty():
		art = UiKit.postcard(TravelCatalog.cover_path(built[0].id), Vector2(196, 144), "", "", false, 6.0)
	else:
		var holder := Panel.new()
		if UiKit.GLASS:
			UiKit.skin(holder, "photo")
		else:
			var fr := PixelBox.make(Color.WHITE, Color.TRANSPARENT, Color("#e2c3a8"))
			fr.step = 2.0
			holder.add_theme_stylebox_override("panel", fr)
		holder.size = Vector2(208, 156)
		var spec: Dictionary = c.map.duplicate()
		spec.scale = maxf(1.0, floorf(float(spec.scale) * 0.5))
		var mini := MapView.region(spec, Vector2(196, 144))
		for d in TravelCatalog.in_continent(c.id):
			mini.pins.append({"lat": d.lat, "lon": d.lon, "big": false, "style": "premium" if d.access != "free" else "unbuilt"})
		mini.position = Vector2(6, 6)
		holder.add_child(mini)
		art = holder
	art.position = Vector2(14, 12)
	art.rotation_degrees = -1.5
	card.add_child(art)

	var head := [UiKit.title(Loc.continent(c.id), 28)]
	if highlight:
		head.append(UiKit.tag(Loc.t("common.traveling")))
	var head_row := UiKit.row(head, 12)
	head_row.position = Vector2(244, 14)
	card.add_child(head_row)
	var en := UiKit.label(str(c.name_en) if Loc.is_ko() else "", 14, UiKit.TEXT_SOFT)
	en.position = Vector2(246, 56)
	card.add_child(en)
	var info := UiKit.label(Loc.t("map.card_info", [pr.total, pr.free, pr.built, pr.stamps]), 17, UiKit.TEXT_SOFT)
	info.position = Vector2(246, 78)
	card.add_child(info)
	# Phase 6: progress = postcards collected / postcards that exist now (was stamps / all places).
	var progress := UiKit.bar(220, float(pr.postcards) / maxf(1.0, pr.built_postcards))
	progress.position = Vector2(246, 108)
	card.add_child(progress)
	# Count right of the bar, ending before the chevron (longer in some languages, e.g. "Открытки").
	var pc := UiKit.label(Loc.t("map.card_postcards", [pr.postcards, pr.built_postcards]), 15, UiKit.TEXT_SOFT, HORIZONTAL_ALIGNMENT_RIGHT)
	pc.position = Vector2(470, 100)
	pc.size = Vector2(124, 24)
	pc.clip_text = true
	card.add_child(pc)
	if pr.new > 0:
		var nt := UiKit.tag("NEW %d" % pr.new, 13)
		nt.position = Vector2(560, 14)
		card.add_child(nt)
	if built.is_empty():
		var soon := UiKit.label(Loc.t("map.card_soon"), 16, UiKit.TEXT_SOFT)
		soon.position = Vector2(246, 134)
		card.add_child(soon)
	else:
		var x := 246.0
		for d in built.slice(0, 3):
			var th := PostcardImage.create(TravelCatalog.cover_path(d.id), Vector2(72, 54))
			th.position = Vector2(x, 128)
			card.add_child(th)
			x += 80.0
		var names := UiKit.label(", ".join(built.slice(0, 3).map(func(d): return Loc.dest(d.id))), 16, UiKit.TEXT)
		names.position = Vector2(x + 4, 144)
		card.add_child(names)
	var chev := UiKit.title("›", 40, UiKit.LOCKED)
	chev.position = Vector2(628, 64)
	card.add_child(chev)
	UiKit.pass_mouse(card)
	return card


## Android back (main.handle_back, after popups): previous screen.
func go_back() -> String:
	back_requested.emit()
	return "screen"
