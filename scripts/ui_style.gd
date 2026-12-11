extends RefCounted
## Shared menu palette, control states and spacing. No per-frame work.

const TEXT := Color("#eef5f3")
const MUTED := Color("#b3c9cc")
const PANEL := Color("#152d38")
const RAISED := Color("#244450")
const OUTLINE := Color("#41616d")
const ACCENT := Color("#87e0c3")
const INK := Color("#102e32")
const FOCUS := Color("#ffdb8d")

static func surface(color: Color, radius := 12, padding := 14, outlined := true) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.set_corner_radius_all(radius)
	style.content_margin_left = padding
	style.content_margin_right = padding
	style.content_margin_top = 10
	style.content_margin_bottom = 10
	if outlined:
		style.set_border_width_all(1)
		style.border_color = OUTLINE
	return style

static func focus() -> StyleBoxFlat:
	var style := surface(Color.TRANSPARENT, 12, 0, false)
	style.draw_center = false
	style.set_border_width_all(3)
	style.border_color = FOCUS
	style.set_expand_margin_all(2)
	return style

static func panel() -> StyleBoxFlat:
	var style := surface(PANEL, 20, 24)
	style.content_margin_top = 22
	style.content_margin_bottom = 22
	style.shadow_color = Color(0.01, 0.025, 0.035, .3)
	style.shadow_size = 12
	style.shadow_offset = Vector2(0, 5)
	return style

static func _buttons(theme: Theme, type: StringName, normal: Color, hover: Color, pressed: Color, text: Color, selected_text: Color) -> void:
	for state in ["normal", "hover", "pressed", "hover_pressed", "disabled"]:
		var color := normal
		if state == "hover": color = hover
		elif state in ["pressed", "hover_pressed"]: color = pressed
		elif state == "disabled": color = Color("#20343e")
		theme.set_stylebox(state, type, surface(color))
		theme.set_color("font_" + ("color" if state == "normal" else state + "_color"), type,
			MUTED.darkened(.25) if state == "disabled" else selected_text if state in ["pressed", "hover_pressed"] else text)
	theme.set_color("font_focus_color", type, text)
	theme.set_stylebox("focus", type, focus())
	theme.set_constant("h_separation", type, 10)
	theme.set_font_size("font_size", type, 17)

static func create() -> Theme:
	var theme := Theme.new()
	theme.default_font_size = 17
	_buttons(theme, &"Button", RAISED, Color("#315965"), ACCENT, TEXT, INK)
	_buttons(theme, &"OptionButton", RAISED, Color("#315965"), Color("#315965"), TEXT, TEXT)
	theme.set_type_variation(&"PrimaryAction", &"Button")
	_buttons(theme, &"PrimaryAction", ACCENT, Color("#a3ecd4"), Color("#65bda2"), INK, INK)
	theme.set_type_variation(&"DangerAction", &"Button")
	_buttons(theme, &"DangerAction", Color("#993b48"), Color("#b44b58"), Color("#7f303d"), TEXT, TEXT)
	for type in ["Label", "RichTextLabel", "CheckButton", "CheckBox"]:
		theme.set_color("font_color" if type != "RichTextLabel" else "default_color", type, TEXT)
	for type in ["CheckButton", "CheckBox"]:
		_buttons(theme, type, PANEL, RAISED, RAISED, TEXT, TEXT)
		for state in ["normal", "disabled"]:
			theme.set_stylebox(state, type, surface(Color.TRANSPARENT, 10, 10, false))
	for type in ["VBoxContainer", "HBoxContainer"]:
		theme.set_constant("separation", type, 10)
	theme.set_constant("h_separation", "GridContainer", 12)
	theme.set_constant("v_separation", "GridContainer", 10)
	theme.set_stylebox("panel", "PanelContainer", panel())
	theme.set_stylebox("panel", "AcceptDialog", panel())
	theme.set_constant("buttons_min_width", "AcceptDialog", 120)
	theme.set_constant("buttons_min_height", "AcceptDialog", 48)
	theme.set_constant("buttons_separation", "AcceptDialog", 12)
	theme.set_font_size("title_font_size", "Window", 18)
	theme.set_color("title_color", "Window", TEXT)
	theme.set_color("title_unfocused_color", "Window", MUTED)
	for state in ["embedded_border", "embedded_unfocused_border"]:
		var border := panel()
		border.expand_margin_top = 36
		theme.set_stylebox(state, "Window", border)
	theme.set_stylebox("panel", "TabContainer", surface(PANEL, 12, 18))
	for type in ["TabBar", "TabContainer"]:
		for state in ["tab_unselected", "tab_hovered", "tab_selected", "tab_disabled"]:
			theme.set_stylebox(state, type, surface(RAISED if state == "tab_selected" else PANEL, 10, 16, false))
		theme.set_color("font_selected_color", type, ACCENT)
		theme.set_color("font_unselected_color", type, MUTED)
		theme.set_color("font_hovered_color", type, TEXT)
		theme.set_stylebox("tab_focus", type, focus())
	theme.set_stylebox("normal", "LineEdit", surface(Color("#102631")))
	theme.set_stylebox("focus", "LineEdit", focus())
	theme.set_color("font_color", "LineEdit", TEXT)
	theme.set_color("font_placeholder_color", "LineEdit", MUTED)
	theme.set_color("caret_color", "LineEdit", ACCENT)
	theme.set_color("selection_color", "LineEdit", Color("#35665e"))
	for type in ["PopupMenu", "TooltipPanel"]:
		theme.set_stylebox("panel", type, panel())
	theme.set_color("font_color", "PopupMenu", TEXT)
	theme.set_color("font_hover_color", "PopupMenu", INK)
	theme.set_stylebox("hover", "PopupMenu", surface(ACCENT, 8, 10, false))
	theme.set_color("font_color", "TooltipLabel", TEXT)
	theme.set_constant("v_separation", "PopupMenu", 12)
	for type in ["HScrollBar", "VScrollBar"]:
		theme.set_stylebox("scroll", type, surface(Color("#102631"), 5, 3, false))
		theme.set_stylebox("scroll_focus", type, focus())
		for state in ["grabber", "grabber_highlight", "grabber_pressed"]:
			theme.set_stylebox(state, type, surface(OUTLINE if state == "grabber" else ACCENT, 5, 3, false))
	for type in ["MenuTitle", "SectionTitle", "MutedText"]:
		theme.set_type_variation(type, &"Label")
		theme.set_font_size("font_size", type, 30 if type == "MenuTitle" else 20 if type == "SectionTitle" else 16)
		theme.set_color("font_color", type, TEXT if type == "MenuTitle" else ACCENT if type == "SectionTitle" else MUTED)
	return theme
