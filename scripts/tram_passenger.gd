extends RefCounted
## First-person passenger space, using the actual full-length saloon seats.
var world: Node3D
var car_index := 1
var eye := Vector3(0, 1.94, 0)
var seated: MeshInstance3D
const STEP_LENGTH := .54
var step_distance := 0.0
var initialized := false
var chooser: Control
var seat_buttons: Array[Button] = []
var tabs: TabContainer

func setup(game: Node3D) -> void:
	world = game

func clear() -> void:
	step_distance = 0.0
	initialized = false
	seated = null
	if is_instance_valid(chooser): chooser.hide()

func car() -> Node3D:
	return world.tram.sections[car_index]

func board(from: Vector3 = Vector3.INF) -> void:
	clear()
	car_index = 1
	if from.is_finite():
		var nearest := INF
		for i in world.tram.sections.size():
			var door: Vector3 = world.tram.sections[i].to_global(Vector3(1.4, .6, world.tram.main_door_z(i)))
			if from.distance_squared_to(door) < nearest:
				nearest = from.distance_squared_to(door)
				car_index = i
	eye = Vector3(0, 1.94, world.tram.main_door_z(car_index))
	world.passenger_look = Vector2.ZERO
	initialized = true
	_sync_listener()

func seats(index: int) -> Array[Node]:
	return world.tram.sections[index].find_children("Moquette seat*", "MeshInstance3D", false, false)

func occupied(chair: MeshInstance3D) -> bool:
	var passengers := chair.get_parent().get_node_or_null("SeatedPassengers")
	if passengers != null:
		for rider: Node3D in passengers.get_children():
			if rider.visible and Vector2(rider.position.x - chair.position.x, rider.position.z - chair.position.z).length() < .18:
				return true
	return false

func sit(index: int, place: int) -> bool:
	if world.tram_mode != 1 or index < 0 or index >= world.tram.sections.size(): return false
	var chairs := seats(index)
	if place < 0 or place >= chairs.size() or occupied(chairs[place]): return false
	car_index = index
	step_distance = 0.0
	seated = chairs[place]
	eye = car().to_local(seated.to_global(Vector3(0, 1.67, .045)))
	world.passenger_look = Vector2.ZERO
	initialized = true
	close()
	_sync_listener()
	world._update_camera(0, true)
	world._refresh_ui()
	return true

func pick_seat(screen_point: Vector2) -> bool:
	if world.tram_mode != 1 or is_choosing(): return false
	if not initialized: board()
	var origin: Vector3 = world.camera.project_ray_origin(screen_point)
	var direction: Vector3 = world.camera.project_ray_normal(screen_point)
	var closest := INF
	var selected := -1
	var chairs := seats(car_index)
	for index in chairs.size():
		var chair: MeshInstance3D = chairs[index]
		var local_origin := chair.to_local(origin)
		var local_direction := chair.global_basis.inverse() * direction
		var hit: Variant = chair.get_aabb().intersects_ray(local_origin, local_direction)
		if hit is Vector3:
			var distance := origin.distance_squared_to(chair.to_global(hit))
			if distance < closest:
				closest = distance
				selected = index
	return selected >= 0 and sit(car_index, selected)

func stand() -> void:
	if not initialized: board()
	seated = null
	var limit: float = preload("res://scripts/tram_full_length.gd").HALF_LENGTHS[car_index] - 1.6
	eye = Vector3(0, 1.94, clampf(eye.z, -limit, limit))
	world.passenger_look = Vector2.ZERO
	close()
	_sync_listener()
	world._update_camera(0, true)
	world._refresh_ui()

func advance(delta: float) -> void:
	if not initialized: board()
	if seated != null or is_choosing() or not world._forklift_controls_available(): return
	var keys: Vector2 = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	keys += Vector2(int(world._movement_pressed(KEY_D))-int(world._movement_pressed(KEY_A)), int(world._movement_pressed(KEY_S))-int(world._movement_pressed(KEY_W)))
	if world._left_stick_available(): keys += world._gamepad_move()
	world.passenger_look.x = wrapf(world.passenger_look.x - clampf(keys.x, -1, 1) * delta * 1.8, -PI, PI)
	var motion := Vector3.FORWARD.rotated(Vector3.UP, world.passenger_look.x) * -clampf(keys.y, -1, 1) * delta * 1.35
	var before := eye
	eye.x = clampf(eye.x + motion.x, -.18, .18)
	# Stay in the clear central aisle; seats and cab enclosures remain solid.
	var half: float = preload("res://scripts/tram_full_length.gd").HALF_LENGTHS[car_index]
	eye.z = clampf(eye.z + motion.z, -half + 1.6, half - 1.6)
	# Count only motion inside the carriage, after limiting travel at the seats.
	step_distance += eye.distance_to(before)
	if step_distance >= STEP_LENGTH:
		step_distance = fmod(step_distance, STEP_LENGTH)
		world._play_step_sample(world.INDOOR_STEPS, .35)
	_sync_listener()

