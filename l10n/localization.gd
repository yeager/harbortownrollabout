extends RefCounted

const SOURCE := "en"

static func load_catalogs() -> void:
	for file in ResourceLoader.list_directory("res://l10n"):
		if file.get_extension() == "po":
			var catalog := load("res://l10n/" + file) as Translation
			if catalog != null:
				TranslationServer.add_translation(catalog)

static func locales() -> PackedStringArray:
	var result := TranslationServer.get_loaded_locales()
	if not SOURCE in result:
		result.append(SOURCE)
	result.sort()
	return result

static func variants(locale: String) -> PackedStringArray:
	var full := TranslationServer.standardize_locale(locale)
	var base := full.get_slice("_", 0)
	return PackedStringArray([full]) if full == base else PackedStringArray([full, base])

static func media(pattern: String, locale: String) -> Resource:
	for variant in variants(locale):
		var path := pattern % variant
		if ResourceLoader.exists(path):
			return load(path)
	return null

# These recordings are station announcements rather than songs.
const STATION_ANNOUNCEMENTS := {
	"de": "Hafenradio (DE).mp3",
	"es": "Radio del Puerto (ES).mp3",
	"fr": "Radio du Port (FR).mp3",
	"nb": "Havneradioen (NB).mp3",
	"fi": "Satamaradio (FI).mp3",
}

static func station_announcement(locale: String) -> String:
	for code in variants(locale):
		if STATION_ANNOUNCEMENTS.has(code):
			return STATION_ANNOUNCEMENTS[code]
	return ""

static func grouped_integer(value: int, locale: String) -> String:
	var digits := str(value)
	var sign_prefix := "-" if value < 0 else ""
	digits = digits.trim_prefix("-")
	var language := TranslationServer.standardize_locale(locale).get_slice("_", 0)
	# CLDR decimal grouping for the game's supported languages.
	var separator: String = {"de": ".", "es": ".", "fi": "\u00a0", "fr": "\u202f", "nb": "\u00a0", "sv": "\u00a0"}.get(language, ",")
	var minimum_digits := 5 if language == "es" else 4
	if digits.length() < minimum_digits:
		return sign_prefix + digits
	for index in range(digits.length() - 3, 0, -3):
		digits = digits.insert(index, separator)
	return sign_prefix + digits

static func radio_title_and_language(file: String) -> PackedStringArray:
	var title := file.get_basename()
	var start := title.rfind(" (")
	if start >= 0 and title.ends_with(")"):
		var tag := title.substr(start + 2, title.length() - start - 3)
		var parts := tag.replace("-", "_").split("_")
		var language := parts[0].to_lower()
		if language in TranslationServer.get_all_languages():
			if parts.size() == 1:
				return PackedStringArray([title.left(start), language])
			if parts.size() == 2 and parts[1].to_upper() in TranslationServer.get_all_countries():
				return PackedStringArray([title.left(start), language + "_" + parts[1].to_upper()])
	return PackedStringArray([title, SOURCE])

static func radio_tracks(locale: String) -> PackedStringArray:
	var by_locale := {}
	var announcements := STATION_ANNOUNCEMENTS.values()
	for file in ResourceLoader.list_directory("res://audio/radio"):
		if file.get_extension() != "mp3" or file in announcements: continue
		var code := radio_title_and_language(file)[1]
		if not by_locale.has(code): by_locale[code] = []
		by_locale[code].append(file)
	for variant in variants(locale):
		if by_locale.has(variant): return PackedStringArray(by_locale[variant])
	return PackedStringArray(by_locale.get(SOURCE, []))

const SETTINGS_PATH := "user://preferences.cfg"

static func apply_language(preference: String, system_locale := OS.get_locale()) -> void:
	var available := locales()
	for choice in [preference, system_locale]:
		if str(choice).strip_edges().is_empty(): continue
		for candidate in variants(str(choice).strip_edges()):
			if candidate in available:
				TranslationServer.set_locale(candidate)
				return
	TranslationServer.set_locale(SOURCE)

static func logo(locale: String) -> Texture2D:
	var localized := media("res://branding/rollabout-%s.png", locale) as Texture2D
	return localized if localized else preload("res://branding/rollabout-en.png")
