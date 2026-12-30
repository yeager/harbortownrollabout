extends SceneTree

func _initialize() -> void:
	call_deferred("check_contact")

func check_contact() -> void:
	var mass := preload("res://vehicles/mass.gd")
	var light := mass.contact_speeds(8,0,Vector3.RIGHT,Vector3.RIGHT,Vector3.RIGHT,1000,4000)
	var heavy := mass.contact_speeds(8,0,Vector3.RIGHT,Vector3.RIGHT,Vector3.RIGHT,4000,1000)
	var approaching := mass.contact_speeds(8,3,Vector3.RIGHT,Vector3.LEFT,Vector3.RIGHT,1000,4000)
	var separating := mass.contact_speeds(2,5,Vector3.RIGHT,Vector3.RIGHT,Vector3.RIGHT,1000,4000)
	if light.x >= heavy.x or light.y >= heavy.y or approaching.x >= light.x or separating != Vector2(2,5):
		printerr("Vehicle masses or direction ignored during contact")
		quit(1)
		return
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	# Keep exact XZ contacts at different heights, including repeated corners.
	var corner := AABB(Vector3(-101, 125, -51), Vector3.ONE)
	var edge := AABB(Vector3(-90, -250, -48), Vector3.ONE)
	var miss := AABB(Vector3(-89.999, 0, -48), Vector3.ONE)
	var sweep_candidates: Array[AABB] = [corner, miss, edge, corner]
	assert(game._sweep_obstacles(sweep_candidates, Rect2(-100, -50, 10, 5)) == [corner, edge, corner])
	assert(sweep_candidates == [corner, miss, edge, corner])
	# The turn query must preserve repeated hits and leave the trailer's source list intact.
	var first_hit := AABB(Vector3(-1.999, -1, 0), Vector3.ONE)
	var second_hit := AABB(Vector3(0, -1, 1.999), Vector3.ONE)
	var candidates: Array[AABB] = [
		AABB(Vector3(1, -1, 0), Vector3.ONE), first_hit,
		AABB(Vector3(0, -1, -2.999995), Vector3.ONE), second_hit, first_hit,
	]
	var kept: Array[AABB] = []
	var column: AABB = game._road_query_column(Rect2(-1, -2, 2, 4))
	game._append_turn_obstacles(kept, candidates, Vector3.ZERO, Vector2(1, 2), column)
	assert(kept == [first_hit, second_hit, first_hit] and candidates.size() == 5)
	_check_turn_filter(game)
	var crash_setting := game.find_child("AllowCrashes", true, false) as CheckButton
	if not game.allow_crashes or crash_setting == null or not crash_setting.button_pressed:
		printerr("A fresh profile must default to breakable traffic signals")
		quit(1)
		return
	for model: String in game.VEHICLE_SCENES_ALL:
		var kg: float = mass.KG.get(model.get_file().get_basename(), 0)
		if kg <= 0 or mass.road_response(kg, 75.0) >= mass.road_response(kg):
			printerr("Missing or ineffective mass for ", model)
			quit(1)
			return
	game._on_vehicle_selected(game.RECOVERY)
	game.ambulance.rotation.y = PI / 4
	var post_size := Vector3(.12, 2, .12)
	for side in [-1, 1]:
		for touches in [false, true]:
			var offset: float = game.player_half_size.x + (-.03 if touches else .30)
			var post_center: Vector3 = game.ambulance.to_global(Vector3(side * offset, 0, 0))
			var post := AABB(post_center - post_size * .5, post_size)
			var depth: float = game._vehicle_overlap_depth(post, game._player_extent(), game.ambulance.basis)
			if (depth > 0) != touches:
				printerr("Turned tow truck misclassified a post beside its body")
				quit(1)
				return
	# The outer boxes overlap, but the diagonal approach clears the other lane.
	var contact: Vector3 = game._traffic_body_contact(Vector3(-5.0, 0.0, 3.6), Vector3(.3, 0.0, .1),
		Basis.looking_at(Vector3(.95, 0.0, .31)), Vector2(1.3, 4.65),
		Basis.looking_at(Vector3.LEFT), Vector2(1.1, 2.4))
	if contact.is_finite():
		printerr("A diagonal tow truck hit a car that was clear in the other lane")
		quit(1)
		return
	var traffic_pose := Transform3D(Basis.looking_at(Vector3.RIGHT), Vector3.ZERO)
	var turning_truck := Transform3D(Basis.looking_at(Vector3(.8, 0, .6)), Vector3(.3, 0, 4.85))
	var turn_gap: float = game._moving_vehicle_gap(traffic_pose, Vector2(1.1, 2.4),
		turning_truck, Vector2(1.3, 4.65))
	if is_finite(turn_gap):
		printerr("Traffic waited for a car outside the turning lane")
		quit(1)
		return
	contact = game._traffic_body_contact(Vector3(-8.0, 0.0, 0.0), Vector3(2.0, 0.0, 0.0),
		Basis.looking_at(Vector3.RIGHT), Vector2(1.3, 4.65),
		Basis.looking_at(Vector3.LEFT), Vector2(1.1, 2.4))
	if not contact.is_equal_approx(Vector3(1.0, .475, 0.0)):
		printerr("A genuine bumper contact lost its time or contact normal")
		quit(1)
		return
	game._on_vehicle_selected(0) # Ambulance for the driving and braking checks.
	game._start_game()
	var other: Dictionary = game.traffic_data.front()
	game.traffic_data.clear()
	game.traffic_data.append(other)
	game.ambulance.rotation.y = -PI / 2
	game.ambulance.position = Vector3(-200, game._surface_height(-200, 0), 0)
	var transferred := false
	var start: Vector3 = game.ambulance.position
	var clearance: float = game._player_extent().x + other.length
	other.actor.rotation.y = -PI/2
	other.speed = 0.0
	other.actor.position = start + Vector3.RIGHT * (clearance + 1.0)
	game.mouse_gas = true
	# A removed car must not brake the player or absorb an impact. An
	# active car with only its distant visual model culled must still stop us.
	var rendered: bool = other.model.visible
	other.actor.hide()
	for crashes in [true, false]:
		game.allow_crashes = crashes
		game.ambulance.position = start
		game.speed = 8.0
		for frame in 15:
			game._drive(1.0 / 60.0)
		if other.speed > 0.0 or game.ambulance.position.x < start.x + 1.8:
			printerr("Inactive city car blocked the player, crashes=", crashes)
			quit(1)
			return
	game.ambulance.position = start
	game.allow_crashes = true
	other.actor.show()
	other.model.hide()
	game.speed = 8.0
	for frame in 30:
		game._drive(1.0 / 60.0)
		if other.speed > 0:
			var gap: float = other.actor.position.x - game.ambulance.position.x - clearance
			if gap >= -.001 and gap <= .03:
				transferred = other.speed > game.speed and game.speed < 8.0
			break
	other.model.visible = rendered
	if not transferred:
		printerr("Expected a bumper impact at contact distance")
		quit(1)
		return

	game.allow_crashes = false
	game.mouse_gas = false
	for direction in [1,-1]:
		game.ambulance.position = start
		game.speed = 0
		other.actor.position = start + Vector3.RIGHT * direction * (clearance + 1.0)
		var action := "ui_up" if direction == 1 else "ui_down"
		Input.action_press(action)
		for frame in 180:
			game._drive(1.0 / 60.0)
			var gap: float = (other.actor.position.x-game.ambulance.position.x)*direction-clearance
			if gap < .30 or game.speed*direction < 0:
				printerr("Assisted driving crossed the safety margin or rebounded")
				quit(1)
				return
		Input.action_release(action)
		var final_gap: float = absf(other.actor.position.x-game.ambulance.position.x)-clearance
		if absf(game.speed) > .01 or final_gap > .45:
			printerr("Assisted driving failed to approach and stop")
			quit(1)
			return
	# Start slightly inside the contact margin and reverse away from each obstacle.
	game.allow_crashes = true
	other.actor.position = start + Vector3.RIGHT * (clearance - .05)
	if not drive_clear(game, start):
		printerr("Could not reverse away from another vehicle")
		quit(1)
		return
	game.traffic_data.clear()
	var parked_car: Node3D = game.parked_cars[game.TAXI]
	var saved_pose := parked_car.transform
	parked_car.rotation.y = -PI / 2.0
	parked_car.position = start
	var parked_bounds: AABB = game._parked_bounds(game.TAXI)
	parked_car.position.x += start.x + game.front_reach - .05 - parked_bounds.position.x
	if game.limit_parked_vehicle_view:
		game.camera.global_position = parked_car.global_position + Vector3.BACK * 82.0
		game._update_parked_render_distance()
		if not game.culled_parked_layers.has(parked_car):
			printerr("The test needs the parked car beyond the Deck graphics range")
			quit(1)
			return
	if not drive_clear(game, start):
		printerr("Could not reverse away from a parked car")
		quit(1)
		return
	parked_car.transform = saved_pose
	for crashes in [true, false]:
		game.allow_crashes = crashes
		var front_barrier := AABB(start + Vector3(game.front_reach - .05, -.2, -1.2), Vector3(.3, .8, 2.4))
		game.roadside_solids.append(front_barrier)
		if not drive_clear(game, start):
			printerr("Could not reverse away from a low parking barrier with collisions enabled: ", crashes)
			quit(1)
			return
		game.roadside_solids.pop_back()
		var rear_barrier := AABB(start + Vector3(-game.rear_reach - .25, -.2, -1.2), Vector3(.3, .8, 2.4))
		game.roadside_solids.append(rear_barrier)
		if not drive_clear(game, start, false):
			printerr("Could not pull forward away from a low parking barrier with collisions enabled: ", crashes)
			quit(1)
			return
		game.roadside_solids.pop_back()
	if not check_wall_speedometer(game, start):
		quit(1)
		return
	for owner in [game.shoe_owner, game.cat_owner]:
		var original: Vector3 = owner.position
		owner.position = start + Vector3.RIGHT * 6
		for crashes in [true, false]:
			game.allow_crashes = crashes
			game.ambulance.position = start
			game.speed = 3
			game.mouse_gas = true
			for frame in 180:
				game._drive(1.0 / 60.0)
			var gap: float = owner.position.x - game.ambulance.position.x - game.front_reach
			if gap < .6 or gap > .8 or absf(game.speed) > .01:
				printerr("Vehicle failed to stop for ", owner.name, " with gap ", gap)
				quit(1)
				return
		owner.position = original
	game.mouse_gas = false
	game.ambulance.rotation.y = 0.0
	# The north kerb along Main street is centred at z = -4.95.
	var curb_z: float = -4.84 + game.front_reach - .05
	var curb_start := Vector3(31.0, game._surface_height(31.0, curb_z), curb_z)
	if not drive_clear(game, curb_start):
		printerr("Could not reverse from the Main street kerb")
		quit(1)
		return
	game.ambulance.rotation.y = -PI / 2.0
	game.ambulance.position = start
	game.speed = 9.0
	game.lights_on = false
	game.sound_on = false
	var route := Curve3D.new()
	route.add_point(start + Vector3.LEFT * 10.0)
	route.add_point(start + Vector3.RIGHT * 50.0)
	other.route = route
	other.distance = 20.0
	other.speed = 0.0
	other.cruise = 2.0
	game.traffic_data.append(other)
	game._place_traffic(other)
	game.mouse_gas = true
	var largest_offset := 0.0
	for frame in 80:
		game._drive(1.0 / 60.0)
		if other.speed > other.cruise + .1:
			printerr("Closing player vehicle struck traffic while it was yielding")
			quit(1)
			return
		game._update_traffic(1.0 / 60.0)
		largest_offset = maxf(largest_offset, float(other.get("yield_offset", 0.0)))
	if largest_offset < 1.0:
		printerr("Ordinary traffic did not move aside for a closing player vehicle")
		quit(1)
		return
	game.ambulance.position = start
	game.speed = 9.0
	other.distance = 20.0
	other.speed = 0.0
	other.yield_offset = 0.0
	game._place_traffic(other)
	var right_barrier := AABB(other.actor.position + Vector3(-4.0, -1.0, float(other.width) + .01),
		Vector3(18.0, 3.0, 1.0))
	game.roadside_solids.append(right_barrier)
	for frame in 35:
		game._update_traffic(1.0 / 60.0)
	game.roadside_solids.pop_back()
	if float(other.yield_offset) > -1.0 or game._traffic_bounds(other).intersects(right_barrier):
		printerr("Traffic did not move left when an obstacle blocked its right side. Offset: ", other.yield_offset, ", target: ", other.yield_target)
		quit(1)
		return
	game.ambulance.position = start + Vector3.LEFT * 35.0
	game.speed = 0.0
	var distance_before_return: float = other.distance
	for frame in 120:
		game._update_traffic(1.0 / 60.0)
	if not is_zero_approx(float(other.yield_offset)) or not is_zero_approx(float(other.yield_target)) or other.distance <= distance_before_return or not is_equal_approx(other.actor.position.z, start.z):
		printerr("Traffic did not return to its lane and keep driving after yielding")
		quit(1)
		return
	game.traffic_data.clear()
	var lamps: Array = game.street_signals.add_practice_head(start + Vector3.RIGHT * (game.front_reach + .8))
	var head: Dictionary = game.street_signals.breakable_masts.back()
	lamps[0].show()
	game.allow_crashes = true
	game.mouse_gas = false
	game.ambulance.position = start
	for frame in 240:
		game.speed = .75
		game._drive(1.0 / 60.0)
	var mast_gap: float = head.bounds.position.x - game.ambulance.position.x - game.front_reach
	if head.get("broken", false) or not game.roadside_solids.has(head.bounds) \
			or mast_gap < -.001 or mast_gap > .10 or not is_zero_approx(game.speed):
		printerr("A touch at walking pace must stop against the signal without breaking it: ", mast_gap)
		quit(1)
		return
	for crashes in [false, true]:
		crash_setting.button_pressed = crashes
		var options := ConfigFile.new()
		if game.allow_crashes != crashes or options.load(game.SETTINGS_PATH) != OK or options.get_value("driving", "allow_crashes") != crashes:
			printerr("The collision setting was not applied and saved: ", crashes)
			quit(1)
			return
		game.ambulance.position = start
		game.speed = 5.0
		game.mouse_gas = true
		const FRAME_TIME := 1.0 / 60.0
		for frame in 25:
			var before: Vector3 = game.ambulance.global_position
			game._process(FRAME_TIME)
			var travel: Vector3 = game.ambulance.global_position - before
			var actual_kmh := Vector2(travel.x, travel.z).length() * 3.6 / FRAME_TIME
			var needle := 150.0 + 240.0 * clampf(actual_kmh / game.speedometer_range, 0.0, 1.0)
			if game.speedometer_kmh != roundi(actual_kmh) or not is_equal_approx(game.speedometer_needle.rotation_degrees, needle):
				printerr("Speedometer must follow actual travel during a traffic signal impact")
				quit(1)
				return
		if not crashes and game.speedometer_kmh != 0:
			printerr("Speedometer must show zero when the signal stops the vehicle")
			quit(1)
			return
		if head.get("broken", false) != crashes or game.roadside_solids.has(head.bounds) == crashes or lamps[0].visible == crashes:
			printerr("Traffic signal damage did not follow the collision setting: ", crashes)
			quit(1)
			return
	var mast: Node3D = head.mast
	var upright: Basis = head.upright_basis
	var fall: Tween = head.fall
	game._start_game()
	if head.get("broken", false) or game.roadside_solids.count(head.bounds) != 1 \
			or not mast.basis.is_equal_approx(upright) or not lamps[0].visible or fall.is_valid():
		printerr("A new game did not restore the traffic signal and cancel its fall")
		quit(1)
		return
	var diagonal := Transform3D(Basis(Vector3.UP, -PI / 4.0), start)
	var narrow_miss := diagonal * Vector3(game.player_half_size.x + .25, 0, -game.front_reach - .3)
	game.street_signals.add_practice_head(narrow_miss)
	var diagonal_head: Dictionary = game.street_signals.breakable_masts.back()
	var destination := diagonal * Vector3(0, 0, -.8)
	if game.street_signals.strike_masts(diagonal, destination, game.player_half_size.x, game.front_reach, game.rear_reach):
		printerr("The diagonal pass clipped a signal beyond the side of the vehicle")
		quit(1)
		return
	diagonal.origin += diagonal.basis.x * .35
	destination += diagonal.basis.x * .35
	game.street_signals.strike_masts(diagonal, destination, game.player_half_size.x, game.front_reach, game.rear_reach)
	if not diagonal_head.get("broken", false):
		printerr("The diagonal pass did not break the signal when the bumper touched it")
		quit(1)
		return
	var signals = game.street_signals
	var damaged_head: Dictionary = signals.heads[1]
	var remaining_head: Dictionary = signals.heads[3]
	var crossing_route := Curve3D.new()
	crossing_route.add_point(Vector3(-28, 0, 1.85))
	crossing_route.add_point(Vector3(45, 0, 1.85))
	other.route = crossing_route
	other.cruise = 6.0
	other.distance = 0.0
	other.speed = 0.0
	game.ambulance.hide()
	game.traffic_data.append(other)
	signals.elapsed = 8.5
	signals.advance(0.0)
	game._place_traffic(other)
	for frame in 600:
		game._update_traffic(1.0 / 60.0)
	var stopped_at: float = other.actor.position.x
	var stopping_line: float = -signals.BOULEVARD_STOP_DISTANCE - other.length
	if absf(other.speed) > .05 or stopped_at < -26.0 or stopped_at > stopping_line + .05:
		printerr("The traffic car did not stop on the red approach before the impact: ", stopped_at, ", speed ", other.speed)
		quit(1)
		return
	var center: Vector3 = damaged_head.bounds.get_center()
	center.y = start.y
	var strike_pose := Transform3D(Basis(Vector3.UP, -PI / 2.0), center - Vector3.RIGHT * 2.0)
	if not signals.strike_masts(strike_pose, center, .8, 1.0, 1.0) or not damaged_head.get("broken", false):
		printerr("The junction test did not strike its intended signal")
		quit(1)
		return
	var fallen_mast: Node3D = damaged_head.mast
	var west_fall: Tween = damaged_head.fall
	for frame in 24:
		if west_fall.is_running():
			west_fall.custom_step(1.0 / 60.0)
		game._update_traffic(1.0 / 60.0)
	if absf(other.actor.position.x - stopped_at) > .05 or absf(other.speed) > .05:
		printerr("The car entered on red while the signal fell")
		quit(1)
		return
	signals.elapsed = 0.0
	signals.advance(0.0)
	for frame in 360:
		game._update_traffic(1.0 / 60.0)
	if other.actor.position.x <= 0.0:
		printerr("The car did not proceed from the stop line after the signal fell and the phase opened")
		quit(1)
		return
	print("A waiting traffic car stayed on red during the signal fall and crossed on green.")
	var foot := Vector3(center.x, game._foot_height(center.x, center.z), center.z)
	if fallen_mast.global_basis.y.dot(Vector3.UP) > .2 or not game._on_foot_clear(foot):
		printerr("A fallen roadside signal must lower its mast and release the walking path")
		quit(1)
		return
	var approach := Vector3(-20, 0, 1.85)
	var zebra: Dictionary
	for crossing: Dictionary in signals.street_crosswalks:
		if crossing.center == Vector3(-12.0, 0, 0):
			zebra = crossing
			break
	if zebra.is_empty():
		printerr("Missing the western pedestrian crossing beside the damaged signal")
		quit(1)
		return
	var across: Vector3 = zebra.axis
	var curb: Vector3 = zebra.center + across * (zebra.curb_distance + .1)
	for elapsed: float in [0.0, 6.5, 8.5]:
		signals.elapsed = elapsed
		signals.advance(0.0)
		var active_lamp := 2 if elapsed == 0.0 else 1 if elapsed < 8.0 else 0
		for index in range(3):
			if damaged_head.lamps[index].visible or remaining_head.lamps[index].visible != (index == active_lamp):
				printerr("A broken lamp relit, or the intact junction signal stopped cycling")
				quit(1)
				return
		if is_inf(signals.red_clearance(approach, Vector3.RIGHT, 2.0)) != (elapsed == 0.0):
			printerr("Damage to one signal disrupted the junction stop line")
			quit(1)
			return
		var walk := elapsed == 8.5
		for pedestrian_head: Dictionary in zebra.signals:
			if pedestrian_head.figures[0].visible == walk or pedestrian_head.figures[1].visible != walk:
				printerr("The pedestrian lights did not follow their phase beside the broken mast")
				quit(1)
				return
		if signals.pedestrian_may_enter(curb, curb - across * .2) != walk:
			printerr("The broken mast disrupted pedestrian passage")
			quit(1)
			return
	var second_center: Vector3 = remaining_head.bounds.get_center()
	second_center.y = start.y
	var second_strike := Transform3D(Basis(Vector3.UP, PI / 2.0), second_center + Vector3.RIGHT * 2.0)
	if not signals.strike_masts(second_strike, second_center, .8, 1.0, 1.0) or not remaining_head.get("broken", false):
		printerr("The second boulevard signal did not break")
		quit(1)
		return
	for elapsed: float in [0.0, 6.5, 7.5, 8.5, 14.5, 15.5, 0.0]:
		signals.elapsed = elapsed
		signals.advance(0.0)
		other.distance = 0.0
		other.speed = 0.0
		game._place_traffic(other)
		for frame in 600:
			game._update_traffic(1.0 / 60.0)
		var vehicle_x: float = other.actor.position.x
		var obeyed_phase: bool = vehicle_x > 0.0 if elapsed == 0.0 else vehicle_x + other.length <= -signals.BOULEVARD_STOP_DISTANCE + .05
		if not obeyed_phase or damaged_head.lamps.any(func(lamp: Node3D): return lamp.visible) \
				or remaining_head.lamps.any(func(lamp: Node3D): return lamp.visible):
			printerr("Traffic did not follow phase ", elapsed, " with two damaged masts; x=", vehicle_x)
			quit(1)
			return
	game.traffic_data.clear()
	signals.elapsed = 8.5
	signals.advance(0.0)
	game._start_game()
	if damaged_head.get("broken", false) or not damaged_head.lamps[0].visible \
			or damaged_head.lamps[1].visible or damaged_head.lamps[2].visible \
			or game.roadside_solids.count(damaged_head.bounds) != 1:
		printerr("A new trip must restore the junction mast with its current red phase")
		quit(1)
		return
	signals.elapsed = 0.0
	signals.advance(0.0)
	if not damaged_head.lamps[2].visible or damaged_head.lamps[0].visible \
			or not is_inf(signals.red_clearance(approach, Vector3.RIGHT, 2.0)):
		printerr("The repaired junction signal did not turn green and release the stop line")
		quit(1)
		return
	if not signals.strike_masts(strike_pose, center, .8, 1.0, 1.0) or not damaged_head.get("broken", false):
		printerr("Could not damage the signal before saving")
		quit(1)
		return
	var junction_upright: Basis = damaged_head.upright_basis
	game.ambulance.position = approach
	game._save_checkpoint()
	game.mode = "menu"
	game._resume_road_checkpoint()
	if game.mode != "playing" or not game.ambulance.position.is_equal_approx(approach) \
			or damaged_head.get("broken", false) or not damaged_head.lamps[2].visible \
			or not fallen_mast.basis.is_equal_approx(junction_upright) or game.roadside_solids.count(damaged_head.bounds) != 1:
		printerr("Continuing a saved trip must restore the damaged signal once and retain the saved position")
		quit(1)
		return
	game.mode = "menu"
	game._on_vehicle_selected(game.FAMILY_ESTATE)
	game.start_button.pressed.emit()
	game.traffic_data.clear()
	game.ambulance.rotation.y = -PI / 2
	game.camera_button.pressed.emit()
	if not game.cockpit_view or not is_instance_valid(game.analog_speed_needle) or not check_wall_speedometer(game, start):
		quit(1)
		return
	game.queue_free()
	await process_frame
	game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	if not check_recovery_police_contact(game):
		quit(1)
		return
	if not check_wash_column_clearance(game):
		quit(1)
		return
	if not check_breakable_street_furniture(game):
		quit(1)
		return
	if not check_resume_at_fallen_signal(game):
		quit(1)
		return
	print("Bumper contact, traffic avoidance, breakable signals and assisted stops passed.")
	game._finish_quit()

