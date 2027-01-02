extends SceneTree

func _initialize() -> void:
	call_deferred("check_driver")

func check_driver() -> void:
	var game = preload("res://main.tscn").instantiate()
	root.add_child(game)
	game._on_vehicle_selected(2)
	await game._start_game()
	if "--station-footway-only" in OS.get_cmdline_user_args():
		if check_station_footway(game):
			game._finish_quit(false)
		else:
			quit(1)
		return
	var station: Node3D = game.get_node("Brandstationen")
	check_tower_boards(station)
	check_roof_hardware(station)
	check_vent_instances(station)
	check_fixed_bay_details(station, game.fire_bay_glass)
	var walls := 0
	var siding: ShaderMaterial
	for core: MeshInstance3D in game.building_occluder_cores:
		if core.get_parent() != station:
			continue
		var finish := core.get_active_material(0) as ShaderMaterial
		if not finish or finish.shader != preload("res://environment/fire_station_siding.gdshader") or (siding and siding != finish):
			printerr("Station walls must share the painted timber finish")
			quit(1)
			return
		siding = finish
		walls += 1
	if walls != 4:
		printerr("Expected two side walls, rear wall and front lintel")
		quit(1)
		return
	var controls := station.find_children("Bay control panel", "Node3D", true, false)
	if controls.size() != 3:
		printerr("Each fire station bay needs a control panel")
		quit(1)
		return
	for panel: Node3D in controls:
		var pier := panel.get_parent_node_3d() as MeshInstance3D
		var housing := panel.find_child("Bay switch housing", true, false) as MeshInstance3D
		var to_pier := pier.global_transform.affine_inverse() * housing.global_transform
		var enclosure := to_pier * housing.get_aabb()
		var mount := pier.get_aabb()
		if absf(enclosure.position.z - mount.end.z) > .001 or enclosure.position.x < mount.position.x \
				or enclosure.end.x > mount.end.x or enclosure.position.y <= mount.position.y:
			printerr("The door control and cable must sit on the pier, clear of the bay")
			quit(1)
			return
	for sample_x in [-36.0, -23.0, -10.0]:
		for sample_z in [7.15, 7.35]:
			var layers := 0
			for floor: AABB in game.driving_surfaces:
				if absf(floor.end.y + .02) < .008 and Rect2(floor.position.x,floor.position.z,floor.size.x,floor.size.z).has_point(Vector2(sample_x,sample_z)):
					layers += 1
			if layers != 1 or absf(game._surface_height(sample_x,sample_z) + .02) > .008:
				printerr("Gap, step or overlap at the fire station apron: ", Vector2(sample_x,sample_z))
				quit(1)
				return
	if not game.sound_on:
		game._toggle_sound()
	if not game.siren_player.playing:
		printerr("The driven fire engine needs an active siren for the station test")
		quit(1)
		return
	for appliance: Node3D in [game.parked_cars[game.LADDER_TRUCK], game.parked_cars[0], game.parked_cars[2]]:
		for audio in appliance.find_children("*", "AudioStreamPlayer", true, false) \
				+ appliance.find_children("*", "AudioStreamPlayer3D", true, false):
			if audio.playing:
				printerr("A parked appliance played a siren while the driven fire engine was responding")
				quit(1)
				return
	game._toggle_sound()
	var truck: Node3D = game.ambulance
	for model in [game.vehicle_model, game.parked_cars[2]]:
		var mounts := model.find_child("Crew seat mounts", true, false) as Node3D
		if mounts == null or mounts.get_child_count() != 36:
			printerr("Expected mounted plates, slide rails, risers and bolts for all four seats")
			quit(1)
			return
		var floor := model.find_child("Crew cab floor", true, false) as MeshInstance3D
		var chassis := model.find_child("Ladder chassis", true, false) as MeshInstance3D
		var to_mounts := mounts.global_transform.affine_inverse()
		var floor_top := ((to_mounts * floor.global_transform) * floor.get_aabb()).end.y
		var chassis_top := ((to_mounts * chassis.global_transform) * chassis.get_aabb()).end.y
		if floor_top - chassis_top < .01:
			printerr("Chassis intrudes into the crew cab floor")
			quit(1)
			return
		var lenses: Array[Node] = model.find_children("Pumper rear plate lamp lens*", "MeshInstance3D", true, false)
		var plate := model.find_child("Rear registration plate", true, false) as MeshInstance3D
		var glazed_cab := model.find_child("Fire crew cab", true, false) as MeshInstance3D
		if lenses.size() != 2 or not plate:
			printerr("The fire engine needs a rear plate and two plate lamps")
			quit(1)
			return
		if not glazed_cab or not game.pumper_glazing or glazed_cab.get_surface_override_material(1) != game.pumper_glazing:
			printerr("The fire engine windshield is missing its reflective glazing")
			quit(1)
			return
		for mode in [1, 0]:
			game.time_mode = mode
			game._update_daylight(0)
			if not is_equal_approx(float(game.pumper_glazing.get_shader_parameter("night")), float(mode)):
				printerr("Windshield reflections did not follow the day-night cycle")
				quit(1)
				return
			for part: MeshInstance3D in lenses + [plate]:
				var finish := part.material_override as StandardMaterial3D
				if not finish or (finish.emission_energy_multiplier > 0.0) != (mode == 1):
					printerr("The fire engine plate lights did not follow day and night")
					quit(1)
					return
	var locker = game.driven_fire_locker
	var instrument_finishes: Array[StandardMaterial3D] = [
		locker.gauge_marks, locker.gauge_needles, locker.dispatch_screen,
	]
	for finish in instrument_finishes:
		if not finish or not finish.emission_enabled:
			printerr("The fire engine needs backlit instruments and a dispatch screen")
			quit(1)
			return
	var daylight: Array[float] = []
	for finish in instrument_finishes:
		daylight.append(finish.emission_energy_multiplier)
	game.time_mode = 1
	game._update_daylight(0)
	for i in instrument_finishes.size():
		if instrument_finishes[i].emission_energy_multiplier <= daylight[i]:
			printerr("The fire engine instrument lighting did not respond to darkness")
			quit(1)
			return
	game.time_mode = 0
	game._update_daylight(0)
	for i in instrument_finishes.size():
		if not is_equal_approx(instrument_finishes[i].emission_energy_multiplier, daylight[i]):
			printerr("The fire engine instrument lighting did not return to its daytime setting")
			quit(1)
			return
	var wheel_x := truck.to_local(game.cabin_wheel.global_position).x
	if wheel_x >= 0:
		printerr("Fire engine steering wheel must be on the left side of the cab")
		quit(1)
		return
	for alma in [false, true]:
		game.play_as_alma = alma
		game._apply_player_appearance()
		game._refresh_ui()
		if absf(truck.to_local(game.road_driver.global_position).x - wheel_x) > .02:
			printerr("Driver and steering wheel are in different seats")
			quit(1)
			return
	var blades := truck.find_children("Crew cab wiper blade*", "MeshInstance3D", true, false)
	if blades.size() != 2:
		printerr("Both fire engine wiper blades must be present")
		quit(1)
		return
	var parked: Array[Transform3D] = []
	for blade: MeshInstance3D in blades:
		parked.append(blade.global_transform)
	game.weather.intensity.x = 1.0
	game._advance_wipers(PI / 10.8)
	game.vehicle_audio.update(game, .016)
	var slide: AudioStreamPlayer = game.vehicle_audio.wiper_slide
	assert(slide.playing)
	var outside := slide.volume_db
	game.cockpit_view = true
	game.vehicle_audio.update(game, .016)
	assert(slide.volume_db > outside)
	game.cockpit_view = false
	game._advance_wipers(PI / 10.8)
	game.vehicle_audio.update(game, .016)
	assert(slide.volume_db < outside and game.vehicle_audio.wiper_flex.playing)
	for i in blades.size():
		var blade := blades[i] as MeshInstance3D
		var centre := blade.get_aabb().get_center()
		if blade.to_global(centre).y < (parked[i] * centre).y + .1:
			printerr("Rain should sweep each blade up the glass")
			quit(1)
			return
	game.weather.intensity = Vector2.ZERO
	game._advance_wipers(2.0)
	game.vehicle_audio.update(game, .016)
	assert(not slide.playing and not game.vehicle_audio.wiper_flex.playing)
	for i in blades.size():
		if not blades[i].global_transform.is_equal_approx(parked[i]):
			printerr("Both blades must park after rain stops")
			quit(1)
			return
	game._toggle_camera_view()
	if not game.cockpit_view or absf(truck.to_local(game.camera.global_position).x - wheel_x) > .02:
		printerr("Cab camera must face the road from the driver's seat")
		quit(1)
		return
	var bay: Vector3 = game.FIRE_RETURN_BAY
	truck.position = Vector3(bay.x, game._surface_height(bay.x, bay.z), bay.z)
	truck.rotation = Vector3.ZERO
	if not check_pumper_bay_envelope(game, station, truck):
		quit(1)
		return
	game.traffic_data.clear()
	game.walker_data.clear()
	game.crossing_pedestrian.hide()
	game.shoe_owner.hide()
	game.cat_owner.hide()
	game.allow_red_lights = true
	game.mouse_gas = true
	var exit_z := 10.0 - float(game.rear_reach) - .15
	for frame in 360:
		game._drive(1.0 / 60)
		if truck.position.z < exit_z:
			break
	game.mouse_gas = false
	if truck.position.z >= exit_z:
		printerr("The fire engine could not drive out through the centre door: ", truck.position)
		quit(1)
		return
	game.mouse_brake = true
	for frame in 120:
		game._drive(1.0 / 60)
		if is_zero_approx(game.speed):
			break
	# A held brake stops the truck. Release and press again to select reverse.
	game.mouse_brake = false
	game._drive(1.0 / 60)
	var station_approach: Transform3D = truck.transform
	game.phone.open_button.pressed.emit()
	game.phone.take_job.pressed.emit()
	for step in 3:
		truck.position = game._mission_destination()
		game._help_at_target()
		if step == 2:
			var before_hose: int = game.wallet
			game._update_arrival(1.0)
			game.vehicle_audio.update(game, .016)
			var jet: AudioStreamPlayer3D = game.vehicle_audio.fire_hose
			assert(jet.playing and jet.global_position.is_equal_approx(game.practice_spray.global_position))
			assert(is_equal_approx(jet.stream.get_length(), 2.5))
			game.paused = true
			game.vehicle_audio.update(game, .016)
			assert(not jet.playing)
			game.paused = false
			game.vehicle_audio.update(game, .016)
			assert(jet.playing)
			truck.position += Vector3.RIGHT * 7.0
			game._update_arrival(.1)
			game.vehicle_audio.update(game, .016)
			assert(not jet.playing)
			if game.practice_hose.visible or game.hose_seconds != 0.0 or game.mission_index != 2 \
					or game.wallet != before_hose or not game.status_label.visible or game.status_label.text != "Stop at the marina marker and restart the hose test.":
				printerr("Interrupted hose test did not explain how to resume")
				quit(1)
				return
			truck.position = game._mission_destination()
			game._help_at_target()
			game.vehicle_audio.update(game, .016)
			assert(jet.playing)
			game._update_arrival(2.5)
			game.vehicle_audio.update(game, .016)
			assert(not jet.playing)
	if game.mode != "complete" or not game.fire_bay_button.is_visible_in_tree():
		printerr("Completing the fire task did not offer a return to bay 711")
		quit(1)
		return
	game.fire_bay_button.pressed.emit()
	if game.mode != "playing" or game.map_goal != bay or not game.free_drive:
		printerr("The post-mission return did not set a route to bay 711")
		quit(1)
		return
	var preferences := ConfigFile.new()
	if preferences.load(game.SETTINGS_PATH) != OK:
		printerr("Return to the fire station did not write a checkpoint")
		quit(1)
		return
	var return_checkpoint: Dictionary = preferences.get_value(game._profile_section(), "road_checkpoint", {})
	if return_checkpoint.get("map_goal") != bay or return_checkpoint.get("vehicle") != 2 \
			or return_checkpoint.get("free_drive") != true:
		printerr("The return route must be saved before the first driving step")
		quit(1)
		return
	game.queue_free()
	await process_frame
	game = preload("res://main.tscn").instantiate()
	root.add_child(game)
	var resume := game.find_child("ResumeCheckpoint", true, false) as Button
	if resume == null:
		printerr("A saved return to bay 711 was not offered in the main menu")
		quit(1)
		return
	resume.pressed.emit()
	if game.map_goal != bay or not game.free_drive or game.vehicle_index != 2:
		printerr("Resuming did not restore the return route and fire engine")
		quit(1)
		return
	var restored_pose: Transform3D = game.ambulance.global_transform
	if restored_pose.origin.distance_to(return_checkpoint.position) > .05:
		# Fresh traffic can occupy the saved coordinates while the profile is loading.
		game.ambulance.global_position = return_checkpoint.position
		game.ambulance.rotation.y = return_checkpoint.heading
		var saved_pose_blocked := overlaps_visible_traffic(game)
		game.ambulance.global_transform = restored_pose
		if not saved_pose_blocked or overlaps_visible_traffic(game):
			printerr("The return checkpoint moved without a traffic obstruction or recovered into traffic")
			quit(1)
			return
	truck = game.ambulance
	station = game.get_node("Brandstationen")
	game.traffic_data.clear()
	game.walker_data.clear()
	game.crossing_pedestrian.hide()
	game.shoe_owner.hide()
	game.cat_owner.hide()
	truck.transform = station_approach
	game.mouse_brake = true
	for frame in 600:
		game._drive(1.0 / 60)
		if truck.position.z >= bay.z - .12:
			break
	game.mouse_brake = false
	game.speed = 0.0
	if truck.position.z < bay.z - .12 or not game._parked_in_fire_bay():
		printerr("The fire engine could not reverse back into marked bay 711: ", truck.position, " expected ", bay)
		quit(1)
		return
	game._change_seat()
	if not game.walker.visible or not game.parked_cars[2].visible:
		printerr("Could not leave the fire engine parked inside bay 711")
		quit(1)
		return
	var garage_bays := [
		[game.parked_cars[game.LADDER_TRUCK], -7.32, -2.85],
		[game.parked_cars[2], -2.41, 2.41],
		[game.parked_cars[0], 2.85, 7.32],
	]
	var world_to_station := station.global_transform.affine_inverse()
	for bay_entry in garage_bays:
		var appliance: Node3D = bay_entry[0]
		var bounds: AABB = (world_to_station * appliance.global_transform) * game._model_bounds(appliance, appliance)
		if bounds.position.x < bay_entry[1] or bounds.end.x > bay_entry[2] or bounds.position.z < -6.52 or bounds.end.z > 6.785:
			printerr(appliance.name, " does not fit inside its station bay: ", bounds)
			quit(1)
			return
		var exit_bounds := bounds.merge(AABB(bounds.position + Vector3.BACK * 15.0, bounds.size))
		for index in game.parked_cars.size():
			var other: Node3D = game.parked_cars[index]
			if other == appliance or not other.visible:
				continue
			var other_bounds: AABB = (world_to_station * other.global_transform) * game._model_bounds(other, other)
			if exit_bounds.intersects(other_bounds):
				printerr("A parked vehicle blocks the straight exit for ", appliance.name, ": ", game.VEHICLE_NAMES_ALL[index])
				quit(1)
				return
	# Sweep the parked ladder truck straight out in station coordinates.
	var ladder: Node3D = game.parked_cars[game.LADDER_TRUCK]
	var floor := station.get_node("Garage concrete floor") as MeshInstance3D
	var floor_top := ((world_to_station * floor.global_transform) * floor.get_aabb()).end.y
	var tires_on_floor := 0
	var underbody_clearance := INF
	var wheel_chock := ladder.find_child("Parked wheel chock", true, false)
	var wedge := wheel_chock.get_node("Rubber wheel wedge") as MeshInstance3D
	var wedge_bottom := ((world_to_station * wedge.global_transform) * wedge.get_aabb()).position.y
	if absf(wedge_bottom - floor_top) > .003:
		printerr("The ladder truck's wheel chock must sit on the garage floor")
		quit(1)
		return
	for part: MeshInstance3D in ladder.find_children("*", "MeshInstance3D", true, false):
		if wheel_chock.is_ancestor_of(part):
			continue
		var bounds := (world_to_station * part.global_transform) * part.get_aabb()
		var clearance := bounds.position.y - floor_top
		if String(part.name).begins_with("Road tire"):
			if absf(clearance) < .008:
				tires_on_floor += 1
		else:
			underbody_clearance = minf(underbody_clearance, clearance)
	if tires_on_floor != 6 or underbody_clearance < .15:
		printerr("Ladder truck floor contact: ", tires_on_floor, " tires, ", underbody_clearance, " m body clearance.")
		quit(1)
		return
	print("Ladder truck floor contact: six tires, ", underbody_clearance, " m minimum body clearance.")
	var rear_platform := ladder.find_child("Rear access platform",true,false) as MeshInstance3D
	var ladder_local := ladder.global_transform.affine_inverse()
	var platform_bounds := (ladder_local * rear_platform.global_transform) * rear_platform.get_aabb()
	var pin_parts := {"Tow pin lifting loop": "Tow pin cap", "Tow pin retaining clip": "Vertical coupling pin"}
	for detail_name: String in pin_parts:
		var detail := ladder.find_child(detail_name,true,false) as MeshInstance3D
		var fastener := ladder.find_child(pin_parts[detail_name],true,false) as MeshInstance3D
		if not detail or not fastener:
			printerr("The ladder truck is missing towing hardware: ", detail_name)
			quit(1)
			return
		var detail_bounds := (ladder_local * detail.global_transform) * detail.get_aabb()
		var fastener_bounds := (ladder_local * fastener.global_transform) * fastener.get_aabb()
		if detail_bounds.position.z < platform_bounds.position.z or not detail_bounds.grow(.003).intersects(fastener_bounds):
			printerr("The towing detail projects past the platform or is detached from the pin: ", detail_name)
			quit(1)
			return
	var ladder_box: AABB = (world_to_station * ladder.global_transform) * game._model_bounds(ladder, ladder)
	var swept := ladder_box.merge(AABB(ladder_box.position + Vector3.BACK * 15.0, ladder_box.size))
	for index in game.parked_cars.size():
		if index == game.LADDER_TRUCK:
			continue
		var parked_vehicle: Node3D = game.parked_cars[index]
		var parked_box: AABB = (world_to_station * parked_vehicle.global_transform) * game._model_bounds(parked_vehicle, parked_vehicle)
		if swept.intersects(parked_box):
			printerr("A parked vehicle blocks the ladder truck exit: ", game.VEHICLE_NAMES_ALL[index])
			quit(1)
			return
	var side_clearance := INF
	var overhead_clearance := INF
	for fixture: MeshInstance3D in station.find_children("*", "MeshInstance3D", false, false):
		var title := String(fixture.name)
		if not (title.begins_with("Garage pier") or title.begins_with("Door guide") \
				or title.begins_with("Garage guard post") \
				or title.begins_with("Door track wall bracket") \
				or title.begins_with("Open red sectional door") or title.begins_with("Station shell") \
				or title.begins_with("Ceiling light strip") or title.begins_with("Garage ceiling beam")):
			continue
		var obstacle := (world_to_station * fixture.global_transform) * fixture.get_aabb()
		if swept.intersects(obstacle):
			printerr("The ladder truck cannot clear ", title, " when leaving its bay")
			quit(1)
			return
		if swept.position.z >= obstacle.end.z or obstacle.position.z >= swept.end.z:
			continue
		if swept.position.y < obstacle.end.y and obstacle.position.y < swept.end.y:
			var gap := maxf(obstacle.position.x - swept.end.x, swept.position.x - obstacle.end.x)
			side_clearance = minf(side_clearance, gap)
		if swept.position.x < obstacle.end.x and obstacle.position.x < swept.end.x \
				and obstacle.position.y >= swept.end.y:
			overhead_clearance = minf(overhead_clearance, obstacle.position.y - swept.end.y)
	if not is_finite(side_clearance) or not is_finite(overhead_clearance):
		printerr("No side or overhead fixture found along the ladder truck exit")
		quit(1)
		return
	print("Ladder truck straight exit: ", side_clearance, " m side, ", overhead_clearance, " m overhead.")
	var bay_floor := station.get_node("Garage concrete floor") as MeshInstance3D
	var floor_box: AABB = (world_to_station * bay_floor.global_transform) * bay_floor.get_aabb()
	for side in [-1, 1]:
		var rack_name := "Equipment rack hoses" if side < 0 else "Equipment rack turnout gear"
		var rack := station.get_node(rack_name) as MeshInstance3D
		var rack_box: AABB = (world_to_station * rack.global_transform) * rack.get_aabb()
		if absf(rack_box.position.y - floor_box.end.y) > .001 \
				or absf(rack_box.get_center().x - side * 7.285) > .001 \
				or absf(rack_box.get_center().z + 5.03) > .001 \
				or rack_box.size.distance_to(Vector3(.59, 2.23, 2.72)) > .001:
			printerr(rack_name, " must sit on the floor between the aisle and side wall")
			quit(1)
			return
	var fixture_counts := {"Workshop bench": 2, "Equipment cabinet": 3, "Equipment rack": 2}
	for fixture_name in fixture_counts:
		var fixtures := station.find_children(fixture_name + "*", "MeshInstance3D", false, false)
		if fixtures.size() != fixture_counts[fixture_name]:
			printerr("Missing fire station furniture: ", fixture_name)
			quit(1)
			return
		for fixture: MeshInstance3D in fixtures:
			var world_bounds: AABB = fixture.global_transform * fixture.get_aabb()
			if not fixture.is_visible_in_tree() or world_bounds not in game.building_bounds:
				printerr("Fire station furniture is hidden or has no matching collision bounds: ", fixture.name)
				quit(1)
				return
	for lane_x in [-3.3, 1.74, 3.3]:
		var entrance := station.to_global(Vector3(lane_x, 0, 8.7))
		var interior_depth := -4.75 if is_equal_approx(lane_x, 1.74) else -2.8
		var destination := station.to_global(Vector3(lane_x, 0, interior_depth))
		entrance.y = game._foot_height(entrance.x, entrance.z)
		game.walker.position = entrance
		game.walking_velocity = Vector3.ZERO
		game.walker.rotation.y = PI
		Input.action_press("ui_up")
		for frame in 600:
			game._walk(1.0 / 60.0)
			if game.walker.position.z >= destination.z:
				break
		Input.action_release("ui_up")
		if game.walker.position.z < destination.z:
			printerr("A parked appliance blocks the visitor route at ", game.walker.position, " through bay lane ", lane_x)
			quit(1)
			return
		if is_equal_approx(lane_x, 1.74):
			Input.action_press("ui_up")
			for frame in 65:
				game._walk(1.0 / 60.0)
			Input.action_release("ui_up")
			var bench_approach: Vector3 = station.to_local(game.walker.position)
			if bench_approach.z < -5.52 or bench_approach.z > -5.10:
				printerr("The player must stop just in front of the bench: ", bench_approach)
				quit(1)
				return
		game.walker.rotation.y = 0.0
		game.walking_velocity = Vector3.ZERO
		Input.action_press("ui_up")
		for frame in 600:
			game._walk(1.0 / 60.0)
			if game.walker.position.z <= entrance.z:
				break
		Input.action_release("ui_up")
		if game.walker.position.z > entrance.z:
			printerr("Could not leave the station through bay lane ", lane_x, " at ", game.walker.position)
			quit(1)
			return
	print("Visitors can enter and leave all three doors and walk to the workshop area with the appliances parked inside.")
	# Begin beside the station ambulance's left front door, on the outer lane.
	var ambulance_door := station.to_global(Vector3(6.88, 0, 1.4))
	ambulance_door.y = game._foot_height(ambulance_door.x, ambulance_door.z)
	if not game._on_foot_clear(ambulance_door):
		printerr("No standing space at the parked ambulance's driver door")
		quit(1)
		return
	game.walker.position = ambulance_door
	game.walker.rotation.y = 0.0
	game.walking_velocity = Vector3.ZERO
	Input.action_press("ui_up")
	for frame in 480:
		game._walk(1.0 / 60.0)
		if station.to_local(game.walker.position).z >= 8.7:
			break
	Input.action_release("ui_up")
	if station.to_local(game.walker.position).z < 8.7:
		printerr("The ambulance driver could not walk out of the full garage")
		quit(1)
		return
	print("Fire engine controls and cockpit checks passed, including exit and return through the centre door.")
	if not check_ambulance_parking(game, station, ambulance_door):
		quit(1)
		return
	if not check_ladder_driving_clearance(game, station):
		quit(1)
		return
	game._finish_quit(false)

