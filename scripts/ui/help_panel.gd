class_name HelpPanel
extends RefCounted
## "How to play" (Phase 4): the same points as the first-stage guide, as one Soft Glass dialog
## that can be opened any time from the settings. Six short lines with small icons.

const ICONS := ["plane", "check", "star", "check", "book", "retry"]


static func open(parent: Control) -> Control:
	var d := UiKit.dialog(parent, Vector2(620, 760), 0.45)
	var o: Control = d[0]
	o.name = "HelpPanel"
	var panel: Control = d[1]
	var t := UiKit.title(Loc.t("help.title"), 34, UiKit.TEXT, HORIZONTAL_ALIGNMENT_CENTER)
	t.position = Vector2(0, 34)
	t.size = Vector2(620, 50)
	panel.add_child(t)
	var y := 108.0
	for i in 6:
		var ic := UiKit.icon(ICONS[i], UiKit.ACCENT, 4)
		ic.position = Vector2(40, y + 6)
		panel.add_child(ic)
		var l := UiKit.label(Loc.t("help.%d" % (i + 1)), 20, UiKit.TEXT)
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART  # before size: an unwrapped label widens itself
		l.position = Vector2(92, y)
		l.size = Vector2(490, 84)
		panel.add_child(l)
		y += 90.0
	var ok := UiKit.px_button(Loc.t("common.close"), func(): o.queue_free(), "primary", 24)
	ok.position = Vector2(170, 652)
	ok.size = Vector2(280, 84)
	panel.add_child(ok)
	return o
