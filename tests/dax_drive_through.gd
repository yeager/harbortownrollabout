extends SceneTree

func _initialize() -> void:
	call_deferred("run")

func check_lights(game) -> bool:
	game.time_mode = 0
	game._update_daylight(0.0)
	var day_sign: float = game.dax.sign_glow.emission_energy_multiplier
	var day_ad: float = game.dax.ad_glow.emission_energy_multiplier
	var tubes: Array[StandardMaterial3D] = game.dax.burger_neon
	if tubes.size() != 4 or game.dax.burger_light.visible:
		return false
	var day_tube_levels := PackedFloat32Array()
	for tube in tubes:
		if not tube.emission_enabled or tube.emission_energy_multiplier <= 0.0:
			return false
		day_tube_levels.append(tube.emission_energy_multiplier)
	if game.dax.menu_light.visible or not is_zero_approx(game.dax.menu_light.light_energy):
		return false
	game.time_mode = 1
	game._update_daylight(0.0)
	if not (game.dax.menu_light.visible and game.dax.menu_light.light_energy > 0.0
		and game.dax.sign_glow.emission_energy_multiplier > day_sign
		and game.dax.ad_glow.emission_energy_multiplier > day_ad
		and game.dax.burger_light.visible and game.dax.burger_light.light_energy > 0.0):
		return false
	for index in tubes.size():
		if tubes[index].emission_energy_multiplier <= day_tube_levels[index]:
			return false

	game.time_mode = 0
	game._update_daylight(0.0)
	for index in tubes.size():
		if not is_equal_approx(tubes[index].emission_energy_multiplier, day_tube_levels[index]):
			return false
	return not game.dax.burger_light.visible and is_zero_approx(game.dax.burger_light.light_energy)

func press_gamepad_accept() -> void:
	for pressed in [true, false]:
		var event := InputEventJoypadButton.new()
		event.device = 1
		event.button_index = JOY_BUTTON_A
		event.pressed = pressed
		Input.parse_input_event(event)
		Input.flush_buffered_events()

func check_order(game) -> bool:
	var cue: AudioStreamPlayer = game.shops.till_sound
	cue.stop()
	var dax = game.dax
	root.gui_release_focus()
	game.speed = 0.0
	game.wallet = 0
	game.ambulance.global_position = dax.to_global(dax.PICKUP)
	if game._serve_dax() or dax.order_pending:
		return false
	game.ambulance.global_position = dax.to_global(dax.ORDER)
	game.speed = 1.0
	press_gamepad_accept()
	if dax.order_pending or cue.playing:
		return false
	game.speed = 0.0
	press_gamepad_accept()
	if not cue.playing or cue.stream.resource_path != "res://audio/dax_order.wav":
		return false
	cue.stop()
	if not dax.order_pending or game.wallet != 0:
		return false
	if game._serve_dax() or cue.playing or not dax.pickup_bag.visible or dax.order_indicator.emission != dax.ORDER_SENT:
		return false
	game.ambulance.global_position = dax.to_global(dax.PICKUP)
	press_gamepad_accept()
	if not cue.playing or cue.stream.resource_path != "res://audio/shop_shortfall.wav":
		return false
	cue.stop()
	if not dax.order_pending or not dax.pickup_bag.visible or game.wallet != 0 or game.purchases.has("Dax burger"):
		return false
	var price_hint := tr("Dax burger costs %d coins") % dax.PRICE
	if game.status_label.text != price_hint or game.message_timer <= 0.0:
		return false
	game.wallet = dax.PRICE
	press_gamepad_accept()
	if not cue.playing or cue.stream.resource_path != "res://audio/till.wav":
		return false
	cue.stop()
	if dax.order_pending or game.wallet != 0 or game.purchases.get("Dax burger", 0) != 1:
		return false
	if game._serve_dax() or dax.pickup_bag.visible or dax.order_indicator.emission != dax.ORDER_READY:
		return false
	game.ambulance.global_position = dax.to_global(dax.ORDER)
	press_gamepad_accept()
	if not dax.order_pending or not dax.pickup_bag.visible:
		return false
	game._start_game()
	game.ambulance.global_position = dax.to_global(dax.PICKUP)
	return not dax.order_pending and not dax.pickup_bag.visible \
		and dax.order_indicator.emission == dax.ORDER_READY and not game._serve_dax()

