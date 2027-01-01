extends SceneTree

func _initialize() -> void:
	verify.call_deferred()

func verify() -> void:
	var game = preload("res://main.tscn").instantiate()
	root.add_child(game)
	await game._start_game()
	game.set_process(false)
	var station := game.get_node("Polisstationen") as Node3D
	var roof := station.get_node("Polisstation/Parapet") as MeshInstance3D
	var felt := roof.get_active_material(1) as ShaderMaterial
	assert(felt.shader == preload("res://environment/fire_roof.gdshader") and felt in game.ground_finishes)
	assert(roof.mesh.get_faces().size() == 188 * 3)
	var deck := roof.mesh.surface_get_arrays(1)
	for index in deck[Mesh.ARRAY_INDEX]:
		assert(absf(deck[Mesh.ARRAY_VERTEX][index].y - roof.get_aabb().end.y) < .001)
	var fittings := station.get_node("Polisstation/Roof plant fittings and drains") as MeshInstance3D
	assert(fittings.mesh.get_surface_count() == 2 and fittings.mesh.get_faces().size() == 672 * 3)
	assert(station.find_children("Roof ventilation *", "MeshInstance3D", true, false).size() == 2)
	var downpipes := station.find_children("Rear downpipe with outlet elbow*", "MeshInstance3D", true, false)
	assert(downpipes.size() == 2)
	for pipe: MeshInstance3D in downpipes:
		var bounds := pipe.transform * pipe.get_aabb()
		var grate := Vector3(bounds.get_center().x, roof.position.y + roof.get_aabb().end.y, -4.27)
		var bars := 0
		for point in fittings.mesh.get_faces():
			if absf(point.x - grate.x) < .16 and absf(point.z - grate.z) < .22 and point.y > grate.y + .023:
				bars += 1
		assert(bars == 7 * 36)
	var batches := station.find_children("StationOfficeGlass*", "MultiMeshInstance3D", true, false)
	var counts: Array[int] = []
	var profiles := {}
	for batch: MultiMeshInstance3D in batches:
		assert(batch.material_override == game.clinic_windows.glass)
		counts.append(batch.multimesh.instance_count)
		profiles[batch.multimesh.mesh.get_aabb()] = pane_profile(batch.multimesh.mesh)
	counts.sort()
	assert(counts == [9, 9, 10, 14] and profiles.size() == 2)
	var offices := 0
	for pane: MeshInstance3D in station.get_node("Polisstation").find_children("* glazing*", "MeshInstance3D", false, false):
		if pane.name.begins_with("Reception"):
			assert(pane.layers == 1)
			continue
		assert(pane.layers == 0 and profiles[pane.get_aabb()] == pane_profile(pane.mesh))
		offices += 1
	assert(offices == 42)
	if station.find_children("Canopy soffit panel*", "MeshInstance3D", false, false).size() != 7:
		fail("The police canopy must have seven soffit panels")
		return
	var windows_per_floor := [0, 0, 0]
	for window: MeshInstance3D in station.find_children("Side glazing*", "MeshInstance3D", true, false):
		var center := station.to_local(window.to_global(window.get_aabb().get_center()))
		var level := roundi((center.y - 1.4) / 3.0)
		if level < 0 or level >= windows_per_floor.size() or absf(center.y - (1.4 + level * 3.0)) > .05:
			fail("A police station window is outside the three expected floors")
			return
		windows_per_floor[level] += 1
	if windows_per_floor != [6, 6, 6]:
		fail("The police station must have three rows of glazing, six windows per floor")
		return
	verify_cycle_racks(station)
	var sign_plate := station.get_node("Cycle parking sign/Aluminium sign edge") as MeshInstance3D
	var facade := station.find_child("Facade", true, false) as MeshInstance3D
	var plate_bounds := sign_plate.global_transform * sign_plate.get_aabb()
	var wall_bounds := facade.global_transform * facade.get_aabb()
	var sign_on_west_side := plate_bounds.get_center().x < wall_bounds.get_center().x
	var wall_gap := wall_bounds.position.x - plate_bounds.end.x if sign_on_west_side \
		else plate_bounds.position.x - wall_bounds.end.x
	if absf(wall_gap) > .005:
		fail("The cycle parking sign must sit flush against the facade")
		return
	for window: MeshInstance3D in station.find_children("Side glazing*", "MeshInstance3D", true, false):
		if plate_bounds.intersects(window.global_transform * window.get_aabb()):
			fail("The cycle parking sign overlaps the station glazing")
			return
	var yard := station.get_node("PoliceVehicleYard") as Node3D
	for seam in [Vector3(7.8,0,-10), Vector3(7.8,0,-17), Vector3(7.05,0,-4.3)]:
		var across := Vector3.RIGHT if is_equal_approx(seam.x,7.8) else Vector3.BACK
		for offset in [-.10, .10]:
			var sample := yard.to_global(seam + across * offset)
			var layers := 0
			for floor: AABB in game.driving_surfaces:
				if absf(floor.end.y + .06) < .003 and Rect2(floor.position.x,floor.position.z,floor.size.x,floor.size.z).has_point(Vector2(sample.x,sample.z)):
					layers += 1
			if layers != 1 or absf(game._surface_height(sample.x,sample.z) + .06) > .005:
				fail("Gap, step or overlap at a police yard seam: " + str(sample))
				return
	var cycle_lamps := station.find_children("Cycle parking downlight*", "SpotLight3D", false, false)
	if cycle_lamps.size() != 2:
		fail("The cycle parking needs two facade lights")
		return
	for lamp: SpotLight3D in cycle_lamps:
		var direction := -lamp.basis.z
		var travel := (-.05-lamp.position.y)/direction.y
		var ground := lamp.position+direction*travel
		if travel <= 0.0 or travel >= lamp.spot_range or absf(ground.x+7.23) > .3:
			fail("A cycle parking light misses the pavement")
			return
	var gate_lamps := yard.find_children("Vehicle gate access light*", "SpotLight3D", true, false)
	if gate_lamps.size() != 2:
		fail("The vehicle gate needs two access lights")
		return
	for lamp: SpotLight3D in gate_lamps:
		var origin := yard.to_local(lamp.global_position)
		var beam := yard.global_basis.inverse() * -lamp.global_basis.z
		var distance := (-.04 - origin.y) / beam.y
		var target := origin + beam * distance
		if distance <= 0.0 or distance >= lamp.spot_range or target.x <= 6.7 or target.x >= 12.05 or target.z <= 8.0:
			fail("A vehicle gate light misses the driveway")
			return
	var rear_lamps := station.find_children("Police rear walk downlight", "SpotLight3D", true, false)
	if rear_lamps.size() != 3:
		fail("The rear walk needs three wall lights")
		return
	for lamp: SpotLight3D in rear_lamps:
		var fixture := lamp.get_parent_node_3d()
		var shell := fixture.find_child("Rear light housing", true, false) as MeshInstance3D
		var diffuser := fixture.get_node("Portbelysning") as MeshInstance3D
		var shell_bounds := shell.global_transform * shell.get_aabb()
		var glass := diffuser.global_transform * diffuser.get_aabb()
		if absf(shell_bounds.end.z - wall_bounds.position.z) > .001 or not shell_bounds.encloses(glass):
			fail("A rear downlight is detached from the wall or its diffuser")
			return
		if diffuser.material_override != game.entrance_diffuser or lamp.position.distance_to(Vector3(0,-.035,-.24)) > .001:
			fail("The rear downlight must sit beneath its day/night diffuser")
			return
	var original_time: int = game.time_mode
	for night in [false,true,false]:
		game.time_mode = int(night)
		game._update_daylight(0)
		if not (cycle_lamps + gate_lamps + rear_lamps).all(func(lamp: SpotLight3D) -> bool: return lamp.visible == night):
			fail("The station exterior lights must follow the day cycle")
			return
	game.time_mode = original_time
	game._update_daylight(0)
	var motorcycle := game.parked_cars[game.POLICE_MOTORCYCLE].get_node("PoliceMotorcycle") as Node3D
	var shield := motorcycle.find_child("Raked windscreen", true, false) as MeshInstance3D
	assert(shield and shield.mesh.get_surface_count() == 2)
	assert(shield.get_aabb().size.x > .42)
	var transparent := 0
	for surface in shield.mesh.get_surface_count():
		var finish := shield.get_active_material(surface) as StandardMaterial3D
		if finish.transparency in [BaseMaterial3D.TRANSPARENCY_ALPHA, BaseMaterial3D.TRANSPARENCY_ALPHA_DEPTH_PRE_PASS]:
			transparent += 1
			assert(finish.albedo_color.a > .15 and finish.albedo_color.a < .35)
	assert(transparent == 1)
	for saddle_name in ["Rider saddle", "Raised passenger saddle"]:
		var saddle := motorcycle.find_child(saddle_name, true, false) as MeshInstance3D
		var welt := saddle.get_node("Saddle stitched welt") as MeshInstance3D
		var bounds := welt.transform * welt.get_aabb()
		assert(bounds.size.x > .30 and bounds.size.x < .35)
		assert(saddle.get_aabb().encloses(bounds))
	var asphalt := yard.get_node("Police yard asphalt") as MeshInstance3D
	var asphalt_bounds := asphalt.global_transform * asphalt.get_aabb()
	var stand_feet := motorcycle.find_children("Central stand foot*", "MeshInstance3D", true, false)
	if stand_feet.size() != 2:
		fail("The parked motorcycle must have two central stand feet")
		return
	for foot: MeshInstance3D in stand_feet:
		var contact := foot.global_transform * foot.get_aabb()
		if absf(contact.position.y - asphalt_bounds.end.y) > .001 \
				or not asphalt_bounds.grow(.02).has_point(contact.get_center() - Vector3.UP*contact.size.y*.5):
			fail("A central stand foot does not rest on the parking surface")
			return
	for vehicle in ["PoliceMinibus", "PatrolCar", "VolvaPatrolSUV"]:
		var pattern := "Van tyre*" if vehicle == "PoliceMinibus" else "Performance tire*"
		var tyres := yard.get_node(vehicle).find_children(pattern, "MeshInstance3D", true, false)
		if tyres.size() != 4:
			fail("The parked vehicle must have four tyres: " + vehicle)
			return
		for tyre: MeshInstance3D in tyres:
			var contact := tyre.global_transform * tyre.get_aabb()
			if absf(contact.position.y - asphalt_bounds.end.y) > .001:
				fail("A tyre does not rest on the parking surface: " + vehicle)
				return
	var minibus_display := yard.get_node("PoliceMinibus") as Node3D
	var passenger_step := minibus_display.find_child("Sliding door step tray", true, false) as MeshInstance3D
	if not passenger_step:
		fail("The minibus is missing its passenger step")
		return
	var to_minibus := minibus_display.global_transform.affine_inverse()
	var step_bounds := to_minibus * passenger_step.global_transform * passenger_step.get_aabb()
	for tyre: MeshInstance3D in minibus_display.find_children("Van tyre*", "MeshInstance3D", true, false):
		var tyre_bounds := to_minibus * tyre.global_transform * tyre.get_aabb()
		if step_bounds.grow(.03).intersects(tyre_bounds):
			fail("The passenger step must clear all four tyres")
			return
	if not check_plate_lights(game, motorcycle, "Motorcycle registration plate", 1) \
		or not check_plate_lights(game, yard.get_node("VolvaPatrolSUV"), "Rear registration plate", 2) \
		or not check_plate_lights(game, yard.get_node("PoliceMinibus"), "Rear fleet plate", 2):
		return
	if not check_fence_perimeter(yard):
		return
	var parking_spaces: Array[String] = ["PatrolCar", "VolvaPatrolSUV", "PoliceMinibus", "PoliceMotorcycle"]
	var head_line := yard.get_node("Parking head line") as MeshInstance3D
	var back_line := yard.get_node("Parking back line") as MeshInstance3D
	var front := (head_line.transform * head_line.get_aabb()).position.z
	var back := (back_line.transform * back_line.get_aabb()).end.z
	var to_yard := yard.global_transform.affine_inverse()
	var footpath := yard.get_node("Police entrance path") as MeshInstance3D
	var footpath_bounds := footpath.transform * footpath.get_aabb()
	var footpath_plan := Rect2(footpath_bounds.position.x, footpath_bounds.position.z,
		footpath_bounds.size.x, footpath_bounds.size.z)
	var displayed_models: Array[String] = []
	for index in parking_spaces.size():
		var vehicle_name := parking_spaces[index]
		var vehicle := motorcycle if vehicle_name == "PoliceMotorcycle" else yard.get_node(vehicle_name) as Node3D
		if vehicle.scene_file_path.is_empty() or displayed_models.has(vehicle.scene_file_path):
			fail("Each display bay must contain a distinct vehicle model: %s" % vehicle_name)
			return
		displayed_models.append(vehicle.scene_file_path)
		var bounds: AABB = (to_yard * vehicle.global_transform) * game._model_bounds(vehicle, vehicle)
		var left_stripe := yard.get_node("Parking stripe %d" % index) as MeshInstance3D
		var right_stripe := yard.get_node("Parking stripe %d" % (index+1)) as MeshInstance3D
		var left := (left_stripe.transform * left_stripe.get_aabb()).end.x
		var right := (right_stripe.transform * right_stripe.get_aabb()).position.x
		var bay := Rect2(left, back, right-left, front-back)
		if footpath_plan.intersects(bay):
			fail("The paved entrance route crosses a parking bay: %s" % vehicle_name)
			return
		if not vehicle.is_visible_in_tree() or bounds.position.x <= left or bounds.end.x >= right \
				or bounds.position.z <= back or bounds.end.z >= front:
			fail("Parked vehicle extends beyond its marked bay: %s (%s)" % [vehicle_name, bounds])
			return
	var pedestrian_gate := yard.get_node("PedestrianGate") as Node3D
	var vehicle_gate := yard.get_node("PoliceVehicleGate") as Node3D
	var latch := vehicle_gate.get_node("Sliding gate latch shoe") as MeshInstance3D
	var receiver := yard.get_node("Sliding gate receiver bridge") as MeshInstance3D
	var closed_latch := (to_yard * latch.global_transform) * latch.get_aabb()
	var receiver_face := (to_yard * receiver.global_transform) * receiver.get_aabb()
	if absf(receiver_face.position.x - closed_latch.end.x) > .015:
		fail("The vehicle gate latch does not align with its receiver")
		return
	var foot_center := pedestrian_gate.global_position
	var vehicle_center := vehicle_gate.global_position
	var driveway := yard.global_transform * AABB(Vector3(4.2,-1,-15),Vector3(9.8,4,36))
	var frontage := AABB(Vector3(-58, -1, -12), Vector3(52, 4, 18))
	var traffic_ambulance: Dictionary = game.emergency_traffic[0].traffic
	var starting_car: AABB = game.ambulance.global_transform * game._model_bounds(game.ambulance,game.vehicle_model)
	if frontage.intersects(starting_car) or frontage.intersects(game._traffic_bounds(traffic_ambulance)):
		fail("Both ambulances must start clear of the police frontage and its approach")
		return

	Input.action_press("ui_up", .4)
	for frame in 2400:
		game._process(1.0 / 60.0)
		if game.ambulance.position.x - game.rear_reach > vehicle_center.x + 3.5:
			break
	Input.action_release("ui_up")
	if game.ambulance.position.x - game.rear_reach <= vehicle_center.x + 3.5:
		fail("The ambulance must drive from its default start past the police gate with live traffic")
		return
	game._start_game()
	game.traffic_data.clear()

	# Traffic at both ends of the western start area must not push the ambulance back to the station.
	for x in [-89.0, -64.0]:
		var car := Node3D.new()
		game.add_child(car)
		car.position = Vector3(x,0,2.35)
		game.traffic_data.append({"actor": car, "width": 1.0, "length": 2.5})
	var start_pose := Transform3D(Basis(Vector3.UP,-PI*.5),game._starting_position())
	if frontage.intersects(start_pose * game._model_bounds(game.ambulance,game.vehicle_model)):
		fail("The ambulance spawn search must leave room to turn in and out")
		return
	var ambulance_at_start: AABB = start_pose * game._model_bounds(game.ambulance, game.vehicle_model)
	for crossing in game.street_signals.CENTRAL_BOULEVARD_CROSSINGS:
		for bounds in [starting_car, ambulance_at_start]:
			if bounds.end.x > crossing - 1.2 and bounds.position.x < crossing + 1.2:
				fail("The ambulance spawn search must also leave the zebra crossing clear")
				return
	var selected: int = game.vehicle_index
	var original_front: float = game.front_reach
	var original_rear: float = game.rear_reach
	var original_size: Vector2 = game.player_half_size
	for vehicle in game.parked_footprints.size():
		# The motorcycle starts in its dedicated yard bay, checked above.
		if vehicle == game.POLICE_MOTORCYCLE:
			continue
		var footprint: Rect2 = game.parked_footprints[vehicle]
		game.vehicle_index = vehicle
		game.front_reach = -footprint.position.y
		game.rear_reach = footprint.end.y
		game.player_half_size = game.parked_sizes[vehicle]
		var at: Vector3 = game._starting_position()
		# The default start faces east, flipping the longitudinal footprint on X.
		var bounds := AABB(
			Vector3(at.x - game.rear_reach, at.y, at.z + footprint.position.x),
			Vector3(footprint.size.y, 1, footprint.size.x))
		if driveway.intersects(bounds):
			fail("A crowded start puts vehicle %d across the police driveway" % vehicle)
			return
	game.vehicle_index = selected
	game.front_reach = original_front
	game.rear_reach = original_rear
	game.player_half_size = original_size
	game.traffic_data.clear()

	if game._on_foot_clear(foot_center) or game._on_foot_clear(vehicle_center):
		fail("Both closed gates must block walking")
		return
	game.walker.show()
	game.walker.global_position = foot_center + Vector3.BACK
	game._update_police_gates(.1)
	var foot_drive := pedestrian_gate.get_node("GateDrive") as AudioStreamPlayer3D
	assert(foot_drive.playing and foot_drive.pitch_scale > 1.0)
	game.paused = true
	assert(not foot_drive.playing)
	game.paused = false
	game._update_police_gates(.1)
	assert(foot_drive.playing and foot_drive.pitch_scale > 1.0)
	game._update_police_gates(2.0)
	assert(not foot_drive.playing)
	if not game._on_foot_clear(foot_center) or vehicle_gate.global_position != vehicle_center:
		fail("A pedestrian should open only the pedestrian gate")
		return
	var entrance := yard.to_global(Vector3(0, 0, 5.2))
	var sidewalk := yard.to_global(Vector3(0, 0, 9.0))
	for side in [-1,1]:
		if game._on_foot_clear(yard.to_global(Vector3(side*2.13,0,5.49))):
			fail("A police entrance planter does not block walking through it")
			return
	for step in range(13):
		for x in [-.85,0.0,.85]:
			if not game._on_foot_clear(yard.to_global(Vector3(x,0,5.20+step*.20))):
				fail("The paved approach to the police entrance is obstructed")
				return
	if not walk_through_gate(game, entrance) or not walk_through_gate(game, sidewalk):
		fail("The pedestrian gate must connect the sidewalk and the station entrance in both directions")
		return
	if not vehicle_gate.global_position.is_equal_approx(vehicle_center):
		fail("Walking to the entrance must leave the vehicle gate closed")
		return
	game.walker.hide()
	game.ambulance.global_position = vehicle_center + Vector3.BACK*3.0
	game.vehicle_index = 0
	game._update_police_gates(2.0)
	if vehicle_gate.global_position != vehicle_center or pedestrian_gate.global_position != foot_center:
		fail("An ambulance should leave both gates closed")
		return

	var beacon := (yard.get_node("Gate beacon lens") as MeshInstance3D).material_override as StandardMaterial3D
	game.vehicle_index = game.XC60_POLICE
	game._update_police_gates(.35)
	if beacon.emission_energy_multiplier <= 0.0:
		fail("The vehicle gate beacon must light as the gate starts moving")
		return
	game._update_police_gates(.1)
	if beacon.emission_energy_multiplier != 0.0:
		fail("The vehicle gate beacon must blink rather than glow continuously")
		return
	game._update_police_gates(2.0)
	var open_latch := (to_yard * latch.global_transform) * latch.get_aabb()
	if open_latch.end.x > yard.to_local(vehicle_center).x - 2.4:
		fail("The open gate latch protrudes into the traffic lane")
		return
	if beacon.emission_energy_multiplier != 0.0:
		fail("The beacon must turn off when the gate is fully open")
		return
	game.ambulance.global_position = vehicle_center + Vector3.BACK*11.0
	game._update_police_gates(.1)
	if beacon.emission_energy_multiplier <= 0.0:
		fail("The beacon must also flash while the gate is closing")
		return
	game._update_police_gates(2.0)
	if beacon.emission_energy_multiplier != 0.0:
		fail("The beacon must turn off when the gate is closed")
		return

	check_vehicle_gate.call_deferred(game, yard, vehicle_gate, vehicle_center, driveway, start_pose)

