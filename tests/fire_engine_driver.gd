extends SceneTree

func _initialize() -> void:
	call_deferred("check_driver")

func check_driver() -> void:
	var game = preload("res://main.tscn").instantiate()
	root.add_child(game)
	game._on_vehicle_selected(2)
	game._start_game()
	var truck: Node3D = game.ambulance
	for model in [game.vehicle_model, game.parked_cars[2]]:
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
	game._advance_wipers(PI / 5.4)
	for i in blades.size():
		var blade := blades[i] as MeshInstance3D
		var centre := blade.get_aabb().get_center()
		if blade.to_global(centre).y < (parked[i] * centre).y + .1:
			printerr("Rain should sweep each blade up the glass")
			quit(1)
			return
	game.weather.intensity = Vector2.ZERO
	game._advance_wipers(2.0)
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
	var station: Node3D = game.get_node("Brandstationen")
	var garage_bays := [
		[station.get_node("LadderTruck"), -7.32, -2.85],
		[game.parked_cars[2], -2.41, 2.41],
		[station.get_node("StationAmbulance"), 2.85, 7.32],
	]
	var world_to_station := station.global_transform.affine_inverse()
	for bay_entry in garage_bays:
		var appliance: Node3D = bay_entry[0]
		var bounds: AABB = (world_to_station * appliance.global_transform) * game._model_bounds(appliance, appliance)
		if bounds.position.x < bay_entry[1] or bounds.end.x > bay_entry[2] or bounds.position.z < -6.52 or bounds.end.z > 6.785:
			printerr(appliance.name, " does not fit inside its station bay: ", bounds)
			quit(1)
			return
	for lane_x in [-3.3, 1.74, 3.3]:
		var entrance := station.to_global(Vector3(lane_x, 0, 8.7))
		var destination := station.to_global(Vector3(lane_x, 0, -2.8))
		entrance.y = game._foot_height(entrance.x, entrance.z)
		game.walker.position = entrance
		game.walking_velocity = Vector3.ZERO
		game.walker.rotation.y = PI
		Input.action_press("ui_up")
		for frame in 480:
			game._walk(1.0 / 60.0)
			if game.walker.position.z >= destination.z:
				break
		Input.action_release("ui_up")
		if game.walker.position.z < destination.z:
			printerr("A parked appliance blocks the visitor route at ", game.walker.position, " through bay lane ", lane_x)
			quit(1)
			return
		game.walker.rotation.y = 0.0
		game.walking_velocity = Vector3.ZERO
		Input.action_press("ui_up")
		for frame in 480:
			game._walk(1.0 / 60.0)
			if game.walker.position.z <= entrance.z:
				break
		Input.action_release("ui_up")
		if game.walker.position.z > entrance.z:
			printerr("Could not leave the station through bay lane ", lane_x, " at ", game.walker.position)
			quit(1)
			return
	print("Visitors can enter and leave through all three doors with the appliances parked inside.")
	print("Fire engine controls and cockpit checks passed, including exit and return through the centre door.")
	game._finish_quit(false)
