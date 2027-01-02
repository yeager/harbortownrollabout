extends SceneTree

func check_counterweight(machine: Node3D) -> void:
	var weight := machine.get_node("Rounded counterweight") as MeshInstance3D
	var paint := weight.material_override as StandardMaterial3D
	assert(paint.normal_enabled and paint.normal_texture and paint.roughness_texture)
	var data := weight.mesh.surface_get_arrays(0)
	var uv: PackedVector2Array = data[Mesh.ARRAY_TEX_UV]
	assert(uv.size() == 120 and data[Mesh.ARRAY_TANGENT].size() == uv.size() * 4)
	for i in range(0, uv.size(), 3):
		assert(absf((uv[i+1] - uv[i]).cross(uv[i+2] - uv[i])) > .00001)
	var grille := machine.get_node("Counterweight grille")
	var parts: Dictionary = grille.get_meta("semantic_parts")
	assert(parts["Cooling vane"] == 5 and parts["Vane rail"] == 2)
	assert(grille.get_child_count() == 1)
	var fins := grille.get_child(0) as MeshInstance3D
	assert(fins.mesh.surface_get_material(0).metallic > .5)
	var inset := machine.get_node("Rear grille inset") as MeshInstance3D
	var frame := inset.transform * inset.get_aabb()
	assert(frame.intersects(fins.get_aabb()))
	assert(fins.get_aabb().end.z <= 1.417)


func _initialize() -> void:
	verify.call_deferred()

func guard_blocks(geometry: PackedVector3Array, z: float) -> bool:
	var start := Vector3(.075, 2.0, z)
	var end := Vector3(.075, 2.4, z)
	for i in range(0, geometry.size(), 3):
		if Geometry3D.segment_intersects_triangle(start, end, geometry[i], geometry[i+1], geometry[i+2]) != null:
			return true
	return false

func check_forklift_guard(machine: Node3D) -> void:
	var guard := machine.get_node("Fixed overhead guard") as MeshInstance3D
	assert(guard.get_meta("fixed_source_meshes") == 45 and guard.mesh.get_surface_count() == 5)
	var faces := guard.mesh.get_faces()
	for i in 7:
		var slat := machine.get_node("Overhead guard slat %d" % i) as MeshInstance3D
		assert(slat.layers == 0 and guard_blocks(faces, slat.position.z))
		if i > 0:
			assert(not guard_blocks(faces, slat.position.z - .0885), "The guard must retain its six open slots")

func check_operator_station(machine: Node3D) -> void:
	var batch := machine.get_node("Fixed operator station") as MeshInstance3D
	assert(batch.get_meta("fixed_source_meshes") == 25 and batch.mesh.get_surface_count() == 3)
	var faces := batch.mesh.get_faces()
	var deck := machine.get_node("Operator floor") as MeshInstance3D
	var floor_y := (deck.transform * deck.get_aabb()).end.y
	for pair in [["Console plinth", "Control console"], ["Lift valve pedestal", "Forklift lift control housing"]]:
		var base := machine.get_node(pair[0]) as MeshInstance3D
		var housing := machine.get_node(pair[1]) as MeshInstance3D
		var bounds := base.transform * base.get_aabb()
		assert(absf(bounds.position.y - floor_y) < .001)
		assert(bounds.intersects(housing.transform * housing.get_aabb()))
		# Verify that both contact planes survived the merge into the visible mesh.
		for source in [base, housing]:
			for point in source.mesh.get_faces():
				var target: Vector3 = source.transform * point
				var matched := false
				for vertex in faces:
					if vertex.distance_squared_to(target) < 1e-12:
						matched = true
						break
				assert(matched, "Merged station moved a support or console by more than one micrometre")
		assert(base.layers == 0 and housing.layers == 0)
	for path in ["Forklift steering wheel", "Forklift lift control/Lift control grip"]:
		var moving := machine.get_node(path) as MeshInstance3D
		assert(moving.layers == 1 and not batch.is_ancestor_of(moving))