func check_pumper_bay_envelope(game, station: Node3D, truck: Node3D) -> bool:
	const REFERENCE_LENGTH := 8.10
	var bounds: AABB = game._model_bounds(truck, game.vehicle_model)
	if absf(bounds.size.z - REFERENCE_LENGTH) > .015:
		printerr("Pumper exterior length differs from the reference: ", bounds.size.z)
		return false
	var body := AABB()
	for handle: MeshInstance3D in game.vehicle_model.find_children("Shutter handle rubber grip*", "MeshInstance3D", true, false):
		var handle_bounds := (truck.global_transform.affine_inverse() * handle.global_transform) * handle.get_aabb()
		body = body.merge(handle_bounds)
	if absf(body.size.x - 2.550) > .015:
		printerr("Pumper width across the fitted locker handles differs from the reference: ", body.size.x)
		return false
	var tires: Array[Node] = game.vehicle_model.find_children("All terrain tire*", "MeshInstance3D", true, false)
	if tires.size() != 4:
		printerr("The two-axle pumper needs four outer tires")
		return false
	var first_axle := INF
	var last_axle := -INF
	for tire: MeshInstance3D in tires:
		var tire_bounds := (truck.global_transform.affine_inverse() * tire.global_transform) * tire.get_aabb()
		if absf(tire_bounds.size.y - tire_bounds.size.z) > .015:
			printerr("Pumper body extension distorted a tire: ", tire.name)
			return false
		first_axle = minf(first_axle, tire_bounds.get_center().z)
		last_axle = maxf(last_axle, tire_bounds.get_center().z)
	if absf(last_axle - first_axle - 4.865) > .02:
		printerr("Unexpected distance between the pumper axles: ", last_axle - first_axle)
		return false
	var to_station := station.global_transform.affine_inverse() * truck.global_transform
	var parked := to_station * bounds
	var toward_exit := station.to_local(truck.global_position + Vector3.FORWARD * 15.0) - station.to_local(truck.global_position)
	var swept := parked.merge(AABB(parked.position + toward_exit, parked.size))
	var cart := station.get_node("Emergency lamp service cart") as Node3D
	var cart_bounds: AABB = cart.transform * game._model_bounds(cart, cart)
	var bench := station.get_node("Workshop bench right") as MeshInstance3D
	if swept.grow(.15).intersects(cart_bounds) or (bench.transform * bench.get_aabb()).intersects(cart_bounds):
		printerr("The lamp cart obstructs the pumper bay or clips the workbench")
		return false
	var side_gap := INF
	var headroom := INF
	var rear_gap := INF
	for fixture: MeshInstance3D in station.find_children("*", "MeshInstance3D", false, false):
		var title := String(fixture.name)
		if not fixture.visible or not (title.begins_with("Garage pier") or title.begins_with("Door guide")
				or title.begins_with("Garage guard post") or title.begins_with("Door track wall bracket")
				or title.begins_with("Open red sectional door") or title.begins_with("Station shell")
				or title.begins_with("Ceiling light strip") or title.begins_with("Garage ceiling beam")
				or title.begins_with("Workshop bench") or title.begins_with("Equipment cabinet")
				or title.begins_with("Equipment rack")):
			continue
		var obstacle := (station.global_transform.affine_inverse() * fixture.global_transform) * fixture.get_aabb()
		if swept.intersects(obstacle):
			printerr("Reference-length pumper does not clear the bay: ", title)
			return false
		var across := parked.position.x < obstacle.end.x and obstacle.position.x < parked.end.x
		var at_height := parked.position.y < obstacle.end.y and obstacle.position.y < parked.end.y
		var along := swept.position.z < obstacle.end.z and obstacle.position.z < swept.end.z
		if along and at_height:
			side_gap = minf(side_gap, maxf(obstacle.position.x - parked.end.x, parked.position.x - obstacle.end.x))
		if along and across and obstacle.position.y >= parked.end.y:
			headroom = minf(headroom, obstacle.position.y - parked.end.y)
		if across and at_height and obstacle.end.z <= parked.position.z:
			rear_gap = minf(rear_gap, parked.position.z - obstacle.end.z)
	if not is_finite(side_gap) or not is_finite(headroom) or not is_finite(rear_gap):
		printerr("Could not measure the pumper bay side, roof and rear clearances")
		return false
	print("Pumper centre bay: %.3f m length, %.3f m body width, %.3f m wheelbase, %.3f m side, %.3f m overhead and %.3f m rear clearance." %
		[bounds.size.z, body.size.x, last_axle - first_axle, side_gap, headroom, rear_gap])
	return true