func check_touch_order(game) -> bool:
	var dax = game.dax
	var button: Button = game.dax_button
	var cue: AudioStreamPlayer = game.shops.till_sound
	game.wallet = 0
	game.ambulance.global_position = dax.to_global(dax.ORDER)
	game.speed = 1.0
	game._refresh_status()
	if button.is_visible_in_tree():
		return false
	game.speed = 0.0
	game._refresh_status()
	if not button.is_visible_in_tree() or button.disabled:
		return false
	button.pressed.emit()
	if not cue.playing or cue.stream.resource_path != "res://audio/dax_order.wav":
		return false
	cue.stop()
	if not dax.order_pending or game.wallet != 0 or button.is_visible_in_tree():
		return false
	game.ambulance.global_position = dax.to_global(dax.PICKUP)
	game._refresh_status()
	var price_hint: String = game.tr("Dax burger costs %d coins") % dax.PRICE
	if cue.playing or not button.is_visible_in_tree() or not button.disabled or button.text != price_hint:
		return false
	game.wallet = dax.PRICE
	game._refresh_status()
	if button.disabled:
		return false
	button.pressed.emit()
	if not cue.playing or cue.stream.resource_path != "res://audio/till.wav":
		return false
	return not dax.order_pending and not button.is_visible_in_tree() and game.wallet == 0 \
		and not dax.pickup_bag.visible and game.purchases.get("Dax burger", 0) == 1

func check_entrance(dax: Node3D) -> void:
	var canopy := dax.find_child("Dax entrance canopy", true, false) as MeshInstance3D
	var bounds := dax.global_transform.affine_inverse() * canopy.global_transform * canopy.get_aabb()
	assert(bounds.position.y > 2.45 and bounds.end.y < 3.15)
	assert(bounds.position.z < -7.8 and bounds.position.z > -8.0)
	for side in [-1, 1]:
		var pane := dax.get_node("Door glass %d" % side) as MeshInstance3D
		var pull := dax.get_node("Door pull %d" % side) as MeshInstance3D
		var mounts := dax.find_children("Door mount %d *" % side, "MeshInstance3D", false, false)
		assert(mounts.size() == 2)
		for mount in mounts:
			var box: AABB = mount.transform * mount.get_aabb()
			assert(box.intersects(pane.transform * pane.get_aabb()))
			assert(box.intersects(pull.transform * pull.get_aabb()))

func check_sash(dax: Node3D) -> void:
	var leaf: Node3D = dax.pickup_sash
	var closed := leaf.position.x
	var pull := leaf.find_child("Sash pull", true, false) as MeshInstance3D
	var bag := dax.pickup_bag as MeshInstance3D
	assert(not dax.order_pending and not bag.visible)
	dax.order_pending = true
	var opening: Tween = dax.sash_motion
	opening.pause()
	opening.custom_step(.21)
	assert(leaf.position.x > closed and leaf.position.x < dax.sash_open_x)
	var grip_bounds := pull.global_transform * pull.get_aabb()
	var bag_bounds := bag.global_transform * bag.get_aabb()
	assert(grip_bounds.end.z < bag_bounds.position.z, "Pull must pass behind the bag")
	dax.order_pending = false
	assert(not opening.is_valid(), "A cancelled order stops the old motion")
	dax.sash_motion.custom_step(.5)
	assert(is_equal_approx(leaf.position.x, closed) and not bag.visible)
	for pending in [true, false]:
		dax.order_pending = pending
		dax.sash_motion.custom_step(.5)
		assert(is_equal_approx(leaf.position.x, dax.sash_open_x if pending else closed))
		assert(bag.visible == pending)

