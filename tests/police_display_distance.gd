extends SceneTree

func _initialize() -> void:
	call_deferred("check")

func check() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game._start_game()
	game.set_process(false)
	var bus := game.get_node("SchoolBus") as Node3D
	assert(game.parked_displays.size() == 4 and game.parked_displays.has(bus))
	var police: Array = game.parked_displays.duplicate()
	police.erase(bus)
	_check_distance(game, police)
	_check_distance(game, [bus])
	var footprint: AABB = bus.global_transform * game._model_bounds(bus, bus)
	assert(footprint.size.z > 9.0 and footprint.size.x > 2.3)
	assert(not game._on_foot_clear(bus.position))
	assert(not game._loading_site_clear(footprint))
	for z in [-4.6, 0.0, 4.6]:
		for side in [-1,1]:
			var aisle := bus.position + Vector3(side * 2.08, 0, z)
			assert(is_equal_approx(game._surface_height(aisle.x, aisle.z), bus.position.y))
			assert(game._on_foot_clear(aisle))
	print("Police displays and school bus restored. Bus aisles clear.")
	quit()

func _check_distance(game, displays: Array) -> void:
	game.long_view_distance = false
	game.limit_parked_vehicle_view = false
	game.limit_parked_vehicle_shadows = false
	game._update_parked_render_distance()
	game._update_parked_shadow_distance()
	var bounds: Array = game.building_bounds.duplicate()
	var saved := {}
	for vehicle in displays:
		assert(not game.parked_cars.has(vehicle))
		for part in vehicle.find_children("*", "GeometryInstance3D", true, false):
			saved[part] = Vector2i(part.layers, part.cast_shadow)
	game.limit_parked_vehicle_view = true
	game.parked_vehicle_view_range = 80.0
	game.city_sun.shadow_enabled = true
	game.limit_parked_vehicle_shadows = true
	var origin: Vector3 = displays[displays.size() / 2].global_position
	for distance in [30, 82, 77, 74, 25, 23, 90]:
		game.camera.global_position = origin + Vector3.BACK * distance
		game._update_parked_render_distance()
		game._update_parked_shadow_distance()
		for vehicle in displays:
			assert(vehicle.visible)
			assert(game.culled_parked_layers.has(vehicle) == (distance >= 77))
			assert(game.suppressed_parked_shadows.has(vehicle) == (distance in [30,82,77,74,25]))
		for part in saved:
			assert(part.layers == (0 if distance >= 77 else saved[part].x))
			if distance == 23:
				assert(part.cast_shadow == saved[part].y)
	game.long_view_distance = true
	game._update_parked_render_distance()
	game.limit_parked_vehicle_shadows = false
	game._update_parked_shadow_distance()
	for part in saved:
		assert(Vector2i(part.layers, part.cast_shadow) == saved[part])
	assert(game.building_bounds == bounds)
	print("Restored ",saved.size()," display parts. Collision bounds unchanged.")