func check_recovery_police_contact(game) -> bool:
	game._on_vehicle_selected(game.RECOVERY)
	game._start_game()
	game.allow_crashes = true
	var police: Dictionary = {}
	for item: Dictionary in game.traffic_data:
		if item.get("police", false):
			police = item
			break
	if police.is_empty():
		printerr("The angled recovery contact needs a traffic police car")
		return false
	var truck: Node3D = game.ambulance
	var cruiser: Node3D = police.actor
	game.traffic_data.clear()
	game.traffic_data.append(police)
	var origin := Vector3(105.42, -.02, -45.46)
	var heading := Vector3(.874, 0, -.486).normalized()
	truck.transform = Transform3D(Basis.looking_at(heading), origin)
	cruiser.transform = Transform3D(Basis.looking_at(Vector3.LEFT), Vector3(111.75, -.02, -50.35))
	police.speed = 0.0
	var contact: Vector3 = game._traffic_body_contact(origin - cruiser.position, heading * 4.0,
		truck.basis, game.player_half_size, cruiser.basis, Vector2(police.width, police.length))
	if not contact.is_finite():
		printerr("The angled recovery setup must put the cruiser across the tow truck's path")
		return false
	truck.position += heading * (contact.y * 4.0 - .005)
	var stopped_at := truck.position
	game.mouse_gas = true
	game.speed = .5
	game._drive(1.0 / 60.0)
	game.mouse_gas = false
	if truck.position.distance_to(stopped_at) > .001 or absf(game.speed) > .001:
		printerr("The tow truck still has speed while pinned at the cruiser's corner")
		return false
	game.mouse_brake = true
	for frame in 90:
		game._drive(1.0 / 60.0)
	game.mouse_brake = false
	if (stopped_at - truck.position).dot(heading) <= 1.0:
		printerr("The tow truck could not back away from the cruiser")
		return false
	print("The angled tow truck stopped at the cruiser and reversed clear.")
	return true