func check_vehicle_gate(game, yard: Node3D, vehicle_gate: Node3D, vehicle_center: Vector3,
		driveway: AABB, start_pose: Transform3D) -> void:
	var vehicle_passage := PhysicsRayQueryParameters3D.create(vehicle_center+Vector3.UP+Vector3.FORWARD, vehicle_center+Vector3.UP+Vector3.BACK)
	await physics_frame
	await physics_frame
	var space := yard.get_world_3d().direct_space_state
	var guard := yard.get_node_or_null("Gate motor guard post") as MeshInstance3D
	if guard == null:
		fail("The vehicle gate motor needs its protective post")
		return
	var guard_bounds := guard.global_transform * guard.get_aabb()
	if space.intersect_ray(vehicle_passage).is_empty():
		fail("The closed vehicle gate must have a physics barrier")
		return
	for approach in [Vector3.BACK, Vector3.FORWARD]:
		game.vehicle_index = game.XC60_POLICE
		game.ambulance.global_position = vehicle_center+approach*4.0
		game._update_police_gates(2.0)
		await physics_frame
		await physics_frame
		if not game._on_foot_clear(vehicle_center) or not space.intersect_ray(vehicle_passage).is_empty():
			fail("A police car must open a clear passage from either side")
			return
		var guard_foot := guard.global_position
		guard_foot.y = game._foot_height(guard_foot.x, guard_foot.z)
		if not game.building_bounds.has(guard_bounds) or game._on_foot_clear(guard_foot):
			fail("Opening the vehicle gate must preserve the fixed motor guard collision")
			return
		game.ambulance.global_position = vehicle_center
		game.vehicle_index = 0
		game._update_police_gates(2.0)
		if vehicle_gate.global_position == vehicle_center:
			fail("The vehicle gate must stay open while the passage is occupied")
			return
		game.ambulance.global_position = vehicle_center+approach*11.0
		game._update_police_gates(2.0)
		if vehicle_gate.global_position != vehicle_center or game._on_foot_clear(vehicle_center):
			fail("The gate must close again after the police car leaves")
			return
	# At 30 km/h the old fixed trigger opened too late to clear the front bumper.
	game.vehicle_index = game.XC60_POLICE
	game._load_vehicle_model()
	await process_frame
	for direction in [-1.0, 1.0]:
		game.ambulance.rotation.y = 0.0 if direction > 0 else PI
		game.speed = 30.0/3.6
		var distance := 14.0
		while distance > game.front_reach:
			game.ambulance.global_position = vehicle_center + Vector3.BACK*direction*distance
			game._update_police_gates(1.0/60.0)
			distance -= game.speed/60.0
		if vehicle_gate.position.x + 2.675 > 6.7:
			fail("The vehicle port must fully clear before the bumper arrives at 30 km/h")
			return
		game.ambulance.global_position = vehicle_center + Vector3.BACK*direction*20.0
		game._update_police_gates(2.0)

	game.ambulance.rotation.y = -PI*.5
	game.ambulance.global_position = vehicle_center + Vector3.BACK*12.0
	game._update_police_gates(2.0)
	if vehicle_gate.global_position != vehicle_center:
		fail("Traffic travelling parallel to the gate must not trigger early opening")
		return

	game.ambulance.rotation.y = -PI/8.0
	game.ambulance.global_position = vehicle_center + Vector3.BACK*10.0 + Vector3.RIGHT*2.0
	game._update_police_gates(2.0)
	if vehicle_gate.global_position != vehicle_center:
		fail("A police car aimed past the opening must not trigger early opening")
		return
	game.ambulance.global_position = vehicle_center + Vector3.BACK*10.0 + Vector3.LEFT*4.0
	game._update_police_gates(2.0)
	if vehicle_gate.global_position == vehicle_center:
		fail("A police car aimed diagonally into the opening should trigger early opening")
		return

	# A long vehicle can occupy an already-open port with its center outside the sensor.
	var saved_front_reach: float = game.front_reach
	var saved_rear_reach: float = game.rear_reach
	var saved_half_size: Vector2 = game.player_half_size
	var bus_footprint: Rect2 = game.parked_footprints[game.BUS]
	var fully_open := vehicle_gate.global_position
	game.vehicle_index = game.BUS
	game.ambulance.global_position = vehicle_center + Vector3.BACK * 4.0
	game.front_reach = -bus_footprint.position.y
	game.rear_reach = bus_footprint.end.y
	game.player_half_size = game.parked_sizes[game.BUS]
	game.speed = 0.0
	for heading in [0.0, PI]:
		game.ambulance.rotation.y = heading
		game._update_police_gates(2.0)
		if not vehicle_gate.global_position.is_equal_approx(fully_open):
			fail("The port must stay open while either end of the bus occupies it")
			return
	game.ambulance.global_position = vehicle_center + Vector3.BACK * (game.rear_reach + 1.0)
	game._update_police_gates(.1)
	var car_drive := vehicle_gate.get_node("GateDrive") as AudioStreamPlayer3D
	assert(car_drive.playing and car_drive.pitch_scale < 1.0)
	var closing_position := vehicle_gate.global_position
	if closing_position.is_equal_approx(fully_open) or closing_position.is_equal_approx(vehicle_center):
		fail("The port must start closing once the bus clears it")
		return
	game.ambulance.global_position = vehicle_center + Vector3.BACK * 4.0
	game._update_police_gates(.1)
	if not vehicle_gate.global_position.is_equal_approx(fully_open):
		fail("The port must reopen if the bus returns while it closes")
		return
	assert(not car_drive.playing)
	game.front_reach = saved_front_reach
	game.rear_reach = saved_rear_reach
	game.player_half_size = saved_half_size
	game.vehicle_index = game.XC60_POLICE

	# Leaving the car across the opening must keep the port from closing onto it.
	game.ambulance.rotation.y = PI
	game.ambulance.global_position = vehicle_center
	game.speed = 0.0
	game._update_police_gates(2.0)
	var open_gate_position := vehicle_gate.global_position
	for tick in 180:
		game._update_police_gates(1.0 / 60.0)
		if not vehicle_gate.global_position.is_equal_approx(open_gate_position):
			fail("The port must stay fully open when a patrol car stops in it")
			return
	game.ambulance.rotation.y = PI - PI / 8.0
	game.ambulance.global_position = vehicle_center + Vector3.BACK * 1.65
	game._update_police_gates(2.0)
	if not vehicle_gate.global_position.is_equal_approx(open_gate_position):
		fail("The port must stay fully open when the patrol car stops at an angle")
		return
	game._change_seat()
	if not game.walker.visible:
		fail("The player must be able to step out of the patrol car in the open port")
		return
	game.walker.global_position = vehicle_center + Vector3.BACK*11.0
	game._update_police_gates(2.0)
	if not vehicle_gate.global_position.is_equal_approx(open_gate_position):
		fail("The port must stay fully open with the patrol car parked diagonally in the opening")
		return
	game.walker.hide()
	game.ambulance.show()
	game.parked_cars[game.XC60_POLICE].hide()
	game.ambulance.global_position = vehicle_center + Vector3.BACK*11.0
	game._update_police_gates(2.0)
	if vehicle_gate.global_position != vehicle_center:
		fail("The port must close once the parked patrol car leaves")
		return

	# Check the full patrol-car footprint on the straight reversing route.
	# Roaming pedestrians yield a temporary obstruction, so check the built route alone.
	for neighbour in game.walker_data:
		neighbour.actor.hide()
	game.ambulance.rotation.y = PI
	game.player_half_size = Vector2(1.25,2.50)
	game.front_reach = 2.50
	game.rear_reach = 2.50
	game.vehicle_index = game.XC60_POLICE
	# Keep the ambulance at the crowded-start position during the actual patrol drive.
	var parked_ambulance: Node3D = game.parked_cars[0]
	if driveway.intersects(game._parked_bounds(0)):
		fail("The ambulance garage space must stay clear of the police approach")
		return
	parked_ambulance.global_transform = start_pose
	parked_ambulance.show()
	var parked_bounds: Array[AABB] = []
	for index in game.parked_cars.size():
		if game.parked_cars[index].visible:
			parked_bounds.append(game._parked_bounds(index))
	for direction in [-1,1]:
		for step in range(55):
			var z := 15.0-step*.5 if direction < 0 else -12.0+step*.5
			game.ambulance.global_position = yard.to_global(Vector3(9.6,0,z))
			game._update_police_gates(2.0)
			for obstacle: AABB in game._road_obstacles(parked_bounds):
				if game._vehicle_overlap_depth(obstacle, game._player_extent(), game.ambulance.basis) > .001:
					fail("The patrol car does not clear the driveway near %s: %s" % [z, obstacle])
					return
			for trunk: Vector3 in game.trunks:
				if game._trunk_gap(game.ambulance.to_local(Vector3(trunk.x,0,trunk.z))) <= trunk.y:
					fail("A tree trunk blocks the police driveway near " + str(z))
					return
	var street_start := yard.to_global(Vector3(9.6,0,15))
	var parking_center := yard.to_global(Vector3(9.6,0,-12))
	game.ambulance.position = street_start
	game._load_vehicle_model()
	await process_frame
	game.speed = 0.0
	game.gentle_driving = true
	game.free_drive = true
	Input.action_press("ui_down")
	for frame in 1300:
		drive_frame(game)
		if game.ambulance.position.z <= parking_center.z+.3:
			break
	Input.action_release("ui_down")
	for frame in 60:
		drive_frame(game)
	if absf(game.speed) > .01 or absf(game.ambulance.position.z-parking_center.z) > .45:
		fail("The patrol car must reverse through the port and stop in the parking bay: " + str(game.ambulance.position))
		return
	Input.action_press("ui_up", .3)
	for frame in 1300:
		drive_frame(game)
		if game.ambulance.position.z >= street_start.z:
			break
	Input.action_release("ui_up")
	if game.ambulance.position.z < street_start.z:
		fail("The patrol car must pull out of the bay and reach the street: " + str(game.ambulance.position))
		return
	var minibus := yard.get_node("PoliceMinibus") as Node3D
	var minibus_bounds: AABB = game._model_bounds(minibus, minibus)
	game.ambulance.global_position = vehicle_center
	game.speed = 0.0
	game._update_police_gates(2.0)
	var open_route: Array[AABB] = game._road_obstacles(parked_bounds)
	for step in 55:
		var pose := Transform3D(minibus.global_basis, yard.to_global(Vector3(9.6,0,-12.0+step*.5)))
		for obstacle in open_route:
			if (pose * minibus_bounds).intersects(obstacle):
				fail("The parked minibus model cannot clear the open vehicle route: %s" % obstacle)
				return
	print("The minibus model clears the open gate and the entire straight approach.")
	var turning_obstacles := open_route.duplicate()
	for mast: MeshInstance3D in yard.find_children("Yard lamp mast*", "MeshInstance3D", false, false):
		var mast_bounds := mast.global_transform * mast.get_aabb()
		turning_obstacles.append(mast_bounds)
	for step in range(33):
		var angle := step * PI / 64.0
		var local_position := Vector3(5.4 + 4.0 * cos(angle), -.06, -12.9 - 4.0 * sin(angle))
		var pose := yard.global_transform * Transform3D(Basis(Vector3.UP, angle), local_position)
		var swept_bounds := pose * minibus_bounds
		for obstacle: AABB in turning_obstacles:
			if swept_bounds.intersects(obstacle):
				fail("The minibus cannot turn behind the display bays: %s" % obstacle)
				return
	print("The minibus clears the rear turning area on a four-metre-radius approach.")
	# Start outside the approach and let the gate react to the changing heading.
	game.ambulance.global_position = street_start + Vector3.RIGHT * 18.0
	game._update_police_gates(2.0)
	if not vehicle_gate.global_position.is_equal_approx(vehicle_center):
		fail("The vehicle gate must start closed for the turning approach")
		return
	var turn_radius := 5.0
	var turn_center := Vector3(street_start.x - turn_radius, 0, 2.35 - turn_radius)
	game.speed = 3.0
	var turn_step: float = turn_radius * PI / (64.0 * game.speed)
	for step in 33:
		var angle := step * PI / 64.0
		var forward := Vector3(cos(angle), 0, -sin(angle))
		game.ambulance.rotation.y = atan2(-forward.x, -forward.z)
		game.ambulance.global_position = turn_center + Vector3(sin(angle), 0, cos(angle)) * turn_radius
		if not check_gate_approach(game, parked_bounds, turn_step):
			return
	var approach_start: Vector3 = game.ambulance.global_position
	for step in range(1, 41):
		game.ambulance.global_position = approach_start + Vector3.FORWARD * (.2 * step)
		if not check_gate_approach(game, parked_bounds, .2 / game.speed):
			return
	print("The gate opened in time for the patrol car's turning approach from the boulevard.")

	print("The patrol car reversed from the street into the bay, parked, and pulled out through the gate.")
	if not check_motorcycle(game, yard, vehicle_gate, vehicle_center):
		return
	print("Police station gates passed walking clearance, access from both sides, physics and reclosure.")
	game._finish_quit(false)

