extends SceneTree

func _initialize() -> void:
	verify.call_deferred()

func verify() -> void:
	var deadline := Timer.new()
	deadline.one_shot = true
	deadline.timeout.connect(func():
		printerr("Milling checkpoint scenario did not finish.")
		quit(1))
	root.add_child(deadline)
	deadline.start(50.0)
	var game = preload("res://main.tscn").instantiate()
	root.add_child(game)
	while not is_instance_valid(game.start_button) or not game.start_button.is_inside_tree():
		await process_frame
	game._on_vehicle_selected(game.ROAD_MILL)
	assert(game.vehicle_index == game.ROAD_MILL)
	game._start_game()
	game.set_process(false)
	var car: Node3D = game.ambulance
	assert(game.mill_tracks.size() == 4)
	check_belt_links(game)
	assert(not game.parked_cars[game.ROAD_MILL].visible)
	var coins: int = game.wallet
	var original := car.position
	assert(Vector2(original.x,original.z).is_equal_approx(game.WorkVehicleYard.MILL_BAY))
	var yard = game.work_vehicle_yard
	assert(not yard.milled_surface.visible)
	assert(game.phone.current_job == game.MILLING_JOB and not game.phone.take_job.visible)
	assert(game.mission_marker.visible)
	var start: Vector3 = yard.milling_lane.to_global(Vector3(3,0,yard.MILL_LANE_START))
	yard.mill_lane(start + Vector3.BACK, start + Vector3.BACK + Vector3.RIGHT, Vector3.RIGHT)
	yard.mill_lane(start + Vector3.RIGHT * 2, start + Vector3.RIGHT * 3, Vector3.RIGHT)
	assert(is_zero_approx(yard.milled_length))
	assert(yard.mill_truck_wheels.size() == 6)
	Input.action_press("ui_up")
	for i in range(600):
		game._drive(1.0/60)
		if yard.milled_length >= 3.0:
			break
	Input.action_release("ui_up")
	game.sound_on = true
	game.vehicle_audio.update(game, .016)
	assert(game.vehicle_audio.asphalt_cut != null and game.vehicle_audio.asphalt_cut.playing)
	assert(game.vehicle_audio.asphalt_cut.global_position.is_equal_approx(game.mill_drum.global_position))
	game.sound_on = false
	game.vehicle_audio.update(game, .016)
	assert(not game.vehicle_audio.asphalt_cut.playing)
	var progress: float = yard.milled_length
	assert(progress >= 3.0 and progress < 4.0)
	assert(game.wallet == coins)
	var truck_position: Vector3 = yard.mill_truck.position
	var load_scale: Vector3 = yard.mill_truck_load.scale
	game._save_checkpoint()
	var saved_pose := car.transform
	game.queue_free()
	await process_frame
	game = preload("res://main.tscn").instantiate()
	root.add_child(game)
	while not is_instance_valid(game.start_button):
		await process_frame
	var resume := game.find_child("ResumeCheckpoint", true, false) as Button
	assert(resume != null)
	resume.pressed.emit()
	game.set_process(false)
	yard = game.work_vehicle_yard
	car = game.ambulance
	assert(car.transform.is_equal_approx(saved_pose), "Resume must retain the working pose beneath the raised conveyor.")
	var support_truck: AABB = game.roadside_solids[yard.mill_truck_obstacle]
	var extent: Vector2 = game._player_extent()
	assert(is_zero_approx(game._checkpoint_obstacle_overlap_depth(support_truck, extent, car.basis)))
	assert(game._vehicle_overlap_depth(support_truck, extent, car.basis) > .02,
		"Fixture must exercise the conveyor overlap rejected by the old restore path.")
	var other_obstacle := support_truck
	other_obstacle.position.z += .001
	assert(is_equal_approx(game._checkpoint_obstacle_overlap_depth(other_obstacle, extent, car.basis),
		game._vehicle_overlap_depth(other_obstacle, extent, car.basis)))
	var opposite := Basis(Vector3.UP, PI * .5)
	assert(is_equal_approx(game._checkpoint_obstacle_overlap_depth(support_truck, extent, opposite),
		game._vehicle_overlap_depth(support_truck, extent, opposite)))
	# The conveyor clearance must not excuse a chassis inside the support truck.
	car.position.x = support_truck.get_center().x
	assert(game._checkpoint_obstacle_overlap_depth(support_truck, extent, car.basis) > .02)
	car.transform = saved_pose
	assert(is_equal_approx(yard.milled_length, progress))
	assert(yard.mill_truck.position.is_equal_approx(truck_position))
	assert(yard.mill_truck_load.scale.is_equal_approx(load_scale))
	assert(yard.mill_truck_load.visible and yard.milled_surface.visible)
	var flow: CPUParticles3D = game.mill_discharge.get_parent()
	assert(not flow.emitting)
	var truck_angles: Array[float] = []
	for wheel: Node3D in yard.mill_truck_wheels:
		truck_angles.append(wheel.rotation.x)
	var roller_angles: Dictionary[Node3D, float] = {}
	var roller_radii: Dictionary[Node3D, float] = {}
	for track in game.mill_tracks:
		assert(track.drums.size() == 2 and track.support_rollers.size() == 5)
		check_roller_clearances(track)
		for wheel: Node3D in track.drums:
			roller_radii[wheel] = track.drum_radius
		for wheel: Node3D in track.support_rollers:
			roller_radii[wheel] = track.support_roller_radius
	Input.action_press("ui_up")
	var position_before_step := car.position
	for i in range(600):
		position_before_step = car.position
		for wheel in roller_radii:
			roller_angles[wheel] = wheel.rotation.x
		game._drive(1.0/60)
		if yard.milled_length >= yard.MILL_LANE_LENGTH:
			break
	if not check_milling_rollers(roller_angles, roller_radii, car.position.x - position_before_step.x, 1.0):
		return
	Input.action_release("ui_up")
	assert(yard.milled_surface.visible)
	assert(yard.mill_truck_load.visible)
	assert(is_equal_approx(truck_position.z - yard.mill_truck.position.z, yard.MILL_LANE_LENGTH - progress))
	assert(is_equal_approx(yard.milled_length, yard.MILL_LANE_LENGTH), str(yard.milled_length, " position: ", car.position))
	assert(is_equal_approx(yard.milled_surface.scale.z, yard.MILL_LANE_LENGTH))
	assert(game.wallet == coins + 15)
	assert(game.phone.delivery_receipts.count("Milling complete.") == 1)
	assert(game.road_checkpoint.milled_length == yard.MILL_LANE_LENGTH)
	assert(game.phone.current_job.is_empty() and not game.mission_marker.visible)
	var gate := yard.mill_truck.find_child("Tailgate", true, false) as MeshInstance3D
	var gate_bounds := gate.global_transform * gate.get_aabb()
	var channel := game.mill_conveyor.find_child("Conveyor side channel", false, false) as MeshInstance3D
	var section := channel.get_aabb()
	var low := channel.to_global(Vector3(0, section.position.y, section.end.z))
	var high := channel.to_global(Vector3(0, section.position.y, section.position.z))
	var rise := high - low
	var angle := rad_to_deg(atan2(rise.y, Vector2(rise.x, rise.z).length()))
	assert(absf(angle - 25.0) < .5, str("Conveyor inclination: ", angle))
	var gate_y := lerpf(low.y, high.y, inverse_lerp(low.x, high.x, gate_bounds.position.x))
	assert(gate_y - gate_bounds.end.y >= .10, str("Tailgate clearance: ", gate_y - gate_bounds.end.y))
	var hood := game.mill_conveyor.find_child("Discharge hood", false, false) as Node3D
	var bed: Node3D = gate.get_parent().get_parent()
	var outlet := bed.to_local(hood.global_position)
	assert(outlet.z > .15 and outlet.z < 5.0, str("Outlet: ", outlet))
	print("Conveyor inclination: ", angle, " degrees. Tailgate clearance: ", gate_y - gate_bounds.end.y)
	for i in yard.mill_truck_wheels.size():
		var wheel: Node3D = yard.mill_truck_wheels[i]
		var expected: float = (yard.MILL_LANE_LENGTH - progress) / float(wheel.get_meta("radius"))
		assert(absf(angle_difference(truck_angles[i] + expected, wheel.rotation.x)) < .015)
	for i in range(120):
		game._drive(1.0/60)
	for wheel in roller_radii:
		roller_angles[wheel] = wheel.rotation.x
	position_before_step = car.position
	Input.action_press("ui_down")
	game._drive(1.0/60)
	Input.action_release("ui_down")
	if not check_milling_rollers(roller_angles, roller_radii, car.position.x - position_before_step.x, -1.0):
		return
	print("All 28 track wheels followed the ground speed in both directions.")
	assert(game.wallet == coins + 15)
	print("Road mill cut the full eight-metre lane from its menu spawn and earned one payment.")
	var heard_truck := false
	var clearance_origin: Vector3 = yard.mill_truck.position
	for wheel_index in yard.mill_truck_wheels.size():
		truck_angles[wheel_index] = yard.mill_truck_wheels[wheel_index].rotation.x
	for frame in range(300):
		game._process(1.0/60)
		if yard.mill_truck.has_meta("special_motor_player"):
			var truck_motor: AudioStreamPlayer3D = yard.mill_truck.get_meta("special_motor_player")
			if truck_motor.playing:
				assert(truck_motor.get_parent() == yard.mill_truck and game.milling_crew_speed.x > 0)
				assert(truck_motor.stream == game.vehicle_audio.loop(game.vehicle_audio.profile("tipper").engine))
				heard_truck = true
	assert(heard_truck and not yard.mill_truck.get_meta("special_motor_player").playing)
	var clearance: float = yard.MILL_TRUCK_CLEARANCE_TRAVEL
	assert(is_equal_approx(clearance_origin.z - yard.mill_truck.position.z, clearance))
	assert(yard.mill_truck_load.visible)
	for wheel_index in yard.mill_truck_wheels.size():
		var wheel: Node3D = yard.mill_truck_wheels[wheel_index]
		var expected := clearance / float(wheel.get_meta("radius"))
		assert(absf(angle_difference(truck_angles[wheel_index] + expected, wheel.rotation.x)) < .015)
	print("The loaded truck rolled clear of the lane on all six wheels.")
	game.vehicle_index = game.PAVER
	game.free_drive = true
	game._load_vehicle_model()
	game.speed = 0.0
	game.steering = 0.0
	car.rotation.y = yard.MILL_YAW
	car.position = start + Vector3.RIGHT * (game.PavingSite.SCREED - .20)
	car.position.y = game._surface_height(car.position.x, car.position.z)
	Input.action_press("ui_up")
	for frame in range(600):
		game._process(1.0/60)
		if yard.resurfaced_length >= yard.MILL_LANE_LENGTH:
			break
	Input.action_release("ui_up")
	assert(is_equal_approx(yard.resurfaced_length, yard.MILL_LANE_LENGTH), str(yard.resurfaced_length, " at ", car.position))
	assert(yard.resurfaced_strip.visible)
	assert(yard.resurfaced_strip.position.z == yard.milled_surface.position.z)
	assert(is_zero_approx(game.paving.laid))
	print("The asphalt paver resurfaced all eight metres over the milled strip.")
	car.position = Vector3(-164.0, -.018, 57.8)
	game.speed = 0.0
	for frame in range(500):
		game._process(1.0/60)
		if yard.mill_roller_travel == yard.MILL_ROLLER_PASS:
			break
	assert(not is_instance_valid(game.vehicle_audio.milling_reverse))
	assert(yard.mill_roller.visible)
	var roller_motor: AudioStreamPlayer3D = yard.mill_roller.get_meta("special_motor_player")
	assert(roller_motor.playing and roller_motor.get_parent() == yard.mill_roller)
	assert(roller_motor.stream == game.vehicle_audio.loop(game.vehicle_audio.roller_profile.engine))
	game._toggle_pause()
	assert(not roller_motor.playing)
	game._toggle_pause()
	assert(not roller_motor.playing)
	assert(yard.compacted_strip.visible)
	assert(is_equal_approx(yard.compacted_strip.scale.z, yard.MILL_LANE_LENGTH))
	for axle: Node3D in yard.mill_roller_parts:
		var radius := .72 if axle == yard.mill_roller_parts[0] else .68
		assert(absf(angle_difference(yard.MILL_ROLLER_PASS / radius, axle.rotation.x)) < .015, str(axle.name, " ", axle.rotation.x))
	print("The roller compacted the full strip and all three axle pivots followed its travel.")
	for frame in range(500):
		game._process(1.0/60)
		if frame == 3:
			assert(roller_motor.playing)
			var warning: AudioStreamPlayer3D = game.vehicle_audio.milling_reverse
			assert(warning.playing and warning.get_parent() == yard.mill_roller)
			assert(warning.stream == preload("res://audio/work_reverse_warning.wav"))
			game._toggle_pause()
			assert(not warning.playing)
			game._toggle_pause()
			assert(not warning.playing)
			var parked: Vector3 = car.position
			car.position = yard.mill_roller.global_position
			var blocked: float = yard.mill_roller_travel
			game._process(1.0/60)
			assert(yard.mill_roller_travel == blocked and not warning.playing)
			car.position = parked
		if frame == 4:
			assert(game.vehicle_audio.milling_reverse.playing)
	assert(not game.vehicle_audio.milling_reverse.playing)
	assert(not roller_motor.playing)
	assert(is_equal_approx(yard.mill_roller_travel, yard.MILL_ROLLER_FINISH))
	for axle: Node3D in yard.mill_roller_parts:
		var radius := .72 if axle == yard.mill_roller_parts[0] else .68
		assert(absf(angle_difference(-1.0 / radius, axle.rotation.x)) < .015)
	game.vehicle_index = game.ROAD_MARKER
	game.parked_cars[game.ROAD_MARKER].hide()
	game._load_vehicle_model()
	car.rotation.y = yard.MILL_YAW
	var nozzle: Vector3 = game.vehicle_model.to_local(game.road_marker_nozzle.global_position)
	var paint_start: Vector3 = yard.milling_lane.to_global(Vector3(yard.MILL_EDGE_LINE_X,0,yard.MILL_LANE_START+.12))
	car.position = paint_start - car.basis * nozzle
	car.position.y = game._surface_height(car.position.x, car.position.z)
	game.speed = 0.0
	game._process(1.0/60)
	assert(yard.painting_guide.visible)
	assert(is_equal_approx(yard.painting_guide.position.x + nozzle.x, yard.MILL_EDGE_LINE_X))
	assert(not game.road_marker_spray.visible)
	Input.action_press("ui_up", .28)
	var saw_spray := false
	for frame in range(720):
		game._drive(1.0/60)
		saw_spray = saw_spray or game.road_marker_spray.visible
		if yard.painted_length >= yard.MILL_LANE_LENGTH:
			break
	Input.action_release("ui_up")
	assert(is_equal_approx(yard.painted_length, yard.MILL_LANE_LENGTH), str(yard.painted_length, " at ", car.position))
	assert(yard.painted_line.visible)
	assert(saw_spray)
	game._process(1.0/60)
	assert(not yard.painting_guide.visible)
	assert(not game.road_marker_spray.visible)
	print("The marking truck painted all eight metres after the roller reversed clear.")
	game._save_checkpoint()
	check_finished_checkpoint.call_deferred(game, coins, clearance)