func check_breakable_street_furniture(game) -> bool:
	game.mode = "menu"
	game._on_vehicle_selected(game.LADDER_TRUCK)
	game._start_game()
	game.traffic_data.clear()
	game.ambulance.rotation.y = -PI / 2.0
	var origin: Vector3 = game.ambulance.position
	var sign := game._signpost(origin + Vector3.RIGHT * (game.front_reach + .7), 0.0) as Node3D
	var sign_entry: Dictionary = game.street_signals.breakable_furniture.back()
	var upright := sign.basis
	var original_solids: Array[AABB] = game.roadside_solids.duplicate()
	var sign_id := sign.get_instance_id()
	var parent_children := sign.get_parent().get_child_count()
	var fixture_count: int = game.street_signals.breakable_furniture.size()
	game.allow_crashes = true
	game.allow_red_lights = true
	for frame in 20:
		game.speed = 6.0
		game._drive(1.0 / 60.0)
		if sign_entry.get("broken", false):
			break
	if not sign_entry.get("broken", false) or game.roadside_solids.has(sign_entry.bounds) or not sign.has_meta("broken_signal"):
		printerr("The ladder truck must topple a street sign and remove its standing collision")
		return false
	for cycle in 3:
		game.street_signals.restore_masts()
		game.street_signals.restore_masts()
		if not sign.basis.is_equal_approx(upright) or sign.has_meta("broken_signal") \
				or sign_entry.get("broken", false) or sign_entry.mast.get_instance_id() != sign_id \
				or sign.get_parent().get_child_count() != parent_children \
				or game.street_signals.breakable_furniture.size() != fixture_count \
				or game.roadside_solids != original_solids:
			printerr("Restoring a struck sign must reuse its mast and original collision slots")
			return false
		if cycle < 2:
			var point := sign.global_position
			var approach := Transform3D(Basis(Vector3.UP, -PI * .5), point - Vector3.RIGHT * 3.0)
			if not game.street_signals.strike_masts(approach, point, .8, 1.0, 1.0) or not sign_entry.get("broken", false):
				printerr("A restored sign must be breakable again")
				return false
	print("Three sign restoration cycles reused the mast and restored the exact collision slots.")
	var angled_pose := Transform3D(Basis(Vector3.UP, -PI / 4.0), Vector3(15, 0, 360))
	var post_center: Vector3 = angled_pose * Vector3(game.player_half_size.x + .05, 0, -game.front_reach - .17)
	game._signpost(post_center, 0.0)
	var corner_sign: Dictionary = game.street_signals.breakable_furniture.back()
	var angled_destination := angled_pose * (Vector3.FORWARD * .12)
	game.street_signals.strike_masts(angled_pose, angled_destination, game.player_half_size.x, game.front_reach, game.rear_reach)
	if corner_sign.get("broken", false):
		printerr("A sign outside the true diagonal bumper corner must stay standing")
		return false
	var sideways := angled_pose.basis.x * .05
	angled_pose.origin += sideways
	angled_destination += sideways
	game.street_signals.strike_masts(angled_pose, angled_destination, game.player_half_size.x, game.front_reach, game.rear_reach)
	if not corner_sign.get("broken", false):
		printerr("The same diagonal pass must topple the sign after true bumper contact")
		return false
	var lamp_index: int = game.street_signals.breakable_furniture.find_custom(
		func(entry: Dictionary) -> bool:
			var at: Vector3 = entry.mast.position
			return entry.mast.name.begins_with("Breakable street lamp") and Vector2(at.x, at.z).is_equal_approx(Vector2(18, -7)))
	if lamp_index < 0:
		printerr("Missing breakable street lamps")
		return false
	var lamp: Dictionary = game.street_signals.breakable_furniture[lamp_index]
	var solids: Array[AABB] = game.roadside_solids
	var lamp_slot := solids.find(lamp.bounds)
	var container_slot: int = game.hooklift_jobs.obstacle_index
	var mill_slot: int = game.work_vehicle_yard.mill_truck_obstacle
	var container_bounds := solids[container_slot]
	var mill_bounds := solids[mill_slot]
	var center: Vector3 = lamp.mast.position
	var light: SpotLight3D = lamp.lamps[0]
	var previous_time_mode: int = game.time_mode
	game.time_mode = 0
	game._update_daylight(0)
	light.show()
	# Drive the actual ladder truck at an existing roadside lamp from the avenue.
	game.ambulance.rotation.y = 0.0
	var lamp_start: Vector3 = center + Vector3.BACK * (game.front_reach + .55)
	lamp_start.y = game._surface_height(lamp_start.x, lamp_start.z)
	game.ambulance.position = lamp_start
	for frame in 60:
		game.speed = 1.0
		game._drive(1.0 / 60.0)
	if lamp.get("broken", false) or game.ambulance.position.z <= center.z + game.front_reach:
		printerr("At walking pace the standing lamp must stop the ladder truck")
		return false
	game.ambulance.position = lamp_start
	for frame in 20:
		game.speed = 6.0
		game._drive(1.0 / 60.0)
		if lamp.get("broken", false):
			break
	if not lamp.get("broken", false) or light.visible or game.roadside_solids.has(lamp.bounds):
		printerr("A struck street lamp must topple, go dark and remove its standing collision")
		return false
	var quay_lamp: Dictionary = {}
	for entry: Dictionary in game.street_signals.breakable_furniture:
		if entry.has("lens") and game.quay_lamp_positions.has(entry.lamps[0]):
			quay_lamp = entry
			break
	if quay_lamp.is_empty():
		printerr("Missing a breakable lamp with a quay reflection")
		return false
	var quay_center: Vector3 = quay_lamp.mast.position
	var reflection: Vector3 = game.quay_lamp_positions[quay_lamp.lamps[0]]
	var quay_approach := Transform3D(Basis(Vector3.UP, -PI / 2.0), quay_center - Vector3.RIGHT * 3.0)
	game.street_signals.strike_masts(quay_approach, quay_center, .8, 1.0, 1.0)
	game.time_mode = 1
	game._update_daylight(0)
	if light.visible or quay_lamp.lamps[0].visible or lamp.lens.get_active_material(0).emission_enabled \
			or quay_lamp.lens.get_active_material(0).emission_enabled or not game.lamp_glass.emission_enabled \
			or game.water_finish.get_shader_parameter("quay_lamps").has(reflection):
		printerr("Broken lamps must stay dark at night, including their lenses and quay reflections")
		return false
	if lamp_slot < 0 or solids[lamp_slot].has_volume() or solids[container_slot] != container_bounds or solids[mill_slot] != mill_bounds:
		printerr("Toppling a lamp must leave the container and milling truck collision slots intact")
		return false
	var fall: Tween = lamp.fall
	fall.custom_step(.34)
	if lamp.mast.basis.y.dot(Vector3.UP) > .25:
		printerr("The broken lamp did not fall")
		return false
	game.mode = "menu"
	game._start_game()
	if lamp.get("broken", false) or sign_entry.get("broken", false) \
			or lamp.mast.basis.y.dot(Vector3.UP) < .99 or sign.basis.y.dot(Vector3.UP) < .99 \
			or solids[lamp_slot] != lamp.bounds or solids.count(lamp.bounds) != 1 or solids.count(sign_entry.bounds) != 1:
		printerr("A new game must restore both props upright with one collision each")
		return false
	game._update_daylight(0)
	if not light.visible or not quay_lamp.lamps[0].visible or lamp.lens.get_active_material(0) != game.lamp_glass \
			or quay_lamp.lens.get_active_material(0) != game.lamp_glass \
			or not game.water_finish.get_shader_parameter("quay_lamps").has(reflection):
		printerr("A new game must restore the lamps' night glow and quay reflections")
		return false
	game.time_mode = previous_time_mode
	game._update_daylight(0)
	return true


