extends SceneTree
## Phase 4: purchase / ads structure (no SDK installed).
##   godot --headless --path . -s res://tests/test_store.gd

var failures := 0
var passes := 0


func check(cond: bool, msg: String) -> void:
	if cond:
		passes += 1
		print("  PASS ", msg)
	else:
		failures += 1
		printerr("  FAIL ", msg)


func _init() -> void:
	print("[products: planned prices kept, store ids not decided]")
	var st := Store.new({"travel_pass": false, "no_ads": false})
	var p := st.products()
	check(p.has("travel_pass") and p.has("no_ads"), "travel_pass and no_ads defined")
	check(int(p.travel_pass.price_plan_krw) == 5900 and int(p.no_ads.price_plan_krw) == 3900, "planned prices 5,900 / 3,900 KRW unchanged")
	check(str(p.travel_pass.entitlement) == "travel_pass" and str(p.no_ads.entitlement) == "no_ads", "entitlement keys")
	var undecided := []
	for id in p:
		for platform in p[id].store_ids:
			if str(p[id].store_ids[platform]) == "":
				undecided.append("%s/%s" % [id, platform])
	print("  INFO store product ids not registered yet: %s" % [undecided])

	print("[release: no billing backend]")
	var ent := {"travel_pass": false, "no_ads": false}
	var rel := Store.for_build(ent, false, PackedStringArray(["--debug-store"]))
	check(not rel.available(), "release build ignores --debug-store: store unavailable")
	var r := rel.purchase("travel_pass")
	check(r.status == "unavailable" and r.message_key == "store.unavailable" and not ent.travel_pass, "purchase unavailable, nothing unlocked")
	check(rel.restore().status == "unavailable" and not ent.travel_pass, "restore unavailable, nothing unlocked")
	check(not Store.ads_should_show(ent), "ads never shown (no SDK, ads.enabled false)")

	print("[debug backend: purchase results]")
	ent = {"travel_pass": false, "no_ads": false}
	var dbg := Store.for_build(ent, true, PackedStringArray(["--debug-store"]))
	check(dbg.available(), "debug build + --debug-store: debug backend")
	dbg.backend.next_result = "cancelled"
	check(dbg.purchase("travel_pass").message_key == "store.cancelled" and not ent.travel_pass, "cancelled: locked")
	dbg.backend.next_result = "failed"
	check(dbg.purchase("travel_pass").message_key == "store.failed" and not ent.travel_pass, "failed: locked")
	dbg.backend.next_result = "pending"
	check(dbg.purchase("travel_pass").message_key == "store.pending" and not ent.travel_pass, "pending: stays locked until confirmed")
	dbg.backend.next_result = "ok"
	check(dbg.purchase("travel_pass").status == "ok" and ent.travel_pass and not ent.no_ads, "ok: only travel_pass unlocked")
	check(dbg.purchase("unknown_product").status == "failed", "unknown product rejected")
	check(TravelCatalog.can_play(SaveStore.new("user://t_store_unused.json"), "gyeongju_01", ent), "premium destination opens with the entitlement")

	print("[restore after reinstall]")
	var fresh := {"travel_pass": false, "no_ads": false}
	var again := Store.new(fresh, dbg.backend)  # same platform account, empty app state
	var rr := again.restore()
	check(rr.status == "ok" and fresh.travel_pass and not fresh.no_ads, "restore re-applies owned products")
	var empty := Store.new({"travel_pass": false, "no_ads": false}, Store.DebugBackend.new())
	check(empty.restore().message_key == "store.restored_none", "nothing to restore -> message")
	print("[debug-only grants]")
	check(not ("--debug-travel-pass" in OS.get_cmdline_user_args()), "test run has no debug grant flag")
	print("PASSED %d  FAILURES %d" % [passes, failures])
	quit(1 if failures > 0 else 0)
