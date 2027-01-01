extends SceneTree

func _initialize() -> void:
	call_deferred("check_response")

func check_response() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	var siren_tracks: Array[PackedByteArray] = []
	for index in range(3):
		var siren: AudioStreamWAV = game.emergency_traffic[index].siren.stream
		if siren == null or siren.data.is_empty() or siren.data in siren_tracks or siren.data != game._vehicle_preview_stream(index).data:
			printerr("Each emergency service needs its own recording in traffic and player vehicles: ", index)
			quit(1)
			return
		siren_tracks.append(siren.data)
	var moped: Dictionary = {}
	for item: Dictionary in game.traffic_data:
		if item.has("rider"):
			moped = item
			break
	if moped.is_empty():
		printerr("The city is missing its ridden moped")
		quit(1)
		return
	game._start_game()
	game.set_process(false)
	if not check_city_high_beams(game):
		quit(1)
		return
	game.ambulance.hide()
	game.traffic_data.clear()
	game.lights_on = true
	if game._responding_road_vehicles().has(game.ambulance):
		printerr("A hidden player ambulance was treated as an emergency on the road")
		quit(1)
		return
	for parked: Node3D in game.parked_cars:
		parked.hide()
	game._spawn_traffic(game.VEHICLE_SCENES_ALL[game.QUATTRO], -36, 2.35, 1, 5.0)
	var civilian: Dictionary = game.traffic_data.back()
	game._spawn_emergency_traffic(0, -50, 2.35, 1)
	var ambulance: Dictionary = game.traffic_data.back()
	var response_lights: Dictionary = game.emergency_traffic.back()
	var original_night: float = game.last_night
	var spill: OmniLight3D = response_lights.spill
	game.last_night = 0.0
	game._update_traffic_signals(0.0)
	var daylight_energy := spill.light_energy
	game.last_night = 1.0
	game._update_traffic_signals(0.0)
	if daylight_energy > .1 or spill.light_energy <= daylight_energy or spill.light_energy > 2.41 or spill.omni_range > 7.0:
		printerr("Emergency light spill must stay local and dim in daylight")
		quit(1)
		return
	game.last_night = original_night
	var response_lamps: Array = response_lights.first_lamps + response_lights.second_lamps
	var traffic_grille_count := 0
	for lamp: MeshInstance3D in response_lamps:
		if "_Grille" in lamp.name:
			traffic_grille_count += 1
	if traffic_grille_count != 8:
		printerr("All eight ambulance grille emitters must be registered as traffic warning lights")
		quit(1)
		return
	for mode in range(3):
		game.traffic_light_mode = mode
		for phase in [0.0, .45, .5]:
			response_lights.phase = phase
			game._update_traffic_signals(0.0)
			for lamp: MeshInstance3D in response_lamps:
				if "_Grille" not in lamp.name:
					continue
				var on_this_side: bool = lamp.name.begins_with("FlashBlue") == (phase < .5)
				var expected: bool = mode == 1 or (mode == 0 and phase != .45 and on_this_side)
				if lamp.visible != expected:
					printerr("Traffic ambulance grille lights did not follow the light setting")
					quit(1)
					return
			assert(response_lights.high_beams.visible == (mode == 0 and phase == 0.0))
	assert(civilian.has("complaint_beams") and not civilian.complaint_beams.visible)
	game.traffic_light_mode = 0
	var route := Curve3D.new()
	route.add_point(Vector3(-58, 0, 2.35))
	route.add_point(Vector3(40, 0, 2.35))
	for item: Dictionary in [civilian, ambulance]:
		item.route = route
		item.distance = item.actor.position.x + 58.0
		game._place_traffic(item)
	var cabin_poses := {}
	for item: Dictionary in [civilian, ambulance]:
		var group: Node3D = item.model.get_node("TrafficOccupants")
		for occupant: Node3D in group.get_children():
			cabin_poses[occupant] = occupant.transform
	game.street_signals.phase = 3
	var moved_aside := false
	var passed := false
	var peak_pitch := 1.0
	for tick in 200:
		var old_distance: Array[float] = []
		var old_wheel_bases: Array[Array] = []
		for item: Dictionary in [civilian,ambulance]:
			assert(item.wheels.size() == 4)
			old_distance.append(item.distance)
			old_wheel_bases.append(item.wheels.map(func(wheel: Node3D) -> Basis: return wheel.basis))
		game._update_traffic(.05)
		for index in 2:
			var item: Dictionary = [civilian,ambulance][index]
			var travel := fposmod(item.distance-old_distance[index],route.get_baked_length())
			for wheel_index in item.wheels.size():
				var wheel: Node3D = item.wheels[wheel_index]
				var roll := Basis(Vector3.RIGHT,travel/float(wheel.get_meta("radius")))
				assert(wheel.basis.is_equal_approx(old_wheel_bases[index][wheel_index]*roll),
					"Traffic wheels did not follow travel during the emergency pass")
		game._update_traffic_signals(.05)
		peak_pitch = maxf(peak_pitch, response_lights.siren.pitch_scale)
		moved_aside = moved_aside or float(civilian.get("yield_offset", 0.0)) > 1.5
		if game._traffic_bounds(civilian).intersects(game._traffic_bounds(ambulance)):
			printerr("Civilian and responding ambulance overlapped")
			quit(1)
			return
		if ambulance.actor.position.x > 5:
			passed = true
			break
	if not moved_aside or not passed or civilian.actor.position.x + civilian.length > -game.street_signals.BOULEVARD_STOP_DISTANCE + .01:
		printerr("Traffic did not yield, the ambulance stopped at red, or the civilian crossed red: ",
			civilian.actor.position, " / ", ambulance.actor.position)
		quit(1)
		return
	for occupant: Node3D in cabin_poses:
		if not is_instance_valid(occupant) or not occupant.is_visible_in_tree() or not occupant.transform.is_equal_approx(cabin_poses[occupant]):
			printerr("An occupant disappeared or moved out of their seat during the traffic manoeuvre")
			quit(1)
			return
	for tick in 20:
		game._update_traffic_signals(.05)
	if peak_pitch <= 1.2 or response_lights.siren.pitch_scale > 1.15:
		printerr("The ambulance siren must speed up near traffic and return to its normal cadence once clear")
		quit(1)
		return
	game.traffic_volume_slider.value = 35.0
	game.game_volume_slider.value = 0.0
	if response_lights.siren.playing or game.traffic_volume_slider.value != 35.0:
		printerr("Master mute did not stop the traffic siren immediately or changed its setting")
		quit(1)
		return
	game.game_volume_slider.value = 100.0
	if not response_lights.siren.playing or not is_equal_approx(response_lights.siren.volume_db, -6.0 + linear_to_db(.35)):
		printerr("Unmuting did not immediately restore the traffic siren at its chosen volume")
		quit(1)
		return
	var outdoor_siren: float = response_lights.siren.volume_db
	var playback = response_lights.siren.get_stream_playback()
	var original_shop: int = game.shops.inside
	game.shops.inside = 0
	game.vehicle_audio.update(game, .125)
	assert(is_equal_approx(response_lights.siren.volume_db, outdoor_siren - 6.0))
	game.vehicle_audio.update(game, .125)
	assert(is_equal_approx(response_lights.siren.volume_db, outdoor_siren - 12.0))
	game.traffic_volume_slider.value = 50.0
	for unit in game.emergency_traffic:
		assert(is_equal_approx(unit.siren.volume_db, -18.0 + linear_to_db(.5)))
	game.traffic_volume_slider.value = 35.0
	game.shops.inside = original_shop
	game.vehicle_audio.update(game, .25)
	assert(is_equal_approx(response_lights.siren.volume_db, outdoor_siren))
	assert(response_lights.siren.get_stream_playback() == playback)
	# A culled body can still be heard. Removing the actor must silence
	# the siren and release its warning lights until it rejoins traffic.
	var rendered: bool = ambulance.model.visible
	var saved_phase: float = response_lights.phase
	var saved_night: float = game.last_night
	game.last_night = 1.0
	response_lights.phase = .05
	ambulance.model.hide()
	for present in [true, false, true]:
		ambulance.actor.visible = present
		game._update_traffic_signals(0.0)
		if response_lights.siren.playing != present or spill.visible != present \
				or response_lights.first_lamps[0].visible != present or response_lights.high_beams.visible != present \
				or game._responding_road_vehicles().has(ambulance.actor) != present:
			printerr("Incorrect emergency response with actor active=", present,
				" siren=", response_lights.siren.playing, " spill=", spill.visible)
			quit(1)
			return
	ambulance.model.visible = rendered
	response_lights.phase = saved_phase
	game.last_night = saved_night
	game._update_traffic_signals(0.0)
	print("Traffic siren and lights follow the actor independently of model culling")
	game.traffic_volume_slider.value = 100.0
	print("A civilian pulled over for a responding ambulance, which passed the red light without contact.")
	game.traffic_data.clear()
	game.ambulance.show()
	game.ambulance.position = Vector3(-30, 0, 2.35)
	game.ambulance.basis = Basis.looking_at(Vector3.RIGHT)
	game.allow_red_lights = false
	game.sound_on = false
	game.lights_on = true
	var grille_left = game.vehicle_model.find_children("FlashBlue_Grille*", "MeshInstance3D", true, false)
	var grille_right = game.vehicle_model.find_children("FlashRed_Grille*", "MeshInstance3D", true, false)
	if grille_left.size() != 4 or grille_right.size() != 4:
		printerr("The ambulance must have four blue emitters on each side of the grille")
		quit(1)
		return
	game.calm_mode = false
	game.steady_player_lights = false
	for phase in range(2):
		game.light_phase = phase * .5
		game._update_emergency_lights()
		if not grille_left.all(func(lamp: MeshInstance3D): return lamp.visible == (phase == 0)) \
				or not grille_right.all(func(lamp: MeshInstance3D): return lamp.visible == (phase == 1)):
			printerr("The ambulance grille lights must alternate between sides")
			quit(1)
			return
	game.mouse_gas = true
	game.speed = 0.0
	for tick in 130:
		game._drive(.05)
		if game.ambulance.position.x > 5.0:
			break
	if game.ambulance.position.x <= 5.0 or game.message == "Red light! Stop at the line and wait for green.":
		printerr("The player ambulance could not use its blue lights to cross red")
		quit(1)
		return
	print("The player ambulance also passed the red light with blue lights and no siren.")
	for service: int in [0, 1, 2, game.XC60_POLICE, game.LADDER_TRUCK]:
		game.vehicle_index = service
		game._load_vehicle_model()
		var high_beams: Node3D = game.player_high_beams
		var pattern: String = game.EMERGENCY_HEADLAMP_PATTERNS[service]
		var lenses: Array[Node] = game.vehicle_model.find_children(pattern, "MeshInstance3D", true, false)
		var normal_finishes := {}
		var lens_span := AABB()
		for lens: MeshInstance3D in lenses:
			var local_bounds: AABB = (game.ambulance.global_transform.affine_inverse() * lens.global_transform) * lens.get_aabb()
			lens_span = local_bounds if normal_finishes.is_empty() else lens_span.merge(local_bounds)
			normal_finishes[lens] = lens.get_active_material(0)
		if lens_span.position.x >= -.2 or lens_span.end.x <= .2 or high_beams.get_child_count() < 2:
			printerr("Missing paired high beams for ", service, " lens bounds ", lens_span)
			quit(1)
			return
		game.lights_on = true
		for state in [
			{"phase": 0.0, "pulse": true},
			{"phase": .5},
			{"phase": 0.0, "steady": true},
			{"phase": 0.0, "calm": true},
			{"phase": 0.0, "paused": true},
			{"phase": 0.0, "pulse": true},
			{"phase": 0.0, "siren_only": true},
		]:
			game.light_phase = state.phase
			game.steady_player_lights = state.get("steady", false)
			game.calm_mode = state.get("calm", false)
			game.paused = state.get("paused", false)
			game.sound_on = state.get("siren_only", false)
			game.lights_on = not game.sound_on
			game._update_emergency_lights()
			var pulsing: bool = state.get("pulse", false)
			assert(high_beams.visible == pulsing)
			for lens: MeshInstance3D in lenses:
				var active: StandardMaterial3D = lens.get_active_material(0)
				assert((active != normal_finishes[lens]) == pulsing)
				if pulsing:
					assert(active.emission_enabled and active.emission_energy_multiplier > 1.0)
		# Switch the blue lights off during a pulse with the siren also off.
		game.sound_on = false
		game.light_phase = 0.0
		game._toggle_lights()
		assert(game.lights_on and high_beams.visible)
		game._toggle_pause()
		assert(game.paused and not high_beams.visible)
		for lens: MeshInstance3D in lenses:
			assert(lens.get_active_material(0) == normal_finishes[lens])
		game._toggle_pause()
		assert(not game.paused and high_beams.visible)
		game._toggle_lights()
		assert(not game.lights_on and not high_beams.visible)
		for lens: MeshInstance3D in lenses:
			assert(lens.get_active_material(0) == normal_finishes[lens])
	game.sound_on = false
	game.lights_on = true
	print("High-beam pulses verified for all five player emergency vehicles and for emergency traffic.")
	for service in range(3):
		game.vehicle_index = service
		game._load_vehicle_model()
		var roof_spills: Array[Node] = game.vehicle_model.find_children("Blue roof light", "OmniLight3D", true, false)
		if service == 0 and roof_spills.is_empty():
			printerr("Missing controlled roof light spill for service ", service)
			quit(1)
			return
		for night in [0.0, 1.0]:
			game.last_night = night
			game._update_emergency_lights()
			for roof_spill: OmniLight3D in roof_spills:
				if roof_spill.omni_range > 7.0 or not is_equal_approx(roof_spill.light_energy, 2.4 * night):
					printerr("Player blue light spill exceeded its local range or brightness for service ", service)
					quit(1)
					return
		game.last_night = original_night
		game.ambulance.rotation.y = -PI / 2.0
		game.ambulance.position = Vector3(-80, 0, 2.35)
		game.speed = 0.0
		game.mouse_gas = false
		game._spawn_traffic(game.VEHICLE_SCENES_ALL[game.QUATTRO], -71, 2.35, 1, 5.0)
		var siren_obstacle: Dictionary = game.traffic_data.back()
		game.sound_on = true
		game._update_siren()
		if game.siren_player.stream != game._vehicle_preview_stream(service) or not game.siren_player.playing:
			printerr("The player vehicle did not start the service siren: ", service)
			quit(1)
			return
		var player_gain: float = game.siren_player.volume_db
		game.traffic_volume_slider.value = 0.0
		if response_lights.siren.playing or not game.siren_player.playing or not is_equal_approx(game.siren_player.volume_db, player_gain):
			printerr("The traffic siren slider affected the player's siren: ", service)
			quit(1)
			return
		game.traffic_volume_slider.value = 100.0
		for tick in 10:
			game._drive(.05)
		var player_peak: float = game.siren_player.pitch_scale
		siren_obstacle.actor.position.x = game.ambulance.position.x - 9.0
		for tick in 10:
			game._drive(.05)
		if player_peak <= 1.2 or not is_equal_approx(game.siren_player.pitch_scale, 1.0):
			printerr("Service siren changed incorrectly with traffic ahead and then behind for vehicle ", service)
			quit(1)
			return
		siren_obstacle.actor.queue_free()
		game.traffic_data.erase(siren_obstacle)
		game.sound_on = false
		game._update_siren()
	print("All three player sirens sped up for traffic ahead and returned to normal with traffic behind.")
	game.mouse_gas = true
	game.emergency_traffic.clear()
	game.vehicle_index = game.A_TRACTOR
	game._load_vehicle_model()
	game.ambulance.position = Vector3(-80,0,2.35)
	game.gentle_driving = false
	game.speed = 0.0
	for tick in 85:
		game._drive(.05)
		if game.speed > 30.0 / 3.6 + .001:
			printerr("A-tractor exceeded 30 km/h")
			quit(1)
			return
	if game.speed < 8.25:
		printerr("A-tractor did not reach its speed limit: ", game.speed)
		quit(1)
		return

	# An excessive cruise setting must not bypass the traffic A-tractor limit.
	game._spawn_traffic(game.VEHICLE_SCENES_ALL[game.A_TRACTOR], -40, 2.35, 1, 15.0)
	var npc_tractor: Dictionary = game.traffic_data.back()
	if npc_tractor.cruise > game.A_TRACTOR_LIMIT or npc_tractor.speed > game.A_TRACTOR_LIMIT:
		printerr("A-tractor traffic spawned above 30 km/h")
		quit(1)
		return
	npc_tractor.actor.hide()
	game.traffic_data.erase(npc_tractor)

	game.vehicle_index = game.QUATTRO
	game._load_vehicle_model()
	game.mouse_gas = false
	game.speed = 0.0
	var stop_x: float = -game.street_signals.BOULEVARD_STOP_DISTANCE - game.front_reach - .10
	game.ambulance.position = Vector3(stop_x,0,2.35)
	game._spawn_traffic(game.VEHICLE_SCENES_ALL[game.QUATTRO],stop_x-7,2.35,1,5.0)
	var follower: Dictionary = game.traffic_data.back()
	follower.route = route
	follower.distance = follower.actor.position.x + 58.0
	game._place_traffic(follower)
	game.street_signals.phase = 3
	game._update_traffic(.1)
	if not game.waited_at_red or follower.horn_wait > 0.0 or follower.complaint_flash.age>=0.0:
		printerr("A driver waiting legally at red was honked at")
		quit(1)
		return
	game.street_signals.phase = 0
	game.waiting_for_clear_crossing = true
	for tick in 24:
		game._update_traffic(.1)
	if follower.horn_wait > 0.0 or follower.horn.playing:
		printerr("Following car honked while the crossing was blocked")
		quit(1)
		return
	game.waiting_for_clear_crossing = false
	game.police_stop_left = 3.0
	for tick in 24:
		game._update_traffic(.1)
	if follower.horn_wait > 0.0 or follower.horn.playing:
		printerr("Following car honked during a police stop")
		quit(1)
		return
	game.police_stop_left = 0.0
	var same_lane_distance: float = follower.distance
	var same_lane_speed: float = follower.speed
	var parallel_lane := Curve3D.new()
	parallel_lane.add_point(Vector3(-58, 0, 6.35))
	parallel_lane.add_point(Vector3(40, 0, 6.35))
	follower.route = parallel_lane
	game._place_traffic(follower)
	for tick in 24:
		game._update_traffic(.1)
	if follower.horn_wait > 0.0 or follower.horn.playing:
		printerr("Traffic in a parallel lane honked at a green-light queue it could pass")
		quit(1)
		return
	follower.route = route
	follower.distance = same_lane_distance
	follower.speed = same_lane_speed
	game._place_traffic(follower)
	var honks := 0
	for tick in 48:
		var before: float = follower.horn_wait
		game._update_traffic(.1)
		if before > 0.0 and follower.horn_wait == 0.0:
			honks += 1
	assert(follower.complaint_flash.cooldown>0.0,"Blocked green signal must trigger a complaint flash")
	check_queue_flashes(game, follower)
	if honks < 2:
		printerr("Following car did not repeat its green-light horn: ", honks)
		quit(1)
		return
	game.street_signals.phase = 3
	game._update_traffic(.1)
	if follower.horn_wait > 0.0 or follower.horn.playing or game.waiting_after_green:
		printerr("A new red signal must immediately silence the green-light horn")
		quit(1)
		return
	game.street_signals.phase = 0
	game._update_traffic(.1)
	if follower.horn_wait <= 0.0 or follower.horn.playing:
		printerr("A second green signal must restart the horn delay")
		quit(1)
		return
	game.speed = 1.0
	game._update_traffic(.1)
	if follower.horn_wait > 0.0 or follower.horn.playing or game.waiting_after_green:
		printerr("Green-light horn persisted after moving")
		quit(1)
		return

	game.vehicle_index = game.A_TRACTOR
	game._load_vehicle_model()
	game.ambulance.position = Vector3(-game.street_signals.BOULEVARD_STOP_DISTANCE - game.front_reach - .10,0,2.35)
	game.street_signals.phase = 3
	game.speed = 0.0
	for tick in 24:
		game._update_traffic(.1)
	if follower.horn_wait != 0.0 or follower.horn.playing:
		printerr("Following car honked at an A-tractor waiting on red")
		quit(1)
		return
	game.speed = 2.0
	game.street_signals.phase = 0
	game._update_traffic(.1)
	if follower.horn_wait <= 0.0:
		printerr("Following car did not react to the slow player A-tractor")
		quit(1)
		return

	game.ambulance.basis = Basis.looking_at(Vector3.LEFT)
	game._update_traffic(.1)
	if follower.horn_wait > 0.0:
		printerr("Following car incorrectly honked at an oncoming A-tractor")
		quit(1)
		return
	game.ambulance.basis = Basis.looking_at(Vector3.RIGHT)

	game.ambulance.hide()
	game._spawn_traffic(game.VEHICLE_SCENES_ALL[game.A_TRACTOR], -35, 2.35, 1, 3.2)
	var slow_tractor: Dictionary = game.traffic_data.back()
	slow_tractor.route = route
	slow_tractor.distance = 23.0
	follower.distance = 16.0
	follower.speed = 3.2
	game._place_traffic(slow_tractor)
	game._place_traffic(follower)
	# At a narrow crossing the route gap can include an oncoming tractor.
	var forward_basis: Basis = slow_tractor.actor.basis
	slow_tractor.actor.rotate_y(PI)
	var oncoming_gap: float = game._forward_traffic_gap(follower.actor.transform, follower.length, follower.width,
		slow_tractor.actor.position, game._traffic_extent(slow_tractor))
	if not is_finite(oncoming_gap) or oncoming_gap >= 8.0:
		printerr("The oncoming traffic fixture must be within honking range")
		quit(1)
		return
	game._update_traffic(.1)
	if follower.horn_wait > 0.0:
		printerr("A traffic car must not honk at an oncoming traffic A-tractor")
		quit(1)
		return
	slow_tractor.actor.basis = forward_basis
	for tick in 21:
		game._update_traffic(.1)
	if not follower.queue_honk or not follower.horn.playing or slow_tractor.queue_honk:
		printerr("A traffic car must honk behind a slower traffic A-tractor")
		quit(1)
		return
	var tractor_stop_x: float = -game.street_signals.BOULEVARD_STOP_DISTANCE - float(slow_tractor.length) - .10
	slow_tractor.distance = tractor_stop_x + 58.0
	slow_tractor.speed = 0.0
	follower.distance = slow_tractor.distance - 7.0
	game._place_traffic(slow_tractor)
	game._place_traffic(follower)
	game.street_signals.phase = 3
	for tick in 24:
		game._update_traffic(.1)
	if follower.queue_honk or follower.horn.playing or follower.horn_wait > 0.0:
		printerr("A traffic car must stop honking when its A-tractor is waiting at red")
		quit(1)
		return
	follower.horn.stop()
	follower.actor.hide()
	slow_tractor.actor.hide()
	game.ambulance.show()

	game.traffic_data.clear()
	game.vehicle_index = game.QUATTRO
	game._load_vehicle_model()
	game._spawn_emergency_traffic(game.XC60_POLICE,stop_x-34.7,-2.35,-1)
	var farther_patrol: Dictionary = game.traffic_data.back()
	game._spawn_emergency_traffic(1,-18,-2.35,-1)
	var police: Dictionary = game.traffic_data.back()
	# Bracket the 35 m response radius from the driver's position before crossing.
	police.actor.position = Vector3(stop_x - 34.5, 0, -2.35)
	game.street_signals.phase = 3
	game.ambulance.position = Vector3(stop_x,0,2.35)
	game.allow_red_lights = true
	game.mouse_gas = true
	game.speed = 5.0
	game._drive(.1)
	var stopped_at: Vector3 = game.ambulance.position
	if game.police_stop_left <= 0.0 or game.speed != 0.0 or not police.horn.playing:
		printerr("Nearby police did not stop a red-light runner")
		quit(1)
		return
	if farther_patrol.horn.playing:
		printerr("Only the nearest eligible patrol should signal the stop")
		quit(1)
		return
	farther_patrol.actor.hide()
	game.traffic_data.erase(farther_patrol)
	game._drive(.1)
	if game.ambulance.position != stopped_at:
		printerr("Player could drive during the police stop")
		quit(1)
		return
	game.street_signals.phase = 0
	game._drive(.1)
	if game.police_stop_left != 0.0 or game.ambulance.position.x <= stopped_at.x:
		printerr("Player remained stopped when the light turned green")
		quit(1)
		return
	# A distant patrol cannot enforce a stop at this junction.
	police.actor.position = Vector3(stop_x - 35.5, 0, -2.35)
	game.street_signals.phase = 3
	game.ambulance.position = Vector3(stop_x,0,2.35)
	game.speed = 5.0
	game.message = ""
	game._drive(.1)
	if game.police_stop_left > 0.0 or game.ambulance.position.x <= stopped_at.x or game.message != "Red light! Stop at the line and wait for green.":
		printerr("A distant patrol intervened, or the red-light warning was missing")
		quit(1)
		return

	police.actor.position = Vector3(-18,0,-2.35)
	police.actor.hide()
	police.horn.stop()
	game.ambulance.position = Vector3(stop_x,0,2.35)
	game.speed = 5.0
	game._drive(.1)
	if game.police_stop_left > 0.0 or game.ambulance.position.x <= stopped_at.x or police.horn.playing:
		printerr("A hidden patrol must not enforce a red-light stop")
		quit(1)
		return
	police.actor.show()
	game.street_signals.phase = 1
	game.ambulance.position = Vector3(stop_x,0,2.35)
	game.speed = 5.0
	game.message = ""
	game._drive(.1)
	if game.police_stop_left > 0.0 or game.ambulance.position.x <= stopped_at.x or not game.message.is_empty():
		printerr("An amber signal triggered red-light enforcement")
		quit(1)
		return
	game.waited_at_red = true
	game.waiting_after_green = true
	game.police_stop_left = 2.0
	game.police_stop_reversing = true
	game.slowing_for_amber = true
	game.waiting_for_signal = true
	game.waiting_for_clear_crossing = true
	game._recover_position()
	if game.message != "Back in a safe place." or game.waited_at_red or game.waiting_after_green or game.police_stop_left > 0.0:
		printerr("Road recovery carried over stale traffic-light state")
		quit(1)
		return
	if game.police_stop_reversing or game.slowing_for_amber or game.waiting_for_signal or game.waiting_for_clear_crossing:
		printerr("Road recovery carried over stale crossing or braking state")
		quit(1)
		return
	game.traffic_data.clear()
	game.emergency_traffic.clear()
	game.ambulance.hide()
	game.traffic_data.append(moped)
	game._spawn_emergency_traffic(2, -78, 2.35, 1)
	var truck: Dictionary = game.traffic_data.back()
	var straight := Curve3D.new()
	straight.add_point(Vector3(-100, 0, 2.35))
	straight.add_point(Vector3(45, 0, 2.35))
	for item: Dictionary in [moped, truck]:
		item.route = straight
		item.distance = 22.0 if item == truck else 31.0
		game._place_traffic(item)
	var initial_gap: float = moped.actor.position.x - truck.actor.position.x
	var closest_gap := initial_gap
	for tick in 100:
		game._update_traffic(.05)
		closest_gap = minf(closest_gap, moped.actor.position.x - truck.actor.position.x)
		if game._traffic_bounds(moped).intersects(game._traffic_bounds(truck)):
			printerr("The responding fire engine hit the moped")
			quit(1)
			return
	if closest_gap >= initial_gap - 2.0:
		printerr("The fire engine did not approach the moped during the test")
		quit(1)
		return
	print("A-tractor speed, repeated horn at green and nearby police stop verified.")
	game.traffic_data.clear()
	game.emergency_traffic.clear()
	game._change_mission_vehicle(game.LADDER_TRUCK)
	game.ambulance.transform = Transform3D(Basis.looking_at(Vector3.RIGHT), Vector3(-50, 0, 2.35))
	game.ambulance.show()
	game.walker.hide()
	game._load_vehicle_model()
	game.speed = 0.0
	game.sound_on = false
	game._update_siren()
	game.vehicle_audio.update(game, .05)
	assert(game.ambulance.get_meta("motor_player").playing and not game.siren_player.playing)
	assert(game._vehicle_preview_stream(game.LADDER_TRUCK) == game.vehicle_audio.loop(game.FIRE_SIREN))
	game.lights_on = false
	game._spawn_traffic(game.VEHICLE_SCENES_ALL[game.QUATTRO], -36, 2.35, 1, 5.0)
	var lead_car: Dictionary = game.traffic_data.back()
	lead_car.route = straight
	lead_car.distance = 64.0
	game._place_traffic(lead_car)
	game._update_traffic(.05)
	if game._player_emergency_response() or float(lead_car.get("yield_target", 0.0)) != 0.0:
		printerr("Engine sound alone must not make traffic yield to the ladder truck")
		quit(1)
		return
	game._toggle_lights()
	for tick in 20:
		game._update_traffic(.05)
	if not game._player_emergency_response() or float(lead_car.get("yield_offset", 0.0)) < 1.0:
		printerr("Traffic did not move over for the ladder truck's blue lights")
		quit(1)
		return
	game._toggle_lights()
	for tick in 25:
		game._update_traffic(.05)
	if game._player_emergency_response() or not is_zero_approx(float(lead_car.get("yield_offset", 0.0))):
		printerr("Traffic did not return to its lane after the ladder truck's blue lights went off")
		quit(1)
		return
	game._toggle_sound()
	assert(game.siren_player.playing and game.siren_player.stream == game.vehicle_audio.loop(game.FIRE_SIREN))
	assert(game._player_emergency_response() and not game.lights_on)
	for tick in 20:
		game._update_traffic(.05)
	assert(float(lead_car.get("yield_offset", 0.0)) >= 1.0)
	game._toggle_sound()
	assert(not game.siren_player.playing and not game._player_emergency_response())
	print("Traffic moved over for the ladder truck's blue lights and returned when they switched off.")
	lead_car.actor.hide()
	game.traffic_data.clear()
	game.ambulance.position = Vector3(-30, 0, 2.35)
	game.allow_red_lights = false
	game.street_signals.phase = 3
	game._spawn_traffic(game.VEHICLE_SCENES_ALL[game.QUATTRO], 0, 2.35, 1, 0.0)
	var stalled_car: Dictionary = game.traffic_data.back()
	game._toggle_lights()
	game._update_siren()
	game.siren_player.pitch_scale = 1.0
	game.mouse_gas = true
	for tick in 130:
		game._drive(.05)
		if game.waiting_for_clear_crossing:
			break
	if not game.waiting_for_clear_crossing or game.ambulance.position.x + game.front_reach >= -5.0:
		printerr("The responding ladder truck did not wait before the occupied crossing")
		quit(1)
		return
	if game.siren_player.playing:
		printerr("The ladder truck engine must use its motor player, not the siren player")
		quit(1)
		return
	stalled_car.actor.hide()
	game.traffic_data.clear()
	for tick in 130:
		game._drive(.05)
		if game.ambulance.position.x > 5.0:
			break
	game.mouse_gas = false
	if game.ambulance.position.x <= 5.0 or game.waiting_for_clear_crossing:
		printerr("The responding ladder truck did not continue when the crossing cleared")
		quit(1)
		return
	print("The ladder truck waited for an occupied junction and continued once it cleared.")
	game.siren_player.stop()
	game._finish_quit(false)