func check_ladder_driving_clearance(game, station: Node3D) -> bool:
	var ladder := game.parked_cars[game.LADDER_TRUCK] as Node3D
	var chock := ladder.find_child("Parked wheel chock", true, false) as Node3D
	var home := ladder.transform
	var away := home
	away.origin += station.global_basis.z * 15.0
	game._set_parked_pose(game.LADDER_TRUCK, away)
	if chock.visible:
		printerr("The ladder truck showed its garage wheel chock on the street")
		return false
	game._set_parked_pose(game.LADDER_TRUCK, home)
	if not chock.visible:
		printerr("Returning the ladder truck to its bay did not restore its wheel chock")
		return false
	var door := ladder.to_global(Vector3(-game.parked_sizes[game.LADDER_TRUCK].x-.4, 0,
		-game.parked_sizes[game.LADDER_TRUCK].y*.27))
	game.walker.global_position = door
	if game._nearest_car() != game.LADDER_TRUCK:
		printerr("The ladder truck cannot be selected at its garage door")
		return false
	game._change_seat()
	if game.walker.visible or ladder.visible or game.vehicle_index != game.LADDER_TRUCK:
		printerr("Boarding must make the garage ladder truck driveable")
		return false
	var truck: Node3D = game.ambulance
	if game.player_wheels.size() != 6 or game.front_knuckles.size() != 2:
		printerr("The ladder truck needs six rolling wheels and two steering knuckles")
		return false
	for model in [game.vehicle_model, ladder]:
		for side in [-1,1]:
			var reflector := model.find_child("Ladder rear reflector %d" % side,true,false) as MeshInstance3D
			var holder := model.find_child("Ladder rear reflector holder %d" % side,true,false) as MeshInstance3D
			var finish := reflector.material_override as ShaderMaterial if reflector else null
			if not holder or not finish or finish.shader.resource_path != "res://environment/retroreflective_sheet.gdshader" \
					or not reflector.position.is_equal_approx(holder.position + Vector3.FORWARD*.013):
				printerr("The ladder truck needs both rear reflectors seated in their holders")
				return false
		var panes: Array[Node] = model.find_children("Cab side glazing*", "MeshInstance3D", true, false)
		panes.append_array(model.find_children("Windscreen", "MeshInstance3D", true, false))
		if panes.size() != 3 or not panes.all(func(pane: MeshInstance3D):
			var base := pane.get_active_material(0)
			return base.next_pass == game.pumper_glazing and base.render_priority < game.pumper_glazing.render_priority):
			printerr("The ladder truck needs reflective windscreen and side glazing")
			return false
		var lamps: Array[Node] = model.find_children("Rear plate lamp diffuser*", "MeshInstance3D", true, false)
		var plate := model.find_child("Rear registration plate", true, false) as MeshInstance3D
		if lamps.size() != 2 or not plate or not plate.material_override:
			printerr("The ladder truck needs two lamps and an illuminated rear plate")
			return false
		for mode in [1, 0]:
			game.time_mode = mode
			game._update_daylight(0)
			if not is_equal_approx(float(game.pumper_glazing.get_shader_parameter("night")), float(mode)):
				printerr("Ladder truck glass reflections did not follow day and night")
				return false
			if (plate.material_override.emission_energy_multiplier > 0) != (mode == 1):
				printerr("The ladder truck rear plate did not follow day and night")
				return false
			for lamp: MeshInstance3D in lamps:
				var beam := lamp.get_node_or_null("Rear plate spotlight") as SpotLight3D
				if not beam or (beam.light_energy > 0) != (mode == 1) \
						or (lamp.material_override.emission_energy_multiplier > 0) != (mode == 1):
					printerr("The ladder truck rear plate lamp did not follow day and night")
					return false
	var left_roof := game.vehicle_model.find_child("FlashBlueRoofBar", true, false) as MeshInstance3D
	var right_roof := game.vehicle_model.find_child("FlashRedRoofBar", true, false) as MeshInstance3D
	if not left_roof or not right_roof \
			or game.player_roof_spills.size() != 2 or not game.light_button.visible:
		printerr("The ladder truck needs two controllable roof warning lights")
		return false
	game.lights_on = false
	game._update_emergency_lights()
	game._toggle_lights()
	for phase in [0.0, .5]:
		game.light_phase = phase
		game._update_emergency_lights()
		if left_roof.visible != (phase == 0.0) or right_roof.visible != (phase != 0.0):
			printerr("The ladder truck roof lenses did not alternate")
			return false
	game._toggle_lights()
	if left_roof.visible or right_roof.visible:
		printerr("The ladder truck warning lights did not switch off")
		return false
	var wheel_angles: Array[float] = []
	for wheel: Node3D in game.player_wheels:
		var rim := wheel.find_child("Vented wheel disc*", false, false)
		if not rim or not rim.has_node("Rim inflation valve"):
			printerr("Each ladder truck valve must follow its rotating wheel disc")
			return false
		var drum := wheel.find_child("Rim bead lip*", false, false) as MeshInstance3D
		if not drum:
			printerr("Missing the rotating ladder truck drum")
			return false
		var span: AABB = (wheel.global_transform.affine_inverse() * drum.global_transform) * drum.get_aabb()
		if span.position.x > -.08 or span.end.x < .08:
			printerr("The drum must reach inboard to the axle and outboard to the rim")
			return false
		wheel_angles.append(wheel.rotation.x)
	game.gentle_driving = true
	var start := station.to_local(truck.global_position)
	Input.action_press("ui_up", .3)
	for frame in 1300:
		game._drive(1.0 / 60.0)
		if station.to_local(truck.global_position).z >= start.z + 15.0:
			break
	Input.action_release("ui_up")
	var finish := station.to_local(truck.global_position)
	if finish.z < start.z + 15.0 or absf(finish.x - start.x) > .05:
		printerr("The ladder model did not drive straight through its garage exit: ", finish)
		return false
	for i in game.player_wheels.size():
		if is_equal_approx(game.player_wheels[i].rotation.x, wheel_angles[i]):
			printerr("A ladder truck wheel stayed still during departure")
			return false
	for frame in 60:
		game._drive(1.0 / 60.0)
	Input.action_press("ui_down", .6)
	var checked_camera := false
	for frame in 1300:
		game._drive(1.0 / 60.0)
		if not checked_camera and game.speed < -.12:
			game._refresh_ui()
			var lens := game.vehicle_model.find_child("Rear camera optical glass", true, false) as MeshInstance3D
			if not game.ladder_reverse_display.visible or game.reverse_feed.render_target_update_mode != SubViewport.UPDATE_ALWAYS \
					or not lens or game.reverse_camera.global_position.distance_to(lens.global_position) > .04 \
					or (-game.reverse_camera.global_basis.z).dot(truck.global_basis.z) < .95:
				Input.action_release("ui_down")
				printerr("The ladder truck reverse display did not show a view from the rear lens")
				return false
			checked_camera = true
		if station.to_local(truck.global_position).z <= start.z + .45:
			break
	Input.action_release("ui_down")
	for frame in 60:
		game._drive(1.0 / 60.0)
	var returned := station.to_local(truck.global_position)
	if returned.distance_to(start) >= .55 or absf(game.speed) >= .02:
		printerr("The ladder truck did not stop inside its bay: ", returned)
		return false
	game._refresh_ui()
	if not checked_camera or game.ladder_reverse_display.visible or game.reverse_feed.render_target_update_mode != SubViewport.UPDATE_DISABLED:
		printerr("The ladder truck reverse view must switch off at a stop")
		return false
	# Start above the ceiling to include the first frame of a damped camera move.
	game.camera.global_position = truck.to_global(Vector3(0, 6, 6))
	game._update_camera(1.0 / 60.0)
	var eye := station.to_local(game.camera.global_position)
	if eye.y >= 4.2 or eye.y <= 2.8 or eye.z >= returned.z - 2.0:
		printerr("Ladder truck chase camera did not stay below the garage beams: ", eye)
		return false
	# Stage a tight park to exercise the alternate door when the first is blocked.
	truck.global_position = station.to_global(Vector3(-5.65, returned.y, returned.z))
	# Simulate one wheel parked on a low curb while the others remain on the floor.
	var contact_wheel: Node3D = game.player_wheels.front()
	var contact_point := contact_wheel.global_position
	var floor_y: float = game._surface_height(contact_point.x, contact_point.z)
	var curb := AABB(Vector3(contact_point.x-.35, floor_y, contact_point.z-.35), Vector3(.70, .10, .70))
	game.driving_surfaces.append(curb)
	game._drive(1.0 / 60.0)
	var contact_ok := true
	for wheel: Node3D in game.player_wheels:
		var hub := wheel.global_position
		var ground: float = game._surface_height(hub.x, hub.z)
		contact_ok = contact_ok and absf(hub.y - float(wheel.get_meta("radius")) - ground) < .008
	if not contact_ok:
		printerr("All six ladder truck wheels need ground contact when stopped across a low curb")
		return false
	var first_exit := truck.to_global(Vector3(game.player_half_size.x+.65, 0,
		-game.parked_sizes[game.LADDER_TRUCK].y*.27))
	if game._on_foot_clear(first_exit):
		printerr("The near-wall exit trial did not block the first door")
		return false
	var parked_pose := truck.global_transform
	game._change_seat()
	if not game.walker.visible or not ladder.visible or truck.visible \
			or not ladder.global_transform.is_equal_approx(parked_pose) \
			or ladder.to_local(game.walker.global_position).x >= 0.0 \
			or not game._on_foot_clear(game.walker.global_position):
		printerr("The ladder truck did not stay where the driver stepped out")
		return false
	var parked_wheels: Array[Node3D] = ladder.get_meta("ladder_wheels")
	if parked_wheels.size() != 6:
		printerr("The parked ladder truck needs all six wheels on the terrain")
		return false
	for wheel in parked_wheels:
		var hub := wheel.global_position
		var ground: float = game._surface_height(hub.x, hub.z)
		if absf(hub.y - float(wheel.get_meta("radius")) - ground) >= .008:
			printerr("The parked ladder truck lost ground contact after the driver stepped out")
			return false
	game._change_seat()
	if game.walker.visible or ladder.visible or game.vehicle_index != game.LADDER_TRUCK:
		printerr("The driver could not reenter the ladder truck from beside the curb")
		return false
	for wheel: Node3D in game.player_wheels:
		var hub := wheel.global_position
		var ground: float = game._surface_height(hub.x, hub.z)
		if absf(hub.y - float(wheel.get_meta("radius")) - ground) >= .008:
			printerr("The ladder truck lost ground contact before its first driving frame")
			return false
	game._change_seat()
	game.driving_surfaces.erase(curb)
	game._set_parked_pose(game.LADDER_TRUCK, parked_pose)
	print("The ladder truck pulled out, reversed into its bay, and stayed parked after the driver stepped out.")
	return true

