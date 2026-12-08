extends SceneTree

const GAME := preload("res://main.tscn")

func _initialize() -> void:
	verify.call_deferred()

func verify() -> void:
	var game = await open_game()
	if not require(game.road_checkpoint.is_empty(), "Use a fresh save directory for this test."):
		return
	game.vehicle_selector.get_child(game.CONTAINER_TRUCK).pressed.emit()
	game.start_button.pressed.emit()
	var job = game.container_jobs
	var starting_coins: int = game.wallet
	var starting_points: int = game.delivery_points
	var starting_receipts: int = game.phone.delivery_receipts.count(job.RECEIPT)
	game.phone.town_activity.pressed.emit()
	if not require(game.road_checkpoint.get("container_job") == "pickup", "Accepting the job should save pickup immediately."):
		return
	var legacy: Dictionary = game.road_checkpoint.duplicate()
	legacy.erase("container_job")
	if not require(game._valid_checkpoint(legacy), "Earlier container truck saves without a job must stay readable."):
		return
	var invalid: Dictionary = game.road_checkpoint.duplicate()
	invalid["container_job"] = false
	if not require(not game._valid_checkpoint(invalid), "Invalid saved container stages must be rejected."):
		return
	game.ambulance.position = job.target()
	game._refresh_ui()
	game.phone.town_activity.pressed.emit()
	job.advance(game, 2.4)
	if not require(job.moving(), "The first interruption should happen during loading."):
		return
	game = await reopen_game(game)
	if not require(game != null, "Could not resume the loading checkpoint."):
		return
	job = game.container_jobs
	if not require(job.stage == job.Stage.PICKUP and job.cargo.get_parent() == game
			and job.cargo.position.is_equal_approx(job.target() + job.GROUND) and game.mission_marker.visible,
			"Interrupted loading should restore the container and route to the pickup bay."):
		return
	game.phone.town_activity.pressed.emit()
	job.advance(game, job.TOTAL_TIME + .01)
	if not require(job.stage == job.Stage.DELIVERY and game.road_checkpoint.get("container_job") == "delivery",
			"Completing pickup should save the secured container immediately."):
		return
	game.ambulance.position = job.target()
	game._refresh_ui()
	game.phone.town_activity.pressed.emit()
	job.advance(game, 2.4)
	if not require(job.moving(), "The second interruption should happen during unloading."):
		return
	game = await reopen_game(game)
	if not require(game != null, "Could not resume the unloading checkpoint."):
		return
	job = game.container_jobs
	if not require(job.stage == job.Stage.DELIVERY and game._vehicle_payload() > 0
			and job.cargo.get_parent() == game.ambulance and job.cargo.position.is_equal_approx(job.MOUNT)
			and game.wallet == starting_coins and game.mission_marker.visible,
			"Interrupted unloading should restore the cargo, delivery route and original coin balance."):
		return
	game.phone.town_activity.pressed.emit()
	job.advance(game, job.TOTAL_TIME + .01)
	if not require(job.stage == job.Stage.DONE and game.wallet == starting_coins + 15,
			"Completing unloading should award delivery coins once."):
		return
	game = await reopen_game(game)
	if not require(game != null, "Could not resume the completed delivery."):
		return
	job = game.container_jobs
	if not require(job.stage == job.Stage.DONE and job.cargo.get_parent() == game
			and game.wallet == starting_coins + 15 and game.delivery_points == starting_points + 15
			and not game.mission_marker.visible,
			"Resuming a completed delivery must leave the container in the bay and never pay twice."):
		return
	var receipt_index: int = game.phone.delivery_receipts.rfind(job.RECEIPT)
	if not require(game.phone.delivery_receipts.count(job.RECEIPT) == starting_receipts + 1
			and game.phone.delivery_receipt_vehicles.get(receipt_index) == game.VEHICLE_NAMES_ALL[game.CONTAINER_TRUCK],
			"Resuming a completed delivery must restore exactly one container truck receipt."):
		return
	game.phone.town_activity.pressed.emit()
	if not require(job.stage == job.Stage.PICKUP and game.wallet == starting_coins + 15,
			"A new delivery should still start from the phone after resuming."):
		return
	print("Container checkpoints restore interrupted loading, interrupted unloading and a completed delivery.")
	game._finish_quit(false)

func open_game() -> Node:
	var game := GAME.instantiate()
	root.add_child(game)
	while not game.is_node_ready():
		await process_frame
	game.set_process(false)
	game.set_physics_process(false)
	return game

func reopen_game(game) -> Node:
	game._save_checkpoint()
	game.queue_free()
	await process_frame
	var loaded = await open_game()
	var resume := loaded.find_child("ResumeCheckpoint", true, false) as Button
	if not resume or loaded.road_checkpoint.is_empty():
		return null
	resume.pressed.emit()
	return loaded

func require(condition: bool, failure: String) -> bool:
	if not condition:
		printerr(failure)
		quit(1)
	return condition