func check_resume_at_fallen_signal(game) -> bool:
	var head: Dictionary = game.street_signals.breakable_masts[0]
	var mast: Node3D = head.mast
	var point := mast.position
	point.y = game._surface_height(point.x, point.z)
	var approach := Transform3D(Basis(Vector3.UP, -PI / 2.0), point - Vector3.RIGHT * 3.0)
	for on_foot in [false, true]:
		game.mode = "menu"
		game._start_game()
		if not game.street_signals.strike_masts(approach, point, .9, 1.5, 1.5) or not head.get("broken", false):
			printerr("Could not topple the signal for the resume check")
			return false
		var fall: Tween = head.fall
		fall.custom_step(.4)
		var fallen_basis := mast.basis
		if fallen_basis.y.dot(Vector3.UP) > .25:
			printerr("The signal did not settle into its fallen position")
			return false
		if game.street_signals.strike_masts(approach, point, .9, 1.5, 1.5) \
				or head.fall != fall or not mast.basis.is_equal_approx(fallen_basis):
			printerr("A second hit registered or moved the fallen signal again")
			return false
		var clear_samples := 0
		var road_obstacles: Array[AABB] = game._road_obstacles(game._visible_parked_bounds())
		for offset in [.45, .90, 1.35]:
			var sample := point + fallen_basis.y * float(offset)
			sample.y = game._surface_height(sample.x, sample.z)
			if not game._on_foot_clear(sample):
				continue
			var foot_area := AABB(sample - Vector3(.1, .1, .1), Vector3(.2, 1.2, .2))
			if not road_obstacles.any(func(obstacle: AABB): return obstacle.intersects(foot_area)):
				clear_samples += 1
		if clear_samples != 3:
			printerr("The fallen signal still blocked the road or footpath at ", 3 - clear_samples, " sampled points")
			return false
		game.ambulance.position = point
		if on_foot:
			game.walker.position = point
			game.walker.show()
			game.ambulance.hide()
		game._save_checkpoint()
		var saved := ConfigFile.new()
		if saved.load(game.SETTINGS_PATH) != OK:
			printerr("Could not read the checkpoint beside the fallen signal")
			return false
		game.road_checkpoint = saved.get_value(game._profile_section(), "road_checkpoint")
		game.mode = "menu"
		game._resume_road_checkpoint()
		if head.get("broken", false) or game.walker.visible != on_foot \
				or game._vehicle_overlap_depth(head.bounds, game._player_extent(), game.ambulance.basis) > 0.0:
			printerr("Resuming at a fallen signal must leave the restored vehicle clear")
			return false
		if on_foot and not game._on_foot_clear(game.walker.position):
			printerr("Resuming on foot at a fallen signal must leave room to walk")
			return false
	print("Resumed safely at a restored signal on foot and in a vehicle.")
	return true