func check_ambulance_parking(game, station: Node3D, door: Vector3) -> bool:
	var parked: Node3D = game.parked_cars[0]
	var bay := station.to_local(parked.global_position)
	game.walker.global_position = door
	if game._nearest_car() != 0:
		printerr("The ambulance cannot be selected at its garage door")
		return false
	game._change_seat()
	if game.walker.visible or parked.visible or game.vehicle_index != 0:
		printerr("Boarding must make the garage ambulance driveable")
		return false
	game.free_drive = true
	game.gentle_driving = true
	Input.action_press("ui_up", .3)
	for frame in 1300:
		game._drive(1.0 / 60.0)
		if station.to_local(game.ambulance.global_position).z >= 8.7:
			break
	Input.action_release("ui_up")
	if station.to_local(game.ambulance.global_position).z < 8.7:
		printerr("The ambulance could not leave its garage bay")
		return false
	for frame in 60:
		game._drive(1.0 / 60.0)
	Input.action_press("ui_down", .3)
	for frame in 1300:
		game._drive(1.0 / 60.0)
		if station.to_local(game.ambulance.global_position).z <= bay.z + .45:
			break
	Input.action_release("ui_down")
	for frame in 60:
		game._drive(1.0 / 60.0)
	if station.to_local(game.ambulance.global_position).distance_to(bay) >= .55 or absf(game.speed) >= .02:
		printerr("The ambulance did not stop inside its bay: ", station.to_local(game.ambulance.global_position), ", speed ", game.speed)
		return false
	game._change_seat()
	if not game.walker.visible or not parked.visible or not game.parked_cars[2].visible \
			or not game.parked_cars[game.LADDER_TRUCK].is_visible_in_tree():
		printerr("All three vehicles must be parked after leaving the ambulance")
		return false
	print("The ambulance pulled out, reversed into its bay, and stayed parked after the driver stepped out.")
	return true

