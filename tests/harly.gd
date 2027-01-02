extends SceneTree

func _initialize() -> void:
	call_deferred("check_harly")

func check_harly() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	var index: int = game.HARLY
	if game.vehicle_selector.get_child(index).text != "Cruiser motorcycle":
		printerr("Missing Harly Dundersson from the vehicle selector")
		quit(1)
		return
	for choose_alma in [false,true]:
		game.mode = "menu"
		game.play_as_alma = choose_alma
		game._apply_player_appearance()
		game.vehicle_selector.get_child(index).pressed.emit()
		game._start_game()
		game.set_process(false)
		var model: Node3D = game.vehicle_model
		var seat := model.find_child("Saddle leather", true, false) as MeshInstance3D
		var piping := seat.get_node("Saddle piping") as MeshInstance3D
		var parked := game.parked_cars[index].find_child("Saddle piping", true, false) as MeshInstance3D
		assert(parked.mesh == piping.mesh and piping.visibility_range_end == 12.0)
		assert(piping.get_aabb().size.z >= seat.get_aabb().size.z - .01)
		assert(seat.get_active_material(0).detail_normal != null)
		var tire := model.find_child("Road tire", true, false) as MeshInstance3D
		var dry := tire.get_active_material(0)
		game._show_mud(true)
		assert(tire.get_active_material(0).next_pass == game.mud_finish)
		game._show_mud(false)
		assert(tire.get_active_material(0) == dry)
		var who := "Alma" if choose_alma else "Axel"
		var portrait := game.road_driver.get_node("LocalPortrait") as MeshInstance3D
		if not game.moped_pose.is_visible_in_tree() or game.player_wheels.size() != 2 \
				or not portrait.visible or not portrait.mesh or portrait.mesh != game.local_portraits.meshes[who]:
			printerr("Expected the chosen character and two working wheels")
			quit(1)
			return
		for legacy in ["Face", "Hair", "AxelPortrait", "AlmaPortrait"]:
			assert(not game.road_driver.get_node(legacy).visible)
		var headwear := game.road_driver.get_node("Jacket/WeatherClothing") as Node3D
		assert(not headwear.get_node("Knit cap").visible and not headwear.get_node("Rain hat").visible)
		var cap := game.road_driver.find_child("SummerCap", true, false) as MeshInstance3D
		assert(not cap or not cap.visible)
		var signals = game.driven_turn_signals
		assert(signals.left.size() == 2 and signals.right.size() == 2)
		for lamp: MeshInstance3D in signals.left + signals.right:
			assert(String(lamp.get_parent().name).begins_with("Harly indicator lens"))
		signals.advance(-1.0, 0.0, false)
		assert(signals.left.all(func(lamp): return lamp.visible) and not signals.right.any(func(lamp): return lamp.visible))
		signals.advance(-1.0, .41, false)
		assert(not signals.left.any(func(lamp): return lamp.visible))
		signals.advance(1.0, 0.0, false)
		assert(signals.right.all(func(lamp): return lamp.visible) and not signals.left.any(func(lamp): return lamp.visible))
		signals.advance(0.0, 0.0, false)
		assert(not signals.right.any(func(lamp): return lamp.visible))
		var car: Node3D = game.ambulance
		var inverse := car.global_transform.affine_inverse()
		for i in 2:
			var suffix := "Left" if i == 0 else "Right"
			var grip: Node3D = model.find_child("Grip"+suffix,true,false)
			var hand: MeshInstance3D = game.moped_pose.hands[i]
			if hand.global_position.distance_to(grip.global_position) > .005 or (game.road_driver.to_local(hand.global_position).x < 0) != (i == 0):
				printerr("Rider's hand is on the wrong grip")
				quit(1)
				return
			var peg := model.find_child("Peg" + suffix, true, false) as Node3D
			var footrest := car.to_local(peg.to_global(Vector3.UP * .020))
			var shoe: MeshInstance3D = game.moped_pose.shoes[i]
			var sole := (inverse * shoe.global_transform) * shoe.get_aabb()
			if absf(sole.position.y - footrest.y) > .005 or footrest.z < sole.position.z or footrest.z > sole.end.z:
				printerr("Harly boot must rest on its footpeg")
				quit(1)
				return
		var face := game.road_driver.get_node("Face") as Node3D
		game.camera_button.pressed.emit()
		if not game.cockpit_view or game.camera.global_position.distance_to(face.to_global(Vector3(0, .0139, -.1073))) > .005:
			printerr("Harly camera must start at the chosen rider's eye position")
			quit(1)
			return
		game.camera_button.pressed.emit()

		assert(game.front_knuckles.size() == 1 and game.front_knuckles[0].name == "Harly fork")
		var wheels: Array[Node3D] = game.player_wheels
		var separation: float = absf(car.to_local(wheels[0].global_position).z - car.to_local(wheels[1].global_position).z)
		assert(absf(separation - 1.665) < .001)
		if DisplayServer.get_name() != "headless":
			game.time_mode = 2
			game.day_phase = .18
			game.weather.season_setting = 2
			game.weather.weather_setting = 1
			game.weather.tick(160)
			game._process(0)
			var initial := car.position
			car.position = Vector3(-389,game._surface_height(-389,2.35),2.35)
			var camera := Camera3D.new()
			root.add_child(camera)
			camera.current = true
			camera.fov = 34
			camera.position = car.to_global(Vector3(3.55,1.42,-2.61) if choose_alma else Vector3(4.15,1.12,1.25))
			camera.look_at(car.to_global(Vector3(0,.84,0)))
			for frame in 6: await process_frame
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png("user://harly-%s.png" % choose_alma)
			camera.free()
			car.position = initial
		for direction in [1,-1]:
			var previous := car.position
			game.mouse_gas = direction == 1
			game.mouse_brake = direction == -1
			game.speed = 0.0
			for frame in 64:
				var prior := car.position
				var angles := [wheels[0].rotation.x, wheels[1].rotation.x]
				game._process(1.0/60)
				for i in 2:
					var spin := angle_difference(angles[i], wheels[i].rotation.x)
					assert(absf(absf(spin) * float(wheels[i].get_meta("radius")) - prior.distance_to(car.position)) < .003)
			print("Harly rider Alma=", choose_alma, " travel ", car.position - previous)
			assert((car.position - previous).dot(-car.basis.z) * direction > .5)
		game.mouse_brake = false
		var rest: Array[Transform3D] = []
		var supports: Array = game.moped_pose.legs + game.moped_pose.shoes
		for part in supports:
			rest.append(part.transform)
		for steer in [-1,1]:
			game.speed = 0
			game.mouse_steering = steer
			for frame in 64:
				game._process(1.0/60)
				for i in supports.size():
					assert(supports[i].transform == rest[i], "Steering moved a leg or boot")
			assert(is_equal_approx(game.front_knuckles[0].rotation.y, -steer * deg_to_rad(33.0)))
			for i in 2:
				var grip := model.find_child("GripLeft" if i == 0 else "GripRight",true,false) as Node3D
				assert(game.moped_pose.hands[i].global_position.distance_to(grip.global_position) < .005)
				var axis := grip.global_basis * Vector3(.135, 0, -.082 if i == 0 else .082)
				var palm: MeshInstance3D = game.moped_pose.hands[i]
				assert(absf(palm.global_basis.x.normalized().dot(axis.normalized())) > .999)
				assert(palm.mesh.get_faces().size() <= 900 * 3)
				var cuff: MeshInstance3D = game.moped_pose.arms[i*2+1]
				assert(absf(cuff.global_basis.y.normalized().dot(axis.normalized())) < .70)
				assert(cuff.mesh.get_faces().size() <= 550 * 3)
		game.mouse_gas = false
		game.mouse_steering = 0
	print("Harly Dundersson passed")
	game._finish_quit(false, 0)
