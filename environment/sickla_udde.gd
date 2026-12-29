extends Node3D
## Standalone district viewer. Local +X is east and -Z is north.

signal close_requested

const Gait := preload("res://characters/walking_gait.gd")
const CENTRE := Vector3(56, 5, -46)
const ENTRANCE := Vector3(10.12, 7.6, 5.78)
const CREDIT := "© OpenStreetMap contributors · ODbL 1.0 · openstreetmap.org/copyright"
const MIN_HEIGHT := 1.6
const MAX_DISTANCE := 540.0
const MAX_PITCH := deg_to_rad(87.0)

@onready var camera: Camera3D = $Camera3D
var cart
var carrier: Node3D
var carrier_drive
var collector: Node3D
var walker: CharacterBody2D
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
	_park_carrier()
	if collector: collector.hide()
	if cart: cart.park()
	set_physics_process(false)
	camera.fov = 58
	_frame(CENTRE, Vector3(-97, 225, 129))

func show_entrance() -> void:
	_park_carrier()
	if collector: collector.hide()
	if cart: cart.park()
	set_physics_process(false)
	camera.fov = 70
	# The outward normal of the long street wall points north-east.
	_frame(ENTRANCE, Vector3(7.85, -4.4, -12.0))

func _park_carrier() -> void:
	if carrier:
		carrier_drive.park()
		carrier.hide()

func show_carrier() -> void:
	if collector: collector.hide()
	if cart: cart.park()
	set_physics_process(false)
	if not carrier:
		carrier = load("res://vehicles/tracked_carrier.gd").new()
		carrier.name = "Tracked rescue carrier"
		add_child(carrier)
		carrier_drive = load("res://environment/sickla_carrier_drive.gd").new()
		carrier.add_child(carrier_drive)
	carrier.show()
	carrier_drive.reset()
	set_physics_process(true)
	camera.fov = 49
	_frame(carrier.to_global(Vector3(0,1.22,0)), carrier.basis * Vector3(-5.65,2.1,-5.7))

func show_collection() -> void:
	_park_carrier()
	if cart: cart.park()
	set_physics_process(false)
	if not collector:
		collector = load("res://vehicles/mobile_waste_truck.gd").new()
		collector.name = "Mobile waste truck"
		collector.position = Vector3(0,.006,-10.55)
		collector.rotation.y = atan2(56.77,38.56)
		add_child(collector)
	collector.show()
	collector.dock()
	camera.fov = 54
	_frame(collector.to_global(Vector3(0,1.88,.42)), collector.basis * Vector3(-7.6,2.2,7.7))

func show_cart() -> void:
	_park_carrier()
	if collector: collector.hide()
	if not cart:
		cart = load("res://environment/sickla_cart.gd").new()
		add_child(cart)
	cart.reset()
	camera.fov = 78
	cart.view(camera)
	set_physics_process(true)

func show_on_foot() -> void:
	_park_carrier()
	if collector: collector.hide()
	if cart: cart.park()
	if not walker:
		# The district uses a level walking plane. Map world X/Z to physics X/Y.
		var edges := StaticBody2D.new()
		var boundary := CollisionShape2D.new()
		boundary.shape = load("res://environment/sickla_walk.tres")
		edges.add_child(boundary)
		add_child(edges)
		walker = CharacterBody2D.new()
		walker.motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
		walker.safe_margin = .015
		var body := CollisionShape2D.new()
		var circle := CircleShape2D.new()
		circle.radius = .34
		body.shape = circle
		walker.add_child(body)
		add_child(walker)
	walker.position = Vector2(13.4, .76)
	camera.fov = 73
	_frame(Vector3(ENTRANCE.x, 3.2, ENTRANCE.z), Vector3(3.28, -1.6, -5.02))
	set_physics_process(true)

func _physics_process(delta: float) -> void:
	var turn := int(Input.is_key_pressed(KEY_LEFT)) - int(Input.is_key_pressed(KEY_RIGHT))
	var forward := int(Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP)) \
		- int(Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN))
	var side := int(Input.is_key_pressed(KEY_D)) - int(Input.is_key_pressed(KEY_A))
	if carrier and carrier.visible:
		if carrier_drive.drive(forward,clampf(side-turn,-1,1),delta):
			var target := carrier.position + Vector3.UP*1.23
			# Orbit at a fixed radius so reversing or taking over from the
			# front inspection view never sends the camera through a cabin.
			var offset := camera.position-target
			var weight := 1.0-exp(-delta*5.0)
			var yaw := lerp_angle(atan2(offset.x,offset.z),carrier_drive.heading,weight)
			var height := lerpf(offset.y,4.35,weight)
			_frame(target,Vector3(0,height,7.65).rotated(Vector3.UP,yaw))
		return
	if cart and cart.visible:
		cart.drive(forward, clampf(side - turn, -1, 1), delta)
		cart.view(camera)
		return
	camera.rotation.y += turn * delta * 1.8
	var speed := Gait.RUN_SPEED if Input.is_key_pressed(KEY_SHIFT) else Gait.WALK_SPEED
	var right := Vector2(camera.basis.x.x, camera.basis.x.z).normalized()
	_walk((right * side + right.orthogonal() * forward).normalized() * speed)

