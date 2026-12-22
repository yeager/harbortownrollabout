extends Control
## Two content-sized HUD islands. Layout work is coalesced after UI changes.

const Palette = preload("res://scripts/ui_style.gd")
const PADDING := 12.0
const GAP := 10.0

var left_panel := PanelContainer.new()
var right_panel := PanelContainer.new()
var logo: TextureRect
var mission: Label
var wallet: Label
var pause: Button
var actions: Array[Button] = []
var action_minimum_widths := {}
var layout_pending := false
var layout_passes := 0

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	offset_left = 22
	offset_right = -22
	offset_top = 18
	get_viewport().size_changed.connect(_queue_layout)
	resized.connect(_queue_layout)

func setup(brand: TextureRect, status: Label, money: Label, pause_action: Button, controls: Array[Button]) -> void:
	logo = brand
	mission = status
	wallet = money
	pause = pause_action
	actions = controls
	left_panel.name = "LeftPanel"
	right_panel.name = "RightPanel"
	for panel in [left_panel, right_panel]:
		panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
		panel.add_theme_stylebox_override("panel", Palette.surface(Color(.055,.09,.11,.94),18,int(PADDING)))
		add_child(panel)
		panel.minimum_size_changed.connect(_queue_layout)
		panel.resized.connect(_queue_layout)
	var left := VBoxContainer.new()
	left.mouse_filter = Control.MOUSE_FILTER_IGNORE
	left.add_theme_constant_override("separation", 4)
	left_panel.add_child(left)
	logo.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	left.add_child(logo)
	mission.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	mission.mouse_filter = Control.MOUSE_FILTER_IGNORE
	left.add_child(mission)
	var right := VBoxContainer.new()
	right.mouse_filter = Control.MOUSE_FILTER_IGNORE
	right.add_theme_constant_override("separation", 6)
	right_panel.add_child(right)
	var summary := HBoxContainer.new()
	summary.mouse_filter = Control.MOUSE_FILTER_IGNORE
	summary.add_theme_constant_override("separation", int(GAP))
	right.add_child(summary)
	wallet.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	wallet.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	wallet.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	wallet.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	wallet.mouse_filter = Control.MOUSE_FILTER_IGNORE
	summary.add_child(wallet)
	summary.add_child(pause)
	var flow := HFlowContainer.new()
	flow.name = "Actions"
	flow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	flow.alignment = FlowContainer.ALIGNMENT_END
	flow.add_theme_constant_override("h_separation", 8)
	flow.add_theme_constant_override("v_separation", 6)
	right.add_child(flow)
	for action in actions:
		action_minimum_widths[action] = action.custom_minimum_size.x
		action.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		action.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
		flow.add_child(action)
	for control in [mission, wallet, pause] + actions:
		control.minimum_size_changed.connect(_queue_layout)
		control.visibility_changed.connect(_queue_layout)
	_queue_layout()

func set_large_text(enabled: bool) -> void:
	mission.add_theme_font_size_override("font_size", 26 if enabled else 20)
	wallet.add_theme_font_size_override("font_size", 22 if enabled else 17)
	for button in actions + [pause]:
		button.add_theme_font_size_override("font_size", 22 if enabled else 17)
	_queue_layout()

func _text_width(label: Label) -> float:
	return label.get_theme_font("font").get_string_size(label.atr(label.text), HORIZONTAL_ALIGNMENT_LEFT,
		-1, label.get_theme_font_size("font_size")).x

func _queue_layout() -> void:
	if layout_pending or not is_instance_valid(mission) or not is_inside_tree():
		return
	layout_pending = true
	_layout.call_deferred()

func _layout() -> void:
	layout_pending = false
	layout_passes += 1
	var available := maxf(size.x, 1.0)
	var left_width := minf(maxf(logo.custom_minimum_size.x, _text_width(mission)) + PADDING * 2,
		minf(380, available * .34))
	var right_content := _text_width(wallet) + pause.get_combined_minimum_size().x + GAP
	var actions_width := 0.0
	var action_count := 0
	for action in actions:
		var word_width := 0.0
		var font := action.get_theme_font("font")
		for word in action.atr(action.text).split(" ", false):
			word_width = maxf(word_width, font.get_string_size(word, HORIZONTAL_ALIGNMENT_LEFT, -1,
				action.get_theme_font_size("font_size")).x)
		var padding := action.get_theme_stylebox("normal").get_minimum_size().x
		action.custom_minimum_size.x = minf(maxf(action_minimum_widths[action], ceilf(word_width + padding) + 2),
			minf(470, available * .40) - PADDING * 2)
		if action.visible:
			actions_width += action.get_combined_minimum_size().x
			action_count += 1
	if action_count > 1:
		actions_width += (action_count - 1) * 8
	var right_width := minf(maxf(right_content, actions_width) + PADDING * 2, minf(470, available * .40))
	left_panel.position = Vector2.ZERO
	left_panel.size = Vector2(left_width, left_panel.get_combined_minimum_size().y)
	right_panel.size = Vector2(right_width, right_panel.get_combined_minimum_size().y)
	right_panel.position = Vector2(available - right_panel.size.x, 0)
	size.y = maxf(left_panel.size.y, right_panel.size.y)
