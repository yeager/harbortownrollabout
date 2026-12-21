extends AudioStreamPlayer

const Languages := preload("res://l10n/localization.gd")
const THEME_PATH := "res://audio/theme/%s.mp3"
var selected_language := ""
var application_suspended := false
var pending_theme := false
var fade_out: Tween

func _exit_tree() -> void:
	if fade_out and fade_out.is_valid():
		fade_out.kill()
	_clear_theme()

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_APPLICATION_RESUMED:
		application_suspended = what == NOTIFICATION_APPLICATION_PAUSED
		stream_paused = application_suspended
		if not application_suspended and pending_theme:
			pending_theme = false
			play()

func show_menu(locale: String) -> void:
	var language := TranslationServer.standardize_locale(locale)
	if language == selected_language:
		return
	selected_language = language
	if fade_out and fade_out.is_valid():
		fade_out.kill()
	stop()
	stream = Languages.media(THEME_PATH, language) as AudioStreamMP3
	pending_theme = stream != null and application_suspended
	if stream:
		volume_db = -12.0
		if not pending_theme:
			play()

func leave_menu(immediate := false) -> void:
	if selected_language.is_empty() and not immediate:
		return
	selected_language = ""
	pending_theme = false
	if fade_out and fade_out.is_valid():
		fade_out.kill()
	if immediate or application_suspended or not playing:
		_clear_theme()
		return
	fade_out = create_tween()
	fade_out.tween_property(self, "volume_db", -48.0, .35)
	fade_out.tween_callback(_clear_theme)

func _clear_theme() -> void:
	stop()
	stream = null
