extends SceneTree
## Run with godot --headless --fixed-fps 60 --script res://tests/recovery_route.gd
## Pass -- 2 --winch-only to stop after the first pickup, before the delivery drive.
## Pass -- --verify-reopen in the same test profile after completing both deliveries from a fresh profile.

func _initialize() -> void:
	call_deferred("check_route")

func check_route() -> void:
	# Seed 2 puts a pedestrian near the station driveway during the second delivery.
	var scenario_seed := 2
	var arguments := OS.get_cmdline_user_args()
	if arguments == PackedStringArray(["--verify-reopen"]):
		verify_reopened_route()
		return
	var winch_only := arguments.has("--winch-only")
	if winch_only:
		arguments.remove_at(arguments.find("--winch-only"))
	if not arguments.is_empty():
		if arguments.size() != 1 or not arguments[0].is_valid_int():
			printerr("Pass one integer seed after --")
			quit(1)
			return
		scenario_seed = arguments[0].to_int()
	seed(scenario_seed)
	print("Recovery route seed: ", scenario_seed)
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	game._on_vehicle_selected(game.RECOVERY)
	game.gentle_driving = true
	game.allow_crashes = true
	game.allow_red_lights = false
	game.start_button.pressed.emit()
	for label in ["Flatbed", "Locker door panel", "Headboard crossbeam"]:
		var panel := game.vehicle_model.find_child(label, true, false) as MeshInstance3D
		var finish := panel.get_active_material(0) as StandardMaterial3D if panel else null
		if not finish or finish.metallic != 0.0 or finish.detail_enabled or not finish.normal_enabled \
				or not finish.normal_texture or not finish.roughness_texture:
			printerr("Missing recovery enamel on ", label)
			quit(1)
			return
	game.phone.open_button.pressed.emit()
	game.phone.take_job.pressed.emit()
	var starting_balance: int = game.wallet
	var starting_points: int = game.delivery_points
	if not drive_to_pickup(game):
		quit(1)
		return
	var pickup: Vector3 = game.ambulance.position
	game._save_checkpoint()
	await retire_scene(game)
	game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	game._resume_road_checkpoint()
	if game.vehicle_index != game.RECOVERY or game.free_drive or game.recovery_leg != 0 \
			or not game.ambulance.position.is_equal_approx(pickup) or not game.casualty.visible \
			or game.casualty.get_parent() != game or game.wallet != starting_balance:
		printerr("Recovery did not resume at the uncompleted pickup")
		quit(1)
		return
	for leg in 4:
		var loading := leg % 2 == 0
		if game.bonnet_smoke.emitting != (leg == 0) or game.loose_wheel.visible != (leg == 2):
			printerr("Wrong breakdown at leg ", leg)
			quit(1)
			return
		if not loading and (game.casualty.get_parent() != game.ambulance or game.SERVICE_STOPS[leg] != game.STATION_DROP):
			printerr("Tow truck must carry its load to the station")
			quit(1)
			return
		if loading:
			if leg == 2 and not drive_to_pickup(game):
				quit(1)
				return
			game.speed = 2
			game._update_arrival(game.HELP_DURATION)
			if game.recovery_leg != leg:
				printerr("Recovery advanced while moving")
				quit(1)
				return
			game.speed = 0
			game._update_arrival(game.HELP_DURATION)
			assert(game.recovery_leg == leg and game.recovery_cable.visible)
			assert(game.casualty_wheels.size() == 4)
			var pull_start: Vector3 = game.casualty.global_position
			var deck: Node3D = game._recovery_deck()
			var deck_edge: Vector3 = deck.to_global(Vector3(0,0,-game.RECOVERY_DECK_EDGE))
			game.sound_on = true
			game._advance_recovery_pull(.2)
			game.vehicle_audio.update(game, .016)
			var tool: AudioStreamPlayer3D = game.vehicle_audio.recovery_tool
			assert(tool.playing and tool.stream == game.vehicle_audio.loop("res://audio/excavator_hydraulics.wav"))
			assert(tool.global_position.is_equal_approx(deck.global_position))
			assert(deck.to_global(Vector3(0,0,-game.RECOVERY_DECK_EDGE)).y < deck_edge.y-.15)
			assert(game.casualty.global_position.distance_to(pull_start) < .15)
			var waiting_pose: Transform3D = game.casualty.global_transform
			var waiting_wheels := casualty_wheel_angles(game)
			game._advance_recovery_pull(.175)
			assert(game.casualty.global_transform.is_equal_approx(waiting_pose),
				"The casualty must stay still while the deck tilts.")
			assert(casualty_wheel_angles(game) == waiting_wheels)
			assert(not game.vehicle_audio.recovery_contact or not game.vehicle_audio.recovery_contact.playing)
			game._advance_recovery_pull(.625)
			var contact: AudioStreamPlayer3D = game.vehicle_audio.recovery_contact
			assert(contact.playing and contact.stream == preload("res://audio/winch_tension.wav"))
			assert(contact.global_position.is_equal_approx(game.casualty.to_global(Vector3(0, .46, 1.85))))
			contact.stop()
			game.vehicle_audio.update(game, .016)
			assert(tool.playing and tool.stream == game.vehicle_audio.loop("res://audio/recovery_winch.wav"))
			assert(tool.global_position.distance_to(deck.to_global(Vector3(.102, .132, 2.045))) < .001)
			_check_winch(game, deck)
			assert(absf(deck.rotation.x) > .25)
			var ramp := game.ambulance.get_node("LoadingRamp") as Node3D
			var hinge := deck.to_global(Vector3(0, -.077, -game.RECOVERY_DECK_EDGE))
			assert(ramp.visible and ramp.global_position.distance_to(hinge) < .001)
			var ramp_foot := ramp.to_global(Vector3(0, 0, 2.34))
			var underlift := game.vehicle_model.get_node("RetractingWheelLift") as Node3D
			var lift_bounds: AABB = (game.ambulance.global_transform.affine_inverse() * underlift.global_transform) * game._model_bounds(underlift, underlift)
			assert(lift_bounds.end.z < ramp.position.z, "The folded wheel lift must retract clear of the ramp.")
			var road_height: float = game._surface_height(ramp_foot.x, ramp_foot.z)
			assert(absf(ramp_foot.y - road_height) < .05,
				"Winching ramp does not reach the road: gap %.3f m" % (ramp_foot.y - road_height))
			var displacement: Vector3 = game.casualty.global_position - pull_start
			var travel := Vector2(displacement.x, displacement.z).length()
			assert(travel > .1)
			for wheel: Node3D in game.casualty_wheels:
				var tread_motion := wheel.global_basis.x.cross(Vector3.DOWN).dot(displacement)
				assert(tread_motion * wheel.rotation.x < 0.0)
				assert(is_equal_approx(absf(wheel.rotation.x) * float(wheel.get_meta("radius")), travel))
			if leg == 0:
				var wheel_angles := casualty_wheel_angles(game)
				var hooked_pose: Transform3D = game.casualty.global_transform
				game._save_checkpoint()
				await retire_scene(game)
				game = load("res://main.tscn").instantiate()
				root.add_child(game)
				game.set_process(false)
				game._resume_road_checkpoint()
				assert(game.recovery_leg == 0 and game.recovery_cable.visible)
				_check_winch(game, game._recovery_deck())
				assert(game.casualty.get_parent() == game and game.casualty.global_transform.is_equal_approx(hooked_pose))
				for index in game.casualty_wheels.size():
					assert(is_equal_approx(game.casualty_wheels[index].rotation.x,wheel_angles[index]))
				assert(is_equal_approx(game.recovery_pull_elapsed, 1.001))
				assert(game.arrival_progress.is_visible_in_tree() and not game.seat_button.is_visible_in_tree())
				assert(is_equal_approx(game.arrival_progress.value, game.recovery_pull_elapsed))
				assert(is_equal_approx(game.arrival_progress.max_value, game.RECOVERY_PULL_SECONDS))
				assert(game.wallet == starting_balance)
			game.sound_on = true
			game._advance_recovery_pull(1.05)
			assert(not game.vehicle_audio.recovery_contact or not game.vehicle_audio.recovery_contact.playing)
			var ramp_start: Vector3 = game.casualty.global_position
			var ramp_angles := casualty_wheel_angles(game)
			game._advance_recovery_pull(.08)
			var ramp_motion: Vector3 = game.casualty.global_position - ramp_start
			assert(ramp_motion.length() > .01)
			for index in game.casualty_wheels.size():
				var wheel: Node3D = game.casualty_wheels[index]
				var tread := wheel.global_basis.x.cross(Vector3.DOWN).dot(ramp_motion)
				assert(tread * (wheel.rotation.x - ramp_angles[index]) < 0.0)
			game._advance_recovery_pull(game.RECOVERY_PULL_SECONDS)
			game.vehicle_audio.update(game, .016)
			assert(not game.vehicle_audio.recovery_tool or not game.vehicle_audio.recovery_tool.playing)
			contact = game.vehicle_audio.recovery_contact
			assert(contact.playing and contact.stream == preload("res://audio/flatbed_lock.wav"))
			assert(contact.global_position.is_equal_approx(game._recovery_deck().global_position))
			contact.stop()
			var destination: Vector3 = game._mission_destination()
			assert(Vector2(destination.x, destination.z).is_equal_approx(Vector2(game.STATION_DROP.x, game.STATION_DROP.z)),
				"Loading must switch the destination to the workshop.")
			var has_delivery_arrow := false
			for arrow: Node3D in game.route_arrows:
				has_delivery_arrow = has_delivery_arrow or arrow.visible
			assert(has_delivery_arrow, "Loading must immediately show a route away from the pickup.")
			assert(not game.recovery_cable.visible and not game.ambulance.get_node("LoadingRamp").visible)
			var lowered: Node3D = game._recovery_deck()
			assert(lowered.get_node("Short stowed winch cable").visible)
			assert(lowered.get_node("HookAssembly").position.distance_to(Vector3(0, .068, 1.699)) < .001)
			assert(is_zero_approx(game._recovery_deck().rotation.x))
			var bed := game.vehicle_model.find_child("Flatbed", true, false) as MeshInstance3D
			var bed_bounds: AABB = (game.ambulance.global_transform.affine_inverse() * bed.global_transform) * bed.get_aabb()
			var load_bounds := AABB()
			var world_to_truck: Transform3D = game.ambulance.global_transform.affine_inverse()
			for part: MeshInstance3D in game.casualty.find_children("*", "MeshInstance3D", true, false):
				if not part.is_visible_in_tree():
					continue
				var bounds := (world_to_truck * part.global_transform) * part.get_aabb()
				load_bounds = load_bounds.merge(bounds) if load_bounds.has_volume() else bounds
			assert(absf(bed_bounds.size.z - 5.12) < .02)
			assert(load_bounds.position.z >= bed_bounds.position.z and load_bounds.end.z <= bed_bounds.end.z,
				"Loaded body bounds %s exceed flatbed bounds %s." % [load_bounds, bed_bounds])
			if winch_only:
				assert(game.recovery_leg == 1 and game.casualty.get_parent() == game.ambulance)
				assert(game.wallet == starting_balance)
				print("Ramp ground contact, winching, save restoration and loaded flatbed verified.")
				game._finish_quit(false)
				return
		else:
			if not drive_to_station(game, leg):
				quit(1)
				return
		if game.delivery_points != starting_points + 20*floori((leg+1)/2.0) or game.recovery_leg != leg+1 or game.wallet != starting_balance + 20*floori((leg+1)/2.0):
			printerr("Recovery leg %d ended at leg %d, position %s, speed %.2f, balance %d, status %s" % [
				leg, game.recovery_leg, game.ambulance.position, game.speed, game.wallet, game.status_label.text])
			quit(1)
			return
		if leg == 0:
			var saved_position: Vector3 = game.ambulance.position
			await retire_scene(game)
			game = load("res://main.tscn").instantiate()
			root.add_child(game)
			game.set_process(false)
			game._resume_road_checkpoint()
			if game.free_drive or game.vehicle_index != game.RECOVERY or not game.ambulance.position.is_equal_approx(saved_position) or game.casualty.get_parent() != game.ambulance:
				printerr("Loaded tow truck did not resume at pickup")
				quit(1)
				return
		if not loading and not game.phone.messages.has("Recovery complete. You earned 20 points and 20 coins."):
			printerr("Missing delivery receipt")
			quit(1)
			return
		if not loading:
			print("Recovery delivery leg ", leg, " completed with its receipt and reward.")
	if game.phone.messages.count("Recovery complete. You earned 20 points and 20 coins.") != 2:
		printerr("Expected one receipt per delivered car")
		quit(1)
		return
	game.ambulance.position = game._mission_destination()
	game.speed = 0
	game._help_at_target()
	game._advance_recovery_pull(game.RECOVERY_PULL_SECONDS)
	print("Next recovery round saved. Reopening the loaded flatbed.")
	await retire_scene(game)
	game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	game._resume_road_checkpoint()
	if game.recovery_leg != 5 or game.casualty.get_parent() != game.ambulance:
		printerr("Could not resume the next round with a car on the flatbed")
		quit(1)
		return
	print("Next recovery round restored. Reopening to verify the score and wallet.")
	var expected_score: int = starting_points + 40 + game.foot_quest_points + game.collected_stars.size() * game.POINTS_PER_STAR
	await retire_scene(game)
	var reopened = load("res://main.tscn").instantiate()
	root.add_child(reopened)
	reopened._start_game()
	var score_text: String = reopened.tr_n("★ %d point", "★ %d points", expected_score) % expected_score
	if reopened.delivery_points != starting_points + 40 or reopened.wallet != starting_balance + 40 or not reopened.wallet_label.text.begins_with(score_text):
		printerr("Recovery rewards were not restored in the player's score and wallet")
		quit(1)
		return
	print("Both deliveries paid once. The score and wallet were restored after reopening.")
	reopened._finish_quit(false)

