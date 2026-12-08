class_name Loc
extends RefCounted
## Localization (Phase 4). Uses Godot's TranslationServer: at start-up every
## data/i18n/<locale>.json (UI strings, key -> text) is turned into a Translation, so tr() and
## TranslationServer.translate() work everywhere. Content names (destinations, countries,
## continents, stages, puzzle subjects) come from data/i18n/content.<locale>.json; Korean content
## comes from the data files themselves (name_ko, country_ko, ...), which stay the source of truth.
##
## Adding a language: add data/i18n/<locale>.json (+ content.<locale>.json) and the locale to
## LANGUAGES. Nothing else changes. Missing keys fall back to English, then Korean, then the key;
## missing content names (a place, a stage) fall back to English content, then the Korean data.
## Phase 6: 15 languages. The texts other than ko / en are generated from tools/i18n/ sources
## (tools/i18n/build_i18n.py) and still need a native speaker's review.
## Fonts: the UI uses Godot's default font with system fallback (ThemeDB.fallback_font). Scripts it
## lacks (Hangul, CJK, Thai) come from the device's fonts; see the Phase 6 report for the font plan.
## Stage ids, save keys and data ids never depend on the language.

const LANGUAGES := ["ko", "en", "ja", "zh_CN", "zh_TW", "es", "fr", "de", "pt", "it", "ru", "id", "th", "vi", "tr"]
const PLANNED := []
const NAMES := {"ko": "한국어", "en": "English", "ja": "日本語", "zh_CN": "简体中文", "zh_TW": "繁體中文",
	"es": "Español", "fr": "Français", "de": "Deutsch", "pt": "Português", "it": "Italiano",
	"ru": "Русский", "id": "Bahasa Indonesia", "th": "ไทย", "vi": "Tiếng Việt", "tr": "Türkçe"}

static var _lang := ""
static var _content := {}      # locale -> content dict
static var _loaded := false


static func _load_all() -> void:
	if _loaded:
		return
	_loaded = true
	for loc in LANGUAGES + PLANNED:
		var path := "res://data/i18n/%s.json" % loc
		if not FileAccess.file_exists(path):
			continue
		var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
		if not d is Dictionary:
			push_error("Loc: bad %s" % path)
			continue
		var t := Translation.new()
		t.locale = loc
		for k in d:
			if not str(k).begins_with("_"):
				t.add_message(StringName(k), str(d[k]))
		TranslationServer.add_translation(t)
		var cpath := "res://data/i18n/content.%s.json" % loc
		if FileAccess.file_exists(cpath):
			var c: Variant = JSON.parse_string(FileAccess.get_file_as_string(cpath))
			_content[loc] = c if c is Dictionary else {}


## Language for a saved setting ("" = follow the system language when supported, else English).
static func resolve(saved: String) -> String:
	if saved in LANGUAGES:
		return saved
	return from_locale(OS.get_locale())


## Device locale ("zh_TW", "pt_BR", "in_ID", "ko_KR"...) -> one of LANGUAGES ("en" when unknown).
static func from_locale(locale: String) -> String:
	var l := locale.replace("-", "_")
	var lang := l.get_slice("_", 0).to_lower()
	var region := l.get_slice("_", 1).to_upper() if l.contains("_") else ""
	if lang == "zh":
		# Traditional script: Taiwan, Hong Kong, Macau, or an explicit Hant tag.
		return "zh_TW" if region in ["TW", "HK", "MO", "HANT"] or l.to_lower().contains("hant") else "zh_CN"
	if lang == "in":   # old Android code for Indonesian
		lang = "id"
	return lang if lang in LANGUAGES else "en"


static func setup(saved: String) -> void:
	_load_all()
	set_language(resolve(saved))


static func set_language(loc: String) -> void:
	_load_all()
	_lang = loc if loc in LANGUAGES else "en"
	TranslationServer.set_locale(_lang)


static func lang() -> String:
	if _lang == "":
		setup("")
	return _lang


static func is_ko() -> bool:
	return lang() == "ko"


## UI text by key; `args` fill %s / %d placeholders.
static func t(key: String, args: Variant = null) -> String:
	lang()
	var s := String(TranslationServer.translate(StringName(key)))
	if s == key:  # missing in this locale: English, then Korean
		for fb in ["en", "ko"]:
			var tr := TranslationServer.get_translation_object(fb)
			if tr != null:
				var m := String(tr.get_message(StringName(key)))
				if m != "":
					s = m
					break
	if args == null:
		return s
	return s % (args if args is Array else [args])


static func _c(section: String, id: String) -> Variant:
	var c: Dictionary = _content.get(lang(), {})
	var v: Variant = c.get(section, {}).get(id, null)
	if v == null and lang() != "en":
		v = _content.get("en", {}).get(section, {}).get(id, null)   # Phase 6: English before Korean
	return v


## Destination display name (catalog id).
static func dest(id: String) -> String:
	var v: Variant = _c("destinations", id)
	if v is Array and v.size() > 0 and not is_ko():
		return str(v[0])
	return str(TravelCatalog.destination(id).get("name_ko", StageLoader.destinations().get(id, {}).get("name_ko", id)))


static func country(id: String) -> String:
	var v: Variant = _c("destinations", id)
	if v is Array and v.size() > 1 and not is_ko():
		return str(v[1])
	return str(TravelCatalog.destination(id).get("country_ko", ""))


## Catalog landmark line of a destination ("경복궁").
static func landmark(id: String) -> String:
	var v: Variant = _c("destinations", id)
	if v is Array and v.size() > 2 and not is_ko():
		return str(v[2])
	return str(TravelCatalog.destination(id).get("subject_ko", ""))


static func continent(cid: String) -> String:
	var v: Variant = _c("continents", cid)
	if v != null and not is_ko():
		return str(v)
	return str(TravelCatalog.continent(cid).get("name_ko", cid))


## Full stage name ("하와이 1 · 첫 해변" / "Hawaii 1 · First Beach").
static func stage_name(sid: String) -> String:
	var v: Variant = _c("stages", sid)
	if v != null and not is_ko():
		return "%s %d · %s" % [dest(str(TravelCatalog.split_stage_id(sid).get("destination", ""))),
			int(TravelCatalog.split_stage_id(sid).get("n", 0)), str(v)]
	return str(StageLoader.get_stage(sid).get("name_ko", sid))


## Short stage title ("첫 해변").
static func stage_title(sid: String) -> String:
	var v: Variant = _c("stages", sid)
	if v != null and not is_ko():
		return str(v)
	var name := str(StageLoader.get_stage(sid).get("name_ko", ""))
	var at := name.rfind("·")
	return name.substr(at + 1).strip_edges() if at >= 0 else name


## Puzzle object name from its Korean data name ("야자수" -> "Palm Tree").
static func subject(ko: String) -> String:
	if ko == "" or is_ko():
		return ko
	var v: Variant = _c("subjects", ko)
	return str(v) if v != null else ko


## Keys of `ko_file` missing from `locale` (tests / translation coverage).
static func missing_keys(locale: String) -> Array:
	_load_all()
	var base: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/i18n/ko.json"))
	var other: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/i18n/%s.json" % locale))
	var out := []
	if base is Dictionary and other is Dictionary:
		for k in base:
			if not str(k).begins_with("_") and not other.has(k):
				out.append(k)
	return out