func check_menu(dax: Node3D) -> void:
	var cabinet := dax.find_child("Dax menu cabinet", true, false) as MeshInstance3D
	var bounds: AABB = dax.global_transform.affine_inverse() * cabinet.global_transform * cabinet.get_aabb()
	assert(absf(bounds.end.x + 8.0) < .003 and bounds.position.x >= -8.42)
	var strip := dax.get_node("Menu canopy diffuser") as MeshInstance3D
	var faces := cabinet.mesh.get_faces()
	for column in 3:
		var screen := dax.get_node("Backlit wall menu panel %d" % column) as MeshInstance3D
		assert(screen.material_override == strip.material_override)
		var centre := cabinet.to_local(screen.global_position)
		# Check the centre and the four visible corners from the driver's side.
		for offset in [Vector2.ZERO, Vector2(-1, -1), Vector2(-1, 1), Vector2(1, -1), Vector2(1, 1)]:
			var point := centre + Vector3(0, offset.x * .82, offset.y * .80)
			for i in range(0, faces.size(), 3):
				assert(Geometry3D.segment_intersects_triangle(point + Vector3.LEFT, point,
					faces[i], faces[i + 1], faces[i + 2]) == null, "Menu frame obscures a screen")

func check_intercom(dax: Node3D) -> void:
	var post := dax.find_child("Dax order post", true, false) as MeshInstance3D
	var light := dax.get_node("Order status light") as MeshInstance3D
	var bounds: AABB = dax.global_transform.affine_inverse() * post.global_transform * post.get_aabb()
	assert(absf(bounds.position.y - .007) < .001 and absf(bounds.end.y - 1.84) < .001)
	assert(bounds.position.x >= -9.0, "Rain hood must stay clear of passing cars")
	assert(light.material_override == dax.order_indicator)
	assert(bounds.has_point(dax.to_local(light.global_position)))

func check_seating(dax: Node3D) -> void:
	var seats := dax.find_children("Dax slatted table", "MeshInstance3D", true, false)
	assert(seats.size() == 7)
	var parasols := 0
	for seat: MeshInstance3D in seats:
		var outside := dax.to_local(seat.global_position).z < -7.0
		var floor_mesh := dax.get_node("Dax terrace" if outside else "Dining floor") as MeshInstance3D
		var floor_bounds := floor_mesh.global_transform * floor_mesh.get_aabb()
		var seat_bounds := seat.global_transform * seat.get_aabb()
		assert(absf(seat_bounds.position.y - floor_bounds.end.y) < .001, "Table feet must rest on the floor")
		var shade := seat.get_parent().find_child("Dax striped parasol", true, false)
		assert(is_instance_valid(shade) == outside)
		if outside:
			parasols += 1
			assert(seat_bounds.size.x <= 1.6 and seat_bounds.size.z <= 1.65 and seat_bounds.end.y <= 1.0)
	assert(parasols == 3)