func check_wash_column_clearance(game) -> bool:
	game._on_vehicle_selected(game.RECOVERY)
	game._start_game()
	game.traffic_data.clear()
	game.allow_crashes = true
	var start := Vector3(-146.3625, -.015, 20.82265)
	game.ambulance.position = start
	game.ambulance.rotation.y = -.47
	game.speed = 0.0
	game.steering = 0.0
	game.mouse_gas = true
	for frame in 12:
		game._drive(.05)
	game.mouse_gas = false
	var travel: float = game.ambulance.position.distance_to(start)
	if travel < .20:
		printerr("Tow truck blocked on the recovery approach, moved ", travel)
		return false
	game.free_drive = false
	game.recovery_leg = 3
	game._sync_recovery()
	if game.casualty.get_parent() != game.ambulance or game._vehicle_payload() <= 0.0:
		printerr("The wash-lane test needs the second car on the flatbed")
		return false
	game.ambulance.position = Vector3(-146.07, -.015, 20.82)
	game.ambulance.rotation.y = 0.0
	game._update_route_arrows()
	var visible_arrows: Array = game.route_arrows.filter(func(arrow: Node3D): return arrow.visible)
	if visible_arrows.size() < 3 or not visible_arrows.slice(0, 3).all(
			func(arrow: Node3D): return absf(arrow.position.x + 146.07) < .08):
		printerr("Loaded tow truck guidance deviated from the recovery approach")
		return false
	# Keep the original route regression and also cross the relocated wash itself.
	game.allow_crashes = false
	var bay: Vector3 = game.wash_center
	for entry: Vector3 in [game.ambulance.position, bay + Vector3(0, -.02, 4)]:
		game.ambulance.position = entry
		game.ambulance.rotation.y = 0.0
		game.speed = 0.0
		game.steering = 0.0
		game.mouse_gas = true
		for frame in 360:
			game._drive(1.0 / 60.0)
			if game.ambulance.position.z < (bay.z - 10.0 if entry.z < 0 else 5.0):
				break
		game.mouse_gas = false
		if game.ambulance.position.z >= (bay.z - 10.0 if entry.z < 0 else 5.0) or absf(game.ambulance.position.x - entry.x) > .10:
			printerr("Loaded tow truck blocked or steered off line from ", entry, " at ", game.ambulance.position)
			return false
	# A missing cabinet collision would also let a straight run pass.
	for side in [-1, 1]:
		var foot := bay + Vector3(side * game.WashHall.POST_X, -.02, 0)
		var posts: Array = game.roadside_solids.filter(func(box: AABB): return box.has_point(foot))
		if posts.size() != 1:
			printerr("Expected one wash cabinet at ", foot)
			return false
		game.ambulance.position = foot + Vector3.BACK * (game.front_reach + 1.18)
		var distance: float = game._road_body_contact(posts[0], Vector3.FORWARD * 2.0)
		if absf(distance - 1.0) > .001:
			printerr("Unexpected wash cabinet contact distance ", distance, " at ", foot)
			return false
	print("The loaded tow truck cleared both the recovery route and the current wash lane.")
	return true


