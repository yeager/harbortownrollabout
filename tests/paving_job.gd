extends SceneTree

func _initialize() -> void:
	verify.call_deferred()

func fail(reason: String) -> void:
	printerr(reason)
	quit(1)

func check_paver_drive_step(game, direction: int) -> bool:
	var tracks = game.bulldozer_tracks
	var before: Vector3 = game.ambulance.position
	var prior_offsets: Vector2 = tracks.offsets
	var prior_angles: Array = tracks.paver_rollers.map(func(roller: Node3D): return roller.rotation.x)
	game._process(1.0 / 60.0)
	var distance: float = (game.ambulance.position - before).dot(-game.ambulance.basis.z)
	if distance * direction < -.0001:
		return false
	var circuit_length: float = tracks.circuit.get_baked_length()
	for side in range(2):
		var expected := fposmod(prior_offsets[side] + distance, circuit_length)
		if absf(wrapf(tracks.offsets[side] - expected, -circuit_length*.5, circuit_length*.5)) > .0002:
			return false
	for index in tracks.paver_rollers.size():
		var roll := angle_difference(prior_angles[index], tracks.paver_rollers[index].rotation.x)
		if absf(roll - distance / .255) > .0002:
			return false
	return true

func advance_and_check_roller_wheels(site, delta: float) -> bool:
	var axles: Array[Node] = site.large_parts + site.small_drums
	var before_positions: Array[Vector3] = []
	var before_rolls: Array[float] = []
	for axle: Node3D in axles:
		before_positions.append(axle.global_position)
		before_rolls.append(axle.rotation.x)
	var large_heading: Vector3 = site.large.global_basis.z
	var small_heading: Vector3 = site.small.global_basis.z
	site.advance(delta)
	var audio = site.city.vehicle_audio
	audio._update_rollers(site, site.large.global_position.lerp(site.small.global_position, .5), true, delta)
	for i in 2:
		var actor: Node3D = [site.large, site.small][i]
		var motor: AudioStreamPlayer3D = actor.get_meta("special_motor_player") if actor.has_meta("special_motor_player") else null
		var moving: bool = site.roller_speeds[i] >= .03
		assert((is_instance_valid(motor) and motor.playing) == moving)
		if moving:
			var profile: Dictionary = audio.roller_profile if i == 0 else audio.tandem_profile
			assert(motor.stream == audio.loop(profile.engine) and motor.get_parent() == actor)
	for roller: Node3D in [site.large,site.small]:
		var driver := roller.get_node("Driver") as Node3D
		var cushion := roller.find_child("Seat cushion",true,false) as MeshInstance3D
		var hips := cushion.to_local(driver.to_global(Vector3.UP*.64))
		var seat := cushion.get_aabb()
		if absf(hips.y - seat.end.y) > .02 or not Rect2(
				Vector2(seat.position.x,seat.position.z),Vector2(seat.size.x,seat.size.z)
			).has_point(Vector2(hips.x,hips.z)):
			fail("A compactor driver lost contact with the seat during a pass")
			return false
	if site.work_cones.visible:
		for part: MeshInstance3D in site.work_cones.get_children():
			var cone_bounds := part.global_transform * part.get_aabb()
			for index in [site.bounds_index,site.bounds_index+1]:
				var roller_bounds: AABB = site.city.building_bounds[index]
				if roller_bounds.intersects(cone_bounds):
					fail("A compactor entered the work cone at %s" % part.position)
					return false
	var large_midpoint := large_heading.slerp(site.large.global_basis.z, .5)
	var small_midpoint := small_heading.slerp(site.small.global_basis.z, .5)
	for index in axles.size():
		var axle := axles[index] as Node3D
		var tandem: bool = index >= site.large_parts.size()
		var radius := .415 if tandem else (.72 if index == 0 else .68)
		var heading := small_midpoint if tandem else large_midpoint
		var travel := (axle.global_position - before_positions[index]).dot(heading)
		if absf(angle_difference(before_rolls[index], axle.rotation.x) * radius - travel) > .001:
			fail("Compactor axle %d did not roll with its ground travel" % index)
			return false
	return true

