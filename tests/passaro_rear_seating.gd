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
	game._change_mission_vehicle(game.FAMILY_ESTATE)
	game._load_vehicle_model()
	await process_frame
	game._refresh_ui()
	# Exercise the free-drive path with a reproducible group of back-seat riders.
	var group: Node3D
	for shot in range(64):
		var previous: Node = game.vehicle_model.get_node_or_null("FreeDrivePassengers")
		if previous:
			previous.free()
		game.traffic_occupant_random.seed = shot
		game._sync_player_passengers()
		group = game.vehicle_model.get_node("FreeDrivePassengers")
		if group.find_children("Passaro rear legs", "Node3D", true, false).size() == 3:
			break
	var rear_poses := group.find_children("Passaro rear legs", "Node3D", true, false)
	if rear_poses.size() != 3:
		push_error("No seeded free-drive session seated three rear passengers.")
		quit(1)
		return
	var model: Node3D = game.vehicle_model
	var louvres := model.find_children("Rear ventilation louvre*", "MeshInstance3D", true, false)
	if louvres.size() != 8:
		push_error("Expected four louvres in each rear vent.")
		quit(1)
		return
	var ventilation := bounds(game.ambulance, model.find_child("Rear ventilation console housing", true, false))
	for part in model.find_children("Rear ventilation*", "MeshInstance3D", true, false):
		ventilation = ventilation.merge(bounds(game.ambulance, part))
	var ok := true
	var middle_seen := false
	for pose in rear_poses:
		var rider: Node3D = pose.get_parent()
		var car: Node3D = game.ambulance
		var head := bounds(car, rider.get_node("Face")).merge(bounds(car, rider.get_node("Hair")))
		var roof := game.vehicle_model.find_child("Long estate roof and pillars",true,false) as MeshInstance3D
		var roof_height := INF
		var faces := roof.mesh.get_faces()
		for point in [head.get_center(), head.get_center() + Vector3(.06,0,.06), head.get_center() + Vector3(-.06,0,.06)]:
			var start := roof.to_local(car.to_global(Vector3(point.x,head.end.y,point.z)))
			var end := roof.to_local(car.to_global(Vector3(point.x,1.60,point.z)))
			for i in range(0,faces.size(),3):
				var hit: Variant = Geometry3D.segment_intersects_triangle(start,end,faces[i],faces[i+1],faces[i+2])
				if hit != null:
					roof_height = minf(roof_height,car.to_local(roof.to_global(hit)).y)
		var gap := INF
		var central := absf(head.get_center().x) < .1
		middle_seen = middle_seen or central
		var tunnel := bounds(car, game.vehicle_model.find_child("Centre tunnel housing", true, false))
		var tunnel_gap := INF
		var console_gap := INF
		var boot_floor := INF
		var carpet := bounds(car, game.vehicle_model.find_child("Passenger compartment carpet", true, false))
		for boot in rider.find_children("* boot", "MeshInstance3D", true, false):
			var shoe := bounds(car,boot)
			boot_floor = minf(boot_floor, shoe.position.y - carpet.end.y)
			if central:
				tunnel_gap = minf(tunnel_gap, maxf(shoe.position.x-tunnel.end.x, tunnel.position.x-shoe.end.x))
		for part in game.vehicle_model.find_children("Front seat reclining shell*", "MeshInstance3D", true, false):
			var seat := bounds(car,part)
			if absf(seat.get_center().x-head.get_center().x) > .1:
				continue
			for leg in rider.get_node("Passaro rear legs").get_children():
				gap = minf(gap,bounds(car,leg).position.z - seat.end.z)
		if central:
			for leg in pose.get_children():
				console_gap = minf(console_gap, triangle_gap_to_console(car, leg, ventilation))
		var head_gap := roof_height - head.end.y
		var cushion_gap := INF
		var hip := car.to_local(rider.to_global(Vector3(0,.66,0)))
		for part in game.vehicle_model.find_children("Rear bench cushion insert*", "MeshInstance3D", true, false):
			var cushion := bounds(car,part)
			if absf(cushion.get_center().x-head.get_center().x) < .1:
				cushion_gap = hip.y - cushion.end.y
		print("REAR ",rider.name," head=",head_gap," legs and boots=",gap," cushion=",cushion_gap," boot floor=",boot_floor," tunnel clearance=",tunnel_gap," vent clearance=",console_gap)
		ok = ok and is_finite(head_gap) and head_gap > .04 and (central or is_finite(gap) and gap > .015) and boot_floor > -.01 and boot_floor < .06 and absf(cushion_gap) < .011 and (not central or tunnel_gap > .015 and console_gap > .015)
	if not ok or not middle_seen:
		quit(1)
		return
	print("PASS: All three Passaro rear seats")
	game._finish_quit(false)

func bounds(car: Node3D, part: MeshInstance3D) -> AABB:
	return (car.global_transform.affine_inverse() * part.global_transform) * part.get_aabb()


func triangle_gap_to_console(car: Node3D, limb: MeshInstance3D, console: AABB) -> float:
	var to_car := car.global_transform.affine_inverse() * limb.global_transform
	var faces := limb.mesh.get_faces()
	var gap := INF
	for index in range(0, faces.size(), 3):
		var triangle := AABB(to_car * faces[index], Vector3.ZERO)
		triangle = triangle.expand(to_car * faces[index + 1]).expand(to_car * faces[index + 2])
		if triangle.end.x >= console.position.x and triangle.position.x <= console.end.x \
				and triangle.end.y >= console.position.y and triangle.position.y <= console.end.y:
			gap = minf(gap, triangle.position.z - console.end.z)
	return gap
