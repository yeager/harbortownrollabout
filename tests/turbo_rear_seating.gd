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
		var roof_height := INF
		var faces := roof.mesh.get_faces()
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
	game._finish_quit(false)

func bounds(car: Node3D, part: MeshInstance3D) -> AABB:
	return (car.global_transform.affine_inverse() * part.global_transform) * part.get_aabb()
