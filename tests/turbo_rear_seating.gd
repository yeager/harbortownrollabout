extends SceneTree

func _initialize() -> void:
	create_timer(150).timeout.connect(func(): quit(1))
	run.call_deferred()

func run() -> void:
	var game := preload("res://main.tscn").instantiate()
	root.add_child(game)
	game._start_game()
	game.set_process(false)
	game.free_drive = true
	game._change_mission_vehicle(game.TURBO_86)
	game._load_vehicle_model()
	await process_frame
	game._refresh_ui()
	# Exercise the free-drive path with a reproducible pair of back-seat riders.
	var group: Node3D
	for shot in range(64):
		var previous: Node = game.vehicle_model.get_node_or_null("FreeDrivePassengers")
		if previous:
			previous.free()
		game.traffic_occupant_random.seed = shot
		game._sync_player_passengers()
		group = game.vehicle_model.get_node("FreeDrivePassengers")
		if group.find_children("Turbo rear legs", "Node3D", true, false).size() == 2:
			break
	var rear_poses := group.find_children("Turbo rear legs", "Node3D", true, false)
	if rear_poses.size() != 2:
		push_error("No seeded free-drive session seated two rear passengers.")
		quit(1)
		return
	var ok := true
	for pose in rear_poses:
		var rider: Node3D = pose.get_parent()
		var car: Node3D = game.ambulance
		var head := bounds(car, rider.get_node("Face")).merge(bounds(car, rider.get_node("Hair")))
		var roof := game.vehicle_model.find_child("Curved roof and glazing",true,false) as MeshInstance3D
		var liner := game.vehicle_model.find_child("Turbo fitted headliner",true,false) as MeshInstance3D
		assert(roof.global_transform.is_equal_approx(liner.global_transform))
		var roof_height := INF
		var faces := roof.mesh.get_faces()
		faces.append_array(liner.mesh.get_faces())
		for point in [head.get_center(), head.get_center() + Vector3(.06,0,.06), head.get_center() + Vector3(-.06,0,.06)]:
			var start := roof.to_local(car.to_global(Vector3(point.x,head.end.y,point.z)))
			var end := roof.to_local(car.to_global(Vector3(point.x,1.4,point.z)))
			for i in range(0,faces.size(),3):
				var hit: Variant = Geometry3D.segment_intersects_triangle(start,end,faces[i],faces[i+1],faces[i+2])
				if hit != null:
					roof_height = minf(roof_height,car.to_local(roof.to_global(hit)).y)
		var gap := INF
		var boot_floor := INF
		for boot in rider.find_children("* boot", "MeshInstance3D", true, false):
			boot_floor = minf(boot_floor, bounds(car,boot).position.y - .303)
		for part in game.vehicle_model.find_children("Turbo reclining front seat back*", "MeshInstance3D", true, false):
			var seat := bounds(car,part)
			if absf(seat.get_center().x-head.get_center().x) > .1:
				continue
			for leg in rider.get_node("Turbo rear legs").get_children():
				gap = minf(gap,bounds(car,leg).position.z - seat.end.z)
		var head_gap := roof_height - head.end.y
		var cushion_gap := INF
		var hip := car.to_local(rider.to_global(Vector3(0,.66,0)))
		for part in game.vehicle_model.find_children("Turbo folding rear seat cushion*", "MeshInstance3D", true, false):
			var cushion := bounds(car,part)
			if absf(cushion.get_center().x-head.get_center().x) < .1:
				cushion_gap = hip.y - cushion.end.y
		print("REAR ",rider.name," head=",head_gap," legs and boots=",gap," cushion=",cushion_gap," boot floor=",boot_floor)
		ok = ok and is_finite(head_gap) and head_gap > .04 and gap > .015 and boot_floor > -.01 and boot_floor < .06 and absf(cushion_gap) < .01
	if not ok:
		quit(1)
		return
	print("PASS: Two compact rear seats")
	check_driver(game)
	check_instruments(game)
	game._change_mission_vehicle(game.TAXI)
	game._load_vehicle_model()
	assert(game.turbo_instruments == null)
	game._update_road_speed_needles(8.0)
	print("Turbo instruments released on vehicle change.")
	game._finish_quit(false)