func frame_camera(camera: Camera3D) -> void:
	if not initialized: board()
	_sync_listener()
	var yaw: float = seated.rotation.y + PI if is_instance_valid(seated) else 0.0
	var gaze := Vector3.FORWARD.rotated(Vector3.RIGHT, world.passenger_look.y).rotated(Vector3.UP, yaw + world.passenger_look.x)
	camera.fov = 70
	camera.global_position = car().to_global(eye)
	camera.look_at(car().to_global(eye + gaze), car().global_basis.y)
	world.listener.global_transform = camera.global_transform

func _sync_listener() -> void:
	if world.listener.get_parent() != car(): world.listener.reparent(car(), false)
	if world.listener.position != eye: world.listener.position = eye

func snapshot() -> Dictionary:
	if not initialized: return {}
	return {"car": car_index, "seat": seats(car_index).find(seated), "eye": eye}

func restore(saved: Dictionary) -> void:
	board()
	var index := int(saved.get("car", 1))
	if index < 0 or index >= world.tram.sections.size(): return
	if sit(index, int(saved.get("seat", -1))): return
	car_index = index
	var point: Vector3 = saved.get("eye", Vector3(0, 1.94, 0))
	if point.is_finite(): eye = Vector3(clampf(point.x, -.18, .18), 1.94, clampf(point.z, -2.7, 2.7))
	_sync_listener()

func is_choosing() -> bool:
	return is_instance_valid(chooser) and chooser.visible

func close() -> void:
	if is_instance_valid(chooser): chooser.hide()
	world.get_viewport().gui_release_focus()

func open() -> void:
	if world.tram_mode != 1: return
	if is_choosing():
		close()
		return
	if not initialized: board()
	if is_instance_valid(chooser): chooser.queue_free()
	seat_buttons.clear()
	chooser = Control.new()
	chooser.name = "TramSeatChooser"
	chooser.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	chooser.z_index = 90
	world.ui.add_child(chooser)
	var shade := ColorRect.new()
	shade.color = Color(0, 0, 0, .45)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	chooser.add_child(shade)
	var card := PanelContainer.new()
	chooser.add_child(card)
	card.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	var extent: Vector2 = Vector2(600, 500).min(world.get_viewport().get_visible_rect().size - Vector2(32, 32)) * .5
	card.offset_left = -extent.x
	card.offset_right = extent.x
	card.offset_top = -extent.y
	card.offset_bottom = extent.y
	card.add_theme_stylebox_override("panel", world._style(Color("#18313a"), 16))
	var margin := MarginContainer.new()
	for edge in ["left", "right", "top", "bottom"]: margin.add_theme_constant_override("margin_" + edge, 16)
	card.add_child(margin)
	var column := VBoxContainer.new()
	margin.add_child(column)
	var title := Label.new()
	title.text = world.tr("Choose a seat")
	title.add_theme_font_size_override("font_size", 26)
	column.add_child(title)
	tabs = TabContainer.new()
	tabs.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(tabs)
	for index in world.tram.sections.size():
		var scroll := ScrollContainer.new()
		tabs.add_child(scroll)
		tabs.set_tab_title(index, world.tr("Car %d") % (index + 1))
		var grid := GridContainer.new()
		grid.columns = 4
		grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		scroll.add_child(grid)
		var chairs := seats(index)
		for place in chairs.size():
			var button: Button = world._button(world.tr("Seat %d") % (place + 1), 110)
			button.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
			button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			button.add_theme_font_size_override("font_size", 18)
			button.disabled = occupied(chairs[place])
			if button.disabled: button.text += "\n" + world.tr("Occupied")
			button.pressed.connect(sit.bind(index, place))
			grid.add_child(button)
			seat_buttons.append(button)
	tabs.current_tab = car_index
	var stand_button: Button = world._button(world.tr("Stand in the aisle"), 140)
	stand_button.pressed.connect(stand)
	column.add_child(stand_button)
	var close_button: Button = world._button(world.tr("Close"), 140)
	close_button.pressed.connect(close)
	column.add_child(close_button)
	tabs.get_tab_bar().grab_focus()