func check_wall_speedometer(game, start: Vector3) -> bool:
	# Sample the HUD through the normal game update as the ambulance reaches a wall.
	game.allow_crashes = true
	game.ambulance.position = start
	game.speed = 8.0
	game.mouse_gas = true
	game.roadside_solids.append(AABB(start + Vector3(game.front_reach + 2.0, -.2, -1.2), Vector3(.3, 2.5, 2.4)))
	var saw_motion := false
	var stationary_frames := 0
	const STEP := 1.0 / 60.0
	for frame in 90:
		var before: Vector3 = game.ambulance.global_position
		game._process(STEP)
		var motion: Vector3 = game.ambulance.global_position - before
		var kmh := Vector2(motion.x, motion.z).length() * 3.6 / STEP
		var angle := 150.0 + 240.0 * clampf(kmh / game.speedometer_range, 0.0, 1.0)
		if not game.speedometer_needle.is_visible_in_tree() or game.speedometer.text != game.tr("%d km/h") % roundi(kmh) or not is_equal_approx(game.speedometer_needle.rotation_degrees, angle):
			printerr("Speedometer disagreed with ground motion during wall contact at frame ", frame)
			return false
		if game.analog_speed_needle:
			var dash_angle := 240.0 * clampf(kmh / 260.0, 0.0, 1.0)
			if not is_equal_approx(game.analog_speed_needle.rotation_degrees.z, dash_angle):
				printerr("The Passaro dashboard needle disagreed with ground motion during wall contact")
				return false
		saw_motion = saw_motion or kmh > 1.0
		stationary_frames = stationary_frames + 1 if is_zero_approx(kmh) else 0
	game.roadside_solids.pop_back()
	if not saw_motion or stationary_frames < 30:
		printerr("Expected the vehicle to move, reach the wall and stay still with the accelerator held")
		return false
	print("Speedometer matched ground motion and held zero against a wall with the accelerator held.")
	return true


