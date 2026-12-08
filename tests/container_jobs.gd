extends SceneTree

func _initialize() -> void:
	verify.call_deferred()

func verify() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	while not game.is_node_ready():
		await process_frame
	game.set_process(false)
	game.set_physics_process(false)
	game.vehicle_selector.get_child(game.CONTAINER_TRUCK).pressed.emit()
	game.start_button.pressed.emit()
	var job = game.container_jobs
	var truck: Node3D = game.ambulance
	if not check(game.vehicle_index == game.CONTAINER_TRUCK and game.player_wheels.size() == 6,
			"The container truck must be selectable and have six rolling wheels."):
		return
	var yard = game.work_vehicle_yard
	var corridors := [
		AABB(Vector3(yard.CONTAINER_ENTRY_X - 1.4, .02, yard.AVENUE_EDGE_Z), Vector3(2.8, 3.42, 39.0)),
		AABB(Vector3(yard.CONTAINER_DROPOFF.x - 4.0, .02, 77.0), Vector3(42.0, 3.42, 23.0)),
	]
	for corridor: AABB in corridors:
		for obstacle: AABB in game.building_bounds + game.roadside_solids:
			if not check(not corridor.intersects(obstacle),
					"Container bay entry is blocked by %s." % obstacle):
				return
		for z in range(ceili(corridor.position.z), floori(corridor.end.z)):
			if not check(absf(game._surface_height(corridor.get_center().x, z) - yard.CONTAINER_PICKUP.y) < .001,
					"Container bay is uneven at %s, %s." % [corridor.get_center().x, z]):
				return
	game.phone.town_activity.pressed.emit()
	if not check(job.stage == job.Stage.PICKUP and game.mission_marker.visible and is_instance_valid(job.cargo),
			"Accepting the job must display the pickup location and create a container."):
		return
	game.phone.town_activity.pressed.emit()
	if not check(job.stage == job.Stage.PICKUP, "The container must stay on the ground until the truck reaches it."):
		return
	truck.position = job.target() + Vector3(1.0, 0, -.55)
	truck.rotation.y = .3
	game.speed = 0.0
	game._refresh_ui()
	game.phone.town_activity.pressed.emit()
	job.advance(game, 2.6)
	if not check(job.stage == job.Stage.LOADING and job.cargo.rotation.x > .10,
			"The container should tilt during loading."):
		return
	job.advance(game, 2)
	if not check(job.stage == job.Stage.DELIVERY and job.cargo.get_parent() == truck and job.cargo.position.is_equal_approx(job.MOUNT),
			"The loaded container must ride on the truck and the job must point to the delivery bay."):
		return
	truck.position = job.target() + Vector3(-.5, 0, .8)
	game._refresh_ui()
	var balance: int = game.wallet
	game.phone.town_activity.pressed.emit()
	job.advance(game, 4.5)
	if not check(job.stage == job.Stage.DONE and job.cargo.get_parent() == game and game.wallet == balance + 15,
			"Unloading must leave the container in the delivery bay and reward the player once."):
		return
	game.phone.town_activity.pressed.emit()
	if not check(job.stage == job.Stage.PICKUP and game.wallet == balance + 15,
			"The job should be replayable without awarding a second reward."):
		return
	print("Container pickup, loading, delivery, unloading and replay passed.")
	game._finish_quit(false)

func check(condition: bool, failure: String) -> bool:
	if not condition:
		printerr(failure)
		quit(1)
	return condition