func check_city_high_beams(game: Node) -> bool:
	var models: Array[int] = [0, 1, 2, game.XC60_POLICE]
	if game.emergency_traffic.size() != models.size():
		printerr("Update the city high-beam check for the current emergency fleet")
		return false
	var phases := PackedFloat32Array()
	var normal_finishes := {}
	var groups: Array[Node3D] = []
	var saved_mode: int = game.traffic_light_mode
	game.traffic_light_mode = 2
	game._update_traffic_signals(0.0)
	for service in models.size():
		var unit: Dictionary = game.emergency_traffic[service]
		var pattern: String = game.EMERGENCY_HEADLAMP_PATTERNS[models[service]]
		var lenses: Array[Node] = unit.traffic.model.find_children(pattern, "MeshInstance3D", true, false)
		if lenses.is_empty() or unit.high_beams.get_child_count() == 0:
			printerr("Missing city traffic high beams for vehicle ", models[service])
			return false
		phases.append(unit.phase)
		groups.append(unit.high_beams)
		for lens: MeshInstance3D in lenses:
			normal_finishes[lens] = lens.get_active_material(0)
	for mode in [0, 1, 2]:
		game.traffic_light_mode = mode
		for phase in [0.0, .2, .5]:
			for unit: Dictionary in game.emergency_traffic:
				unit.phase = phase
			game._update_traffic_signals(0.0)
			var pulsing: bool = mode == 0 and phase == 0.0
			for beams in groups:
				if beams.visible != pulsing:
					printerr("City traffic did not follow its emergency lighting setting")
					return false
			for lens: MeshInstance3D in normal_finishes:
				if (lens.get_active_material(0) != normal_finishes[lens]) != pulsing:
					printerr("City traffic failed to restore or pulse a headlamp lens: ", lens.name)
					return false
	# Switch the sky during a pulse without toggling the headlamp lenses.
	var saved_time: int = game.time_mode
	game.traffic_light_mode = 0
	for unit: Dictionary in game.emergency_traffic:
		unit.phase = 0.0
	game._update_traffic_signals(0.0)
	for time in [0, 1, 0]:
		game.time_mode = time
		game._update_daylight(0.0)
		for group in groups:
			assert(group.visible)
			for beam: SpotLight3D in group.get_children():
				assert(beam.visible == (time == 1))
		for lens: MeshInstance3D in normal_finishes:
			assert(lens.get_active_material(0) != normal_finishes[lens])
	game.time_mode = saved_time
	game._update_daylight(0.0)
	for service in models.size():
		game.emergency_traffic[service].phase = phases[service]
	game.traffic_light_mode = saved_mode
	game._update_traffic_signals(0.0)
	print("City ambulance, both police cars and fire truck pulsed and restored their high beams.")
	return true