func drive_clear(game, start: Vector3, reverse := true) -> bool:
	game.ambulance.position = start
	game.speed = 0.0
	var action := "ui_down" if reverse else "ui_up"
	var direction: Vector3 = game.ambulance.basis.z if reverse else -game.ambulance.basis.z
	Input.action_press(action)
	for frame in 90:
		game._drive(1.0 / 60.0)
	Input.action_release(action)
	return (game.ambulance.position - start).dot(direction) > 1.0

func _check_turn_filter(game: Node3D) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 74
	for i in 64:
		var center := Vector3(rng.randf_range(-900, 900), 0, rng.randf_range(-900, 900))
		var extent := Vector2(rng.randf_range(.3, 5), rng.randf_range(.3, 8))
		var area := Rect2(Vector2(center.x, center.z) - extent, extent * 2)
		var obstacles: Array[AABB] = []
		var expected: Array[AABB] = []
		var kept: Array[AABB] = []
		for j in 96:
			var size := Vector3(rng.randf_range(.02, 10), 1, rng.randf_range(.02, 10))
			var origin := center + Vector3(rng.randf_range(-20, 20), rng.randf_range(-80, 80), rng.randf_range(-20, 20))
			if j % 3 == 0:
				origin.x = area.end.x + rng.randf_range(-.001, .001)
				origin.z = center.z
			var obstacle := AABB(origin, size)
			obstacles.append(obstacle)
			if minf(center.x - origin.x, obstacle.end.x - center.x) + extent.x > .00001 \
					and minf(center.z - origin.z, obstacle.end.z - center.z) + extent.y > .00001:
				expected.append(obstacle)
		game._append_turn_obstacles(kept, obstacles, center, extent, game._road_query_column(area))
		assert(kept == expected)
