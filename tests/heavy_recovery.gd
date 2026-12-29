extends SceneTree
## Reuse the test profile with -- --verify-rewards after completing both deliveries.

func _initialize() -> void:
	create_timer(120).timeout.connect(func():
		printerr("Heavy recovery scenario exceeded its time limit")
		quit(1))
	check_recovery.call_deferred()

func check_recovery() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	if OS.get_cmdline_user_args() == PackedStringArray(["--verify-rewards"]):
		assert(game.find_child("ResumeCheckpoint", true, false) == null,
			"The menu must not offer to continue a completed recovery")
		game._resume_road_checkpoint()
		assert(game.mode == "menu" and not game.heavy_recovery.loaded())
		assert(game.road_checkpoint.is_empty(), "A completed round must not reopen an active job")
		assert(game.wallet == 40 and game.delivery_points == 40)
		assert(game.phone.delivery_receipts.count(game.phone.HEAVY_RECOVERY_RECEIPT) == 2)
		for receipt_index in game.phone.delivery_receipts.size():
			if game.phone.delivery_receipts[receipt_index] == game.phone.HEAVY_RECOVERY_RECEIPT:
				assert(game.phone.delivery_receipt_vehicles.get(receipt_index) == game.VEHICLE_NAMES_ALL[game.HEAVY_RECOVERY])
		print("PASS: reopening preserves both rewards and receipts without resuming or paying again")
		game._finish_quit(false)
		return
	game._on_vehicle_selected(game.HEAVY_RECOVERY)
	game.start_button.pressed.emit()
	game.phone.open_button.pressed.emit()
	game.phone.take_job.pressed.emit()
	var recovery = game.heavy_recovery
	var starting_wallet: int = game.wallet
	var starting_points: int = game.delivery_points
	var starting_receipts: int = game.phone.delivery_receipts.count(game.phone.HEAVY_RECOVERY_RECEIPT)
	assert(game.player_wheels.size()==8)
	assert(game.front_knuckles.size()==4)
	assert(game.vehicle_index==55)
	var winding: Mesh
	for model: Node3D in [game.vehicle_model, game.parked_cars[game.HEAVY_RECOVERY]]:
		var drums := model.find_children("Recovery winch drum*", "MeshInstance3D", true, false)
		var boom := model.find_child("Main recovery boom", true, false) as MeshInstance3D
		var local := model.global_transform.affine_inverse()
		var beam := local * boom.global_transform * boom.get_aabb()
		assert(drums.size() == 2)
		for drum: MeshInstance3D in drums:
			var bounds := local * drum.global_transform * drum.get_aabb()
			assert(not bounds.intersects(beam))
			assert(absf(absf(bounds.get_center().x) + bounds.size.x * .5 - .72) < .001)
			var coil := drum.get_node("Wire and retaining flanges") as MeshInstance3D
			assert(coil.mesh.get_faces().size() <= 1800 * 3)
			assert(winding == null or winding == coil.mesh)
			winding = coil.mesh
		for disc: MeshInstance3D in model.find_children("Wound recovery wire*", "MeshInstance3D", true, false):
			assert(not disc.visible)
	assert(game._vehicle_payload()==0)
	print("Heavy home: ",game.ambulance.position," size: ",game.player_half_size)
	var home: AABB = game.ambulance.global_transform*game._model_bounds(game.ambulance,game.vehicle_model)
	for obstacle in game.building_bounds:
		assert(not home.intersects(obstacle),"Heavy depot overlaps building: "+str(obstacle))
	for expected in range(4):
		assert(recovery.leg==expected)
		var pickup := expected % 2 == 0
		if pickup:
			if not yard_arrows_stay_on_site(game, recovery):
				quit(1)
				return
			if not drive_to_pickup(game, recovery):
				quit(1)
				return
		var truck_pose: Transform3D = game.ambulance.global_transform
		var load_yaw: float = recovery.targets[expected / 2].rotation.y
		assert(game._at_target())
		if pickup:
			var blocker := Node3D.new()
			game.add_child(blocker)
			blocker.global_position = recovery.destination()
			var traffic := {"actor": blocker, "width": 1.0, "length": 2.4}
			game.traffic_data.append(traffic)
			game._help_at_target()
			assert(recovery.elapsed == 0.0 and game.ambulance.global_transform.is_equal_approx(truck_pose),
				"Pickup alignment must wait for visible traffic without moving the truck")
			assert(game.message == "The recovery bay is blocked. Move a little and try again.")
			blocker.hide()
			game._help_at_target()
			game.traffic_data.pop_back()
			blocker.queue_free()
		else:
			game._help_at_target()
		assert(recovery.elapsed>0,"Alignment blocked on leg "+str(expected))
		game.sound_on = true
		for step in range(230):
			recovery.advance(1.0/60)
			var contact: AudioStreamPlayer3D = game.vehicle_audio.recovery_contact
			if step == (140 if pickup else 118):
				game.vehicle_audio.update(game, .016)
				assert(contact and contact.playing)
				assert(contact.global_position.is_equal_approx(recovery._attachment()))
				assert(contact.stream == (preload("res://audio/hook_contact.wav") if pickup else preload("res://audio/cargo_latch.wav")))
				contact.stop()
			else:
				assert(not contact or not contact.playing)
			if step in [12, 107, 150, 195, 229]:
				game.vehicle_audio.update(game, .016)
				var tool: AudioStreamPlayer3D = game.vehicle_audio.recovery_tool
				assert(tool.playing == (step < 216 and (pickup or step != 150)))
				if tool.playing:
					assert(tool.global_position.is_equal_approx(recovery.lift.global_position))
					var winch: bool = tool.stream == game.vehicle_audio.loop("res://audio/recovery_winch.wav")
					assert(winch == (pickup and step == 107))
			if not pickup:
				assert(game.ambulance.global_transform.is_equal_approx(truck_pose), "Unloading must leave the truck where it stopped")
				assert(absf(angle_difference(recovery.targets[expected / 2].rotation.y, load_yaw)) < .001,
					"Unloading must retain the cargo's heading")
		assert(recovery.leg==expected+1)
		assert(recovery.elapsed==0)
		var deliveries := floori((expected + 1) / 2.0)
		assert(game.wallet == starting_wallet + 20 * deliveries)
		assert(game.delivery_points == starting_points + 20 * deliveries)
		assert(game.phone.delivery_receipts.count(game.phone.HEAVY_RECOVERY_RECEIPT) == starting_receipts + deliveries)
		if recovery.loaded():
			assert(game._vehicle_payload()>12000)
			assert(game._mission_destination().x==recovery.HOME.x)
			var state: Dictionary = recovery.checkpoint()
			recovery.restore(state)
			assert(recovery.loaded())
			assert(recovery.convoy_clear(game.ambulance.global_transform),"Loaded convoy blocks itself")
			var bus: Node3D = recovery.targets[expected/2]
			var before: Vector3 = game.ambulance.position
			var lifted: Array[Node3D] = []
			var supported: Array[Node3D] = []
			for wheel: Node3D in recovery.wheels[expected/2]:
				if bus.to_local(wheel.global_position).z<0: lifted.append(wheel)
				else: supported.append(wheel)
			assert(not lifted.is_empty() and not supported.is_empty())
			var front_angle := lifted[0].rotation.x
			var rear_angle := supported[0].rotation.x
			if not yard_arrows_stay_on_site(game, recovery):
				quit(1)
				return
			if not drive_to_yard(game, recovery):
				quit(1)
				return
			assert(game.ambulance.position.distance_to(before) >= 8.0)
			assert(is_equal_approx(lifted[0].rotation.x,front_angle),"Lifted front wheels should not roll")
			assert(not is_equal_approx(supported[0].rotation.x,rear_angle),"Supported rear wheels must roll")
	assert(game.mode=="complete")
	assert(game.mission_index==3)
	print("PASS: heavy vehicle selection, 8 wheels/4 steering joints, bus/truck pickup-delivery, payload, checkpoint and completion")
	game._finish_quit(false)


