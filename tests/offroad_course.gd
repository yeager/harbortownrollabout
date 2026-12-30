extends SceneTree
## Full laps with automatic heading. Propulsion, terrain and scoring stay live.

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	seed(634)
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	var course = game.monster_course
	for id in [game.MOTOCROSS, game.HUNTSMAN, game.TRAIL_BUGGY]:
		game.mode = "menu"
		game.vehicle_selector.get_child(game._road_card(id)).pressed.emit()
		game._start_game()
		game.gentle_driving = true
		var body: Node3D = game.ambulance
		assert(game.vehicle_index == id and course.can_start())
		assert(body.position.distance_to(course.STAGING) < .15)
		assert(not game._near_parked_vehicle(body.position, 2.5))
		assert(not game.phone.take_job.visible and game.phone.town_activity.visible)
		if id == game.MOTOCROSS:
			assert(game.moped_pose.is_visible_in_tree() and game.player_wheels.size() == 2)
			assert(game.front_knuckles.size() == 1 and game.player_brake_lens)
			assert(game.driven_turn_signals.left.size() == 2 and game.driven_turn_signals.right.size() == 2)
			for alma in [true, false]:
				game.play_as_alma = alma
				game._apply_player_appearance()
				game._refresh_ui()
				game._toggle_camera_view()
				game._update_camera(.016, true)
				var eye: Vector3 = game.road_driver.get_node("Face").to_global(Vector3(0,.0139,-.1073))
				assert(game.cockpit_view and not game.road_driver.visible and eye.distance_to(game.camera.global_position) < .001)
				game._toggle_camera_view()
				assert(game.moped_pose.is_visible_in_tree())
				for steer in [1.0, -1.0, 0.0]:
					game.steering = steer
					game.mouse_steering = steer
					game._drive(1.0/60)
					assert(is_equal_approx(game.front_knuckles[0].rotation.y, -game.steering * deg_to_rad(33)))
					for hand in 2:
						var grip: Node3D = game.moped_pose.grips[hand]
						assert(grip.global_position.distance_to(game.moped_pose.hands[hand].global_position) < .002)
		else:
			assert(game.player_wheels.size() == 4 and game.front_knuckles.size() == 2)
		course.start()
		assert(course.waiting_for_start())
		var before: int = game.wallet
		var progress := 7.0
		var jumps := 0
		var worst := 0.0
		Input.action_press("ui_up")
		for tick in 3600:
			var nearest := INF
			var distance := progress
			for i in range(-4, 9):
				var sample := progress + i * .25
				var frame: Transform3D = course.pose(sample)
				var line: Vector3 = course.to_global(frame.origin - frame.basis.x * 3.3)
				var error := Vector2(line.x,line.z).distance_squared_to(Vector2(body.position.x,body.position.z))
				if error < nearest:
					nearest = error
					distance = sample
			progress = distance
			var look: Transform3D = course.pose(progress + 2.7)
			var aim: Vector3 = course.to_global(look.origin - look.basis.x * 3.3) - body.position
			body.rotation.y = atan2(-aim.x, -aim.z)
			var previous := body.position
			var airborne: bool = game.bridge_jump_left > 0
			game._drive(1.0/60)
			course.advance(1.0/60, previous)
			if not airborne and game.bridge_jump_left > 0:
				jumps += 1
			if game.bridge_jump_left <= 0:
				for wheel: Node3D in game.player_wheels:
					var hub := wheel.global_position
					var gap: float = hub.y - wheel.get_meta("radius") - game._surface_height(hub.x, hub.z)
					worst = maxf(worst, absf(gap))
			if not course.race_active: break
		Input.action_release("ui_up")
		print("Course ", id, " gates ", course.next_gate, " jumps ", jumps, " worst contact gap ", worst)
		assert(not course.race_active and course.next_gate == course.GATE_COUNT)
		assert(jumps == course.RAMPS.size() and worst < .01)
		assert(game.wallet == before + course.PRIZE)
		assert(game.phone.delivery_receipt_vehicles.get(game.phone.delivery_receipts.size()-1) == game.VEHICLE_NAMES_ALL[id])
		game._refresh_dispatch()
		game.phone.town_activity.pressed.emit()
		var party = game.cushion_party
		assert(party.active)
		Input.action_press("ui_up")
		for tick in 900:
			var previous := body.position
			game._drive(1.0/60)
			party.advance(game, 1.0/60, previous)
			if not party.active: break
		Input.action_release("ui_up")
		assert(not party.active and party.rows_hit == 3 and absf(body.position.y - party.ground - 1.24) < .02)
		print("Cushion landing ", id, " at ", body.position)
	game._finish_quit(false)
