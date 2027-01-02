extends SceneTree

func _initialize() -> void:
	call_deferred("check_dakota")

func check_dakota() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	var index: int = game.PUCH_DAKOTA
	if game.vehicle_selector.get_child(index).text != "Moped":
		printerr("Missing Pusch Dakotta from the vehicle selector")
		quit(1)
		return
	for choose_alma in [false,true]:
		game.mode = "menu"
		game.play_as_alma = choose_alma
		game._apply_player_appearance()
		game.vehicle_selector.get_child(index).pressed.emit()
		game._start_game()
		game.ambulance.position = Vector3(-389,game._surface_height(-389,2.35),2.35)
		var start: Vector3 = game.ambulance.position
		var model: Node3D = game.vehicle_model
		var who := "Alma" if choose_alma else "Axel"
		var portrait := game.road_driver.get_node("LocalPortrait") as MeshInstance3D
		if not game.moped_pose.is_visible_in_tree() or game.player_wheels.size() != 2 \
				or not portrait.visible or not portrait.mesh or portrait.mesh != game.local_portraits.meshes[who]:
			printerr("Expected the chosen character and two working wheels")
			quit(1)
			return
		for legacy in ["Face", "Hair", "AxelPortrait", "AlmaPortrait"]:
			assert(not game.road_driver.get_node(legacy).visible)
		var helmet: MeshInstance3D = game.moped_pose.get_node("Helmet")
		var hair: MeshInstance3D = game.road_driver.get_node("Hair")
		assert(helmet.is_visible_in_tree() and helmet.mesh.get_faces().size() <= 900*3)
		var hair_bounds: AABB = (helmet.global_transform.affine_inverse() * hair.global_transform) * hair.get_aabb()
		var clearance := helmet.get_aabb().end.y - hair_bounds.end.y
		assert(clearance > .005 and clearance < .06, "Check crown clearance")
		var headwear := game.road_driver.get_node("Jacket/WeatherClothing") as Node3D
		assert(not headwear.get_node("Knit cap").visible and not headwear.get_node("Rain hat").visible)
		var cap := game.road_driver.find_child("SummerCap", true, false) as MeshInstance3D
		assert(not cap or not cap.visible)
		var signals = game.driven_turn_signals
		assert(signals.left.size() == 2 and signals.right.size() == 2)
		for lamp: MeshInstance3D in signals.left + signals.right:
			assert(String(lamp.get_parent().name).begins_with("Dakota indicator lens"))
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
				printerr("Dakotta boot must rest on its footpeg")
				quit(1)
				return
		var face := game.road_driver.get_node("Face") as Node3D
		game.camera_button.pressed.emit()
		if not game.cockpit_view or game.camera.global_position.distance_to(face.to_global(Vector3(0, .0139, -.1073))) > .005:
			printerr("Dakotta camera must start at the chosen rider's eye position")
			quit(1)
			return
		game.camera_button.pressed.emit()

		game.mouse_gas = true
		var previous: Vector3
		for frame in 45:
			previous = game.ambulance.position
			game._process(1.0/60)
		game.mouse_gas = false
		var displacement: Vector3 = game.ambulance.position - previous
		var actual_kmh := Vector2(displacement.x, displacement.z).length() * 60.0 * 3.6
		var expected_angle := deg_to_rad(-252.0) * clampf(actual_kmh / 40.0, 0.0, 1.0)
		if actual_kmh <= 0.0 or not is_instance_valid(game.moped_speed_needle) or not is_equal_approx(game.moped_speed_needle.rotation.y, expected_angle):
			printerr("Speedometer did not follow the moped speed")
			quit(1)
			return
		var expected_hud_angle: float = 150.0 + 240.0 * actual_kmh / game.speedometer_range
		if not game.speedometer_needle.is_visible_in_tree() or game.speedometer_kmh != roundi(actual_kmh) or not is_equal_approx(game.speedometer_needle.rotation_degrees, expected_hud_angle):
			printerr("The left speedometer did not show measured moped speed")
			quit(1)
			return
		if game.speed < 1 or start.distance_to(game.ambulance.position) < .35 or absf(game.player_wheels[0].rotation.x) < .05:
			printerr("Dakota did not move with visible wheel rotation")
			quit(1)
			return
		var straight: float = game.ambulance.rotation.y
		Input.action_press("ui_right")
		game.mouse_gas = true
		for frame in 18:
			game._drive(1.0/60)
		Input.action_release("ui_right")
		game.mouse_gas = false
		if absf(angle_difference(straight, game.ambulance.rotation.y)) < .01:
			printerr("The rider cannot steer the Dakota")
			quit(1)
			return
		game.mouse_brake = true
		for frame in 30:
			game._process(1.0/60)
		if not is_zero_approx(game.speed) or not is_zero_approx(game.moped_speed_needle.rotation.y):
			printerr("Dakota failed to stop while braking")
			quit(1)
			return
		if game.speedometer_kmh != 0 or not is_equal_approx(game.speedometer_needle.rotation_degrees, 150.0):
			printerr("The left speedometer retained a reading after the moped stopped")
			quit(1)
			return
		var stopped_at: Vector3 = game.ambulance.position
		for frame in 15:
			game._process(1.0/60)
		if not stopped_at.is_equal_approx(game.ambulance.position):
			printerr("Holding the brake moved the stopped Dakota")
			quit(1)
			return
		game.mouse_brake = false
		game._change_seat()
		if game.speedometer_face.is_visible_in_tree():
			printerr("The left speedometer stayed visible after dismounting")
			quit(1)
			return
		if not game.walker.visible or not game.parked_cars[index].visible or game.road_driver.is_visible_in_tree():
			printerr("Dismount did not leave a parked moped")
			quit(1)
			return
		game._change_seat()
		if game.walker.visible or game.vehicle_index != index or not game.road_driver.is_visible_in_tree():
			printerr("Could not remount the parked moped")
			quit(1)
			return
	game.mode = "menu"
	game._on_vehicle_selected(0)
	game._start_game()
	game._change_seat()
	var parked_moped: Node3D = game.parked_cars[index]
	var approach := parked_moped.to_global(Vector3(.85,0,-.12))
	game.walker.position = Vector3(approach.x, game._foot_height(approach.x,approach.z), approach.z)
	game._change_seat()
	if game.vehicle_index != index or game.walker.visible or parked_moped.visible:
		printerr("The moped could not be picked up from its depot bay")
		quit(1)
		return
	if not game.speedometer_needle.is_visible_in_tree() or game.speedometer_kmh != 0 or not is_equal_approx(game.speedometer_needle.rotation_degrees, 150.0):
		printerr("The left speedometer must start at zero on the parked moped")
		quit(1)
		return
	for item in game.traffic_data:
		if item.has("rider"):
			var start: Vector3 = item.actor.position
			var pose: Node3D = item.rider.find_child("Helmet",true,false)
			game._update_traffic(.12)
			if pose and pose.is_visible_in_tree() and item.wheels.size() == 2 and start.distance_to(item.actor.position) > .1:
				print("Pusch Dakotta menu, Axel, Alma, grips, depot, brakes, wheels and NPC passed")
				game._finish_quit()
				return
	printerr("Missing moving Dakota with seated NPC rider")
	quit(1)
