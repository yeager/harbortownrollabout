extends SceneTree
## Only the former exposed parking slab may lift an old checkpoint.
const Parking := preload("res://environment/north_parking.gd")

func _initialize() -> void:
	check_restore.call_deferred()

func check_restore() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	while not is_instance_valid(game.start_button):
		await process_frame
	for other in [Vector3(-213, -.09, 52), Vector3(-213, -.1, 45), Vector3(-207, -.1, 52),
			Vector3(-221, -.1, 52), Vector3(-195, -.1, 56), Vector3(-292, -.1, -65)]:
		assert(not Parking.on_old_slab(other))
	game._select_player_profile(false, true)
	game._on_vehicle_selected(game.FAMILY_ESTATE)
	game._start_game()
	game.set_process(false)
	var estate: Transform3D = game.fleet_home_registry[game.FAMILY_ESTATE].pose
	game.ambulance.transform = estate
	game._save_checkpoint()
	var old: Vector3 = estate.origin
	old.y = -.1
	game.road_checkpoint.position = old
	game.mode = "menu"
	game._resume_road_checkpoint()
	assert(game.ambulance.visible and game.ambulance.position.is_equal_approx(estate.origin))
	game._change_seat()
	game._save_checkpoint()
	var exit_point: Vector3 = game.road_checkpoint.walk_position
	var walker := exit_point
	walker.y = -.1
	assert(Parking.on_old_slab(walker))
	var parked: Transform3D = game.fleet_home_registry[game.VOVLO_434].pose
	parked.origin.z += .2
	parked.origin.y = -.1
	var keys: PackedStringArray = game.CheckpointVehicles.keys(game.VEHICLE_SCENES_ALL)
	var entry := {"id": game.VOVLO_434, "key": keys[game.VOVLO_434], "pose": parked}
	game.road_checkpoint.position = old
	game.road_checkpoint.walk_position = walker
	game.road_checkpoint.fleet_parked_v1 = [entry]
	game.mode = "menu"
	game._resume_road_checkpoint()
	assert(game.parked_cars[game.FAMILY_ESTATE].position.is_equal_approx(estate.origin))
	assert(game.walker.visible and game.walker.position.is_equal_approx(exit_point))
	assert(game._on_foot_clear(exit_point) and game._nearest_car() == game.FAMILY_ESTATE)
	parked.origin.y = Parking.TOP
	assert(game.parked_cars[game.VOVLO_434].transform.is_equal_approx(parked))
	# This old footprint straddled the raised service lay-by and was invalid.
	var straddling := parked
	straddling.origin = Vector3(-220, -.1, 52)
	assert(not game._restore_fleet_parked([entry.merged({"pose": straddling}, true)], true))
	assert(game.parked_cars[game.VOVLO_434].transform.is_equal_approx(parked))
	game._save_checkpoint()
	assert(game.road_checkpoint.position.is_equal_approx(estate.origin))
	assert(game.road_checkpoint.walk_position.is_equal_approx(exit_point))
	game._select_player_profile(true, true)
	assert(game.road_checkpoint.is_empty())
	game._select_player_profile(false, true)
	game.mode = "menu"
	game._resume_road_checkpoint()
	assert(game.parked_cars[game.FAMILY_ESTATE].position.is_equal_approx(estate.origin))
	assert(game.walker.position.is_equal_approx(exit_point))
	assert(game.parked_cars[game.VOVLO_434].transform.is_equal_approx(parked))
	print("North parking restored former active, walking and fleet poses, rejected a straddling record and reloaded the new profile.")
	game._finish_quit(false)