func drive_to_pickup(game: Node3D, recovery: Node3D) -> bool:
	const STEP := 1.0 / 60.0
	var truck := game.ambulance as Node3D
	var destination: Vector3 = recovery.destination()
	var target := Vector2(destination.x, destination.z)
	var start := Vector2(truck.position.x, truck.position.z)
	var forward := -truck.basis.z
	var reverse := Vector2(forward.x, forward.z).dot(start.direction_to(target)) < -.15
	var stopping := false
	for frame in range(2400):
		var position := Vector2(truck.position.x, truck.position.z)
		forward = -truck.basis.z
		var direction := -Vector2(forward.x, forward.z) if reverse else Vector2(forward.x, forward.z)
		var error := direction.angle_to(position.direction_to(target))
		stopping = stopping or position.distance_to(target) < 4.8
		game.mouse_steering = clampf(error * (-2.6 if reverse else 2.6), -1.0, 1.0)
		game.mouse_brake = (reverse and not stopping) or (stopping and not reverse)
		game.mouse_gas = (not reverse and not stopping and game.speed < 2.8) or (reverse and stopping)
		game.street_signals.advance(STEP)
		game.tram.advance(STEP, false, 0.0, 0.0)
		game._update_traffic(STEP)
		game._drive(STEP)
		recovery.advance(STEP)
		if stopping and recovery.can_act():
			print("Heavy pickup reached from ", start, " to ", truck.position)
			game.mouse_brake = false
			game.mouse_gas = false
			game.mouse_steering = 0.0
			return true
	printerr("Cannot reach heavy pickup ", target, " from ", truck.position, " in leg ", recovery.leg)
	return false