func verify_reopened_route() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	game._resume_road_checkpoint()
	var score: int = 40 + game.foot_quest_points + game.collected_stars.size() * game.POINTS_PER_STAR
	var score_text: String = game.tr_n("★ %d point", "★ %d points", score) % score
	if game.vehicle_index != game.RECOVERY or game.recovery_leg != 5 \
			or game.casualty.get_parent() != game.ambulance \
			or game.wallet != 40 or game.delivery_points != 40 \
			or game.phone.delivery_receipts.count(game.phone.RECOVERY_RECEIPT) != 2 \
			or not game.wallet_label.text.begins_with(score_text):
		printerr("A fresh process did not restore the loaded flatbed, two receipts and both rewards.")
		quit(1)
		return
	print("A fresh process restored the loaded flatbed, 40 coins, 40 delivery points and exactly two receipts.")
	game._finish_quit(false)

func retire_scene(game: Node) -> void:
	for player in game.find_children("*", "AudioStreamPlayer", true, false):
		player.stop()
	for player in game.find_children("*", "AudioStreamPlayer3D", true, false):
		player.stop()
	game.queue_free()
	await process_frame

func drive_to_pickup(game: Node) -> bool:
	const STEP := 1.0 / 60.0
	var car: Node3D = game.ambulance
	var pickup: Vector3 = game._mission_destination()
	var target := Vector3.INF
	var last_progress := car.position
	var stuck_frames := 0
	var yielding_until := -1
	var yield_origin := Vector3.INF
	for frame in 15000:
		if frame < yielding_until:
			game.mouse_steering = 0
			game.mouse_gas = false
			game.mouse_brake = yielding_until - frame in range(50, 115)
			if game.speed < -.1 and target.is_finite():
				# Point the nose back toward the lane while making room in reverse.
				var toward_lane := target - car.position
				toward_lane.y = 0.0
				var correction := (-car.basis.z).signed_angle_to(toward_lane.normalized(), Vector3.UP)
				game.mouse_steering = clampf(correction * 2.4, -1.0, 1.0)
			game._process(STEP)
			continue
		if frame % 12 == 0:
			game._update_route_arrows()
			target = Vector3.INF
			for arrow: Node3D in game.route_arrows:
				if arrow.visible:
					target = arrow.position
					break
		var distance := car.position.distance_to(pickup)
		var heading := -car.global_basis.z
		var aim := target if target.is_finite() and distance > 6.0 else pickup
		var direction := aim - car.position
		direction.y = 0.0
		var error := heading.signed_angle_to(direction.normalized(), Vector3.UP)
		game.mouse_steering = clampf(-error * 2.4, -1.0, 1.0)
		var stopping := distance < 1.05
		var desired_speed := minf(lerpf(5.5, 1.6, clampf(absf(error) * 2.1, 0.0, 1.0)), maxf(distance * .45, .8))
		game.mouse_gas = not stopping and game.speed < desired_speed
		game.mouse_brake = stopping and game.speed > .06
		game._process(STEP)
		if stopping and absf(game.speed) <= .06 and game._at_target():
			game.mouse_brake = false
			game.mouse_steering = 0
			print("Recovery reached pickup leg ", game.recovery_leg, " with traffic active.")
			return true
		if car.position.distance_to(last_progress) > .3:
			last_progress = car.position
			stuck_frames = 0
		else:
			stuck_frames += 1
			if stuck_frames == 12 * 60 and car.position.distance_to(yield_origin) >= 5.0:
				yield_origin = car.position
				yielding_until = frame + 145
				stuck_frames = 0
				print("Recovery gave way en route to pickup near ", car.position)
			elif stuck_frames >= 24 * 60:
				break
	report_traffic_blockers(game, car.position)
	printerr("Recovery could not reach its pickup at ", pickup, " from ", car.position, " aiming at ", target)
	return false