func verify() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game._start_game()
	game.set_process(false)
	var warehouse = game.get_node("Warehouse")
	warehouse.set_process(false)
	var night_lights: Array[MeshInstance3D] = []
	for truck_name in ["LoadingTruck", "StandbyTruck"]:
		var vehicle: Node3D = warehouse.get_node(truck_name)
		var expected_counts := {
			warehouse.rear_marker_material: 6,
			warehouse.side_marker_material: 4,
			warehouse.rear_plate_material: 3,
		}
		var counts := {}
		for mesh: MeshInstance3D in vehicle.find_children("*", "MeshInstance3D", true, false):
			var finish := mesh.get_active_material(0)
			if expected_counts.has(finish):
				counts[finish] = counts.get(finish, 0) + 1
				night_lights.append(mesh)
		assert(counts == expected_counts, "Unexpected active light materials on " + truck_name)
	var stations: Array[Node] = warehouse.find_children("Fixed operator station", "MeshInstance3D", true, false)
	assert(stations.size() == 2)
	for station in stations:
		check_operator_station(station.get_parent())
		check_forklift_guard(station.get_parent())
		check_counterweight(station.get_parent())
	var roof_vehicle: Node3D = warehouse.loader
	var driver := roof_vehicle.get_node("ForkliftCrew/Driver") as Node3D
	var machine_space := roof_vehicle.global_transform.affine_inverse()
	var cushion := roof_vehicle.get_node("Operator cushion") as MeshInstance3D
	var seat := cushion.transform * cushion.get_aabb()
	var hips := driver.get_node("TrouserSeat") as MeshInstance3D
	var hip_bounds := (machine_space * hips.global_transform) * hips.get_aabb()
	assert(absf(seat.end.y - hip_bounds.position.y) < .035,
		"The forklift operator's hips must rest against the cushion")
	var floor_mesh := roof_vehicle.get_node("Operator floor") as MeshInstance3D
	var floor := floor_mesh.transform * floor_mesh.get_aabb()
	for boot_name in ["Left boot", "Right boot"]:
		var boot := driver.get_node("Forklift legs/" + boot_name) as MeshInstance3D
		var sole := (machine_space * boot.global_transform) * boot.get_aabb()
		assert(absf(sole.position.y - floor.end.y) < .025,
			"The forklift operator's boot must rest near the floor")
	var hair := driver.get_node("Hair") as MeshInstance3D
	var head_bounds := (roof_vehicle.global_transform.affine_inverse() * hair.global_transform) * hair.get_aabb()
	for part_name in ["Overhead guard end beam", "Overhead guard side rail"]:
		var part := roof_vehicle.get_node(part_name) as MeshInstance3D
		var underside := (part.transform * part.get_aabb()).position.y
		assert(underside - head_bounds.end.y > .025,
			"The forklift operator needs clearance below %s" % part_name)
	var prior_edge := -INF
	for index in 7:
		var slat := roof_vehicle.get_node("Overhead guard slat %d" % index) as MeshInstance3D
		var bounds := slat.transform * slat.get_aabb()
		assert(bounds.position.y - head_bounds.end.y > .025)
		if index > 0:
			assert(absf(bounds.position.z - prior_edge - .129) < .001,
				"The forklift guard needs a consistent open gap between slats")
		prior_edge = bounds.end.z
	assert(roof_vehicle.find_children("Overhead guard joint plate*", "MeshInstance3D", false, false).size() == 4)
	var forklift_tail_lights: Array[Node] = warehouse.loader.find_children("Red rear lens", "MeshInstance3D", true, false)
	assert(forklift_tail_lights.size() == 2)
	night_lights.append_array(forklift_tail_lights)
	var original_time_mode: int = game.time_mode
	for number in [1,2]:
		var sign := warehouse.get_node("Dock number %d" % number) as Label3D
		var backing := warehouse.get_node("Dock number backplate %d" % number) as MeshInstance3D
		assert(sign.text == str(number) and sign.is_visible_in_tree())
		assert(is_equal_approx(sign.position.x, -5.4 if number == 1 else 5.4))
		assert(is_equal_approx(sign.position.y, backing.position.y))
		var backing_face: float = backing.position.z + backing.get_aabb().position.z
		assert(sign.position.z < backing_face)
		assert(sign.global_basis.z.dot(warehouse.global_basis.z) < -.99,
			"The dock number must face the yard and its incoming traffic")
	var dock_lamps: Array[Node] = warehouse.find_children("Loading dock downlight*", "SpotLight3D", false, false)
	assert(dock_lamps.size() == 2)
	var cargo_lamps: Array[SpotLight3D] = warehouse.cargo_lamps
	assert(cargo_lamps.size() == 2)
	# Exercise pending sky updates at teardown without submitting intermediate frames.
	var draw_light_changes := DisplayServer.get_name() != "headless" and "--rapid-light-changes" not in OS.get_cmdline_user_args()
	for light_mode in [0, 1, 0]:
		game.time_mode = light_mode
		game._update_daylight(0.0)
		if draw_light_changes:
			RenderingServer.force_draw()
		assert(dock_lamps.all(func(lamp: SpotLight3D) -> bool: return lamp.visible == (light_mode == 1)))
		for mesh in night_lights:
			var finish := mesh.get_active_material(0) as StandardMaterial3D
			assert(finish.emission_enabled)
			assert((finish.emission_energy_multiplier > 0.0) == (light_mode == 1))
		assert(not warehouse.fork_reverse_finish.emission_enabled)
		warehouse._pose_loading(0.0)
		assert(cargo_lamps.all(func(lamp: SpotLight3D) -> bool: return not lamp.visible))
		warehouse._pose_loading(4.0)
		assert(cargo_lamps.all(func(lamp: SpotLight3D) -> bool: return lamp.visible == (light_mode == 1)))
	game.time_mode = original_time_mode
	game._update_daylight(0.0)
	if draw_light_changes:
		RenderingServer.force_draw()
	assert(game._on_foot_clear(warehouse.to_global(Vector3(0,0,-8))))
	assert(game._on_foot_clear(warehouse.to_global(Vector3(-3.3,0,-10.2))))
	assert(not game._on_foot_clear(warehouse.to_global(Vector3(0,0,-10))))
	for bay in [-5.4,5.4]:
		for offset in [-2.63,2.63]:
			var bollard: Vector3 = warehouse.to_global(Vector3(bay+offset,0,-10.60))
			assert(not game._on_foot_clear(bollard), "A dock bollard must block walking through it")
		for offset in [-1.0,0.0,1.0]:
			assert(game._on_foot_clear(warehouse.to_global(Vector3(bay+offset,0,-10.2))),
				"The loading door must stay clear between its bollards")
	var dock_hardware_counts := {
		"Dock buffer steel mount": 4,
		"Dock buffer rubber block": 4,
		"Shutter guide anchor plate": 12,
	}
	for part_name: String in dock_hardware_counts:
		var parts: Array[Node] = warehouse.find_children(part_name+"*", "MeshInstance3D", false, false)
		assert(parts.size() == dock_hardware_counts[part_name])
		for part: MeshInstance3D in parts:
			var bounds := part.transform * part.get_aabb()
			for bay: float in [-5.4,5.4]:
				assert(bounds.end.x < bay - 2.54 or bounds.position.x > bay + 2.54,
					"Dock hardware must not reduce the 5.08 m clear width of either loading door")
	var delivery_lines: Array[Node] = warehouse.find_children("Delivery bay line*", "MeshInstance3D", false, false)
	assert(delivery_lines.size() == 2)
	var left_line := warehouse.get_node("Delivery bay line -1") as MeshInstance3D
	var right_line := warehouse.get_node("Delivery bay line 1") as MeshInstance3D
	var left_bounds := left_line.transform * left_line.get_aabb()
	var right_bounds := right_line.transform * right_line.get_aabb()
	var receiving_area := Rect2(left_bounds.end.x, maxf(left_bounds.position.z,right_bounds.position.z),
		right_bounds.position.x - left_bounds.end.x,
		minf(left_bounds.end.z,right_bounds.end.z) - maxf(left_bounds.position.z,right_bounds.position.z))
	for pattern in ["Pallet bay transverse marking*", "Pallet bay longitudinal marking*"]:
		var marks: Array[Node] = warehouse.find_children(pattern, "MeshInstance3D", false, false)
		assert(marks.size() == warehouse.PALLET_COUNT * 4)
		for mark: MeshInstance3D in marks:
			var bounds := mark.transform * mark.get_aabb()
			var plan := Rect2(bounds.position.x,bounds.position.z,bounds.size.x,bounds.size.z)
			assert(receiving_area.encloses(plan), "A pallet corner marking crosses the receiving area lines")
	var pallet_areas: Array[Rect2] = []
	for pallet: Node3D in warehouse.delivered_pallets:
		var footprint: AABB = pallet.transform * warehouse.RECEIVED_PALLET_BOUNDS
		var area := Rect2(footprint.position.x,footprint.position.z,footprint.size.x,footprint.size.z)
		assert(receiving_area.encloses(area), "The delivered pallet must fit inside the receiving area")
		for prior: Rect2 in pallet_areas:
			assert(not prior.intersects(area), "The receiving slots must leave space between pallets")
		pallet_areas.append(area)
	for dock in ["1", "2"]:
		var vehicle_name := "LoadingTruck" if dock == "1" else "StandbyTruck"
		var dock_truck := warehouse.get_node(vehicle_name) as Node3D
		var truck_top: float = dock_truck.position.y + game._model_bounds(dock_truck,dock_truck).end.y
		var guides: Array[Node] = warehouse.find_children("Dock approach guide "+dock+" *", "MeshInstance3D", false, false)
		assert(guides.size() == 2)
		for guide: MeshInstance3D in guides:
			var lane_side := absf(guide.position.x - dock_truck.position.x) - guide.get_aabb().size.x * .5
			assert(lane_side > warehouse.TRUCK_FOOTPRINT.size.x * .5)
			var paint := guide.global_transform * guide.get_aabb()
			for fraction in [.05,.5,.95]:
				var z := lerpf(paint.position.z,paint.end.z,fraction)
				var surface: float = game._surface_height(paint.get_center().x,z)
				assert(paint.end.y > surface and paint.end.y - surface < .02,
					"The dock guide must sit visibly on the apron")
			for delivery_line: MeshInstance3D in delivery_lines:
				var gap := absf(guide.position.x - delivery_line.position.x)
				assert(gap > (guide.get_aabb().size.x + delivery_line.get_aabb().size.x) * .5,
					"Truck approach paint must not cross the pallet delivery bay lines")
		for prefix in ["Raised shutter bottom rail ", "Shutter hood folded lower lip "]:
			var overhead := warehouse.get_node(prefix+dock) as MeshInstance3D
			var underside := (overhead.transform * overhead.get_aabb()).position.y
			assert(underside - truck_top >= .14,
				"Each loading door must leave 14 cm of clearance over its truck model")
	warehouse._pose_loading(0.0)
	var work_lights := warehouse.find_children("Forklift forward work light*", "SpotLight3D", true, false) as Array[Node]
	assert(work_lights.size() == 2)
	var loader: Node3D = warehouse.loader
	for light: SpotLight3D in work_lights:
		assert(light.get_parent() == loader and light.light_energy > 0.0)
		var beam := -light.basis.z.normalized()
		assert(beam.y < 0.0 and beam.z < 0.0)
		var floor_distance := -light.position.y / beam.y
		assert(floor_distance < light.spot_range)
		var floor_hit := light.position + beam * floor_distance
		assert(floor_hit.z < warehouse.FORK_TIP_Z and absf(floor_hit.x) < .8)
	var staged: Vector3 = warehouse.cargo.global_position
	warehouse._pose_loading(9.0)
	assert(is_equal_approx(warehouse.forklift_chains.position.y,
		fposmod(warehouse.carriage.position.y, warehouse.FORKLIFT_CHAIN_LINK_PITCH * 2.0)))
	assert(warehouse.forklift_wheels.size() == 4)
	for wheel: Node3D in warehouse.forklift_wheels:
		assert(is_equal_approx(wheel.rotation.x * warehouse.FORKLIFT_WHEEL_RADIUS,
			warehouse.loader.position.z - warehouse.FORKLIFT_HOME_Z))
	assert(warehouse.cargo.global_position.y > staged.y + 1.3)
	warehouse._pose_loading(14.0)
	var truck: Node3D = warehouse.truck
	var cargo: Node3D = warehouse.cargo
	var cargo_at_truck := truck.to_local(cargo.global_position)
	assert(cargo_at_truck.z + .42 < 4.13)
	var mast := warehouse.loader.find_child("Mast channel", true, false) as MeshInstance3D
	var mast_bounds: AABB = truck.global_transform.affine_inverse() * mast.global_transform * mast.get_aabb()
	assert(mast_bounds.position.z > 4.15)
	assert(cargo_at_truck.z - .42 > -1.61)
	assert(cargo_at_truck.y >= warehouse.FLOOR)
	var tine: MeshInstance3D = warehouse.carriage.get_node("Fork tine")
	for frame in range(90,211):
		warehouse._pose_loading(frame / 10.0)
		var tine_bounds: AABB = truck.global_transform.affine_inverse() * tine.global_transform * tine.get_aabb()
		if tine_bounds.position.z < warehouse.CARGO_FLOOR_REAR - .0001:
			assert(tine_bounds.position.y >= warehouse.FLOOR - .0001)
	warehouse._pose_loading(19.0)
	for wheel: Node3D in warehouse.forklift_wheels:
		assert(wheel.rotation.x > (warehouse.INSERT_Z - warehouse.FORKLIFT_HOME_Z) / warehouse.FORKLIFT_WHEEL_RADIUS)
	var delivered: Node3D = warehouse.loaded_cargo
	assert(not cargo.visible and delivered.visible)
	assert(delivered.get_parent() == truck)
	assert(is_equal_approx(delivered.position.y, warehouse.FLOOR))
	assert(warehouse.loader.position.z > warehouse.INSERT_Z + .2)
	game.walker.show()
	game.walker.global_position = warehouse.to_global(Vector3(0,0,-6))
	for round_index in [1, 2]:
		warehouse.cycle_time = 22.9
		warehouse._pose_loading(22.9)
		warehouse._process(.2)
		assert(warehouse.load_round == round_index)
		assert(warehouse.cycle_time == 2.0)
		assert(is_equal_approx(truck.position.z, warehouse.TRUCK_Z))
		assert(cargo.visible)
		for i in warehouse.PALLET_COUNT:
			assert(warehouse.shipment[i].visible == (i < round_index))
	warehouse._pose_loading(24.0)
	assert(is_zero_approx(warehouse.doors[0].rotation.y))
	assert(warehouse.truck_wheels.size() == 6)
	for t in [24.0, 25.0, 27.0, 31.0]:
		warehouse._pose_loading(t)
		for pallet: Node3D in warehouse.shipment:
			assert(pallet.visible and pallet.get_parent() == truck)
		for wheel: Node3D in warehouse.truck_wheels:
			var axle_direction: float = (truck.global_basis.inverse() * wheel.global_basis.x.normalized()).x
			assert(is_equal_approx(wheel.rotation.x * axle_direction * wheel.position.y,
				truck.position.z - warehouse.TRUCK_Z))
	assert(is_equal_approx(truck.position.z, warehouse.TRUCK_Z - warehouse.DELIVERY_TRAVEL))
	for pallet: Node3D in warehouse.delivered_pallets:
		assert(game._on_foot_clear(pallet.global_position))
	assert(not warehouse.tail_lift.visible)
	warehouse._pose_loading(32.5)
	assert(warehouse.tail_lift.visible and warehouse.tail_lift.position.z < 4.92)
	warehouse._pose_loading(33.0)
	assert(is_equal_approx(warehouse.tail_lift.position.z, 4.92))
	warehouse._pose_loading(35.65)
	assert(warehouse.tail_lift.visible and warehouse.tail_lift.position.y < .2)
	assert(is_equal_approx(warehouse.shipment[2].position.y, .11))
	warehouse._pose_loading(35.85)
	var riding: Vector3 = warehouse.shipment[2].position
	assert(is_zero_approx(riding.x) and riding.z > 4.92 and is_equal_approx(riding.y,.11))
	warehouse._pose_loading(36.22)
	var ramp: Vector3 = warehouse.shipment[2].position
	assert(is_zero_approx(ramp.x) and ramp.z > riding.z and ramp.y > 0.0 and ramp.y < riding.y)
	warehouse._pose_loading(36.60)
	var yard: Vector3 = warehouse.shipment[2].position
	assert(yard.x > 0.0 and yard.y >= 0.0 and yard.y < .005)
	var heel: float = warehouse.LIFT_RAMP_HEEL_Z
	var tip: float = warehouse.LIFT_RAMP_TIP_Z
	var runner_end: float = ramp.z - warehouse.LIFT_DEPLOYED_Z - warehouse.RECEIVED_PALLET_BOUNDS.size.z * .5
	var lip_height: float = warehouse.LIFT_LOW_DECK_Y + warehouse.LIFT_RAMP_TIP_Y - warehouse.LIFT_DECK_TOP
	assert(is_equal_approx(ramp.y,lerpf(.11,lip_height,inverse_lerp(heel,tip,runner_end))))
	warehouse.cycle_time = 35.0
	warehouse._pose_loading(35.0)
	var lift_height: float = warehouse.tail_lift.position.y
	game.walker.global_position = truck.to_global(Vector3(0,0,5.1))
	warehouse._process(.2)
	assert(is_equal_approx(warehouse.cycle_time, 35.0))
	assert(is_equal_approx(warehouse.tail_lift.position.y, lift_height))
	game.walker.global_position = warehouse.to_global(Vector3(0,0,-6))
	warehouse._process(.2)
	assert(is_equal_approx(warehouse.cycle_time, 35.2))
	assert(warehouse.tail_lift.position.y < lift_height)
	warehouse._pose_loading(48.0)
	for i in warehouse.PALLET_COUNT:
		assert(warehouse.delivered_pallets[i].visible and not warehouse.shipment[i].visible)
		assert(warehouse.delivered_pallets[i].get_parent() == warehouse)
		assert(not game._on_foot_clear(warehouse.delivered_pallets[i].global_position))
	warehouse._pose_loading(49.0)
	assert(warehouse.tail_lift.visible and warehouse.tail_lift.position.z < 4.92)
	warehouse._pose_loading(50.0)
	assert(not warehouse.tail_lift.visible)
	var vehicle_pose: Transform3D = game.ambulance.global_transform
	for pallet: Node3D in warehouse.delivered_pallets:
		var at := pallet.global_position
		at.y -= .08
		game.ambulance.global_position = at
		var occupied: Array[AABB] = game._road_obstacles(game._visible_parked_bounds())
		var blocked := false
		for obstacle in occupied:
			if obstacle.get_center().distance_to(pallet.global_position) < .5:
				blocked = blocked or game._vehicle_overlap_depth(obstacle,
					game._player_extent(), game.ambulance.basis) > 0.0
		assert(blocked)
	game.ambulance.global_transform = vehicle_pose
	for time in [52.0, 54.0, 57.0, 60.0]:
		var previous_z: float = truck.position.z
		var previous_angle: float = warehouse.truck_wheels[0].rotation.x
		warehouse._pose_loading(time)
		assert(truck.position.z == previous_z if time == 52.0 else truck.position.z > previous_z)
		for wheel: Node3D in warehouse.truck_wheels:
			assert(is_equal_approx((previous_angle - wheel.rotation.x) * wheel.position.y,
				truck.position.z - previous_z))
	assert(is_equal_approx(truck.position.z, warehouse.TRUCK_Z))
	warehouse._pose_loading(56.0)
	assert(truck.position.z > warehouse.TRUCK_Z - warehouse.DELIVERY_TRAVEL)
	warehouse.cycle_time = 59.9
	warehouse._pose_loading(59.9)
	warehouse._process(.2)
	assert(warehouse.load_round == 0)
	assert(cargo.visible and cargo.global_position.is_equal_approx(staged))
	warehouse.cycle_time = 10.0
	warehouse._pose_loading(10.0)
	game.walker.show()
	game.walker.global_position = warehouse.loader.global_position + Vector3(0,0,-2.7)
	warehouse._process(1.0)
	assert(is_equal_approx(warehouse.cycle_time, 10.0))
	game.walker.global_position = warehouse.to_global(Vector3(0,0,-6))
	warehouse._process(1.0)
	assert(is_equal_approx(warehouse.cycle_time, 11.0))
	for lift_time in [7.0, 16.0]:
		warehouse.cycle_time = lift_time
		warehouse._pose_loading(lift_time)
		var fork_height: float = warehouse.carriage.position.y
		game.walker.global_position = warehouse.loader.to_global(Vector3(.97,0,-2.3))
		warehouse._process(.25)
		assert(is_equal_approx(warehouse.cycle_time, lift_time))
		assert(is_equal_approx(warehouse.carriage.position.y, fork_height))
		game.walker.global_position = warehouse.to_global(Vector3(0,0,-6))
		warehouse._process(.25)
		assert(is_equal_approx(warehouse.cycle_time, lift_time + .25))
		assert(not is_equal_approx(warehouse.carriage.position.y, fork_height))
	warehouse.load_round = 0
	warehouse._pose_loading(0.0)
	var closed_door: Node3D = warehouse.doors[0]
	var handle: Node3D = closed_door.get_node("Lock handle grip")
	var near_hardware := handle.global_position + closed_door.global_basis.z * .38
	game.walker.global_position = Vector3(near_hardware.x, closed_door.global_position.y - 1.0, near_hardware.z)
	assert(warehouse._blocks_doors(.03, 0), "Door clearance must include the protruding lock hardware")
	var latch: AudioStreamPlayer3D = warehouse.cargo_latch
	latch.stop()
	warehouse.cycle_time = 0.0
	var listener_position: Vector3 = game.listener.global_position
	game.listener.global_position = handle.global_position
	warehouse._process(.03)
	assert(not latch.playing and warehouse.cycle_time == 0.0)
	game.walker.global_position = warehouse.to_global(Vector3(0,0,-6))
	game.listener.global_position = handle.global_position
	warehouse._process(.1)
	assert(latch.playing and latch.pitch_scale > 1.0)
	var open_db := latch.volume_db
	latch.stop()
	warehouse._process(.1)
	assert(not latch.playing)
	warehouse.load_round = warehouse.PALLET_COUNT - 1
	warehouse.cycle_time = 23.9
	warehouse._pose_loading(23.9)
	game.vehicle_audio.street_loss_db = 12.0
	game.listener.global_position = handle.global_position
	warehouse._process(.1)
	assert(latch.playing and latch.pitch_scale < 1.0)
	assert(is_equal_approx(latch.volume_db, open_db - 12.0))
	game.vehicle_audio.street_loss_db = 0.0
	game.paused = true
	warehouse._process(.1)
	assert(not latch.playing)
	game.paused = false
	game.listener.global_position = listener_position
	for door_time in [1.0, 23.0]:
		warehouse.load_round = 0 if door_time < 2.0 else warehouse.PALLET_COUNT - 1
		warehouse.cycle_time = door_time
		warehouse._pose_loading(door_time)
		var door: Node3D = warehouse.doors[0]
		var angle := door.rotation.y
		var panel: Node3D = door.get_node("Cargo door panel")
		var at := panel.global_position
		game.walker.global_position = Vector3(at.x, 0, at.z)
		warehouse._process(.1)
		assert(is_equal_approx(warehouse.cycle_time, door_time))
		assert(is_equal_approx(door.rotation.y, angle))
		game.walker.global_position = warehouse.to_global(Vector3(0,0,-6))
		warehouse._process(.1)
		assert(is_equal_approx(warehouse.cycle_time, door_time + .1))
		assert(not is_equal_approx(door.rotation.y, angle))
	warehouse.cycle_time = 11.0
	warehouse._pose_loading(11.0)
	game.paused = true
	warehouse._process(1.0)
	assert(is_equal_approx(warehouse.cycle_time, 11.0))
	game.paused = false
	game.walker.global_position = warehouse.to_global(Vector3(0,0,-6))
	warehouse.load_round = 0
	warehouse.cycle_time = 0.0
	warehouse._pose_loading(0.0)
	for frame in 1030:
		warehouse._process(.1)
	assert(warehouse.load_round == 0 and warehouse.cycle_time < 2.0)
	for pallet: Node3D in warehouse.delivered_pallets:
		assert(pallet.visible)
	while warehouse.load_round < warehouse.PALLET_COUNT - 1 or warehouse.cycle_time < 31.0:
		var prior_time: float = warehouse.cycle_time
		var prior_round: int = warehouse.load_round
		warehouse._process(.1)
		assert(warehouse.cycle_time != prior_time or warehouse.load_round != prior_round)
	for pallet: Node3D in warehouse.delivered_pallets:
		assert(not pallet.visible and game._on_foot_clear(pallet.global_position))
	for frame in 290:
		warehouse._process(.1)
	for pallet: Node3D in warehouse.delivered_pallets:
		assert(pallet.visible and not game._on_foot_clear(pallet.global_position))
	# Check the visible lenses as well as the audible warning on the reversing leg.
	var reverse_lenses := truck.find_children("Reversing lens*", "MeshInstance3D", true, false)
	assert(reverse_lenses.size() == 2)
	warehouse.load_round = 0
	warehouse.cycle_time = 19.0
	warehouse._pose_loading(19.0)
	var saved_listener: Vector3 = game.listener.global_position
	game.listener.global_position = warehouse.fork_reverse.global_position + Vector3.RIGHT * 100
	warehouse._process(.05)
	assert(not warehouse.fork_reverse.playing and warehouse.fork_reverse_finish.emission_enabled)
	warehouse._update_fork_beacon(false, 0.0)
	game.listener.global_position = warehouse.fork_reverse.global_position
	warehouse.cycle_time = 19.0
	warehouse._pose_loading(19.0)
	warehouse._process(.1)
	assert(warehouse.fork_reverse.playing and not warehouse.truck_reverse.playing)
	assert(warehouse.fork_reverse_finish.emission_enabled)
	var palm: Node3D = warehouse.lift_control_arm.get_node("Hand")
	var rim_grip: Vector3 = warehouse.fork_steering_wheel.to_global(Vector3(.16,0,0))
	for direction in [-1.0,-.5,0.0,.5,1.0]:
		warehouse._pose_lift_control(direction,.25)
		var lever_grip: Vector3 = warehouse.lift_control.to_global(Vector3(0,.164,0))
		assert(palm.to_global(game.PALM_GRIP).distance_to(rim_grip.lerp(lever_grip,absf(direction))) < .001)
		for arm: Node3D in driver.get_meta("arms"):
			var upper := arm.get_child(0) as MeshInstance3D
			var elbow := upper.position * 2.0
			var wrist := arm.get_node("Hand") as Node3D
			var bend := rad_to_deg((-elbow).angle_to(wrist.position - elbow))
			assert(bend > 20.0 and bend < 165.0,
				"The forklift operator needs a bent elbow while using the controls: %.1f degrees" % bend)
	assert(warehouse.rear_fork_work_lights.size() == 2)
	for beam: SpotLight3D in warehouse.rear_fork_work_lights:
		assert(beam.visible and beam.position.z > 0 and beam.basis.z.z < 0 and beam.basis.z.y > 0)
	assert(warehouse.fork_beacon_finish.emission_enabled)
	assert(warehouse.fork_beacon_finish.emission_energy_multiplier > 0.0)
	warehouse._update_fork_beacon(true,.07)
	warehouse._update_fork_beacon(true,.16)
	assert(is_zero_approx(warehouse.fork_beacon_finish.emission_energy_multiplier))
	warehouse._update_fork_beacon(true,0.0)
	assert(warehouse.fork_beacon_finish.emission_energy_multiplier > 0.0)
	game.walker.global_position = warehouse.loader.to_global(Vector3(.97,0,1.2))
	warehouse._process(.1)
	assert(is_equal_approx(warehouse.cycle_time, 19.1))
	assert(not warehouse.fork_reverse.playing)
	assert(not warehouse.fork_reverse_finish.emission_enabled)
	assert(not warehouse.fork_beacon_finish.emission_enabled)
	for beam: SpotLight3D in warehouse.rear_fork_work_lights:
		assert(not beam.visible)
	game.walker.global_position = warehouse.to_global(Vector3(0,0,-6))
	warehouse._process(.1)
	assert(warehouse.fork_reverse.playing)
	warehouse.load_round = warehouse.PALLET_COUNT - 1
	warehouse.cycle_time = 27.0
	warehouse._pose_loading(27.0)
	warehouse._process(.1)
	assert(not warehouse.truck_reverse.playing and not warehouse.fork_reverse.playing)
	for lens: MeshInstance3D in reverse_lenses:
		assert(not (lens.get_active_material(0) as StandardMaterial3D).emission_enabled)
	warehouse.cycle_time = 55.0
	warehouse._pose_loading(55.0)
	game.listener.global_position = warehouse.truck_reverse.global_position + Vector3.RIGHT * 100
	warehouse._process(.05)
	assert(not warehouse.truck_reverse.playing and warehouse.truck_reverse_material.emission_enabled)
	game.listener.global_position = warehouse.truck_reverse.global_position
	warehouse.cycle_time = 55.0
	warehouse._pose_loading(55.0)
	warehouse._process(.1)
	assert(warehouse.truck_reverse.playing and not warehouse.fork_reverse.playing)
	for lens: MeshInstance3D in reverse_lenses:
		assert((lens.get_active_material(0) as StandardMaterial3D).emission_enabled)
	game.walker.global_position = warehouse.truck.to_global(Vector3(0,0,4.4))
	warehouse._process(.1)
	assert(is_equal_approx(warehouse.cycle_time, 55.1))
	assert(not warehouse.truck_reverse.playing)
	for lens: MeshInstance3D in reverse_lenses:
		assert(not (lens.get_active_material(0) as StandardMaterial3D).emission_enabled)
	game.walker.global_position = warehouse.to_global(Vector3(0,0,-6))
	warehouse._process(.1)
	assert(warehouse.truck_reverse.playing)
	game.paused = true
	warehouse._process(.1)
	assert(not warehouse.truck_reverse.playing)
	game.paused = false
	var air: AudioStreamPlayer3D = warehouse.truck_air
	for arrival in [31.0, 60.0]:
		warehouse.load_round = warehouse.PALLET_COUNT - 1
		warehouse.cycle_time = arrival - .15
		warehouse._pose_loading(warehouse.cycle_time)
		game.listener.global_position = air.global_position
		warehouse._process(.1)
		assert(not air.playing)
		game.paused = true
		warehouse._process(.1)
		assert(not air.playing)
		game.paused = false
		warehouse._process(.1)
		assert(air.playing and not warehouse.truck_reverse.playing)
		air.stop()
		warehouse._process(.1)
		assert(not air.playing)
	game.listener.global_position = saved_listener
	warehouse.load_round = warehouse.PALLET_COUNT - 1
	var brake_lenses := truck.find_children("Rear brake lens*", "MeshInstance3D", true, false)
	assert(brake_lenses.size() == 2)
	for phase in [26.0, 29.0, 54.0, 58.0]:
		warehouse.cycle_time = phase
		warehouse._pose_loading(phase)
		warehouse._process(.1)
		assert(is_equal_approx(warehouse.cycle_time, phase + .1))
		for lens: MeshInstance3D in brake_lenses:
			assert((lens.get_active_material(0) as StandardMaterial3D).emission_enabled == (phase in [29.0, 58.0]))
	game.paused = true
	warehouse._process(.1)
	for lens: MeshInstance3D in brake_lenses:
		assert(not (lens.get_active_material(0) as StandardMaterial3D).emission_enabled)
	game.paused = false
	game.walker.global_position = warehouse.to_global(warehouse.JOB_CONSOLE)
	assert(game._on_foot_clear(game.walker.global_position))
	assert(not warehouse.dispatch_in_progress)
	var away_position: Vector3 = warehouse.truck.position
	assert(not warehouse.truck_available_for_job())
	game._help_at_target()
	assert(not warehouse.forklift_job)
	assert(warehouse.truck.position.is_equal_approx(away_position))
	assert(warehouse.job_hint() == warehouse.tr("Delivery in progress. Wait for the truck to return."))
	if game.tablet_controls:
		game._refresh_status()
		assert(not game.tablet_controls.help_pad.visible)
	for frame in 65:
		warehouse._process(.1)
	assert(warehouse.truck_available_for_job())
	var initial_wallet: int = game.wallet
	var initial_points: int = game.delivery_points
	var initial_receipts: int = game.phone.delivery_receipts.size()
	# Leaving with a pallet on the forks must restore the automatic cycle.
	var automatic_time: float = warehouse.cycle_time
	var automatic_cargo_position: Vector3 = warehouse.cargo.position
	var automatic_carriage_height: float = warehouse.carriage.position.y
	game.walker.global_position = warehouse.to_global(warehouse.JOB_CONSOLE)
	game._help_at_target()
	assert(warehouse.forklift_job)
	for choice in [not game.play_as_alma, game.play_as_alma]:
		game.play_as_alma = choice
		game._apply_player_appearance()
		for part: VisualInstance3D in game.walker.find_children("*","VisualInstance3D",true,false):
			assert(part.layers == 0)
	assert(move_and_check_forklift(warehouse, Vector2(0,-1),
		(warehouse.loader.position.z - warehouse.PICKUP_Z) / 1.75))
	game._help_at_target()
	assert(warehouse.job_has_pallet)
	assert(move_and_check_forklift(warehouse, Vector2(1,1), .25))
	game._change_seat()
	assert(not warehouse.forklift_job and not warehouse.dispatch_in_progress)
	assert(warehouse.cycle_time == automatic_time)
	assert(warehouse.cargo.position.is_equal_approx(automatic_cargo_position))
	assert(is_equal_approx(warehouse.carriage.position.y, automatic_carriage_height))
	assert(game.wallet == initial_wallet and game.phone.delivery_receipts.size() == initial_receipts)
	game.walker.global_position = warehouse.to_global(warehouse.UNLOAD_CONSOLE)
	game._help_at_target()
	assert(warehouse.forklift_job and warehouse.job_unloading)
	assert(move_and_check_forklift(warehouse, Vector2(1,-1), 5.0))
	game._help_at_target()
	assert(warehouse.job_has_pallet)
	assert(move_and_check_forklift(warehouse, Vector2(-1,1),
		(warehouse.PICKUP_Z - warehouse.loader.position.z) / 1.75))
	assert(move_and_check_forklift(warehouse, Vector2(-1,0), 2.0))
	game._help_at_target()
	assert(warehouse.job_pallet_count == 1 and warehouse.job_floor_pallets[0].visible)
	game._change_seat()
	assert(not warehouse.forklift_job and not warehouse.dispatch_in_progress)
	assert(warehouse.cycle_time == automatic_time)
	assert(not warehouse.job_floor_pallets[0].visible)
	var floor_bounds: AABB = game.building_bounds[warehouse.job_floor_bounds_start]
	assert(floor_bounds.end.y < warehouse.job_floor_pallets[0].global_position.y - 1.0)
	assert(game.wallet == initial_wallet and game.phone.delivery_receipts.size() == initial_receipts)
	for unloading in [false, true]:
		game.walker.global_position = warehouse.to_global(warehouse.UNLOAD_CONSOLE if unloading else warehouse.JOB_CONSOLE)
		assert(game._on_foot_clear(game.walker.global_position))
		game._help_at_target()
		assert(warehouse.forklift_job and warehouse.job_unloading == unloading)
		warehouse._process(.1)
		assert(warehouse.fork_beacon_finish.emission_enabled)
		assert(warehouse.forklift_chain_sheaves.size() == 2)
		for lift_input in [1.0, -1.0]:
			assert(move_and_check_forklift(warehouse, Vector2(lift_input,0), .4))
			var height: float = warehouse.carriage.position.y
			assert(is_equal_approx(height, .3 if lift_input > 0 else 0.0))
			assert(is_equal_approx(warehouse.lift_control.rotation.x, lift_input*.32))
			game.paused = true
			warehouse._process(.1)
			assert(is_zero_approx(warehouse.lift_control.rotation.x))
			var right_hand: Node3D = warehouse.lift_control_arm.get_node("Hand")
			var steering_grip: Vector3 = warehouse.fork_steering_wheel.to_global(Vector3(.16,0,0))
			assert(right_hand.to_global(game.PALM_GRIP).distance_to(steering_grip) < .001)
			assert(is_equal_approx(warehouse.carriage.position.y,height))
			game.paused = false
			assert(is_equal_approx(warehouse.forklift_chains.position.y,
				fposmod(height, warehouse.FORKLIFT_CHAIN_LINK_PITCH * 2.0)))
			for sheave: Node3D in warehouse.forklift_chain_sheaves:
				var expected := Basis(Vector3.RIGHT, height / float(warehouse.FORKLIFT_CHAIN_SHEAVE_RADIUS))
				assert(sheave.basis.is_equal_approx(expected))
		game._update_camera(0.0)
		var camera_start: Vector3 = game.camera.global_position
		assert(move_and_check_forklift(warehouse, Vector2(0,-1),.2))
		game._update_camera(0.0)
		assert(game.camera.global_position.z < camera_start.z)
		var face: Node3D = warehouse.loader.get_node("ForkliftCrew/Driver/Face")
		assert(game.listener.is_current() and game.listener.get_parent() == warehouse.loader)
		assert(game.listener.global_position.distance_to(face.global_position) < .002)
		assert(game.listener.global_basis.is_equal_approx(game.camera.global_basis))
		assert(game._listener_velocity().distance_to(-warehouse.global_basis.z * 1.75) < .001)
		var fork_focus: Vector3 = warehouse.loader.to_global(Vector3(0,1.35,-1.1))
		assert((-game.camera.global_basis.z).dot(game.camera.global_position.direction_to(fork_focus)) > .99)
		game._help_at_target()
		assert(not warehouse.job_has_pallet)
		if unloading:
			assert(move_and_check_forklift(warehouse, Vector2(0,-1),5.0))
			assert(is_equal_approx(warehouse.loader.position.z, warehouse.FORKLIFT_AT_SILL))
			game._help_at_target()
			assert(not warehouse.job_has_pallet)
			assert(warehouse.job_hint().contains(warehouse.tr("Raise the forks")))
			assert(move_and_check_forklift(warehouse, Vector2(1,-1),5.0))
			assert(move_and_check_forklift(warehouse, Vector2(-1,0),5.0))
			assert(is_equal_approx(warehouse.loader.position.z, warehouse.INSERT_Z))
			assert(is_equal_approx(warehouse.carriage.position.y, warehouse.FORKS_CLEAR_FLOOR))
			assert(move_and_check_forklift(warehouse, Vector2(-1,1),5.0))
			assert(is_zero_approx(warehouse.carriage.position.y))
		var frozen_time: float = warehouse.cycle_time
		var before_job: int = game.wallet
		var before_receipts: int = game.phone.delivery_receipts.size()
		for i in warehouse.PALLET_COUNT:
			for pickup in [true, false]:
				var at_truck: bool = unloading == pickup
				var goal: float = warehouse.INSERT_Z if at_truck else warehouse.PICKUP_Z
				var travel := "Drive forward" if goal < warehouse.loader.position.z else "Reverse"
				assert(warehouse.job_hint().contains(warehouse.tr(travel)))
				if not pickup or unloading or i > 0:
					var height_action := "Raise the forks" if at_truck else "Lower the forks"
					assert(warehouse.job_hint().contains(warehouse.tr(height_action)))
				var approach := goal + .10
				var motion := Vector2(1 if at_truck else -1, signf(approach - warehouse.loader.position.z))
				assert(move_and_check_forklift(warehouse, motion, absf(approach - warehouse.loader.position.z) / 1.75))
				assert(move_and_check_forklift(warehouse, Vector2(motion.x,0), 2.0))
				assert(warehouse.job_hint().contains(warehouse.tr(
					"Ready to pick up the pallet" if pickup else "Ready to set down the pallet")))
				game._help_at_target()
				assert(is_equal_approx(warehouse.loader.position.z, goal))
				assert(warehouse.job_has_pallet == pickup)
				warehouse._process(.1)
				assert(warehouse.cycle_time == frozen_time)
			var completed: bool = i == warehouse.PALLET_COUNT - 1
			assert(game.wallet == before_job + 15 * int(completed))
			assert(game.phone.delivery_receipts.size() == before_receipts + int(completed))
			if not unloading and i < warehouse.PALLET_COUNT - 1:
				assert(warehouse.job_pallet_count == i + 1)
				assert(not warehouse.dispatch_in_progress)
				assert(is_equal_approx(warehouse.truck.position.z, warehouse.TRUCK_Z),
					"The truck must stay at the dock until it has all three pallets")
		assert(warehouse.job_pallet_count == 3)
		assert(is_zero_approx(warehouse.lift_control.rotation.x))
		assert(not warehouse.fork_beacon_finish.emission_enabled)
		assert(warehouse.job_floor_pallets[2].visible == unloading)
		assert(warehouse.shipment[2].visible != unloading)
		game._help_at_target()
		assert(game.wallet == before_job + 15 and game.phone.delivery_receipts.size() == before_receipts + 1)
		var cargo_positions: Array[Vector3] = []
		for pallet: Node3D in warehouse.shipment:
			cargo_positions.append(pallet.global_position)
		game._change_seat()
		assert(not warehouse.forklift_job)
		assert(game.listener.get_parent() == game.walker and game.listener.is_current())
		assert(not warehouse.fork_reverse_finish.emission_enabled)
		for beam: SpotLight3D in warehouse.rear_fork_work_lights:
			assert(not beam.visible)
		if not unloading:
			assert(warehouse.dispatch_in_progress)
			for console: Vector3 in [warehouse.JOB_CONSOLE, warehouse.UNLOAD_CONSOLE]:
				game.walker.global_position = warehouse.to_global(console)
				game._help_at_target()
				assert(not warehouse.forklift_job and warehouse.dispatch_in_progress)
			assert(is_equal_approx(warehouse.cycle_time, warehouse.PALLET_HANDOFF_TIME))
			assert(is_equal_approx(warehouse.loader.position.z, warehouse.INSERT_Z))
			for i in warehouse.PALLET_COUNT:
				assert(warehouse.shipment[i].visible)
				assert(warehouse.shipment[i].global_position.is_equal_approx(cargo_positions[i]))
			var checked_departure_obstacle := false
			for frame in 140:
				if not checked_departure_obstacle and warehouse._truck_z(warehouse.cycle_time + .1) < warehouse.truck.position.z - .001:
					var pedestrian_position: Vector3 = game.walker.global_position
					var truck_bounds: AABB = game.building_bounds[warehouse.truck_bounds_index]
					game.walker.global_position = Vector3(truck_bounds.get_center().x,
						truck_bounds.position.y, truck_bounds.position.z - .10)
					var blocked_time: float = warehouse.cycle_time
					var blocked_pose: Transform3D = warehouse.truck.global_transform
					warehouse._process(.1)
					assert(warehouse.cycle_time == blocked_time and warehouse.truck.global_transform == blocked_pose,
						"The loaded truck must wait for a pedestrian in front of it")
					game.walker.global_position = pedestrian_position
					var car_position: Vector3 = game.ambulance.global_position
					var car_visible: bool = game.ambulance.visible
					game.ambulance.show()
					var extent: Vector2 = game._player_extent()
					game.ambulance.global_position = Vector3(truck_bounds.get_center().x,
						truck_bounds.position.y, truck_bounds.position.z - extent.y - .10)
					warehouse._process(.1)
					assert(warehouse.cycle_time == blocked_time and warehouse.truck.global_transform == blocked_pose,
						"The loaded truck must wait for the player's parked car")
					for travel_mode in ["boating", "ferry_passenger", "operating_excavator", "tram_mode"]:
						var previous_mode: Variant = game.get(travel_mode)
						game.set(travel_mode, 1 if travel_mode == "tram_mode" else true)
						warehouse._process(.1)
						assert(warehouse.cycle_time == blocked_time and warehouse.truck.global_transform == blocked_pose,
							"The parked car must remain an obstacle while the player uses another vehicle")
						game.set(travel_mode, previous_mode)
					game.ambulance.global_position = car_position
					game.ambulance.visible = car_visible
					var parked_car: Node3D = game.parked_cars[0]
					var parked_pose := parked_car.global_transform
					var parked_visible := parked_car.visible
					parked_car.show()
					parked_car.global_position = Vector3(truck_bounds.get_center().x,
						truck_bounds.position.y, truck_bounds.position.z - 1.0)
					warehouse._process(.1)
					assert(warehouse.cycle_time == blocked_time and warehouse.truck.global_transform == blocked_pose,
						"The loaded truck must wait for a car left behind after switching vehicles")
					parked_car.global_transform = parked_pose
					parked_car.visible = parked_visible
					var traffic: Dictionary = game.traffic_data[0]
					var traffic_actor: Node3D = traffic.actor
					var traffic_pose := traffic_actor.global_transform
					var traffic_visible := traffic_actor.visible
					traffic_actor.show()
					traffic_actor.global_position = Vector3(truck_bounds.get_center().x,
						truck_bounds.position.y, truck_bounds.position.z - 1.0)
					warehouse._process(.1)
					assert(warehouse.cycle_time == blocked_time and warehouse.truck.global_transform == blocked_pose,
						"The loaded truck must wait when city traffic blocks departure")
					traffic_actor.global_transform = traffic_pose
					traffic_actor.visible = traffic_visible
					var neighbor: Node3D = game.walker_data[0].actor
					var neighbor_pose := neighbor.global_transform
					var neighbor_visible := neighbor.visible
					neighbor.show()
					neighbor.global_position = Vector3(truck_bounds.get_center().x,
						truck_bounds.position.y, truck_bounds.position.z - .10)
					warehouse._process(.1)
					assert(warehouse.cycle_time == blocked_time and warehouse.truck.global_transform == blocked_pose,
						"The loaded truck must wait for a city pedestrian")
					neighbor.global_transform = neighbor_pose
					neighbor.visible = neighbor_visible
					checked_departure_obstacle = true
				warehouse._process(.1)
			assert(checked_departure_obstacle)
			assert(warehouse.truck.position.z < warehouse.TRUCK_Z - 6.0)
			var dispatch_time: float = warehouse.cycle_time
			var dispatch_pose: Transform3D = warehouse.truck.global_transform
			game.paused = true
			warehouse._process(.5)
			assert(warehouse.dispatch_in_progress and warehouse.cycle_time == dispatch_time)
			assert(warehouse.truck.global_transform == dispatch_pose)
			game.paused = false
			warehouse._process(.1)
			assert(is_equal_approx(warehouse.cycle_time, dispatch_time + .1))
			for i in warehouse.PALLET_COUNT:
				var pallet: Node3D = warehouse.shipment[i]
				assert(pallet.visible and pallet.get_parent() == warehouse.truck)
				assert(is_equal_approx(pallet.position.z, warehouse._stored_pallet_z(i)))
			for frame in 170:
				warehouse._process(.1)
				for i in warehouse.PALLET_COUNT:
					assert(warehouse.shipment[i].visible != warehouse.delivered_pallets[i].visible,
						"Each pallet must remain visible exactly once during delivery")
			for pallet: Node3D in warehouse.delivered_pallets:
				assert(pallet.visible)
			assert(warehouse.dispatch_in_progress)
			game.listener.global_position = warehouse.truck_reverse.global_position
			var return_warning_seen := false
			for frame in 130:
				var previous_z: float = warehouse.truck.position.z
				warehouse._process(.1)
				var reversing: bool = warehouse.truck.position.z - previous_z > .0001 and warehouse.cycle_time >= 52.0
				assert(warehouse.truck_reverse.playing == reversing)
				assert(warehouse.truck_reverse_material.emission_enabled == reversing)
				return_warning_seen = return_warning_seen or reversing
			assert(return_warning_seen)
			game.listener.global_position = saved_listener
			assert(not warehouse.dispatch_in_progress)
			assert(is_equal_approx(warehouse.truck.position.z, warehouse.TRUCK_Z))
			for i in warehouse.PALLET_COUNT:
				assert(not warehouse.shipment[i].visible and warehouse.delivered_pallets[i].visible,
					"The returning truck must be empty and leave each pallet at the destination")
	assert(game.wallet == initial_wallet + 30)
	assert(game.delivery_points == initial_points + 30)
	for pallet: Node3D in warehouse.job_floor_pallets:
		assert(pallet.visible and not game._on_foot_clear(pallet.global_position))
		var middle_aisle: Vector3 = pallet.global_position
		middle_aisle.x = warehouse.to_global(warehouse.JOB_CONSOLE).x
		assert(game._on_foot_clear(middle_aisle))
	warehouse._process(.1)
	for pallet: Node3D in warehouse.job_floor_pallets:
		assert(pallet.visible)
	if "--tablet-controls" in OS.get_cmdline_user_args():
		assert(game.tablet_controls != null)
	if game.tablet_controls:
		game.walker.global_position = warehouse.to_global(warehouse.JOB_CONSOLE)
		game.walking_velocity = Vector3.ZERO
		game._refresh_status()
		var controls = game.tablet_controls
		assert(controls.help_pad.is_visible_in_tree())
		assert(game.status_label.text.contains("✓"))
		touch_pad(controls.help_pad, true)
		touch_pad(controls.help_pad, false)
		assert(warehouse.forklift_job)
		for pallet: Node3D in warehouse.job_floor_pallets:
			assert(pallet.visible)
		game._refresh_status()
		assert(not game.tablet_scooter_button.visible)
		var town_map: Window = game.get_node("TownMap")
		var parked_z: float = warehouse.loader.position.z
		for overlay: Node in [town_map, game.phone.handset]:
			overlay.show()
			Input.action_press("pad_forward")
			Input.action_press("pad_right")
			game._walk(.5)
			game._refresh_status()
			assert(is_equal_approx(warehouse.loader.position.z, parked_z))
			assert(is_zero_approx(warehouse.carriage.position.y))
			assert(not controls.help_pad.visible)
			Input.action_release("pad_right")
			Input.action_release("pad_forward")
			overlay.hide()
			game._refresh_status()

		assert(game.status_label.text == warehouse.job_hint(false, true))
		var forward: TouchScreenButton = controls.walking.get_node("pad_forward")
		var lift: TouchScreenButton = controls.steering.get_node("pad_right")
		touch_pad(forward, true)
		game._process(1.2)
		assert(game.speedometer_face.visible and game.speedometer_kmh == 6)
		assert(game.speedometer_needle.rotation_degrees > 150.0)
		touch_pad(forward, false)
		touch_pad(controls.help_pad, true)
		touch_pad(controls.help_pad, false)
		assert(warehouse.job_has_pallet)
		touch_pad(lift, true)
		game._process(1.0)
		assert(game.speedometer_kmh == 0)
		touch_pad(lift, false)
		assert(warehouse.carriage.position.y > .6)
		game.seat_button.pressed.emit()
		assert(not warehouse.forklift_job)
		assert(game.wallet == initial_wallet + 30)
	game.walker.global_position = warehouse.to_global(warehouse.UNLOAD_CONSOLE)
	game._help_at_target()
	assert(warehouse.forklift_job and warehouse.job_unloading)
	for pallet: Node3D in warehouse.job_floor_pallets:
		assert(not pallet.visible and game._on_foot_clear(pallet.global_position))
	game._change_seat()
	assert(game.wallet == initial_wallet + 30)
	assert(game.phone.delivery_receipts.size() == initial_receipts + 2)
	assert(game.phone.delivery_receipts[initial_receipts] == game.phone.WAREHOUSE_LOAD_RECEIPT)
	assert(game.phone.delivery_receipts[initial_receipts + 1] == game.phone.WAREHOUSE_UNLOAD_RECEIPT)
	assert(game.phone.messages[0] == game.phone.WAREHOUSE_UNLOAD_RECEIPT)
	var checkpoint := ConfigFile.new()
	game._store_player_progress(checkpoint, "warehouse-test")
	var reloaded := ConfigFile.new()
	assert(reloaded.parse(checkpoint.encode_to_text()) == OK)
	game.phone.delivery_receipts.clear()
	game._load_player_progress(reloaded, "warehouse-test")
	assert(game.phone.delivery_receipts.size() == initial_receipts + 2)
	assert(game.phone.delivery_receipts[-2] == game.phone.WAREHOUSE_LOAD_RECEIPT)
	assert(game.phone.delivery_receipts[-1] == game.phone.WAREHOUSE_UNLOAD_RECEIPT)
	game.phone.receipt_menu.about_to_popup.emit()
	var receipt_list: PopupMenu = game.phone.receipt_menu.get_popup()
	assert(receipt_list.get_item_text(0).ends_with(game.phone.tr("Warehouse unloading")))
	assert(receipt_list.get_item_text(1).ends_with(game.phone.tr("Warehouse loading")))
	for index in [initial_receipts, initial_receipts + 1]:
		receipt_list.id_pressed.emit(index)
		assert(game.phone.receipt_dialog.dialog_text == game.phone.tr(game.phone.delivery_receipts[index]))
		game.phone.receipt_dialog.hide()
	print("Forklift jobs: loading, unloading, controls and rewards passed.")
	var original_heading: float = warehouse.rotation.y
	var original_walker_pose: Transform3D = game.walker.global_transform
	warehouse.rotation.y += PI * .5
	game.walker.show()
	for entry in [[warehouse.truck,warehouse.truck_bounds_index,warehouse.TRUCK_FOOTPRINT],
			[warehouse.loader,warehouse.forklift_bounds_index,warehouse.FORKLIFT_FOOTPRINT]]:
		var machine: Node3D = entry[0]
		var bounds_index: int = entry[1]
		var footprint: AABB = entry[2]
		var original_bounds: AABB = game.building_bounds[bounds_index]
		var bounds := machine.global_transform * footprint
		game.replace_building_bound(bounds_index, bounds)
		for direction in [-1,1]:
			var point: Vector3 = bounds.get_center() + warehouse.global_basis.z * direction * (bounds.size.x * .5 + .55)
			game.walker.global_position = Vector3(point.x,bounds.position.y,point.z)
			assert(warehouse._blocks_loading(bounds_index,float(direction)))
			assert(not warehouse._blocks_loading(bounds_index,float(-direction)))
		game.replace_building_bound(bounds_index, original_bounds)
	warehouse.rotation.y = original_heading
	game.walker.global_transform = original_walker_pose
	print("Warehouse access, pallet lift, three-pallet delivery and truck return passed.")
	game._finish_quit(false)