func check_motorcycle(game, yard: Node3D, gate: Node3D, gate_center: Vector3) -> bool:
	game.vehicle_index = 0
	game._start_game()
	game.traffic_data.clear()
	game._change_seat()
	var index: int = game.POLICE_MOTORCYCLE
	var bike: Node3D = game.parked_cars[index]
	var near := bike.to_global(game._road_entry_offset(index, Vector3.LEFT) + Vector3.LEFT * .45)
	near.y = game._foot_height(near.x, near.z)
	game.walker.position = near
	game._change_seat()
	if game.vehicle_index != index or game.walker.visible or bike.visible:
		fail("The rider could not mount the police motorcycle from its bay")
		return false
	if game.player_wheels.size() != 2 or not game.moped_pose.visible:
		fail("The police motorcycle needs two rolling wheels and a rider pose")
		return false
	var panels := (game.ambulance as Node3D).find_children("Pannier reflective panel*", "MeshInstance3D", true, false)
	assert(panels.size() == 4)
	var rear_stripes := 0
	for panel: MeshInstance3D in panels:
		assert(panel.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF)
		var bounds := panel.transform * panel.get_aabb()
		assert(bounds.end.y < .907) # Lower edge of the latch bases.
		if bounds.position.z < -.868:
			assert(panel.get_active_material(0).resource_name == "Patrol blue")
			assert(panel.mesh.surface_get_array_index_len(0) == 24)
			rear_stripes += 1
	assert(rear_stripes == 2)
	game.lights_on = false
	game._toggle_lights()
	game._update_emergency_lights()
	if not game.lights_on or game.blue_light_meshes.is_empty() or game.red_light_meshes.is_empty():
		fail("The police motorcycle warning lights are not connected")
		return false
	game.sound_on = false
	game._toggle_sound()
	var police_siren: AudioStream = game.vehicle_audio.loop("res://audio/siren_police.wav")
	if not game.siren_player.playing or game.siren_player.stream != police_siren:
		fail("The police motorcycle must use the police siren")
		return false
	game._toggle_sound()
	var gate_local := yard.to_local(gate_center)
	var exit_points := [
		yard.to_global(Vector3(gate_local.x, 0, -6.25)),
		yard.to_global(Vector3(gate_local.x, 0, gate_local.z + 2.5)),
	]
	var waypoint := 0
	Input.action_press("ui_up", .25)
	for frame in 900:
		var offset: Vector3 = exit_points[waypoint] - game.ambulance.position
		offset.y = 0
		if offset.length() < .75:
			waypoint += 1
			if waypoint == exit_points.size():
				break
			offset = exit_points[waypoint] - game.ambulance.position
			offset.y = 0
		var forward: Vector3 = -game.ambulance.global_basis.z
		game.mouse_steering = clampf(-forward.signed_angle_to(offset, Vector3.UP) * 2.5, -1.0, 1.0)
		drive_frame(game)
	Input.action_release("ui_up")
	game.mouse_steering = 0.0
	if waypoint != exit_points.size() or gate.global_position.is_equal_approx(gate_center):
		fail("The motorcycle must ride from its bay through the vehicle gate: %s, waypoint %d" % [yard.to_local(game.ambulance.position), waypoint])
		return false
	game.speed = 0.0
	game.vehicle_audio.update(game, 1.0 / 60.0)
	var motor := game.ambulance.get_meta("motor_player") as AudioStreamPlayer3D
	var motorcycle_stream := motor.stream
	if not motor.playing or motorcycle_stream != game.vehicle_audio.loop("res://audio/police_motorcycle_engine.wav"):
		fail("The motorcycle must have its own engine audible before dismounting")
		return false
	game._change_seat()
	if motor.playing:
		fail("The player motor must stop immediately on dismounting")
		return false
	if not game.walker.visible or not bike.visible:
		fail("The rider could not dismount the police motorcycle")
		return false
	print("Police motorcycle passed mounting, riding, warning lights, gate access and dismounting.")
	game._change_seat()
	game.vehicle_audio.update(game, 1.0 / 60.0)
	if game.walker.visible or not motor.playing or motor.stream != motorcycle_stream:
		fail("The same engine must idle on the first audio update after immediate remounting")
		return false
	game.phone.open_button.pressed.emit()
	if not game.phone.take_job.visible:
		fail("The motorcycle rider should be offered a patrol job")
		return false
	game.phone.take_job.pressed.emit()
	var starting_coins: int = game.wallet
	for stop: int in [0, 2, 1]:
		var expected: Vector3 = game.TARGETS[stop]
		var destination: Vector3 = game._mission_destination()
		if game.phone.current_job != game.MOTORCYCLE_PATROL_TASKS[stop] \
				or game.phone.vehicle_action != game.phone.Action.INSPECT \
				or not Vector2(destination.x, destination.z).is_equal_approx(Vector2(expected.x, expected.z)):
			fail("The patrol dispatch, action and destination must agree at stop %d" % stop)
			return false
		game.ambulance.position = destination
		game._help_at_target()
	if game.mode != "complete" or game.wallet != starting_coins + 30:
		fail("Completing all three motorcycle inspections must finish the patrol and pay once per stop")
		return false
	print("The motorcycle patrol dispatched all three inspections and paid out 30 coins.")
	return true

