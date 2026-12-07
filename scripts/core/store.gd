class_name Store
extends RefCounted
## In-app purchase service (Phase 4 structure). The game talks only to this class; a platform
## backend does the real work. Today no billing plugin is installed, so release builds use the
## "none" backend (store unavailable: nothing can be bought, nothing is unlocked). Debug builds can
## pass `-- --debug-store` for the "debug" backend, which simulates purchase results so the flow
## and UI can be tested; it never runs in release builds.
##
## Entitlements are NOT saved in the save file (policy kept from Phase 1): on each start the
## backend's purchase records (Google Play Billing queryPurchases / StoreKit) are the source of
## truth, which also covers reinstalls. A future Google Play backend must acknowledge purchases
## and only grant after the purchase state is PURCHASED (pending stays locked).
##
## Results: {"status": "ok"|"cancelled"|"failed"|"pending"|"unavailable", "product": id, "message_key": ...}

const PRODUCTS_PATH := "res://data/products.json"

signal entitlements_changed

var backend: Object = null           # an object with available(), purchase(id), restore() -> results
var entitlements: Dictionary         # shared with App.entitlements (same Dictionary)
var _products := {}


func _init(p_entitlements: Dictionary, p_backend: Object = null) -> void:
	entitlements = p_entitlements
	backend = p_backend if p_backend != null else NoneBackend.new()
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(PRODUCTS_PATH))
	if d is Dictionary:
		for p in d.get("products", []):
			_products[str(p.id)] = p


static func for_build(p_entitlements: Dictionary, debug_build: bool, args: PackedStringArray) -> Store:
	if debug_build and "--debug-store" in args:
		return Store.new(p_entitlements, DebugBackend.new())
	return Store.new(p_entitlements, NoneBackend.new())


func products() -> Dictionary:
	return _products


func available() -> bool:
	return backend.available()


## Buys `product_id`; on "ok" turns its entitlement on. Unknown product -> "failed".
func purchase(product_id: String) -> Dictionary:
	if not _products.has(product_id):
		return {"status": "failed", "product": product_id, "message_key": "store.failed"}
	if not available():
		return {"status": "unavailable", "product": product_id, "message_key": "store.unavailable"}
	var r: Dictionary = backend.purchase(product_id)
	if r.status == "ok":
		_grant(product_id)
	r["message_key"] = {"ok": "", "cancelled": "store.cancelled", "pending": "store.pending",
		"unavailable": "store.unavailable"}.get(r.status, "store.failed")
	r["product"] = product_id
	return r


## Re-applies every owned product (start-up, reinstall, "구매 복원").
func restore() -> Dictionary:
	if not available():
		return {"status": "unavailable", "owned": [], "message_key": "store.unavailable"}
	var owned: Array = backend.restore()
	for pid in owned:
		_grant(str(pid))
	return {"status": "ok", "owned": owned, "message_key": "store.restored" if not owned.is_empty() else "store.restored_none"}


func _grant(product_id: String) -> void:
	var key := str(_products.get(product_id, {}).get("entitlement", ""))
	if key != "" and not bool(entitlements.get(key, false)):
		entitlements[key] = true
		entitlements_changed.emit()


## No billing plugin: nothing to buy or restore.
class NoneBackend:
	func available() -> bool:
		return false

	func purchase(_id: String) -> Dictionary:
		return {"status": "unavailable"}

	func restore() -> Array:
		return []


## Debug only: `next_result` decides the next purchase outcome (tests / --debug-store); owned
## products survive a simulated "reinstall" (restore) inside the run, never on disk.
class DebugBackend:
	var next_result := "ok"
	var owned: Array = []

	func available() -> bool:
		return true

	func purchase(id: String) -> Dictionary:
		var r := next_result
		if r == "ok" and not owned.has(id):
			owned.append(id)
		return {"status": r}

	func restore() -> Array:
		return owned.duplicate()


## Ads (Phase 4 structure): no SDK is installed and data/products.json ads.enabled is false, so
## this never shows anything. When an SDK exists, it is called only through should_show().
static func ads_should_show(entitlements: Dictionary) -> bool:
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(PRODUCTS_PATH))
	var enabled := d is Dictionary and bool(d.get("ads", {}).get("enabled", false))
	return enabled and not bool(entitlements.get("no_ads", false))
