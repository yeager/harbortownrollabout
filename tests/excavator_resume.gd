extends SceneTree

func _initialize() -> void:
	call_deferred("check_resume")

func check_resume() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game.vehicle_selector.get_child(game.VEHICLE_NAMES_ALL.size()).pressed.emit()
	game.start_button.pressed.emit()
	game.set_process(false)
	game.traffic_data.clear()
	game.mouse_steering = 1.0
	for frame in 94:
		game._drive_excavator(1.0 / 60)
	game.mouse_steering = 0.0
	game.mouse_gas = true
	var off_slab := false
	for frame in 500:
		game._drive_excavator(1.0 / 60)
		var hull: AABB = game._crawler_bounds()
		var footprint := Rect2(hull.position.x, hull.position.z, hull.size.x, hull.size.z)
		if not game.EQUIPMENT_YARD.intersects(footprint):
			off_slab = true
			break
	if not off_slab or not is_equal_approx(game.excavator.position.y, game._surface_height(game.excavator.position.x, game.excavator.position.z)):
		printerr("The excavator could not drive off the slab onto the surrounding ground")
		quit(1)
		return
	game.mouse_gas = false
	game.cab_turntable.rotation.y = .6
	var operator: Node3D = game.excavator_operator.get_node("Driver")
	var cushion: MeshInstance3D = game.cab_turntable.find_child("Seat cushion", true, false)
	var footrest: MeshInstance3D = game.cab_turntable.get_node("Excavator operator footrest")
	var hips := cushion.to_local(operator.to_global(Vector3(0,.64,0)))
	assert(absf(hips.y-cushion.get_aabb().end.y) < .02)
	for boot_name in ["Left boot", "Right boot"]:
		var boot := operator.get_node("Excavator operator legs").get_node(boot_name) as MeshInstance3D
		var sole := boot.get_aabb().get_center()
		sole.y = boot.get_aabb().position.y
		assert(absf(footrest.to_local(boot.to_global(sole)).y-footrest.get_aabb().end.y) < .005)
	var grips: Array[Node] = game.cab_turntable.find_children("Joystick grip*", "MeshInstance3D", true, false)
	assert(grips.size() == 2)
	for grip: MeshInstance3D in grips:
		var arm: Node3D = operator.get_meta("arms")[int(grip.position.x < cushion.position.x)]
		var hand := arm.get_node("Hand") as Node3D
		assert(hand.to_global(game.PALM_GRIP).distance_to(grip.to_global(grip.get_aabb().get_center())) < .005)
	game.boom_joint.rotation.x = -.6
	game.bucket_joint.rotation.x = -.3
	var base: Transform3D = game.excavator.transform
	var previous_hose_bounds := AABB()
	for angle in [-.62, .65]:
		game.stick_joint.rotation.x = angle
		game._drive_excavator(0)
		game._update_stick_hoses()
		var bucket_pose: Transform3D = game.bucket_joint.global_transform
		var expected_hose_bounds: AABB = game.stick_hose_mesh.get_aabb()
		if not expected_hose_bounds.has_volume() or expected_hose_bounds.is_equal_approx(previous_hose_bounds):
			printerr("The hose geometry must change between the stick limits")
			quit(1)
			return
		previous_hose_bounds = expected_hose_bounds
		game._save_checkpoint()
		await release_game(game)
		game = load("res://main.tscn").instantiate()
		root.add_child(game)
		game._resume_road_checkpoint()
		if not game.operating_excavator or game.listener.get_parent() != game.cab_turntable \
				or not game.excavator.transform.is_equal_approx(base) \
				or not game.bucket_joint.global_transform.is_equal_approx(bucket_pose) \
				or not game.stick_hose_mesh.get_aabb().is_equal_approx(expected_hose_bounds):
			printerr("Excavator, bucket or hose pose lost after restart at stick angle ", angle)
			quit(1)
			return
	game.mouse_gas = true
	for frame in 45:
		game._process(1.0 / 60)
	if game.excavator.position.distance_to(base.origin) < .5:
		printerr("Excavator did not drive after restart")
		quit(1)
		return
	game.excavator.position = Vector3(70, 0, 20)
	game._save_checkpoint()
	await release_game(game)
	game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game._resume_road_checkpoint()
	if not game.operating_excavator or not game._crawler_clear():
		printerr("A saved excavator position in the canal did not return to the equipment yard")
		quit(1)
		return
	print("Restored valid excavator and bucket poses and recovered an invalid canal position.")
	game._finish_quit(false)

func release_game(game: Node) -> void:
	for player in game.find_children("*", "AudioStreamPlayer3D", true, false):
		player.stop()
	for player in game.find_children("*", "AudioStreamPlayer", true, false):
		player.stop()
	game.queue_free()
	await create_timer(.4).timeout