func drive_to_station(game: Node, leg: int) -> bool:
	var origin: Vector3 = game.ambulance.position
	var forward: Vector3 = -game.ambulance.basis.z
	var goal := Vector2(game.STATION_DROP.x, game.STATION_DROP.z)
	var route := Curve2D.new()
	var start := Vector2(origin.x, origin.z)
	var heading := Vector2(forward.x, forward.z)
	game.navigator.remaining_lane.clear()
	var points: PackedVector2Array = game.navigator.driving_path(start, goal, heading, true)
	for point in points:
		route.add_point(point)
	# Aim five metres ahead on the route as the live traffic simulation advances.
	var last_position := Vector2(origin.x, origin.z)
	var stopped_frames := 0
	var reverse_frames := 0
	var last_yield := Vector2.INF
	var yields := 0
	var loaded_wheels: Array[Basis] = []
	for wheel: Node3D in game.casualty_wheels:
		loaded_wheels.append(wheel.basis)
	for frame in 4800:
		var position := Vector2(game.ambulance.position.x, game.ambulance.position.z)
		if reverse_frames == 0 and yields < 4:
			stopped_frames = stopped_frames + 1 if position.distance_to(last_position) < .005 else 0
			if stopped_frames >= 160 and position.distance_to(last_yield) >= 5.0:
				last_yield = position
				yields += 1
				stopped_frames = 0
				reverse_frames = 85
				print("Recovery yielded near ", position)
		last_position = position
		if reverse_frames > 0:
			# Brake, release the pedal, then press again to engage reverse.
			for action in ["ui_right", "ui_left", "ui_up"]:
				Input.action_release(action)
			game.mouse_brake = reverse_frames > 77 or reverse_frames in range(13, 76)
			game._process(.05)
			if not verify_loaded_wheels(game, loaded_wheels):
				return false
			reverse_frames -= 1
			continue
		var target := route.sample_baked(minf(route.get_closest_offset(position) + 5, route.get_baked_length()))
		if frame % 600 == 0:
			print("Recovery delivery leg ", leg, " at simulation second ", frame * .05,
				": position ", position, ", target ", target, ", speed ", game.speed)
		forward = -game.ambulance.basis.z
		var angle := Vector2(forward.x, forward.z).angle_to(position.direction_to(target))
		Input.action_press("ui_right", clampf(angle * 2.6, 0, 1))
		Input.action_press("ui_left", clampf(-angle * 2.6, 0, 1))
		game.mouse_brake = position.distance_to(goal) < 1.7
		Input.action_press("ui_up", 0 if game.mouse_brake else (.40 if leg == 3 else .65))
		game._process(.05)
		if game.recovery_leg != leg:
			break
		if not verify_loaded_wheels(game, loaded_wheels):
			return false
	for action in ["ui_right", "ui_left", "ui_up"]:
		Input.action_release(action)
	game.mouse_brake = false
	if game.recovery_leg == leg:
		var actor: Node3D = game.ambulance
		var point := Vector2(actor.position.x, actor.position.z)
		var aim := route.sample_baked(minf(route.get_closest_offset(point) + 5.0, route.get_baked_length()))
		printerr("Loaded tow truck stalled at ", actor.position, " aiming at ", aim)
		report_traffic_blockers(game, actor.position)
	return game.recovery_leg != leg