func verify() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	game.set_physics_process(false)
	game._on_vehicle_selected(game.PAVER)
	game._start_game()
	var signals = game.driven_turn_signals
	for side in [-1, 1]:
		signals.advance(side, 0, true)
		var ends := {}
		var lights: Array = signals.left if side < 0 else signals.right
		for flash: MeshInstance3D in lights:
			var lens := flash.get_parent() as MeshInstance3D
			if not flash.is_visible_in_tree() or game.ambulance.to_local(flash.global_position).x * side <= 0:
				fail("Paver must flash on the selected side")
				return
			if lens.name.begins_with("Hopper amber corner marker") and lens.mesh == flash.mesh:
				ends.front = true
			elif lens.get_parent().name == "Floating screed":
				var panel := lens.get_parent() as MeshInstance3D
				var bounds := panel.get_aabb()
				if is_equal_approx(lens.position.z, bounds.position.z) and bounds.has_point(lens.position):
					ends.rear = true
		if lights.size() != 2 or ends.size() != 2:
			fail("Expected one hopper marker and one screed signal per side")
			return
	signals.advance(0, 0, false)
	var site = game.paving
	game._change_seat()
	if not game.walker.visible:
		fail("Could not reach the asphalt paver on foot")
		return
	game._change_mission_vehicle(3)
	game.free_drive = true
	game._change_seat()
	if game.walker.visible or game.free_drive or game.vehicle_index != game.PAVER \
			or game.phone.current_job != site.TASKS[0] or not game.mission_marker.visible:
		fail("Boarding the asphalt paver from free exploration must start its paving task")
		return
	await process_frame
	for roller: Node3D in [site.large,site.small]:
		var roller_driver := roller.get_node("Driver") as Node3D
		var hub_name := "Road roller steering hub" if roller == site.large else "Steering wheel hub"
		var steering := roller.find_child(hub_name,true,false) as Node3D
		if roller == site.large:
			var pad := roller.find_child("Road roller horn pad",true,false) as Node3D
			var toward_driver := roller_driver.global_position - steering.global_position
			toward_driver.y = 0.0
			if not pad or (pad.global_position-steering.global_position).dot(toward_driver) <= 0.0:
				fail("The road roller steering wheel must face the driver")
				return
		var rim_radius := .174 if roller == site.large else .175
		for arm: Node3D in roller_driver.get_meta("arms"):
			var hand := arm.get_node("Hand") as Node3D
			var rim_grip := steering.to_global(Vector3.LEFT * signf(arm.position.x) * rim_radius)
			if hand.to_global(game.PALM_GRIP).distance_to(rim_grip) > .005:
				fail("Each roller driver must hold the correct side of the wheel")
				return
			if roller == site.small:
				var upper := arm.get_child(0) as Node3D
				var forearm := arm.get_node("Forearm") as Node3D
				var bend := rad_to_deg(upper.basis.y.angle_to(forearm.basis.y))
				if bend < 20.0 or bend > 115.0:
					fail("The tandem roller driver's elbow must stay bent at the wheel, got %.1f degrees" % bend)
					return
	var original_precipitation: Vector2 = game.weather.intensity
	var roller_wiper: Node3D = site.large_wiper
	var parked_wiper := roller_wiper.transform
	game.weather.intensity = Vector2(1,0)
	game._advance_wipers(.58)
	if roller_wiper.rotation.z < 1.0 or not roller_wiper.position.is_equal_approx(parked_wiper.origin):
		fail("The large roller wiper must sweep around its fixed spindle in rain")
		return
	var sweep_phase: float = site.large_wiper_phase
	var raised_wiper := roller_wiper.transform
	game._load_vehicle_model()
	if site.large_wiper_phase != sweep_phase or not roller_wiper.transform.is_equal_approx(raised_wiper):
		fail("Reloading the player vehicle interrupted the roller wiper")
		return
	var front_glass := site.large.find_child("Cab end glazing",true,false) as MeshInstance3D
	var rubber_edge := roller_wiper.get_node("Windscreen wiper rubber edge") as MeshInstance3D
	var glass_bounds := front_glass.get_aabb()
	for frame in 64:
		game._advance_wipers(.02)
		var blade_bounds := (front_glass.global_transform.affine_inverse() * rubber_edge.global_transform) * rubber_edge.get_aabb()
		if blade_bounds.position.x < glass_bounds.position.x or blade_bounds.end.x > glass_bounds.end.x \
				or blade_bounds.position.y < glass_bounds.position.y or blade_bounds.end.y > glass_bounds.end.y \
				or blade_bounds.position.z < glass_bounds.end.z - .003:
			fail("The large roller blade must sweep over the front face within the glass edges")
			return
	game.weather.intensity = Vector2.ZERO
	game._advance_wipers(2.0)
	if not roller_wiper.transform.is_equal_approx(parked_wiper):
		fail("The large roller wiper did not return to its parked position")
		return
	game.weather.intensity = original_precipitation
	if not site.work_cones.visible:
		fail("An unfinished road must still have its work zone cones")
		return
	var cone_positions := {}
	for part: MeshInstance3D in site.work_cones.get_children():
		var bounds := part.transform * part.get_aabb()
		if bounds.position.z < site.WIDTH * .5 and bounds.end.z > -site.WIDTH * .5:
			fail("Work cone geometry must stay outside the paving width")
			return
		if part.mesh is CylinderMesh:
			cone_positions[Vector2(part.position.x,part.position.z)] = true
	if cone_positions.size() != 12:
		fail("The work zone must retain all twelve cones")
		return
	var road_sample: Vector3 = site.to_global(Vector3(12.5,0,0))
	if game.driving_surfaces.count(site.gravel_surface) != 1 \
			or game.driving_surfaces[site.road_surface_index].has_volume():
		fail("The unfinished road must register the gravel base once and keep the asphalt slot inactive")
		return
	var gravel_height: float = game._surface_height(road_sample.x, road_sample.z)
	var gravel_grip: float = site.road_grip_at(road_sample)
	if gravel_grip >= 1.0 or site.road_grip_at(road_sample + Vector3.BACK * 5.0) != 1.0:
		fail("Only the gravel work area should reduce road grip before paving")
		return
	if game.free_drive or site.stage() != 0 or not game.vehicle_model.find_child("Floating screed",true,false):
		fail("The asphalt paver did not start at the paving job")
		return
	var prompt := game.mission_marker.get_node("MissionLabel") as Label3D
	assert(prompt.fixed_size and prompt.autowrap_mode == TextServer.AUTOWRAP_WORD_SMART)
	assert(prompt.position.y > 4.0 and prompt.width * prompt.pixel_size <= .61)
	assert(prompt.text == game.tr(site.TASKS[0]).to_upper())
	var liners := game.vehicle_model.find_children("Hopper floor wear liner*", "MeshInstance3D", true, false) as Array[Node]
	assert(liners.size() == 4)
	var steel: StandardMaterial3D = liners[0].get_active_material(0)
	for liner in liners:
		assert(liner.get_active_material(0) == steel)
	assert(steel.normal_enabled and steel.normal_texture and steel.albedo_texture)
	assert(steel.roughness_texture and steel.roughness_texture == steel.metallic_texture)
	assert(steel.roughness_texture_channel == BaseMaterial3D.TEXTURE_CHANNEL_GREEN)
	assert(steel.metallic_texture_channel == BaseMaterial3D.TEXTURE_CHANNEL_BLUE)
	var wear := steel.roughness_texture.get_image()
	assert(wear.has_mipmaps())
	var centre := wear.get_pixelv(wear.get_size() / 2)
	var rim := wear.get_pixel(0, wear.get_height() / 2)
	assert(centre.g < rim.g and centre.b > rim.b)
	var wing := game.vehicle_model.find_child("Hopper wing", true, false) as MeshInstance3D
	var enamel := wing.get_active_material(0) as StandardMaterial3D
	assert(enamel.metallic == 0.0 and enamel.normal_enabled and enamel.roughness_texture)
	var wheel: Node3D = game.cabin_wheel
	if not wheel or game.ambulance.to_local(wheel.global_position).x < .5:
		fail("The paver steering wheel is missing from the right-hand console")
		return
	var right_seat: MeshInstance3D
	for cushion: MeshInstance3D in game.vehicle_model.find_children("Seat cushion*", "MeshInstance3D", true, false):
		if game.ambulance.to_local(cushion.global_position).x > 0.0:
			right_seat = cushion
			break
	if not right_seat:
		fail("The paver is missing a right seat")
		return
	var surface := right_seat.get_aabb()
	var seat_top := right_seat.to_global(Vector3(surface.get_center().x, surface.end.y, surface.get_center().z))
	for alma in [true, false]:
		game.play_as_alma = alma
		game._apply_player_appearance()
		game._refresh_ui()
		var hip: Vector3 = game.road_driver.to_global(Vector3.UP * .64)
		if not game.road_driver.visible or hip.distance_to(seat_top) > .04:
			fail("The paver operator must sit on the right seat cushion")
			return
		var hands: Array = game.road_driver.get_meta("arms")
		for index in hands.size():
			var hand := hands[index].get_node("Hand") as Node3D
			var grip := wheel.to_global(Vector3.RIGHT * game.grip_radius * (-1 if index == 0 else 1))
			if hand.to_global(game.PALM_GRIP).distance_to(grip) > .006:
				fail("The paver operator's hand must stay on the steering wheel")
				return
	var straight_wheel := wheel.basis
	Input.action_press("ui_right")
	game._drive(1.0/60)
	Input.action_release("ui_right")
	if wheel.basis.is_equal_approx(straight_wheel):
		fail("The paver steering wheel did not respond to steering")
		return
	game.steering = 0.0
	if game.headlights.size() != 4:
		fail("The paver needs four canopy work lights")
		return
	var forward_beams := 0
	for lamp: SpotLight3D in game.headlights:
		var beam := -lamp.global_basis.z.normalized()
		if beam.y >= 0.0 or (lamp.global_position.y - game.ambulance.global_position.y) / -beam.y >= lamp.spot_range:
			fail("A paver work beam must reach the road within its range")
			return
		if beam.dot(-game.ambulance.global_basis.z) > 0.0:
			forward_beams += 1
	if forward_beams != 2:
		fail("Two paver work lights must illuminate each direction")
		return
	if site.roller_work_lights.size() != 6:
		fail("Both rollers need work lights")
		return
	for lamp: SpotLight3D in site.roller_work_lights:
		var beam := -lamp.global_basis.z.normalized()
		if beam.y >= 0.0 or (lamp.global_position.y - site.global_position.y) / -beam.y >= lamp.spot_range:
			fail("A roller's work beam must reach the road within its range")
			return
	for time in [1,0]:
		game.time_mode = time
		game._update_daylight(0.0)
		for lamp: SpotLight3D in game.headlights + site.roller_work_lights:
			if lamp.visible != (time == 1) or (lamp.light_energy > 0) != (time == 1):
				fail("The paving crew work lights did not follow daylight")
				return
	var tracks = game.bulldozer_tracks
	if tracks.belts.size() != 2 or tracks.paver_rollers.size() != 12:
		fail("The paver needs two belts and twelve track roller pivots")
		return
	for roller: Node3D in tracks.paver_rollers:
		for pattern in ["Track roller*", "Roller flange*", "Roller hub*", "Roller bearing cover*", "Rotating roller inspection stripe*"]:
			if not roller.find_child(pattern, false, false):
				fail("A track roller is missing a rotating part: " + pattern)
				return
		if roller.find_children("Roller hub bolt*", "MeshInstance3D", false, false).size() != 4:
			fail("A track roller is missing rotating hub bolts")
			return
	var push_rollers: Array[Node] = game.vehicle_model.find_children("Truck push roller*", "MeshInstance3D", true, false)
	var push_roller_poses: Array[Transform3D] = []
	if push_rollers.size() != 2:
		fail("The paver needs both truck contact rollers")
		return
	for roller: MeshInstance3D in push_rollers:
		var bounds: AABB = (game.ambulance.global_transform.affine_inverse() * roller.global_transform) * roller.get_aabb()
		if bounds.position.y < .1:
			fail("A truck contact roller is too low and could read as a ground wheel")
			return
		push_roller_poses.append(roller.transform)
	var circuit_length: float = tracks.circuit.get_baked_length()
	for motion in [Vector2(.4, 0), Vector2(-.4, 0), Vector2(0, .15), Vector2.ZERO]:
		var prior_offsets: Vector2 = tracks.offsets
		var prior_angles: Array = tracks.paver_rollers.map(func(roller: Node3D): return roller.rotation.x)
		var prior_shoes: Array[Transform3D] = []
		for belt_node: MultiMeshInstance3D in tracks.belts:
			var belt := belt_node.multimesh
			if belt.instance_count < 40 or belt.mesh.get_surface_count() != 2:
				fail("The animated shoes lost their separate grip surface")
				return
			prior_shoes.append(belt.get_instance_transform(0))
		tracks.advance(motion.x, motion.y)
		var turn_travel: float = motion.y * tracks.track_center
		var expected_travel := Vector2(motion.x - turn_travel, motion.x + turn_travel)
		for side in 2:
			if not is_equal_approx(tracks.offsets[side], fposmod(prior_offsets[side] + expected_travel[side], circuit_length)):
				fail("Paver belt %d did not track motion %s" % [side, motion])
				return
			if DisplayServer.get_name() != "headless":
				var shoe: Transform3D = tracks.belts[side].multimesh.get_instance_transform(0)
				if shoe.is_equal_approx(prior_shoes[side]) != is_zero_approx(expected_travel[side]):
					fail("The rendered shoe did not match paver belt movement")
					return
		for i in tracks.paver_rollers.size():
			var roller: Node3D = tracks.paver_rollers[i]
			var side := 0 if roller.position.x < 0 else 1
			var expected := wrapf(prior_angles[i] + expected_travel[side] / .255, -PI, PI)
			if not is_equal_approx(roller.rotation.x, expected):
				fail("Paver roller %d did not follow its belt for motion %s" % [i, motion])
				return
	for i in push_rollers.size():
		if not push_rollers[i].transform.is_equal_approx(push_roller_poses[i]):
			fail("A raised truck contact roller turned without touching a truck")
			return
	var spawn: Vector3 = game.ambulance.position
	site.pave(spawn + Vector3.BACK * 2.0,spawn + Vector3(4,0,2),Vector3.RIGHT)
	site.pave(spawn,spawn - Vector3.RIGHT,Vector3.RIGHT)
	if site.laid != 0.0:
		fail("The paver laid asphalt in reverse or outside the lane")
		return
	# Drive the machine itself to verify the bands and rollers through normal input.
	game.sound_on = true
	var start_pose: Transform3D = game.ambulance.transform
	Input.action_press("ui_down")
	for tick in 30:
		if not check_paver_drive_step(game, -1):
			Input.action_release("ui_down")
			fail("Reversing the paver did not turn both bands and all twelve rollers with the chassis")
			return
	Input.action_release("ui_down")
	assert(not game.vehicle_audio.paver_feed or not game.vehicle_audio.paver_feed.playing)
	if game.ambulance.position.distance_to(start_pose.origin) < .05 or site.laid != 0.0:
		fail("The paver must be able to reverse without laying asphalt")
		return
	game.ambulance.transform = start_pose
	game.speed = 0.0
	Input.action_press("ui_up")
	var flights: Array[Node] = game.paver_conveyor
	var augers: Array[Node] = game.paver_augers
	if flights.size() != 14 or augers.size() != 2:
		fail("The paver needs fourteen conveyor flights and two augers")
		return
	var flight: Node3D = flights[0]
	var flight_before := flight.position
	var auger_before: Array[float] = []
	var highest_flight := -INF
	for auger: Node3D in augers:
		auger_before.append(auger.rotation.x)
		var flight_mesh := auger.find_child("Auger helical flight*", true, false) as MeshInstance3D
		if flight_mesh == null:
			fail("A material auger is missing its helical flight")
			return
		var radius := 0.0
		for vertex in flight_mesh.mesh.get_faces():
			var point := auger.to_local(flight_mesh.to_global(vertex))
			radius = maxf(radius, Vector2(point.y, point.z).length())
		var axis := game.vehicle_model.to_local(auger.global_position) as Vector3
		highest_flight = maxf(highest_flight, axis.y + radius)
	var curtains := game.vehicle_model.find_children("Auger rubber curtain*", "MeshInstance3D", true, false) as Array[Node]
	if curtains.size() != augers.size():
		fail("Each auger needs a rubber curtain")
		return
	for curtain: MeshInstance3D in curtains:
		var bounds: AABB = (game.vehicle_model.global_transform.affine_inverse() * curtain.global_transform) * curtain.get_aabb()
		if bounds.position.y - highest_flight < .01:
			fail("An auger curtain enters the flight's rotational clearance")
			return
	for tick in 650:
		if not check_paver_drive_step(game, 1):
			Input.action_release("ui_up")
			fail("Forward paving did not turn both bands and all twelve rollers with the chassis")
			return
		if site.laid >= 7.0:
			break
	Input.action_release("ui_up")
	if site.laid < 7.0 or site.laid >= site.LENGTH or not site.fresh.visible:
		fail("The paver did not reach a partially laid strip")
		return
	if flight.position.is_equal_approx(flight_before):
		fail("The conveyor flight did not move while laying asphalt")
		return
	for index in augers.size():
		if is_equal_approx(augers[index].rotation.x,auger_before[index]):
			fail("A material auger stayed still while laying asphalt")
			return
	var feed: AudioStreamPlayer3D = game.vehicle_audio.paver_feed
	assert(feed.playing and feed.bus == &"Engines")
	assert(feed.global_position.is_equal_approx(augers[0].global_position.lerp(augers[1].global_position, .5)))
	game._toggle_pause()
	assert(not feed.playing)
	game._toggle_pause()
	assert(not feed.playing)
	var saved_length: float = site.laid
	game._toggle_camera_view()
	if not game.cockpit_view or game.road_driver.visible or game.mission_marker.get_node("MissionLabel").visible:
		fail("The paver driver view must hide the avatar and floating instructions")
		return
	game._save_checkpoint()
	# Dispose of each scene between checkpoints without suspending the long test function.
	game.free()
	game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	game.set_physics_process(false)
	var partial_resume := game.find_child("ResumeCheckpoint",true,false) as Button
	if not partial_resume:
		fail("The partially paved road did not save a checkpoint")
		return
	partial_resume.pressed.emit()
	site = game.paving
	if not game.cockpit_view or game.road_driver.visible or game.mission_marker.get_node("MissionLabel").visible:
		fail("Resuming a paver job must restore the unobstructed driver view")
		return
	game._toggle_camera_view()
	if game.cockpit_view or not game.road_driver.visible or not game.mission_marker.get_node("MissionLabel").visible:
		fail("Returning to the exterior view must restore the driver and instructions")
		return
	if not is_equal_approx(site.laid,saved_length) or not site.fresh.visible or site.stage() != 0:
		fail("Resuming must restore the partially paved road")
		return
	var cone_reflectors := {}
	for part: MeshInstance3D in site.work_cones.get_children():
		var finish := part.material_override as ShaderMaterial
		if not finish or finish.shader.resource_path != "res://environment/retroreflective_sheet.gdshader":
			continue
		if not part.is_visible_in_tree():
			fail("A cone lost its reflector after resuming an active paving job")
			return
		var at := Vector2(part.position.x,part.position.z)
		cone_reflectors[at] = int(cone_reflectors.get(at,0)) + 1
	if cone_reflectors.size() != 12 or cone_reflectors.values().any(func(count: int): return count != 2):
		fail("Each of the twelve work zone cones needs two visible reflector bands")
		return
	Input.action_press("ui_up")
	for tick in 650:
		game._process(1.0/60)
		if site.stage() == 1:
			break
	Input.action_release("ui_up")
	if site.stage() != 1:
		fail("Driving did not finish laying the asphalt strip")
		return
	prompt = game.mission_marker.get_node("MissionLabel") as Label3D
	assert(prompt.fixed_size and prompt.text == game.tr(site.TASKS[1]).to_upper())
	var conveyor_flight := game.paver_conveyor[0] as Node3D
	var stopped_flight := conveyor_flight.position
	game._process(1.0/60)
	if not conveyor_flight.position.is_equal_approx(stopped_flight):
		fail("The conveyor kept moving after paving finished")
		return
	if site.large_parts.size() != 3:
		fail("The large roller requires both rear wheel pivots and the drum")
		return
	if site.small_drums.size() != 2:
		fail("The tandem roller requires both drum pivots")
		return
	for axle: Node3D in site.large_parts + site.small_drums:
		var radius := .415 if axle in site.small_drums else (.72 if axle == site.large_parts[0] else .68)
		var original := axle.transform
		for direction in [-1.0, 1.0]:
			axle.transform = original
			var start_angle := axle.rotation.x
			var moving := Transform3D(Basis.IDENTITY, Vector3.BACK * .24 * direction)
			site._roll_axle(axle, Transform3D.IDENTITY, moving, radius)
			if absf(angle_difference(start_angle, axle.rotation.x) - .24 * direction / radius) > .001:
				fail("A compactor wheel or drum rotated incorrectly for signed travel")
				return
		axle.transform = original
	var initial_rear_angles: Array[float] = []
	for axle in site.large_parts.slice(1):
		initial_rear_angles.append(axle.rotation.x)
	var large_drum: Node3D = site.large_parts[0]
	var small_drum: Node3D = site.small_drums[0]
	var initial_large_angle := large_drum.rotation.x
	var initial_small_angle := small_drum.rotation.x
	game.walker.show()
	game.ambulance.hide()
	var current_pose: Transform3D = site.large.transform
	var before_turn := Transform3D(Basis.IDENTITY,current_pose.origin)
	game.walker.global_position = site.large.global_position + Vector3.BACK * 2.35
	if not site._player_blocks(before_turn,site.large,Vector3(2.7,3.4,5.1)):
		fail("The roller must check the space occupied before turning")
		return
	game.walker.position = site.large.global_position + Vector3.RIGHT * 2.45
	var before: Vector3 = site.large.position
	if not advance_and_check_roller_wheels(site, .13):
		return
	if not site.large.position.is_equal_approx(before) or site.roller_speed.text != game.tr("%d km/h") % 0:
		fail("The large roller advanced into a person")
		return
	game.walker.hide()
	var rear_left := site.large_parts[1] as Node3D
	var rear_right := site.large_parts[2] as Node3D
	if rear_left.position.x > rear_right.position.x:
		var temporary := rear_left
		rear_left = rear_right
		rear_right = temporary
	var checked_turn := false
	for tick in 650:
		var old_clear: float = site.large_clear
		var left_angle := rear_left.rotation.x
		var right_angle := rear_right.rotation.x
		if not advance_and_check_roller_wheels(site, .05):
			return
		if site.large_clear > old_clear:
			var left_turn := angle_difference(left_angle,rear_left.rotation.x)
			var right_turn := angle_difference(right_angle,rear_right.rotation.x)
			if right_turn <= left_turn + .005:
				fail("The large roller's outside wheel must cover more ground in the turn")
				return
			checked_turn = true
		if site.edge_pass >= 5.0:
			break
	if not checked_turn:
		fail("The large roller did not reach its turn")
		return
	if site.edge_pass < 5.0 or site.other_edge_pass > 0.0:
		fail("The small roller did not reach the first edge")
		return
	if is_equal_approx(large_drum.rotation.x, initial_large_angle):
		fail("The large roller drum did not rotate with travel")
		return
	for index in initial_rear_angles.size():
		if is_equal_approx(site.large_parts[index+1].rotation.x,initial_rear_angles[index]):
			fail("A rear wheel did not roll with the large roller")
			return
	for during_turn in [false, true]:
		if during_turn:
			for tick in 250:
				site.advance(.05)
				if site.edge_transfer >= .25:
					break
			if site.edge_transfer < .25 or site.edge_transfer >= 1.0:
				fail("The tandem roller did not reach the turn between edges")
				return
		var saved_passes: PackedFloat64Array = site.roller_progress()
		var saved_wheel_angles: PackedFloat64Array = site.roller_wheel_angles()
		var saved_roller_pose: Transform3D = site.small.transform
		var saved_edge_length: float = site.edge_pass
		game._save_checkpoint()
		game.free()
		game = load("res://main.tscn").instantiate()
		root.add_child(game)
		game.set_process(false)
		game.set_physics_process(false)
		var roller_resume := game.find_child("ResumeCheckpoint", true, false) as Button
		if not roller_resume:
			fail("The compaction pass did not save a checkpoint")
			return
		roller_resume.pressed.emit()
		site = game.paving
		if site.roller_progress() != saved_passes or not site.small.transform.is_equal_approx(saved_roller_pose) \
				or not site.edges[0].visible or not is_equal_approx(site.edges[0].scale.x, saved_edge_length) \
				or site.edges[1].visible:
			fail("Resuming must restore the compacted edge and roller pose (during turn: %s)" % during_turn)
			return
		var restored_wheel_angles: PackedFloat64Array = site.roller_wheel_angles()
		for axle in saved_wheel_angles.size():
			if absf(angle_difference(saved_wheel_angles[axle], restored_wheel_angles[axle])) > .0001:
				fail("A compactor wheel or drum jumped to a different angle on resume")
				return
		game.ambulance.hide()
	small_drum = site.small_drums[0]
	initial_small_angle = small_drum.rotation.x
	game.ambulance.hide()
	var turning_pose: Transform3D = site.small.transform
	var turn_progress: float = site.edge_transfer
	game.time_mode = 1
	game._update_daylight(0)
	if not site.roller_work_lights.all(func(lamp: SpotLight3D): return lamp.visible and lamp.light_energy > 0.0):
		fail("The working rollers need their lamps on at night")
		return
	var blocked_drum_angle := small_drum.rotation.x
	game.walker.show()
	game.walker.global_position = site.small.global_position + Vector3.BACK * 1.75
	site.advance(.2)
	if not site.small.transform.is_equal_approx(turning_pose) or site.edge_transfer != turn_progress \
			or not is_equal_approx(small_drum.rotation.x, blocked_drum_angle):
		fail("Blocking the tandem roller during the turn must hold its pose, drums and progress")
		return
	if site.tandem_speed.text != game.tr("%d km/h") % 0 or site.tandem_progress.text != "50%":
		fail("The blocked tandem roller must show zero speed and hold its displayed progress")
		return
	if not site.roller_work_lights.all(func(lamp: SpotLight3D): return lamp.visible and lamp.light_energy > 0.0):
		fail("The work lights must stay on when compaction stops for a pedestrian at night")
		return
	game.walker.hide()
	var paused_passes: PackedFloat64Array = site.roller_progress()
	var paused_wheels: PackedFloat64Array = site.roller_wheel_angles()
	game.paused = true
	game._process(.2)
	game.paused = false
	if site.roller_progress() != paused_passes or site.roller_wheel_angles() != paused_wheels \
			or not site.small.transform.is_equal_approx(turning_pose):
		fail("Pausing during the turn must hold both rollers' progress and wheel angles")
		return
	site.advance(.2)
	if site.edge_transfer <= turn_progress:
		fail("The tandem roller must continue the turn once clear")
		return
	var audio = game.vehicle_audio
	assert(audio.roller_profile.engine != audio.tandem_profile.engine)
	assert(audio.tandem_profile.engine == "res://audio/tandem_diesel.wav")
	audio._update_rollers(site, site.small.global_position, true, .2)
	var tandem_motor: AudioStreamPlayer3D = site.small.get_meta("special_motor_player")
	assert(tandem_motor.playing)
	audio._update_rollers(site, site.small.global_position + Vector3.RIGHT * 100, true, .2)
	assert(not tandem_motor.playing)
	audio._update_rollers(site, site.small.global_position, true, .2)
	assert(tandem_motor.playing)
	game._toggle_pause()
	assert(not tandem_motor.playing)
	game._toggle_pause()
	assert(not tandem_motor.playing)
	var pending_coins: int = game.wallet
	var pending_points: int = game.delivery_points
	var completion_receipt: String = site.TASKS[2]
	var pending_receipts: int = game.phone.delivery_receipts.count(completion_receipt)
	for tick in 1000:
		if not advance_and_check_roller_wheels(site, .05):
			return
		if site.small_approach > 0.0 and (site.base_pass < site.LENGTH or site.large_clear < 1.0):
			fail("The small roller entered before the large roller had completed and cleared the centre pass")
			return
		if site.other_edge_pass > 0.0 and (site.edge_pass < site.LENGTH or site.edge_transfer < 1.0):
			fail("The return edge pass started before the first edge was complete")
			return
		if site.stage() == 2:
			break
	if site.roller_speed.text != game.tr("%d km/h") % 0 or site.roller_progress_display.text != "100%":
		fail("The large roller must retain 100% main pass progress after parking")
		return
	if site.tandem_speed.text != game.tr("%d km/h") % 0 or site.tandem_progress.text != "100%":
		fail("The completed tandem roller must show zero speed and 100% progress")
		return
	if site.stage() != 2 or site.base_pass < site.LENGTH or site.edge_pass < site.LENGTH or site.other_edge_pass < site.LENGTH:
		fail("Both rollers did not finish their passes")
		return
	if site.roller_work_lights.any(func(lamp: SpotLight3D): return lamp.visible or lamp.light_energy > 0.0):
		fail("The completed rollers left their work lights on")
		return
	if site.work_cones.visible:
		fail("The work zone cones must be removed after compaction")
		return
	if is_equal_approx(small_drum.rotation.x,initial_small_angle):
		fail("The roller drums did not rotate with travel")
		return
	var coins: int = game.wallet
	site.advance(1.0)
	if coins != pending_coins + 20 or game.wallet != coins or game.delivery_points != pending_points + 20 \
			or game.phone.delivery_receipts.count(completion_receipt) != pending_receipts + 1 \
			or not game.road_checkpoint.get("paving_complete", false) or game.mission_marker.visible:
		fail("Finishing the road did not save a single completion")
		return
	print("Normal driving laid 25 metres and both rollers completed the main and edge passes.")
	game.free()
	game = load("res://main.tscn").instantiate()
	root.add_child(game)
	var resume := game.find_child("ResumeCheckpoint", true, false) as Button
	if not resume:
		fail("The finished paving job must have a saved checkpoint")
		return
	resume.pressed.emit()
	site = game.paving
	if game.vehicle_index != game.PAVER or site.stage() != 2 or not site.center.visible \
			or site.work_cones.visible or not site.edges.all(func(edge): return edge.visible and is_equal_approx(edge.scale.x, site.LENGTH)):
		fail("Resuming must restore the completed surface, including both compacted edges")
		return
	game.time_mode = 1
	game._update_daylight(0)
	if site.roller_work_lights.any(func(lamp: SpotLight3D): return lamp.visible or lamp.light_energy > 0.0):
		fail("Reloading a completed road switched the parked rollers' work lights back on")
		return
	var asphalt_height: float = (site.center.global_transform * site.center.get_aabb()).end.y
	var completed_lane := AABB(site.to_global(Vector3(0, -.2, -site.WIDTH * .5)),
		Vector3(site.LENGTH, 3.0, site.WIDTH))
	for index in [site.bounds_index, site.bounds_index + 1]:
		if completed_lane.intersects(game.building_bounds[index]):
			fail("Parked rollers must leave the entire finished lane clear")
			return
	if site.road_grip_at(road_sample) != 1.0 or site.road_grip_at(road_sample + Vector3.BACK * 2.5) != gravel_grip:
		fail("Finished asphalt must restore normal road grip while the shoulder stays gravel")
		return
	if game.driving_surfaces.count(site.gravel_surface) != 1 \
			or not game.driving_surfaces[site.road_surface_index].has_volume():
		fail("The completed road must retain one gravel base and restore the active asphalt surface")
		return
	if asphalt_height <= gravel_height or not is_equal_approx(game._surface_height(road_sample.x, road_sample.z), asphalt_height) \
			or not is_equal_approx(game._surface_height(road_sample.x, road_sample.z + site.WIDTH), gravel_height):
		fail("The finished lane must support wheels at asphalt height while the shoulder stays gravel")
		return
	var speeds: Array[float] = []
	game.mouse_brake = true
	# Sample west of the container truck's parking bay so the comparison
	# measures braking grip without triggering obstacle assistance.
	var braking_sample: Vector3 = road_sample + Vector3.LEFT * 5.0
	for offset in [0.0, 2.5]:
		var stop: Vector3 = braking_sample + Vector3.BACK * offset
		stop.y = game._surface_height(stop.x, stop.z)
		game.ambulance.global_position = stop
		game.speed = 4.0
		game._drive(.05)
		speeds.append(game.speed)
	game.mouse_brake = false
	if speeds[0] <= 0.0 or speeds[0] >= speeds[1] or speeds[1] >= 4.0:
		fail("The same brake input must slow the paver more on asphalt than on gravel")
		return
	site.advance(5.0)
	if game.wallet != coins or game.phone.delivery_receipts.count(completion_receipt) != 1:
		fail("Resuming must keep the original reward and receipt without paying again: wallet %d, expected %d, receipts %s" % [game.wallet, coins, str(game.phone.delivery_receipts)])
		return
	print("The finished road, reward and receipt survived reopening and resuming the game.")
	game._finish_quit(false)