func overlaps_visible_traffic(game) -> bool:
	var extent: Vector2 = game._player_extent()
	for item in game.traffic_data:
		if item.actor.is_visible_in_tree() and game._vehicle_overlap_depth(
				game._traffic_bounds(item), extent, game.ambulance.basis) > 0.0:
			return true
	return false

func check_station_footway(game: Node3D) -> bool:
	game._change_seat()
	game.set_process(false)
	var player: Node3D = game.walker
	player.position = Vector3(-23.0, game._foot_height(-23.0, 8.3), 8.3)
	var largest_step := 0.0
	for leg in range(2):
		player.rotation.y = 0.0 if leg == 0 else -PI * .5
		game.walking_velocity = Vector3.ZERO
		Input.action_press("ui_up")
		for tick in 780:
			var before := player.position
			game._walk(1.0 / 60.0)
			largest_step = maxf(largest_step, absf(player.position.y - before.y))
			if not game._on_foot_clear(player.position):
				Input.action_release("ui_up")
				printerr("Blocked fire station footway at ", player.position)
				return false
			if (leg == 0 and player.position.z <= 6.35) or (leg == 1 and player.position.x >= -5.2):
				break
		Input.action_release("ui_up")
		if (leg == 0 and player.position.z > 6.35) or (leg == 1 and player.position.x < -5.2):
			printerr("Could not reach the fire station footway or corner: ", player.position)
			return false
	if largest_step > .025:
		printerr("Unexpected step in the fire station approach: ", largest_step)
		return false
	print("Walked from the fire station apron to the eastern corner; maximum vertical step %.3f m." % largest_step)
	return true

