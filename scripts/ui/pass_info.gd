class_name PassInfo
extends RefCounted
## Temporary travel-pass notice. Purchases are not implemented: this panel only explains that
## premium destinations open with the travel pass and has no buy / price button.


static func open(parent: Control) -> Control:
	var d := UiKit.dialog(parent, Vector2(580, 470), 0.55)
	var o: Control = d[0]
	var panel: Control = d[1]
	var lock := UiKit.icon("lock", UiKit.ACCENT, 6)
	lock.position = Vector2(266, 36)
	panel.add_child(lock)
	var t := UiKit.title(Loc.t("pass.title"), 34, UiKit.TEXT, HORIZONTAL_ALIGNMENT_CENTER)
	t.position = Vector2(0, 100)
	t.size = Vector2(580, 50)
	panel.add_child(t)
	var body := UiKit.label(Loc.t("pass.body"),
		20, UiKit.TEXT_SOFT, HORIZONTAL_ALIGNMENT_CENTER)
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.position = Vector2(30, 160)
	body.size = Vector2(520, 170)
	panel.add_child(body)
	var ok := UiKit.px_button(Loc.t("common.ok"), func(): o.queue_free(), "secondary", 24)
	ok.position = Vector2(150, 356)
	ok.size = Vector2(280, 80)
	panel.add_child(ok)
	return o