func report_traffic_blockers(game: Node, position: Vector3) -> void:
	var car: Node3D = game.ambulance
	var forward := -car.basis.z
	var parked: Array[AABB] = game._visible_parked_bounds()
	print("Stalled recovery state: heading ", forward, " speed ", game.speed,
		" signal gap ", game.street_signals.red_clearance(position, forward, game.front_reach),
		" junction gap ", game.street_signals.junction_queue_gap(position, forward, game.front_reach,
			game.front_reach + game.rear_reach, game.player_half_size.x,
			game._junction_vehicle_obstacles(car, parked)),
		" rail gap ", game.street_signals.road_rail_clearance(position, forward, game.front_reach, game.tram.rail_bounds()))
	for item: Dictionary in game.traffic_data:
		if item.actor.position.distance_to(position) < 26.0:
			var actor: Node3D = item.actor
			var heading := -actor.basis.z
			var contact: Vector3 = game._traffic_body_contact(position - actor.position, forward,
				car.basis, game.player_half_size, actor.basis, Vector2(item.width, item.length))
			if contact.is_finite():
				print("Recovery traffic contact within one metre: ", actor.position, " distance ", contact.y)
			print("Traffic near stalled recovery: ", actor.position, " speed ", item.speed,
				" heading ", heading, " model ", item.model.scene_file_path,
				" signal gap ", game.street_signals.red_clearance(actor.position, heading, item.length),
				" junction gap ", game.street_signals.junction_queue_gap(actor.position, heading,
					item.length, 2.0 * item.length, item.width,
					game._junction_vehicle_obstacles(actor, parked), item.route, item.distance, item.get("emergency", false)),
				" rail gap ", game.street_signals.road_rail_clearance(actor.position, heading, item.length, game.tram.rail_bounds()),
				" yield offset ", item.get("yield_offset", 0.0))
			for obstacle: AABB in game._junction_vehicle_obstacles(actor, parked):
				var blocker: Array[AABB] = [obstacle]
				var gap: float = game.street_signals.junction_queue_gap(actor.position, heading,
					item.length, 2.0 * item.length, item.width, blocker, item.route, item.distance, item.get("emergency", false))
				if gap > .5:
					continue
				for other: Dictionary in game.traffic_data:
					if game._traffic_bounds(other) == obstacle:
						print("Junction blocker: ", other.model.scene_file_path, " ", other.actor.position,
							" speed ", other.speed, " heading ", -other.actor.basis.z)
				print("Junction blocker bounds: ", obstacle, " gap ", gap)
			for other: Dictionary in game.traffic_data:
				if other.actor == actor:
					continue
				var gap: float = game._forward_traffic_gap(actor.transform, item.length, item.width,
					other.actor.position, Vector2(other.width, other.length), other.actor.basis)
				if gap < 2.0:
					print("Nearby traffic blocker: ", other.actor.position, " gap ", gap, " speed ", other.speed)
			for entry: Dictionary in game.walker_data:
				var person: Node3D = entry.actor
				if person.visible and game._forward_traffic_gap(actor.transform, item.length, item.width,
						person.position, Vector2(.45, .45)) < 2.0:
					print("Nearby pedestrian blocker: ", person.name, " at ", person.position)