func check_fixed_bay_details(station: Node3D, glass: Material) -> void:
	assert(station.find_children("Side clerestory *", "MeshInstance3D", true, false).is_empty())
	for side in [-1, 1]:
		var panels := (station.get_node("High side glass " + str(side)) as MultiMeshInstance3D).multimesh
		var trim := (station.get_node("High side frames " + str(side)) as MultiMeshInstance3D).multimesh
		assert(panels.instance_count == 4 and trim.instance_count == 4)
		assert(trim.mesh.get_faces().size() == 6 * 36)
		assert(is_equal_approx(trim.mesh.get_aabb().position.y, -.52))
		assert(panels.mesh.surface_get_material(0) == glass)
		if DisplayServer.get_name() == "headless":
			continue
		var data := panels.mesh.surface_get_arrays(0)
		for i in 4:
			var pose := panels.get_instance_transform(i)
			assert(pose.origin.is_equal_approx(trim.get_instance_transform(i).origin))
			for j in data[Mesh.ARRAY_VERTEX].size():
				var point: Vector3 = pose * data[Mesh.ARRAY_VERTEX][j]
				var normal: Vector3 = pose.basis * data[Mesh.ARRAY_NORMAL][j]
				if normal.x * side > .99:
					assert(is_equal_approx(absf(point.x), 8.12))
				else:
					assert(normal.x * side < -.99 and is_equal_approx(absf(point.x), 7.56))
	var expected := {
		"Sectional door hinge strips": 12, "Overhead door tracks": 6,
		"Track suspension brackets": 6, "Red locker doors": 6, "Locker pulls": 6,
		"Clerestory glass": 6,
	}
	for title in expected:
		var panel := station.get_node(title) as MultiMeshInstance3D
		assert(panel.multimesh.instance_count == expected[title])
	var panes := (station.get_node("Clerestory glass") as MultiMeshInstance3D).multimesh
	assert(panes.mesh.surface_get_material(0) == glass)
	assert(panes.mesh.get_faces().size() == 12)
	var faces := panes.mesh.surface_get_arrays(0)
	for vertex in faces[Mesh.ARRAY_VERTEX].size():
		var depth: float = faces[Mesh.ARRAY_VERTEX][vertex].z
		assert(faces[Mesh.ARRAY_NORMAL][vertex].z * signf(depth) > .99)
	var frames := station.get_node("Clerestory frames and drip sills") as MeshInstance3D
	assert(frames.get_aabb().end.z >= -6.84)
	assert(station.find_children("Open red sectional door *", "MeshInstance3D", false, false).size() == 3)
	var beams: Array[AABB] = []
	var roof := station.find_child("Station roof", true, false) as MeshInstance3D
	assert(roof.mesh.get_surface_count() == 2)
	assert(roof.get_active_material(0) is StandardMaterial3D)
	var deck := roof.mesh.surface_get_arrays(1)
	var top: PackedVector3Array = deck[Mesh.ARRAY_VERTEX]
	for index in deck[Mesh.ARRAY_INDEX]:
		assert(absf(top[index].y - roof.get_aabb().end.y) < .001)
	var felt := roof.get_active_material(1) as ShaderMaterial
	assert(felt and felt.shader == preload("res://environment/fire_roof.gdshader"))
	assert(felt.get_shader_parameter("mineral") is Texture2D)
	var roof_bounds := (station.global_transform.affine_inverse() * roof.global_transform) * roof.get_aabb()
	for beam: MeshInstance3D in station.find_children("Garage ceiling beam *", "MeshInstance3D", false, false):
		var bounds := beam.transform * beam.get_aabb()
		assert(bounds.intersects(roof_bounds))
		assert(bounds.position.y > frames.get_aabb().end.y)
		beams.append(bounds)
	assert(beams.size() == 4)
	var strips := station.find_children("Ceiling light strip *", "MeshInstance3D", false, false)
	assert(strips.size() == 9)
	for strip: MeshInstance3D in strips:
		var fixture := strip.transform * strip.get_aabb()
		assert(beams.any(func(beam): return beam.intersects(fixture)))
		assert(fixture.position.y > frames.get_aabb().end.y)
	if DisplayServer.get_name() == "headless":
		return
	var tracks := (station.get_node("Overhead door tracks") as MultiMeshInstance3D).multimesh
	var hangers := (station.get_node("Track suspension brackets") as MultiMeshInstance3D).multimesh
	for i in 6:
		var bay := (floori(i / 2.0) - 1) * 5.04
		var side := -1 if i % 2 == 0 else 1
		var pane := panes.get_instance_transform(i) * panes.mesh.get_aabb()
		assert(pane.position.z < -6.84 and pane.end.z > -6.52 and frames.get_aabb().encloses(pane))
		assert(is_equal_approx(pane.get_center().x, bay + side * .93))
		var rail := tracks.get_instance_transform(i) * tracks.mesh.get_aabb()
		assert(is_equal_approx(rail.get_center().x, bay + side * 2.18))
		var hanger := hangers.get_instance_transform(i) * hangers.mesh.get_aabb()
		assert(rail.intersects(hanger))
		assert(beams.any(func(beam): return beam.intersects(hanger)))

