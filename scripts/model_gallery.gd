extends AcceptDialog
## On-demand inspection of static models, independent of the selected vehicle.

const Catalog := preload("res://scripts/vehicle_body_catalog.gd")
const Bodies := preload("res://scripts/local_vehicle_bodies.gd")

var bodies: Bodies
var keys := Catalog.DISPLAYS.keys()
var selector := OptionButton.new()
var view := SubViewport.new()
var picture := TextureRect.new()
var camera := Camera3D.new()
var pivot := Node3D.new()
var unavailable := Label.new()
var zoom := 1.0
var dimensions := Vector3.ZERO


func present(parent: Node, source: Bodies) -> void:
	bodies = source
	name = "ModelGallery"
	title = tr("3D models")
	get_ok_button().text = "Close"
	exclusive = true
	transient = true
	wrap_controls = false
	theme = parent.get_window().theme
	parent.add_child(self)
	var column := VBoxContainer.new()
	add_child(column)
	var row := HBoxContainer.new()
	column.add_child(row)
	_control(row, "←", "Previous model", _step.bind(-1))
	selector.fit_to_longest_item = false
	selector.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	# Several distinct models share the same translated vehicle type.
	for i in keys.size():
		selector.add_item("%02d / %02d    %s" % [i + 1, keys.size(), tr(Catalog.DISPLAYS[keys[i]])])
	selector.item_selected.connect(_select)
	row.add_child(selector)
	_control(row, "→", "Next model", _step.bind(1))
	_control(row, "−", "Zoom out", _magnify.bind(1.0 / 1.15))
	_control(row, "+", "Zoom in", _magnify.bind(1.15))
	_build_studio(column)
	var hint := Label.new()
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.text = "Drag to rotate. Scroll to zoom."
	hint.custom_minimum_size.x = 280
	hint.size.x = 280
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(hint)
	window_input.connect(_navigate)
	visibility_changed.connect(_on_visibility_changed)
	popup_centered_clamped(Vector2i(880, 600), .92)
	_select(0)


func _on_visibility_changed() -> void:
	if not visible:
		queue_free()


func _control(row: HBoxContainer, glyph: String, description: String, action: Callable) -> void:
	var button := Button.new()
	button.text = glyph
	button.tooltip_text = tr(description)
	button.accessibility_name = tr(description)
	button.custom_minimum_size = Vector2(48, 44)
	button.pressed.connect(action)
	row.add_child(button)


func _build_studio(column: VBoxContainer) -> void:
	view.own_world_3d = true
	view.render_target_update_mode = SubViewport.UPDATE_DISABLED
	view.msaa_3d = Viewport.MSAA_2X
	add_child(view)
	pivot.rotation_order = EULER_ORDER_XYZ
	view.add_child(pivot)
	view.add_child(camera)
	camera.position.z = 4.0
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	var studio := Environment.new()
	studio.background_mode = Environment.BG_COLOR
	studio.background_color = Color("#283947")
	studio.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	studio.ambient_light_color = Color("#e8f3ff")
	studio.ambient_light_energy = .58
	camera.environment = studio
	for angle in [-40, 135]:
		var light := DirectionalLight3D.new()
		light.rotation_degrees = Vector3(-38, angle, 0)
		light.light_energy = 1.15 if angle < 0 else .7
		view.add_child(light)
	picture.texture = view.get_texture()
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.size_flags_vertical = Control.SIZE_EXPAND_FILL
	picture.mouse_filter = Control.MOUSE_FILTER_STOP
	picture.mouse_default_cursor_shape = Control.CURSOR_DRAG
	picture.gui_input.connect(_orbit)
	picture.resized.connect(_frame_model)
	column.add_child(picture)
	unavailable.text = "Model unavailable"
	unavailable.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	unavailable.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	unavailable.mouse_filter = Control.MOUSE_FILTER_IGNORE
	picture.add_child(unavailable)
	unavailable.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


func _navigate(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and not selector.get_popup().visible:
		if event.keycode in [KEY_LEFT, KEY_RIGHT]:
			set_input_as_handled()
			_step(-1 if event.keycode == KEY_LEFT else 1)


func _step(direction: int) -> void:
	_select(posmod(selector.selected + direction, keys.size()))


func _select(index: int) -> void:
	selector.select(index)
	for previous in pivot.get_children():
		previous.free()
	pivot.transform = Transform3D.IDENTITY
	zoom = 1.0
	dimensions = Vector3.ZERO
	unavailable.show()
	var body := bodies._load_shell("display_" + keys[index])
	if body:
		pivot.add_child(body)
		# Imported node transforms may carry both orientation and unit conversion.
		var bounds := AABB()
		for part: MeshInstance3D in body.find_children("*", "MeshInstance3D", true, false):
			var box := part.global_transform * part.get_aabb()
			bounds = bounds.merge(box) if bounds.has_surface() else box
		if bounds.has_surface():
			body.position -= bounds.get_center()
			pivot.scale = Vector3.ONE * (2.0 / bounds.size.length())
			dimensions = bounds.size * pivot.scale.x
			pivot.rotation_degrees = Vector3(15, -32 if bounds.size.x > bounds.size.z else 58, 0)
			unavailable.hide()
		else:
			body.free()
	_frame_model()


func _frame_model() -> void:
	if picture.size.x < 2 or picture.size.y < 2:
		return
	view.size = Vector2i(picture.size)
	# Fit the entire horizontal orbit without zooming in and out at each turn.
	var pitch := pivot.rotation.x
	var span := Vector2(dimensions.x, dimensions.z).length()
	var height := dimensions.y * cos(pitch) + span * absf(sin(pitch))
	camera.size = 1.1 * maxf(height, 2.0 * picture.size.y / picture.size.x) / zoom
	view.render_target_update_mode = SubViewport.UPDATE_ONCE


func _magnify(factor: float) -> void:
	zoom = clampf(zoom * factor, .65, 4.0)
	_frame_model()


func _orbit(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			_magnify(1.15)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			_magnify(1.0 / 1.15)
	elif event is InputEventMouseMotion and event.button_mask & MOUSE_BUTTON_MASK_LEFT:
		_rotate_model(event.relative)
	elif event is InputEventScreenDrag:
		_rotate_model(event.relative)


func _rotate_model(delta: Vector2) -> void:
	pivot.rotation.y += delta.x * .01
	pivot.rotation.x = clampf(pivot.rotation.x + delta.y * .01, -1.5, 1.5)
	_frame_model()