func check_fence_perimeter(yard: Node3D) -> bool:
	var panels := yard.find_children("Vertical steel bars", "MultiMeshInstance3D", true, false)
	var barriers: Array[AABB] = []
	for bars: Node3D in panels:
		var colliders := bars.get_parent().find_children("*", "CollisionShape3D", true, false)
		if colliders.size() != 1:
			fail("A fixed fence panel needs one collider")
			return false
		var collider := colliders[0] as CollisionShape3D
		var shape := collider.shape as BoxShape3D
		var to_yard := yard.global_transform.affine_inverse() * collider.global_transform
		barriers.append(to_yard * AABB(-shape.size * .5, shape.size))
	var spans := [
		[Vector2(-8.05,-19.3), Vector2(12.25,-19.3)],
		[Vector2(-8.05,-19.3), Vector2(-8.05,8)],
		[Vector2(12.25,-19.3), Vector2(12.25,8)],
		[Vector2(-8.05,8), Vector2(-1.25,8)],
		[Vector2(1.25,8), Vector2(6.7,8)],
		[Vector2(12.05,8), Vector2(12.25,8)],
	]
	for span: Array in spans:
		var steps := ceili(span[0].distance_to(span[1]) / .05)
		for step in steps:
			var sample: Vector2 = span[0].lerp(span[1], (step + .5) / steps)
			for height in [.01,2.7]:
				var point := Vector3(sample.x,height,sample.y)
				if not barriers.any(func(bounds: AABB) -> bool: return bounds.has_point(point)):
					fail("The police yard has a gap in its fixed perimeter at %s" % point)
					return false
	return true