func check_finished_checkpoint(game: Node3D, coins: int, clearance: float) -> void:
	game.queue_free()
	await process_frame
	game = preload("res://main.tscn").instantiate()
	root.add_child(game)
	game._resume_road_checkpoint()
	game.set_process(false)
	var yard = game.work_vehicle_yard
	assert(game.vehicle_index == game.ROAD_MARKER)
	assert(yard.milled_surface.visible and is_equal_approx(yard.milled_length, yard.MILL_LANE_LENGTH))
	assert(yard.resurfaced_strip.visible and is_equal_approx(yard.resurfaced_length, yard.MILL_LANE_LENGTH))
	assert(yard.compacted_strip.visible and is_equal_approx(yard.mill_roller_travel, yard.MILL_ROLLER_FINISH))
	assert(yard.painted_line.visible and is_equal_approx(yard.painted_length, yard.MILL_LANE_LENGTH))
	assert(game.wallet == coins + 15 and game.phone.delivery_receipts.count("Milling complete.") == 1)
	var truck_before_reset: Vector3 = yard.mill_truck.position
	var truck_angles: Array[float] = []
	for wheel: Node3D in yard.mill_truck_wheels:
		truck_angles.append(wheel.rotation.x)
	game._start_game()
	var reset_travel: float = truck_before_reset.z - yard.mill_truck.position.z
	assert(is_equal_approx(reset_travel, -yard.MILL_LANE_LENGTH - clearance))
	for index in yard.mill_truck_wheels.size():
		var wheel: Node3D = yard.mill_truck_wheels[index]
		var expected := reset_travel / float(wheel.get_meta("radius"))
		assert(absf(angle_difference(truck_angles[index] + expected, wheel.rotation.x)) < .015,
			"Incorrect wheel rotation when returning the milling tipper: " + str(wheel.name))
	print("All six milling tipper wheels rotated in reverse when the job reset.")
	assert(is_zero_approx(yard.milled_length))
	assert(not yard.mill_truck_load.visible and not yard.milled_surface.visible)
	assert(not yard.resurfaced_strip.visible and is_zero_approx(yard.resurfaced_length))
	assert(not yard.painted_line.visible and is_zero_approx(yard.painted_length))
	print("Checkpoint restored the partial cut and matching truck load, resumed to completion, and reset for a new trip.")
	# Let pending mirror/render-target work finish before destroying the scene.
	if DisplayServer.get_name() != "headless":
		for frame in range(3):
			await process_frame
			await RenderingServer.frame_post_draw
	game._finish_quit(false)