func drive_to_yard(game: Node3D, recovery: Node3D) -> bool:
	const STEP := 1.0 / 60.0
	var truck := game.ambulance as Node3D
	var start := Vector2(truck.position.x, truck.position.z)
	var course := Curve2D.new()
	for point in recovery.delivery_course():
		course.add_point(point)
	var distance := course.get_baked_length()
	var progress := 0.0
	var braking := false
	for frame in range(2400):
		var position := Vector2(truck.position.x, truck.position.z)
		progress = maxf(progress, course.get_closest_offset(position))
		var aim := course.sample_baked(minf(progress + 2.2, distance))
		var forward := -truck.basis.z
		var error := Vector2(forward.x, forward.z).angle_to(position.direction_to(aim))
		braking = braking or (progress >= distance - 1.5 and recovery.destination().distance_to(truck.position) < 5.8)
		game.mouse_steering = clampf(error * 2.6, -1.0, 1.0)
		game.mouse_gas = not braking and game.speed < 2.8
		game.mouse_brake = braking
		game.street_signals.advance(STEP)
		game.tram.advance(STEP, false, 0.0, 0.0)
		game._update_traffic(STEP)
		game._drive(STEP)
		recovery.advance(STEP)
		if braking and recovery.can_act():
			print("Heavy convoy drove from ", start, " to ", truck.position, " with its load attached.")
			game.mouse_brake = false
			game.mouse_steering = 0.0
			return true
	printerr("Loaded heavy recovery did not reach the yard: ", truck.position, ", route progress ", progress, " of ", distance)
	var load_body: Node3D = recovery.targets[recovery.leg / 2]
	var vicinity: AABB = (load_body.global_transform * recovery.bounds[recovery.leg / 2]).expand(truck.global_position).grow(2.0)
	for obstacle: AABB in game._road_obstacles(game._visible_parked_bounds()):
		if vicinity.intersects(obstacle):
			printerr("Nearby solid: ", obstacle)
	for vehicle: Dictionary in game.traffic_data:
		var traffic_bounds: AABB = game._traffic_bounds(vehicle)
		if vicinity.intersects(traffic_bounds):
			printerr("Nearby traffic: ", traffic_bounds)
	return false


func yard_arrows_stay_on_site(game: Node3D, recovery: Node3D) -> bool:
	game._update_route_arrows()
	var visible_arrows := 0
	for arrow: Node3D in game.route_arrows:
		if not arrow.visible:
			continue
		visible_arrows += 1
		if not recovery.SITE.has_point(Vector2(arrow.position.x, arrow.position.z)):
			printerr("The heavy recovery guide leaves the yard at ", arrow.position)
			return false
	if visible_arrows == 0:
		printerr("The heavy recovery guide has no visible arrows for leg ", recovery.leg)
	return visible_arrows > 0