func check_plate_lights(game, vehicle: Node3D, plate_name: String, expected_lamps: int) -> bool:
	var plate := vehicle.find_child(plate_name, true, false) as MeshInstance3D
	var lamps := vehicle.find_children("Rear plate spotlight*", "SpotLight3D", true, false)
	if not plate or lamps.size() != expected_lamps:
		fail("Missing rear plate or spotlights on " + str(vehicle.name))
		return false
	for lamp: SpotLight3D in lamps:
		var toward_plate := plate.to_global(plate.get_aabb().get_center()) - lamp.global_position
		if toward_plate.length() >= lamp.spot_range or (-lamp.global_basis.z).angle_to(toward_plate) >= deg_to_rad(lamp.spot_angle):
			fail("The plate must be within the spotlight's beam on " + str(vehicle.name))
			return false
	var previous_time_mode: int = game.time_mode
	game.time_mode = 0
	game._update_daylight(0)
	var off_by_day := lamps.all(func(lamp: SpotLight3D): return is_zero_approx(lamp.light_energy))
	game.time_mode = 1
	game._update_daylight(0)
	var on_at_night := lamps.all(func(lamp: SpotLight3D): return lamp.light_energy > 0.0)
	game.time_mode = previous_time_mode
	game._update_daylight(0)
	if not off_by_day or not on_at_night:
		fail("The rear plate lights must follow the day-night cycle on " + str(vehicle.name))
		return false
	return true