func casualty_wheel_angles(game: Node) -> PackedFloat64Array:
	var angles := PackedFloat64Array()
	for wheel: Node3D in game.casualty_wheels:
		angles.append(wheel.rotation.x)
	return angles

func verify_loaded_wheels(game: Node, loaded_wheels: Array[Basis]) -> bool:
	for i in loaded_wheels.size():
		if not game.casualty_wheels[i].basis.is_equal_approx(loaded_wheels[i]):
			printerr("Cargo wheel ", i, " rotated while the car was on the flatbed")
			return false
	return true

func _check_winch(game: Node3D, deck: Node3D) -> void:
	var hook := deck.get_node("HookAssembly") as Node3D
	var sleeve := hook.get_node("Winch cable swage") as MeshInstance3D
	var cable: MeshInstance3D = game.recovery_cable
	assert(deck.has_node("Cable guide saddle") and hook.has_node("Recovery hook safety latch"))
	assert(hook.has_node("Stowed recovery hook") and not deck.get_node("Short stowed winch cable").visible)
	assert(hook.global_position.distance_to(game.casualty.to_global(Vector3(0, .46, 1.85))) < .001)
	var exit := deck.to_local(cable.to_global(Vector3.BACK * .5))
	assert(exit.distance_to(Vector3(.102, .132, 2.045)) < .001)
	assert(sleeve.get_aabb().has_point(sleeve.to_local(cable.get_node("ToHook").to_global(Vector3.FORWARD * .5))))
