extends SceneTree
const Identity := preload("res://scripts/checkpoint_vehicles.gd")
func _initialize() -> void:
	verify.call_deferred()
func verify() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	while not game.is_node_ready(): await process_frame
	game.set_process(false)
	game.set_physics_process(false)
	var identifiers := Identity.keys(game.VEHICLE_SCENES_ALL)
	assert(identifiers.size() == game.VEHICLE_NAMES_ALL.size())
	var unique := {}
	for key in identifiers:
		assert(not unique.has(key), "Save identities must be unique: " + key)
		unique[key] = true
	for old_id in [55, 56, 57]:
		var expected: int = Identity.PUBLISHED_IDS[old_id]
		game.mode = "menu"
		game._on_vehicle_selected(expected)
		game.start_button.pressed.emit()
		game.free_drive = true
		game._save_checkpoint()
		var legacy: Dictionary = game.road_checkpoint.duplicate(true)
		for key in Identity.EXPANDED_MARKERS + ["vehicle_layout", "vehicle_key", "progress_keys"]:
			legacy.erase(key)
		legacy.vehicle = old_id
		legacy.progress = {55: 0, 56: 1, 57: 0}
		if old_id == 57: legacy.container_job = "pickup"
		if old_id == 55: legacy.bucket_job = 0
		var config := ConfigFile.new()
		config.set_value(game._profile_section(), "road_checkpoint", legacy)
		game.mode = "menu"
		game._load_player_progress(config, game._profile_section())
		assert(not game.road_checkpoint.is_empty(), "Published checkpoint was discarded")
		assert(game.road_checkpoint.vehicle == expected)
		game._resume_road_checkpoint()
		assert(game.vehicle_index == expected)
		assert(game.vehicle_progress.get(game.DOCTOR_CAR) == 1)
		if old_id == 57:
			assert(game.container_jobs.stage == game.container_jobs.Stage.PICKUP)
			assert(is_instance_valid(game.container_jobs.cargo))
		game._save_checkpoint()
		assert(game.road_checkpoint.vehicle_key == identifiers[expected])
		assert(game.road_checkpoint.progress_keys.get(identifiers[game.DOCTOR_CAR]) == 1)
	print("Published bucket, doctor and container saves resume with the correct vehicle and preserved progress.")
	game._finish_quit(false)
