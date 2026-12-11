extends SceneTree

const GAME := preload("res://main.tscn")

func _initialize() -> void:
	verify.call_deferred()

func verify() -> void:
	var game := open_game()
	game.vehicle_selector.get_child(game.BUCKET_TRUCK).pressed.emit()
	game.start_button.pressed.emit()
	var jobs = game.bucket_jobs
	var task_lamp: Light3D = game.street_signals.lamp_at_upright_position(jobs.ITEMS[0])
	var mast := task_lamp.get_parent() as Node3D
	var collision_point := mast.global_position
	var strike := Transform3D(Basis.looking_at(Vector3.RIGHT), collision_point - Vector3.RIGHT * 3.0)
	game.street_signals.strike_masts(strike, collision_point, .24, .4, .45)
	if not require(mast.has_meta("broken_signal"), "The test must knock down the lamp before accepting the job."):
		return
	game.phone.town_activity.pressed.emit()
	if not require(game.road_checkpoint.get("bucket_job") == 0 and is_instance_valid(jobs.lamp)
			and game.mission_marker.visible and game.mission_marker.global_position.is_equal_approx(jobs.STOPS[0]),
			"Accepting the crane job must save the lamp task: saved=%s, lamp=%s, marker=%s, position=%s" % [
			game.road_checkpoint.get("bucket_job"), is_instance_valid(jobs.lamp),
			game.mission_marker.visible, game.mission_marker.global_position]):
		return
	var legacy: Dictionary = game.road_checkpoint.duplicate()
	legacy.erase("bucket_job")
	var invalid: Dictionary = game.road_checkpoint.duplicate()
	invalid["bucket_job"] = jobs.STOPS.size()
	if not require(game._valid_checkpoint(legacy) and not game._valid_checkpoint(invalid),
			"Old crane truck saves must still load and invalid job numbers must be rejected."):
		return
	game = await reopen_game(game)
	jobs = game.bucket_jobs
	if not require(is_instance_valid(jobs.lamp) and jobs.lamp.get_parent().has_meta("broken_signal"),
			"The lamp job must find the damaged pole after loading the saved trip."):
		return
	game.ambulance.position = jobs.STOPS[0]
	game._use_town_activity()
	game.time_mode = 1
	game._update_daylight(0.0)
	if not require(jobs.lamp.global_position.distance_to(jobs.ITEMS[0]) < .2 \
			and not jobs.lamp.visible and not jobs.lamp.get_parent().has_meta("broken_signal"),
			"The pole must stand upright but the faulty bulb must stay off at night during the lift."):
		return
	jobs.advance(game, .9)
	if not require(jobs.stage == jobs.Stage.RAISING, "Expected to interrupt the rising basket."):
		return
	game = await reopen_game(game)
	jobs = game.bucket_jobs
	if not require(jobs.stage == jobs.Stage.DRIVE and jobs.job == 0 and not jobs.deployed()
			and jobs.lamp.has_meta("service_outage") and game.mission_marker.visible,
			"The interrupted lift must restore the lamp job with the basket stowed."):
		return
	game._use_town_activity()
	jobs.advance(game, 3.2)
	game._use_town_activity()
	if not require(jobs.stage == jobs.Stage.LOWERING and game.road_checkpoint.get("bucket_job") == 1,
			"Changing the bulb must save the kite as the next task before the basket lowers."):
		return
	game = await reopen_game(game)
	jobs = game.bucket_jobs
	if not require(jobs.stage == jobs.Stage.DRIVE and jobs.job == 1 and not jobs.deployed()
			and is_instance_valid(jobs.prop) and jobs.prop.global_position.is_equal_approx(jobs.ITEMS[1])
			and game.mission_marker.visible and game.mission_marker.global_position.is_equal_approx(jobs.STOPS[1])
			and not game.street_lights.any(func(light: Light3D) -> bool: return light.has_meta("service_outage")),
			"Resuming after changing the bulb must show the kite and keep the repaired lamp working."):
		return
	game.time_mode = 1
	game._update_daylight(0.0)
	var repaired_light: Light3D = game.street_signals.lamp_at_upright_position(jobs.ITEMS[0])
	if not require(repaired_light.visible, "The repaired bulb must turn on at night after loading."):
		return
	for i in [1, 2]:
		game.ambulance.position = jobs.STOPS[i]
		game._use_town_activity()
		jobs.advance(game, 3.2)
		game._use_town_activity()
		jobs.advance(game, 3.2)
	if not require(jobs.stage == jobs.Stage.OFF and not game.road_checkpoint.has("bucket_job"),
			"The completed crane job must stay finished in the checkpoint."):
		return
	print("Crane truck checkpoints safely resume the lamp and kite jobs and clear on completion.")
	game._finish_quit(false)

func open_game() -> Node:
	var game := GAME.instantiate()
	root.add_child(game)
	game.set_process(false)
	game.set_physics_process(false)
	return game

func reopen_game(game: Node) -> Node:
	game._save_checkpoint()
	game.queue_free()
	await process_frame
	var loaded := open_game()
	loaded._resume_road_checkpoint()
	return loaded

func require(condition: bool, failure: String) -> bool:
	if not condition:
		printerr(failure)
		quit(1)
	return condition
