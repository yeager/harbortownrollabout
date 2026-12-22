extends SceneTree
## Preserve late callback placement and the last moving interpolation update.

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	while not is_instance_valid(game.start_button):
		await process_frame
	game._start_game()
	game.set_process(false)
	game.mouse_gas = false
	game.mouse_steering = 0.0
	game.speed = 0.0
	game.steering = 0.0
	game.ambulance.global_position = Vector3(28, game._surface_height(28, 2.35), 2.35)
	var original: Vector3 = game.ambulance.global_position
	var audio_script := GDScript.new()
	audio_script.source_code = "extends \"res://scripts/vehicle_audio.gd\"\nvar injected := false\nfunc touchdown(city: Node3D, _vertical_speed: float) -> void:\n\tinjected = true\n\tcity.ambulance.global_position += Vector3.RIGHT\n"
	assert(audio_script.reload() == OK)
	var hook = audio_script.new()
	var previous_audio = game.vehicle_audio
	game.vehicle_audio = hook
	game.bridge_jump_time = .1
	game.bridge_jump_left = .001
	game._drive(1.0 / 60.0)
	assert(hook.injected, "Late touchdown callback did not run")
	assert(game.ambulance.global_position == original, "Position guard ignored a late carrier movement")
	game.vehicle_audio = previous_audio
	var previous_interpolation := is_physics_interpolation_enabled()
	set_physics_interpolation_enabled(true)
	for frame in 6:
		game.ambulance.global_position += Vector3.RIGHT * .1
		game._drive(1.0 / 60.0)
		await physics_frame
		await process_frame
	for frame in 6:
		game._drive(1.0 / 60.0)
		await physics_frame
		await process_frame
	var position: Vector3 = game.ambulance.global_position
	var interpolated: Vector3 = game.ambulance.get_global_transform_interpolated().origin
	assert(interpolated.distance_to(position) < .00001, "Stopped interpolation retained a previous moving pose")
	for node: Node3D in [game.vehicle_model, game.road_driver_mount]:
		assert(node.get_global_transform_interpolated().is_equal_approx(node.global_transform), "Child interpolation failed to settle")
	set_physics_interpolation_enabled(previous_interpolation)
	print("Player position: late callback correction and moving-to-held interpolation passed")
	game._finish_quit(false)
