extends SceneTree

func _initialize() -> void:
	verify.call_deferred()

func verify() -> void:
	seed(74)
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	while not game.is_node_ready(): await process_frame
	game.set_process(false)
	game.set_physics_process(false)
	game._on_vehicle_selected(game.DUMPER)
	await game._start_game()
	game.set_process(false)
	game.set_physics_process(false)
	game.allow_red_lights = true
	for item in game.traffic_data: item.actor.hide()
	var rails: Array[AABB] = []
	for run in [1,-1,2,-2]:
		var sense := signi(run)
		var turning := absi(run) == 2
		var peak_joint := 0.0
		var outside := 0.0
		var x := 46.0 if sense == 1 else 104.0
		game.ambulance.transform = Transform3D(Basis(Vector3.UP,-sense*PI/2), Vector3(x,0,-48))
		var max_height := 0.0
		var worst_gap := 0.0
		var max_pitch := 0.0
		for i in 240:
			game.speed = 5.0
			game.steering = 0.0
			if turning and (i in range(35,75) or i in range(165,205)):
				game.steering = sense * .35 * cos(TAU * (i-35 if i < 100 else i-165)/20.0)
			game._drive_articulated_dumper(.05,rails)
			if game.speed == 0:
				print("BLOCK ",game.ambulance.position)
				break
			max_height = maxf(max_height,game.ambulance.position.y)
			max_pitch = maxf(max_pitch,absf(game.vehicle_model.global_basis.z.y))
			var rig: RefCounted = game.dumper_vehicle.rig
			outside = maxf(outside, projection_error(game.dumper_vehicle))
			if absf(game.vehicle_model.global_basis.z.y) > .25:
				peak_joint = maxf(peak_joint, absf(rig.steering_degrees))
			for role in rig.WHEEL_ROLES:
				var hub: Vector3 = rig.roles[role].global_position
				var clearance := INF
				for sample in range(-9,10):
					var dx := sample * .1
					var bottom := hub.y - sqrt(.951*.951 - dx*dx)
					clearance = minf(clearance, bottom - game._surface_height(hub.x+dx,hub.z))
				worst_gap = maxf(worst_gap,absf(clearance))
			if i in [55,105,185] and "--capture" in OS.get_cmdline_user_args():
				game.camera.global_position = game.ambulance.position + Vector3(0,5,-12 if game.ambulance.position.x > 85 else 12)
				game.camera.look_at(game.ambulance.position + Vector3.UP*2)
				await RenderingServer.frame_post_draw
				root.get_texture().get_image().save_png(OS.get_cache_dir().path_join("bridge-%d-%d.png" % [run,i]))
		print("AX40_BRIDGE ",run," joint ",peak_joint," ",game.ambulance.position," ",max_height," ",max_pitch," worst gap ",worst_gap)
		print("Projection error ", outside)
		if outside > .0001:
			quit(1)
			return
		if turning: assert(peak_joint > 5.0)
		assert(worst_gap < 0.02, "Wheel clearance exceeds 2 cm")
		assert(absf(game.ambulance.position.x-x)>59 and max_height>5.8 and max_pitch>.4)
	game._finish_quit(false)

func projection_error(vehicle: RefCounted) -> float:
	var error := 0.0
	for index in vehicle.collider.compound_bounds.size():
		var source: Dictionary = vehicle.collider.compound_bounds[index]
		var bounds: Dictionary = vehicle.traffic_bounds[index]
		var mount: Node3D = vehicle.rig.roles.front if source.frame == "front" else vehicle.model
		var local: Transform3D = vehicle.traffic_frame(bounds).affine_inverse() * mount.global_transform
		var box := AABB(source.center - source.half, source.half * 2)
		for corner in 8:
			var offset: Vector3 = (local * box.get_endpoint(corner)).abs() - bounds.half
			error = maxf(error, maxf(offset.x, offset.z))
	return error