func check_route(game) -> bool:
	var dax = game.dax
	var paving: Array[AABB] = []
	for node in dax.get_children():
		var mesh := node as MeshInstance3D
		if mesh == null or mesh.material_override != game.road_finish:
			continue
		var bounds := mesh.transform * mesh.get_aabb()
		paving.append(AABB(Vector3(bounds.position.x,-1,bounds.position.z), Vector3(bounds.size.x,2,bounds.size.z)))
	for index: int in [game.MULTUM, game.GULLWING]:
		var car: Node3D = game.parked_cars[index]
		# A rotated mesh box can project well beyond grouped curved trim.
		# Measure the installed geometry in lot space before checking its corners.
		var bounds := AABB()
		var measured := false
		for part: MeshInstance3D in car.find_children("*", "MeshInstance3D", true, false):
			if not part.mesh:
				continue
			var to_lot: Transform3D = dax.global_transform.affine_inverse() * part.global_transform
			for surface in part.mesh.get_surface_count():
				var vertices: PackedVector3Array = part.mesh.surface_get_arrays(surface)[Mesh.ARRAY_VERTEX]
				for point in to_lot * vertices:
					bounds = bounds.expand(point) if measured else AABB(point, Vector3.ZERO)
					measured = true
		if not measured:
			printerr("No parking geometry for ", game.VEHICLE_NAMES_ALL[index])
			return false
		for x in [bounds.position.x, bounds.end.x]:
			for z in [bounds.position.z, bounds.end.z]:
				var corner := Vector3(x, 0, z)
				if not paving.any(func(area: AABB) -> bool: return area.has_point(corner)):
					printerr("A parked Dax vehicle extends off the asphalt: ", game.VEHICLE_NAMES_ALL[index])
					return false
	# The approach begins on the avenue, which meets Dax at the road edge.
	var road_edge: float = game.tram.SOUTH + game.ROAD_HALF
	for node in game.get_children():
		var mesh := node as MeshInstance3D
		if mesh == null or mesh.material_override != game.road_finish:
			continue
		var world_bounds := mesh.global_transform * mesh.get_aabb()
		if absf(world_bounds.end.z - road_edge) > .001:
			continue
		var bounds: AABB = dax.global_transform.affine_inverse() * world_bounds
		paving.append(AABB(Vector3(bounds.position.x, -1, bounds.position.z),
			Vector3(bounds.size.x, 2, bounds.size.z)))
	var obstacles: Array[AABB] = game.building_bounds.duplicate()
	# The neighboring aggregate loaders need clearance throughout their work cycle.
	var plant = game.concrete_plant
	for item: Dictionary in plant.loaders:
		var envelope: AABB = obstacles[item.bounds]
		for frame in range(121):
			plant._pose_loader(item, frame * .25)
			envelope = envelope.merge(game.building_bounds[item.bounds])
		plant._pose_loader(item, item.time)
		obstacles[item.bounds] = envelope
	for index in game.parked_cars.size():
		if game.parked_cars[index].visible:
			obstacles.append(game._parked_bounds(index))

	var samples: Array[Transform3D] = []
	var radius := 5.0
	for side in [-1, 1]:
		var turn_start: float = dax.REAR_LANE_Z - radius
		for step in range(44):
			var z := lerpf(-14.5, turn_start, step / 43.0)
			samples.append(Transform3D(Basis.IDENTITY, Vector3(side * dax.LANE_OFFSET, 0, z)))
		for step in range(19):
			var angle := step * PI / 36.0
			var turn := Vector3(side * (dax.LANE_OFFSET - radius + cos(angle) * radius), 0.0,
				turn_start + sin(angle) * radius)
			samples.append(Transform3D(Basis(Vector3.UP, -side * angle), turn))
	for step in range(28):
		var x := lerpf(-dax.LANE_OFFSET + radius, dax.LANE_OFFSET - radius, step / 27.0)
		samples.append(Transform3D(Basis(Vector3.UP, PI * .5), Vector3(x, 0, dax.REAR_LANE_Z)))
	samples.append(Transform3D(Basis(Vector3.UP, PI * .5), dax.PICKUP))

	for pose in samples:
		# Check the perimeter and center of a 5.5 × 2.4 m vehicle.
		for length in [-2.75, -1.375, 0.0, 1.375, 2.75]:
			for width in [-1.20, -.60, 0.0, .60, 1.20]:
				var point := pose * Vector3(width, 0, length)
				var paved := false
				for bounds in paving:
					if bounds.has_point(point):
						paved = true
						break
				if not paved:
					printerr("Drive-through route leaves the asphalt at ", point)
					return false
				var world_point: Vector3 = dax.to_global(point)
				for bounds in obstacles:
					if bounds.has_point(world_point):
						printerr("Drive-through route hits an obstacle at ", point, " bounds ", bounds)
						return false
	return true

func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game._start_game()
	game.set_process(false)
	game.set_physics_process(false)
	check_menu(game.dax)
	check_intercom(game.dax)
	check_seating(game.dax)
	check_entrance(game.dax)
	check_sash(game.dax)
	var lights_ok := check_lights(game)
	var order_ok := check_touch_order(game) if game.tablet_controls else check_order(game)
	if not lights_ok:
		printerr("Dax menu, roof signs and advertisement did not follow the day/night setting")
	if not order_ok:
		printerr("Dax ordering, payment or pickup state was incorrect")
	if lights_ok and order_ok and check_route(game):
		print("Dax full-route clearance, lighting, ordering and single-charge pickup passed.")
		game._finish_quit(false)
	else:
		quit(1)