func walk_through_gate(game, destination: Vector3) -> bool:
	const STEP := 1.0 / 60.0
	var start: Vector3 = game.walker.position
	game.walker.look_at(Vector3(destination.x, start.y, destination.z))
	game.walking_velocity = Vector3.ZERO
	var reached := false
	Input.action_press("ui_up")
	for frame in 240:
		game._update_police_gates(STEP)
		game._walk(STEP)
		if absf(game.walker.position.z - destination.z) < .08:
			reached = true
			break
	Input.action_release("ui_up")
	return reached

func check_gate_approach(game, parked_bounds: Array[AABB], delta: float) -> bool:
	game._update_police_gates(delta)
	for obstacle: AABB in game._road_obstacles(parked_bounds):
		if game._vehicle_overlap_depth(obstacle, game._player_extent(), game.ambulance.basis) > .001:
			fail("The patrol car cannot turn in and pass the vehicle gate: %s" % obstacle)
			return false
	return true

func drive_frame(game: Node3D) -> void:
	const STEP := 1.0/60.0
	game._update_police_gates(STEP)
	game._drive(STEP)

func fail(message: String) -> void:
	printerr(message)
	quit(1)

# Verify that matching bounds really do identify the same bevel geometry.
func pane_profile(mesh: Mesh) -> Array[Vector3]:
	var points: Array[Vector3] = []
	for vertex: Vector3 in mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
		points.append(vertex.snapped(Vector3.ONE * .00001))
	points.sort()
	return points

func verify_cycle_racks(station: Node3D) -> void:
	var batches := station.find_children("Hoop anchors", "MultiMeshInstance3D", true, false)
	assert(batches.size() == 4)
	var shared := (batches[0] as MultiMeshInstance3D).multimesh
	assert(shared.instance_count == 8)
	var head := shared.mesh as CylinderMesh
	assert(is_equal_approx(head.height, .015) and is_equal_approx(head.top_radius, .009))
	var hoop: Mesh
	var positions := [-302, -94, 114, 322]
	for bolts: MultiMeshInstance3D in batches:
		var rack := bolts.get_parent() as Node3D
		positions.erase(roundi(rack.position.z * 100))
		assert(bolts.multimesh == shared and bolts.material_override != null)
		assert(rack.get_child_count() == 6)
		var tube := rack.get_child(0) as MeshInstance3D
		if hoop == null:
			hoop = tube.mesh
		assert(tube.mesh == hoop)
	assert(positions.is_empty())
