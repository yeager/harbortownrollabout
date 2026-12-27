extends Node3D
## Standalone district viewer. Local +X is east and -Z is north.

signal close_requested

const CENTRE := Vector3(56, 5, -46)
const ENTRANCE := Vector3(10.12, 7.6, 5.78)
const CREDIT := "© OpenStreetMap contributors · ODbL 1.0 · openstreetmap.org/copyright"
const MIN_HEIGHT := 1.6
const MAX_DISTANCE := 540.0
const MAX_PITCH := deg_to_rad(87.0)

@onready var camera: Camera3D = $Camera3D
var distance := 0.0

func _ready() -> void:
	# Keep the custom entrance and its building on the full shadow path.
	var silhouettes := $District.find_child("Block silhouettes", true, false) as MeshInstance3D
	if silhouettes:
		silhouettes.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
		for block: MeshInstance3D in $District.find_children("Block *", "MeshInstance3D", true, false):
			if block != silhouettes and block.name != "Block 43024387":
				block.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_build_skyline()
	_build_overlay()
	show_overview()

func show_overview() -> void:
	camera.fov = 58
	_frame(CENTRE, Vector3(-97, 225, 129))

func show_entrance() -> void:
	camera.fov = 70
	# The outward normal of the long street wall points north-east.
	_frame(ENTRANCE, Vector3(7.85, -4.4, -12.0))

func _frame(centre: Vector3, offset: Vector3) -> void:
	camera.position = centre + offset
	camera.look_at(centre)
	distance = offset.length()

func _move_camera(offset: Vector3) -> void:
	camera.position = (camera.position + offset).clamp(
		Vector3(-520, MIN_HEIGHT, -610), Vector3(630, 545, 520))

func _rotate_camera(motion: Vector2, orbit: bool) -> void:
	var pivot := camera.position - camera.basis.z * distance
	var limit := MAX_PITCH
	if orbit:
		limit = minf(limit, asin(clampf((pivot.y - MIN_HEIGHT) / distance, -1.0, 1.0)))
	camera.rotation.x = clampf(camera.rotation.x - motion.y * .004, -MAX_PITCH, limit)
	camera.rotation.y -= motion.x * .004
	if orbit:
		_move_camera(pivot + camera.basis.z * distance - camera.position)

func _zoom(factor: float) -> void:
	var next := clampf(distance * factor, 1.0, MAX_DISTANCE)
	_move_camera(camera.basis.z * (next - distance))
	distance = next

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		if event.button_mask & MOUSE_BUTTON_MASK_LEFT:
			_rotate_camera(event.relative, true)
		elif event.button_mask & MOUSE_BUTTON_MASK_RIGHT:
			_rotate_camera(event.relative, false)
	elif event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			_zoom(.84)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			_zoom(1.0 / .84)
	elif event is InputEventKey and event.pressed:
		match event.keycode:
			KEY_HOME, KEY_1: show_overview()
			KEY_2: show_entrance()
			KEY_EQUAL, KEY_PLUS, KEY_KP_ADD: _zoom(.84)
			KEY_MINUS, KEY_KP_SUBTRACT: _zoom(1.0 / .84)
			KEY_ESCAPE: _request_close()

func _request_close() -> void:
	get_viewport().set_input_as_handled()
	if get_tree().current_scene == self:
		get_tree().quit()
	else:
		close_requested.emit()

func _process(delta: float) -> void:
	var right := int(Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT)) \
		- int(Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT))
	var forward := int(Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP)) \
		- int(Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN))
	var rise := int(Input.is_key_pressed(KEY_E)) - int(Input.is_key_pressed(KEY_Q))
	if right == 0 and forward == 0 and rise == 0:
		return
	var direction := camera.basis.x * right - camera.basis.z * forward + Vector3.UP * rise
	var speed := clampf(camera.position.y * .6, 5.0, 72.0)
	if Input.is_key_pressed(KEY_SHIFT):
		speed *= 3.0
	_move_camera(direction.normalized() * speed * delta)

func _build_overlay() -> void:
	var hud := CanvasLayer.new()
	add_child(hud)
	var controls := HBoxContainer.new()
	hud.add_child(controls)
	controls.position = Vector2(16, 16)
	controls.add_theme_constant_override("separation", 8)
	var background := StyleBoxFlat.new()
	background.bg_color = Color("#10242fe8")
	background.set_corner_radius_all(10)
	background.content_margin_left = 16
	background.content_margin_right = 16
	var hover := background.duplicate() as StyleBoxFlat
	hover.bg_color = Color("#155966")
	var destinations := {"1   Sickla Udde": show_overview, "2   Sickla Kanalgata 28": show_entrance}
	for title: String in destinations:
		var button := Button.new()
		button.text = title
		button.custom_minimum_size.y = 40
		button.add_theme_stylebox_override("normal", background)
		button.add_theme_stylebox_override("hover", hover)
		button.add_theme_stylebox_override("pressed", hover)
		button.pressed.connect(destinations[title])
		controls.add_child(button)
	var close := Button.new()
	hud.add_child(close)
	close.text = "×"
	close.tooltip_text = tr("Close")
	close.custom_minimum_size = Vector2(44, 44)
	close.add_theme_font_size_override("font_size", 24)
	close.add_theme_stylebox_override("normal", background)
	close.add_theme_stylebox_override("hover", hover)
	close.add_theme_stylebox_override("pressed", hover)
	close.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT, Control.PRESET_MODE_MINSIZE, 16)
	close.pressed.connect(_request_close)
	var credit := Label.new()
	hud.add_child(credit)
	credit.text = CREDIT
	credit.add_theme_font_size_override("font_size", 15)
	credit.add_theme_constant_override("outline_size", 5)
	credit.add_theme_color_override("font_outline_color", Color("#10242f"))
	credit.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT, Control.PRESET_MODE_MINSIZE, 14)

func _build_skyline() -> void:
	# One muted distant silhouette beyond the surveyed area, excluded from shadows.
	var blocks := MultiMesh.new()
	blocks.transform_format = MultiMesh.TRANSFORM_3D
	blocks.use_colors = true
	var shape := BoxMesh.new()
	var finish := StandardMaterial3D.new()
	finish.vertex_color_use_as_albedo = true
	finish.roughness = 1
	shape.material = finish
	blocks.mesh = shape
	blocks.instance_count = 180
	var rng := RandomNumberGenerator.new()
	rng.seed = 283
	for i in blocks.instance_count:
		var angle := TAU * i / blocks.instance_count
		var yaw := Basis(Vector3.UP, angle)
		var height := rng.randf_range(8, 29) * (1.7 if i % 23 == 0 else 1.0)
		var size := Vector3(rng.randf_range(18, 38), height, rng.randf_range(35, 75))
		var at := Vector3(CENTRE.x, height * .5 - 2, CENTRE.z) + yaw.z * rng.randf_range(574, 625)
		blocks.set_instance_transform(i, Transform3D(yaw.scaled_local(size), at))
		blocks.set_instance_color(i, Color("#6a8086").lerp(Color("#b3ae9f"), rng.randf()))
	var skyline := MultiMeshInstance3D.new()
	skyline.name = "Distant shoreline"
	skyline.multimesh = blocks
	skyline.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(skyline)