func touch_pad(pad: TouchScreenButton, pressed: bool) -> void:
	var event := InputEventScreenTouch.new()
	event.position = pad.get_global_transform_with_canvas().origin
	event.pressed = pressed
	root.push_input(event, true)
	Input.flush_buffered_events()


func move_and_check_forklift(warehouse: Node3D, keys: Vector2, delta: float) -> bool:
	var start_z: float = warehouse.loader.position.z
	var prior_angles: Array[float] = []
	for wheel: Node3D in warehouse.forklift_wheels:
		prior_angles.append(wheel.rotation.x)
	warehouse.move_job_forklift(keys, delta)
	var travel: float = warehouse.loader.position.z - start_z
	var reversing := travel > .0001
	if warehouse.fork_reverse_finish.emission_enabled != reversing:
		printerr("Forklift reverse lenses disagree with manual travel")
		return false
	for beam: SpotLight3D in warehouse.rear_fork_work_lights:
		if beam.visible != reversing:
			printerr("A rear work light disagrees with manual forklift travel")
			return false
	if not (is_zero_approx(travel) if is_zero_approx(keys.y) else travel * keys.y >= 0.0):
		return false
	for i in warehouse.forklift_wheels.size():
		var wheel: Node3D = warehouse.forklift_wheels[i]
		var wheel_travel: float = (wheel.rotation.x - prior_angles[i]) * warehouse.FORKLIFT_WHEEL_RADIUS
		if absf(wheel_travel - travel) >= .00001:
			return false
	return true