func check_queue_flashes(game, follower: Dictionary) -> void:
	# Repeated horns during cooldown must not advance a single car twice.
	assert(game.pending_complaint_flashes.count(follower) == 1)
	game._update_complaint_flashes(.05)
	assert(follower.complaint_beams.visible and is_equal_approx(follower.complaint_flash.age, .05))
	game.paused = true
	game._update_complaint_flashes(1.0)
	assert(not follower.complaint_beams.visible and is_equal_approx(follower.complaint_flash.cooldown, 7.95))
	game.paused = false
	game._update_complaint_flashes(.18)
	assert(not follower.complaint_beams.visible)
	game.calm_mode = true
	game._update_complaint_flashes(.01)
	assert(follower.complaint_beams.visible)
	game.calm_mode = false
	follower.actor.hide()
	game._update_complaint_flashes(.1)
	assert(not follower.complaint_beams.visible)
	follower.actor.show()
	game._update_complaint_flashes(.01)
	assert(follower.complaint_beams.visible)
	game._update_complaint_flashes(.5)
	assert(not follower.complaint_beams.visible and follower.complaint_flash.cooldown > 0.0)
	game._update_complaint_flashes(8.0)
	assert(not game.pending_complaint_flashes.has(follower))
	game._request_complaint_flash(follower)
	# Retiring another actor must not skip the surviving car in the same tick.
	var retired := Node3D.new()
	var removed := {"actor": retired, "complaint_flash": game.HeadlightFlash.new(), "complaint_beams": retired}
	game._request_complaint_flash(removed)
	retired.free()
	game._update_complaint_flashes(.01)
	assert(follower.complaint_beams.visible and not game.pending_complaint_flashes.has(removed))
	game._update_complaint_flashes(8.0)
	assert(not follower.complaint_beams.visible)