func _walk(velocity: Vector2) -> void:
	walker.velocity = velocity
	walker.move_and_slide()
	camera.position = Vector3(walker.position.x, MIN_HEIGHT, walker.position.y)

func _frame(centre: Vector3, offset: Vector3) -> void:
	camera.position = centre + offset
	camera.look_at(centre)
	distance = offset.length()

func _move_camera(offset: Vector3) -> void:
	camera.position = (camera.position + offset).clamp(
		Vector3(-520, MIN_HEIGHT, -610), Vector3(630, 545, 520))

func _rotate_camera(motion: Vector2, orbit: bool) -> void:
	if cart and cart.visible:
		cart.look = (cart.look - motion * .004).clamp(Vector2(-1.5, -.43), Vector2(1.5, .52))
		return
	var pivot := camera.position - camera.basis.z * distance
	var limit := MAX_PITCH
	if orbit:
		limit = minf(limit, asin(clampf((pivot.y - MIN_HEIGHT) / distance, -1.0, 1.0)))
	camera.rotation.x = clampf(camera.rotation.x - motion.y * .004, -MAX_PITCH, limit)
	camera.rotation.y -= motion.x * .004
	if orbit:
		_move_camera(pivot + camera.basis.z * distance - camera.position)

func _zoom(factor: float) -> void:
	if is_physics_processing():
		camera.fov = clampf(camera.fov * factor, 42, 84)
		return
	var next := clampf(distance * factor, 1.0, MAX_DISTANCE)
	_move_camera(camera.basis.z * (next - distance))
	distance = next

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		if event.button_mask & MOUSE_BUTTON_MASK_LEFT:
			_rotate_camera(event.relative, not is_physics_processing())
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
			KEY_3: show_on_foot()
			KEY_4: show_cart()
			KEY_5: show_collection()
			KEY_6: show_carrier()
			KEY_EQUAL, KEY_PLUS, KEY_KP_ADD: _zoom(.84)
			KEY_MINUS, KEY_KP_SUBTRACT: _zoom(1.0 / .84)
			KEY_ESCAPE: _request_close()

func _request_close() -> void:
	# A final physics tick must not fall through to an uninitialized walker.
	set_physics_process(false)
	_park_carrier()
	if cart: cart.park()
	get_viewport().set_input_as_handled()
	var tree := get_tree()
	if tree.current_scene == self:
		# Standalone Escape bypasses the main game's real-time audio drain.
		var drain := maxf(.4, AudioServer.get_output_latency() + AudioServer.get_time_to_next_mix())
		tree.create_timer(drain,true,false,true).timeout.connect(tree.quit)
		queue_free()
	else:
		close_requested.emit()

func _process(delta: float) -> void:
	if is_physics_processing():
		return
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
	var controls := HFlowContainer.new()
	controls.anchor_right = 1.0
	controls.offset_right = -80
	hud.add_child(controls)
	controls.offset_left = 16
	controls.offset_top = 16
	controls.add_theme_constant_override("h_separation", 8)
	var background := StyleBoxFlat.new()
	background.bg_color = Color("#10242fe8")
	background.set_corner_radius_all(10)
	background.content_margin_left = 16
	background.content_margin_right = 16
	var hover := background.duplicate() as StyleBoxFlat
	hover.bg_color = Color("#155966")
	var destinations := {
		"1   Sickla Udde": show_overview,
		"2   Sickla Kanalgata 28": show_entrance,
		"3   " + tr("On foot"): show_on_foot,
		"4   " + tr("Golf cart"): show_cart,
		"5   " + tr("Vacuum waste truck"): show_collection,
		"6   " + tr("Tracked rescue carrier"): show_carrier,
	}
	for title: String in destinations:
		var button := Button.new()
		button.text = title
		button.focus_mode = Control.FOCUS_NONE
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