func check_instruments(game) -> void:
	var cluster = game.turbo_instruments
	assert(cluster != null)
	var panel: Node3D = cluster.speedometer.get_parent()
	assert(panel.find_children("Turbo dial tick*", "GeometryInstance3D", false, false).is_empty())
	assert(panel.find_children("Turbo analog needle*", "MeshInstance3D", false, false).is_empty())
	assert(panel.get_node("Turbo dial printing").mesh.get_surface_count() == 1)
	assert(panel.find_children("Turbo gauge face*", "MeshInstance3D", false, false).is_empty())
	assert(panel.get_node("Turbo dial printing").mesh.get_faces().size() == 5 * 40 * 9)
	var hood := panel.get_node("Padded instrument hood") as MeshInstance3D
	var case_bounds := hood.transform * hood.get_aabb()
	assert(case_bounds.size.is_equal_approx(Vector3(.568, .178, .102)))
	assert(cluster.tachometer.position.y > cluster.speedometer.position.y)
	for ring: MeshInstance3D in panel.find_children("Turbo gauge bezel*", "MeshInstance3D", false, false):
		var bezel := ring.transform * ring.get_aabb()
		assert(case_bounds.intersects(bezel) and bezel.position.z < case_bounds.position.z)
	for hand: MeshInstance3D in [cluster.tachometer, cluster.speedometer, cluster.hour, cluster.minute]:
		assert(hand.get_aabb().end.y == 1.0)
		assert(hand.position.z < panel.get_node("Turbo dial printing").get_aabb().position.z)
	for speed in [0.0, 50.0, -50.0, 170.0, 340.0, 400.0]:
		game._update_road_speed_needles(speed / 3.6)
		var expected := -120.0 + 240.0 * minf(absf(speed) / 340, 1)
		assert(absf(cluster.speedometer.rotation_degrees.z - expected) < .001)
	game.road_engine_load = 0.0
	game._update_road_speed_needles(10.0)
	var revs: float = cluster.tachometer.rotation.z
	var pressure: float = cluster.oil.rotation.z
	var boost: float = cluster.boost.rotation.z
	game.road_engine_load = 1.0
	game._update_road_speed_needles(10.0)
	assert(cluster.tachometer.rotation.z > revs and cluster.oil.rotation.z > pressure)
	assert(cluster.boost.rotation.z > boost)
	game.time_mode = 2
	game.day_phase = .0625
	game._update_daylight(0.0)
	assert(absf(angle_difference(cluster.hour.rotation.z, deg_to_rad(45))) < .001)
	assert(absf(angle_difference(cluster.minute.rotation.z, PI)) < .001)
	print("Verified speed limits, reverse, load response and the 13:30 clock.")

func check_driver(game) -> void:
	var liner := game.vehicle_model.find_child("Turbo fitted headliner",true,false) as MeshInstance3D
	var faces := liner.mesh.get_faces()
	var wheel: Node3D = game.cabin_wheel
	var original: bool = game.play_as_alma
	for alma in [false, true]:
		game.play_as_alma = alma
		game._apply_player_appearance()
		game._refresh_ui()
		var driver: Node3D = game.road_driver
		assert(driver.is_visible_in_tree())
		var head := bounds(liner, driver.get_node("Face"))
		for part: MeshInstance3D in driver.find_children("*","MeshInstance3D",true,false):
			if part.is_visible_in_tree() and bounds(liner, part).end.y > head.end.y:
				head = head.merge(bounds(liner, part))
		var gap := INF
		for x in [-.05, 0., .05]:
			for z in [-.05, 0., .05]:
				var start := head.get_center() + Vector3(x,0,z)
				var ceiling := INF
				for i in range(0, faces.size(), 3):
					var hit: Variant = Geometry3D.segment_intersects_triangle(start,start + Vector3.UP,faces[i],faces[i+1],faces[i+2])
					if hit != null:
						ceiling = minf(ceiling, hit.y)
				assert(is_finite(ceiling))
				gap = minf(gap, ceiling - head.end.y)
		print("Driver ",alma," headroom ",gap)
		assert(gap > 0.)
		var arms: Array = driver.get_meta("arms")
		assert(arms.size() == 2)
		for step in range(-10,11):
			wheel.basis = game.cabin_wheel_rest_basis * Basis(game.cabin_wheel_axis, -step * .12)
			game._pose_driver_arms(true)
			for index in 2:
				var hand: Node3D = arms[index].get_node("Hand")
				var grip := wheel.to_global(Vector3.RIGHT * game.grip_radius * (-1 if index == 0 else 1))
				assert(hand.to_global(game.PALM_GRIP).distance_to(grip) < .005)
	wheel.basis = game.cabin_wheel_rest_basis
	game.play_as_alma = original
	game._apply_player_appearance()
	game._refresh_ui()

func bounds(car: Node3D, part: MeshInstance3D) -> AABB:
	return (car.global_transform.affine_inverse() * part.global_transform) * part.get_aabb()
