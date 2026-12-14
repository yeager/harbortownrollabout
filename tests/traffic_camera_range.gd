extends SceneTree

func _initialize() -> void:
	check.call_deferred()

func check() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game._on_vehicle_selected(game.SYBERTRAK)
	game._start_game()
	game.set_process(false)
	var item: Dictionary = game.traffic_data[0]
	var model: Node3D = item.model
	var actor: Node3D = item.actor
	game.city_sun.shadow_enabled = false
	game.camera.global_transform = Transform3D.IDENTITY
	game.camera.far = 130
	game.camera.fov = 110
	actor.global_position = Vector3(0, 0, 110)
	game._update_traffic_render_distance()
	assert(not model.visible and actor.visible)
	var corner := Vector3(114, 110, -125)
	assert(game.camera.is_position_in_frustum(corner))
	actor.global_position = corner
	game._update_traffic_render_distance()
	assert(model.visible)
	actor.global_position = Vector3(0, 0, 76)
	game._update_traffic_render_distance()
	assert(not model.visible)
	game._toggle_camera_view()
	assert(game.cockpit_view and game.reverse_feed)
	game.camera.global_position = game.ambulance.global_position + Vector3(0, 0, -200)
	actor.global_position = game.ambulance.to_global(Vector3(0, 0, 10))
	game._update_traffic_render_distance()
	assert(not model.visible)
	game.speed = -1.0
	game._refresh_status()
	game._update_traffic_render_distance()
	assert(game.reverse_monitor.visible and model.visible)
	game.speed = 0.0
	game._refresh_status()
	game._update_traffic_render_distance()
	assert(not game.reverse_monitor.visible and not model.visible)
	game.camera.global_transform = Transform3D.IDENTITY
	actor.global_position = Vector3(0, 0, -20)
	game._update_traffic_render_distance()
	assert(model.visible)
	model.hide()
	actor.global_position = Vector3(0, 0, -20)
	game._update_traffic_render_distance()
	assert(not model.visible)
	print("Traffic camera range passed")
	game._finish_quit(false)
