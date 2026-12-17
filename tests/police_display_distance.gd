extends SceneTree

func _initialize() -> void:
	call_deferred("check")

func check() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game._start_game()
	game.set_process(false)
	game.long_view_distance = false
	game.limit_parked_vehicle_view = false
	game.limit_parked_vehicle_shadows = false
	game._update_parked_render_distance()
	game._update_parked_shadow_distance()
	assert(game.parked_displays.size() == 3)
	var bounds: Array = game.building_bounds.duplicate()
	var saved := {}
	for vehicle in game.parked_displays:
		assert(not game.parked_cars.has(vehicle))
		for part in vehicle.find_children("*", "GeometryInstance3D", true, false):
			saved[part] = Vector2i(part.layers, part.cast_shadow)
	game.limit_parked_vehicle_view = true
	game.parked_vehicle_view_range = 80.0
	game.city_sun.shadow_enabled = true
	game.limit_parked_vehicle_shadows = true
	var origin: Vector3 = game.parked_displays[1].global_position
	for distance in [30, 82, 77, 74, 25, 23, 90]:
		game.camera.global_position = origin + Vector3.BACK * distance
		game._update_parked_render_distance()
		game._update_parked_shadow_distance()
		for vehicle in game.parked_displays:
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
	quit()
