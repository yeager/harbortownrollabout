extends Control

signal help_requested
signal jump_requested
signal brake_released
signal layout_changed

var steering := Node2D.new()
var walking := Node2D.new()
var pedals := Node2D.new()
var pedal_pictures: Array[TextureRect] = []
var pedal_touches := {}
var arm_captions: Array[Label] = []
var showing_arm_controls := false
var help_pad: TouchScreenButton
var jump_pad: TouchScreenButton
var safe_area := Rect2()

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(steering)
	add_child(walking)
	add_child(pedals)
	_add_pad(steering, Vector2(-84, 0), "◀", "pad_left")
	_add_pad(steering, Vector2(84, 0), "▶", "pad_right")
	_add_pad(walking, Vector2(0, -84), "▲", "pad_forward")
	_add_pad(walking, Vector2(0, 0), "▼", "pad_back")
	_add_pad(pedals, Vector2(-85, 0), "−", "pad_brake", preload("res://art/brake_pedal.svg"))
	_add_pad(pedals, Vector2(0, 0), "+", "pad_accelerate", preload("res://art/accelerator_pedal.svg"))
	help_pad = _add_pad(self, Vector2.ZERO, "✓", "")
	help_pad.name = "HelpPad"
	help_pad.pressed.connect(func(): help_requested.emit())
	help_pad.hide()
	jump_pad = _add_pad(self, Vector2.ZERO, "↑", "")
	jump_pad.name = "JumpPad"
	jump_pad.pressed.connect(func(): jump_requested.emit())
	jump_pad.hide()
	resized.connect(_position_pads)
	_position_pads()

func configure(on_foot: bool, driving: bool, can_steer: bool, can_help: bool, can_jump: bool, arm_controls: bool) -> void:
	steering.visible = on_foot or (driving and can_steer)
	walking.visible = on_foot
	pedals.visible = driving
	if showing_arm_controls != arm_controls:
		showing_arm_controls = arm_controls
		for picture in pedal_pictures:
			picture.visible = not arm_controls
		for caption in arm_captions:
			caption.visible = arm_controls
	help_pad.visible = can_help
	jump_pad.visible = can_jump

func _position_pads() -> void:
	var area := Rect2(Vector2.ZERO, size)
	if OS.get_name() in ["Android", "iOS"]:
		var window_size := Vector2(get_window().size)
		var safe_pixels := Rect2(DisplayServer.get_display_safe_area())
		if window_size.x > 0.0 and window_size.y > 0.0 and safe_pixels.has_area():
			var to_canvas := size / window_size
			var inset_area := area.intersection(Rect2(safe_pixels.position * to_canvas, safe_pixels.size * to_canvas))
			if inset_area.has_area():
				area = inset_area
	_position_pads_in(area)

func _position_pads_in(area: Rect2) -> void:
	if safe_area == area:
		return
	var release_pads := safe_area.has_area() and is_visible_in_tree()
	if release_pads:
		# Hiding the controls releases captured fingers before moving the pads.
		hide()
	safe_area = area
	var left := Vector2(area.position.x + 130, area.end.y - 105)
	steering.position = left
	walking.position = left
	pedals.position = Vector2(area.end.x - 62, left.y)
	help_pad.position = pedals.position - Vector2(0, 90)
	jump_pad.position = pedals.position
	if release_pads:
		show()
	layout_changed.emit()

func _add_pad(group: CanvasItem, center: Vector2, glyph: String, action_name: String, icon: Texture2D = null) -> TouchScreenButton:
	var pad := TouchScreenButton.new()
	if not action_name.is_empty():
		pad.name = action_name
	pad.position = center
	if not icon:
		pad.action = action_name
	var hitbox := RectangleShape2D.new()
	hitbox.size = Vector2(78, 78)
	pad.shape = hitbox
	group.add_child(pad)
	var face := Panel.new()
	face.position = -hitbox.size / 2
	face.size = hitbox.size
	face.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color("#162c3ce6")
	normal.border_color = Color("#c1d8e1")
	normal.set_border_width_all(2)
	normal.set_corner_radius_all(18)
	face.add_theme_stylebox_override("panel", normal)
	pad.add_child(face)
	if icon:
		var picture := TextureRect.new()
		picture.texture = icon
		picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
		picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		face.add_child(picture)
		picture.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		pedal_pictures.append(picture)
	var caption := Label.new()
	face.add_child(caption)
	caption.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	caption.mouse_filter = Control.MOUSE_FILTER_IGNORE
	caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	caption.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	caption.add_theme_font_size_override("font_size", 34)
	caption.text = glyph
	if icon:
		caption.hide()
		arm_captions.append(caption)
	if icon:
		pedal_touches[pad] = {"fingers": {}, "face": face}
		pad.visibility_changed.connect(func():
			if not pad.is_visible_in_tree():
				_release_pedal(pad)
		)
		pad.tree_exiting.connect(_release_pedal.bind(pad))
	else:
		pad.pressed.connect(func(): face.modulate = Color("#84d6ff"))
		pad.released.connect(func(): face.modulate = Color.WHITE)
	return pad

func _input(event: InputEvent) -> void:
	if not event is InputEventScreenTouch:
		return
	for pad: TouchScreenButton in pedal_touches:
		if not pad.is_visible_in_tree():
			continue
		var fingers: Dictionary = pedal_touches[pad].fingers
		if event.is_canceled() or not event.pressed:
			if fingers.erase(event.index) and fingers.is_empty():
				_set_pedal_pressed(pad, false)
		elif Rect2(-pad.shape.size / 2, pad.shape.size).has_point(
				pad.get_global_transform_with_canvas().affine_inverse() * event.position):
			if fingers.is_empty():
				_set_pedal_pressed(pad, true)
			fingers[event.index] = true
			get_viewport().set_input_as_handled()

func _set_pedal_pressed(pad: TouchScreenButton, pressed: bool) -> void:
	var face: Panel = pedal_touches[pad].face
	face.modulate = Color("#84d6ff") if pressed else Color.WHITE
	if pressed:
		Input.action_press(pad.name)
	else:
		Input.action_release(pad.name)
		if pad.name == &"pad_brake":
			brake_released.emit()

func has_held_pedal() -> bool:
	for state: Dictionary in pedal_touches.values():
		if not state.fingers.is_empty():
			return true
	return false

func _release_pedal(pad: TouchScreenButton) -> void:
	var fingers: Dictionary = pedal_touches[pad].fingers
	if not fingers.is_empty():
		fingers.clear()
		_set_pedal_pressed(pad, false)