func check_milling_rollers(angles: Dictionary[Node3D, float], radii: Dictionary[Node3D, float],
		travel: float, direction: float) -> bool:
	if travel * direction <= .0001:
		printerr("The milling machine did not move in the expected direction.")
		quit(1)
		return false
	for wheel in angles:
		var expected := -travel / radii[wheel]
		if absf(angle_difference(angles[wheel] + expected, wheel.rotation.x)) > .0002:
			printerr("Incorrect rotation at ", wheel.get_path())
			quit(1)
			return false
	return true


func check_belt_links(game: Node3D) -> void:
	var reference := Node3D.new()
	game.work_vehicle_yard.build_milling_machine(reference)
	var loops: Array = game.mill_tracks.duplicate()
	loops.append(game.mill_conveyor)
	for loop in loops:
		var original = reference.get_node(game.vehicle_model.get_path_to(loop))
		var group: MultiMesh = loop.moving_links
		assert(loop.links.is_empty() and group.instance_count == original.links.size())
		assert(group.instance_count == (37 if loop == game.mill_conveyor else 36))
		var view := loop.find_child("* instances", false, false) as MultiMeshInstance3D
		assert(view and view.multimesh == group)
		for part in original.links:
			assert(part.mesh == group.mesh and part.material_override == view.material_override)
		if DisplayServer.get_name() == "headless":
			continue
		var initial_phase: float = loop.phase
		var roller_poses: Dictionary[Node3D, Transform3D] = {}
		for roller in loop.drums + loop.support_rollers:
			roller_poses[roller] = roller.transform
		original.advance(initial_phase)
		for motion in [Vector2.ZERO, Vector2(.48, .13), Vector2(-1.3, -.07), Vector2(9.2, 0)]:
			var distance: float = motion.x + motion.y * loop.position.x
			loop.advance(distance)
			original.advance(distance)
			for i in group.instance_count:
				var actual := group.get_instance_transform(i)
				assert(actual.is_equal_approx(original.links[i].transform))
				assert(group.custom_aabb.grow(.00001).encloses(actual * group.mesh.get_aabb()))
		loop.phase = initial_phase
		loop.advance(0.0)
		for roller in loop.drums + loop.support_rollers:
			roller.transform = roller_poses[roller]
	reference.free()


func check_roller_clearances(track: Node3D) -> void:
	var shoe := track.moving_links.mesh as BoxMesh
	var contact_y: float = -track.drum_radius + shoe.size.y * .5
	for roller: Node3D in track.support_rollers:
		var wheel := roller.get_node("Lower support roller") as MeshInstance3D
		var radius := wheel.mesh.get_aabb().size.x * .5
		assert(is_equal_approx(radius, track.support_roller_radius))
		assert(is_equal_approx(roller.position.y - radius, contact_y))
		assert(wheel.basis.y.x * signf(track.position.x) > .999)
		for neighbour: Node3D in track.support_rollers:
			if neighbour != roller:
				assert(neighbour.position.distance_to(roller.position) > 2.0 * radius)
		for end: Node3D in track.drums:
			var sprocket := end.get_node("Track sprocket") as MeshInstance3D
			var centre_distance := Vector2(end.position.y, end.position.z).distance_to(
				Vector2(roller.position.y, roller.position.z))
			assert(centre_distance > radius + sprocket.mesh.get_aabb().size.x * .5)
