class_name SaveStore
extends RefCounted
## Local progress: cleared stages, unlocked album entries, settings. JSON in user://.
## Keys: cleared {stage_id: {at}} (also the per-stage postcards), album {destination_id: {at,
## first_stage}} (first clear of a destination, kept as before), last_played (stage id, "" = none),
## settings, seen {postcard stage_id: true} (Phase 6: postcards opened in the album; a collected
## postcard not in seen shows NEW). Older saves without a key load with its default; purchases are
## NOT stored here.
##
## Phase 6 robustness: save_data writes `<path>.tmp` first and only then replaces the save, keeping
## the previous file as `<path>.bak`. An app killed mid-write leaves either the old or the new save,
## never a half file. load_data falls back to .bak (then .tmp) when the main file is missing or does
## not parse; `recovered_from` tells which one was used (tests / report).

const VERSION := 1

var path := "user://save.json"
var data := {}
var recovered_from := ""   # "" = main file (or fresh), "bak" / "tmp" = recovered


func _init(p_path := "user://save.json") -> void:
	path = p_path
	data = _defaults()


static func _defaults() -> Dictionary:
	return {"version": VERSION, "cleared": {}, "album": {}, "last_played": "",
		"settings": {"resolution": 128, "sound": true}, "seen": {}}


func load_data() -> void:
	data = _defaults()
	recovered_from = ""
	var parsed: Variant = _read(path)
	if not parsed is Dictionary:
		for alt in ["bak", "tmp"]:
			parsed = _read(path + "." + alt)
			if parsed is Dictionary:
				recovered_from = alt
				push_warning("SaveStore: %s unreadable, recovered from .%s" % [path, alt])
				break
	if parsed is Dictionary:
		for k in data:
			if parsed.has(k) and typeof(parsed[k]) == typeof(data[k]):
				if data[k] is Dictionary:
					data[k].merge(parsed[k], true)
				else:
					data[k] = parsed[k]
		if not parsed.has("seen"):
			# Saves from before Phase 6: postcards already collected are not "new".
			for sid in data.cleared:
				data.seen[sid] = true


static func _read(p: String) -> Variant:
	if not FileAccess.file_exists(p):
		return null
	var text := FileAccess.get_file_as_string(p)
	if text.strip_edges() == "":
		return null
	return JSON.parse_string(text)


func save_data() -> bool:
	var tmp := path + ".tmp"
	var f := FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		push_error("SaveStore: cannot write %s (%s)" % [tmp, FileAccess.get_open_error()])
		return false
	f.store_string(JSON.stringify(data, "\t"))
	f.flush()
	var ok := f.get_error() == OK
	f.close()
	if not ok:
		push_error("SaveStore: write error on %s" % tmp)
		return false
	# Replace: main -> .bak, .tmp -> main. A crash between the two renames leaves .bak (+ .tmp).
	var bak := path + ".bak"
	if FileAccess.file_exists(path):
		if FileAccess.file_exists(bak):
			DirAccess.remove_absolute(bak)
		DirAccess.rename_absolute(path, bak)
	var err := DirAccess.rename_absolute(tmp, path)
	if err != OK:
		push_error("SaveStore: cannot move %s into place (%s)" % [tmp, err])
		return false
	return true


func mark_cleared(stage_id: String, destination_id: String) -> void:
	var now := int(Time.get_unix_time_from_system())
	if not data.cleared.has(stage_id):
		data.cleared[stage_id] = {"at": now}
	if not data.album.has(destination_id):
		data.album[destination_id] = {"at": now, "first_stage": stage_id}
	save_data()


func is_cleared(stage_id: String) -> bool:
	return data.cleared.has(stage_id)


func is_unlocked(destination_id: String) -> bool:
	return data.album.has(destination_id)


## Phase 6 album: a collected postcard is "new" until it has been opened in the album.
func is_new_postcard(stage_id: String) -> bool:
	return data.cleared.has(stage_id) and not data.seen.has(stage_id)


func mark_seen(stage_id: String) -> void:
	if data.seen.has(stage_id) or not data.cleared.has(stage_id):
		return
	data.seen[stage_id] = true
	save_data()


func new_postcard_count() -> int:
	var n := 0
	for sid in data.cleared:
		if not data.seen.has(sid):
			n += 1
	return n


func last_played() -> String:
	return str(data.get("last_played", ""))


func set_last_played(stage_id: String) -> void:
	if data.last_played == stage_id:
		return
	data.last_played = stage_id
	save_data()


func clear_time(stage_id: String) -> int:
	return int(data.cleared.get(stage_id, {}).get("at", 0))


func get_setting(key: String, default: Variant = null) -> Variant:
	return data.settings.get(key, default)


func set_setting(key: String, value: Variant) -> void:
	data.settings[key] = value
	save_data()