func check_tower_boards(station: Node3D) -> void:
	var source := preload("res://environment/brandstation.glb").instantiate()
	var expected := PackedVector3Array()
	for board: MeshInstance3D in source.find_children("Drying tower timber cladding*", "MeshInstance3D", true, false):
		expected.append_array(board.transform * board.mesh.get_faces())
	source.free()
	var tower := station.find_child("Tower board finish", true, false) as MeshInstance3D
	assert(tower.mesh.get_surface_count() == 1 and not expected.is_empty())
	assert(expected == tower.mesh.get_faces(), "Keep the original bevels and vent cutouts")
	var paint := tower.get_active_material(0) as StandardMaterial3D
	assert(paint.vertex_color_use_as_albedo and paint.vertex_color_is_srgb)
	assert(paint.detail_albedo and paint.detail_normal and paint.roughness_texture)
	var data := tower.mesh.surface_get_arrays(0)
	assert(data[Mesh.ARRAY_TANGENT].size() == 4 * data[Mesh.ARRAY_VERTEX].size())

func check_roof_hardware(station: Node3D) -> void:
	var source := preload("res://environment/brandstation.glb").instantiate()
	var before := source.find_child("Station roof", true, false) as MeshInstance3D
	var after := station.find_child("Station roof", true, false) as MeshInstance3D
	assert(after.get_active_material(0) == before.get_active_material(0))
	assert(after.mesh.get_faces().size() == before.mesh.get_faces().size())
	assert(after.get_aabb().is_equal_approx(before.get_aabb()))
	var originals := source.find_children("Smoke vent *", "MeshInstance3D", true, false)
	assert(originals.size() == 24)
	var expected := {}
	for part: MeshInstance3D in originals:
		var finish := part.get_active_material(0)
		if not expected.has(finish): expected[finish] = PackedVector3Array()
		expected[finish].append_array(part.transform * part.mesh.get_faces())
	source.free()
	var groups := station.find_children("Roof hardware *", "MeshInstance3D", false, false)
	assert(groups.size() == 3 and expected.size() == 3)
	var extra := 0
	for group: MeshInstance3D in groups:
		var finish := group.get_active_material(0)
		var points := group.mesh.get_faces()
		var original: PackedVector3Array = expected[finish]
		assert(points.size() >= original.size())
		for i in original.size():
			assert(points[i].distance_to(original[i]) < .001, "Roof vent moved during grouping")
		extra += points.size() - original.size()
		expected.erase(finish)
	assert(expected.is_empty() and extra == 4 * 3 * 36)

func check_vent_instances(station: Node3D) -> void:
	var source := preload("res://environment/brandstation.glb").instantiate()
	var total := 0
	for visual: MultiMeshInstance3D in station.find_children("Facade vent *", "MultiMeshInstance3D", true, false):
		var key := String(visual.name).trim_suffix(" instances")
		var originals := source.find_children(key + "*", "MeshInstance3D", true, false)
		var batch := visual.multimesh
		assert(batch.instance_count == originals.size())
		total += originals.size()
		for i in originals.size():
			var part := originals[i] as MeshInstance3D
			assert(part.get_parent().name == visual.get_parent().name or part.get_parent() == source)
			assert(part.get_active_material(0) == batch.mesh.surface_get_material(0))
			assert(part.mesh.get_faces() == batch.mesh.get_faces(), key)
			if DisplayServer.get_name() != "headless":
				assert(batch.get_instance_transform(i).is_equal_approx(part.transform))
	assert(total == 58)
	source.free()
