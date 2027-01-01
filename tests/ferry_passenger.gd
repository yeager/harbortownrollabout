extends SceneTree
## Run from the imported project with godot --headless --script res://tests/ferry_passenger.gd

func _initialize() -> void:
	call_deferred("check_crossings")

func check_crossings() -> void:
	var game = load("res://main.tscn").instantiate()
	game.traffic_occupant_random.seed = 7
	root.add_child(game)
	game.play_as_alma = true
	game._apply_player_appearance()
	game._start_game()
	game._change_seat()
	var source := preload("res://vehicles/lotten.glb").instantiate() as Node3D
	check_fixed_fittings(game.ferry, source)
	check_lifebuoys(game.ferry, source)
	source.free()
	var floor_panel := game.ferry.find_child("Lotten saloon floor", true, false) as MeshInstance3D
	var cushions: Array[Node] = game.ferry.find_children("Lotten seat cushion*", "MeshInstance3D", true, false)
	assert(floor_panel != null and cushions.size() == 14)
	var saloon: Node3D = game.ferry.get_node("FerryPassengers")
	assert(saloon.get_child_count() > 0)
	for rider: Node3D in saloon.get_children():
		var on_cushion := false
		for cushion: MeshInstance3D in cushions:
			var hips := cushion.to_local(rider.to_global(Vector3(0,.64,0)))
			on_cushion = on_cushion or (absf(hips.x) < .02 and absf(hips.z) < .02 and absf(hips.y-cushion.get_aabb().end.y) < .02)
		assert(on_cushion)
		for boot_name in ["Left boot", "Right boot"]:
			var boot := rider.get_node("Ferry passenger legs").get_node(boot_name) as MeshInstance3D
			var sole := boot.get_aabb().get_center()
			sole.y = boot.get_aabb().position.y
			assert(absf(floor_panel.to_local(boot.to_global(sole)).y-floor_panel.get_aabb().end.y) < .005)
	for z in range(int(game.FERRY_LANDINGS[0]), int(game.FERRY_LANDINGS[1])+1):
		var height: float = game._pier_height(58.0, z)
		if is_nan(height) or absf(height + .66) > .01:
			printerr("Missing boardwalk deck between the ferry landings at ", z)
			quit(1)
			return
	var bridge_parts := get_nodes_in_group("north_bridge_deck")
	for pier: MeshInstance3D in get_nodes_in_group("north_bridge_piers"):
		bridge_parts.append(pier)
		bridge_parts.append(pier.get_child(0))
	var ferry: Node3D = game.ferry
	var mast_lens := ferry.find_child("Mast lantern lens", true, false) as MeshInstance3D
	if not mast_lens:
		printerr("Lotten is missing its modeled mast lantern")
		quit(1)
		return
	var original_time_mode: int = game.time_mode
	var lantern := mast_lens.get_active_material(0) as StandardMaterial3D
	game.time_mode = 1
	game._update_daylight(0)
	if game.ferry_sidelights.size() != 2 or not game.ferry_sidelights.all(
			func(lens: StandardMaterial3D): return lens.emission_enabled and lens.emission_energy_multiplier > 0):
		printerr("Both Lotten sidelights must light at night")
		quit(1)
		return
	if game.ferry_deck_lights.size() != 4 or not game.ferry_deck_lights.all(
			func(light: SpotLight3D): return light.visible and light.light_energy > 0):
		printerr("Lotten must light both boarding decks at night")
		quit(1)
		return
	var lit_at_night := lantern.emission_enabled and lantern.emission_energy_multiplier > 0
	game.time_mode = 0
	game._update_daylight(0)
	if game.ferry_deck_lights.any(func(light: SpotLight3D): return light.visible):
		printerr("Lotten boarding deck lights must turn off in daylight")
		quit(1)
		return
	if not lit_at_night or not is_zero_approx(lantern.emission_energy_multiplier):
		printerr("Lotten mast lantern must light only at night")
		quit(1)
		return
	game.time_mode = original_time_mode
	game._update_daylight(0)
	var ferry_bounds: AABB = game._model_bounds(ferry, ferry)
	var radar: Node3D = game.ferry_radar
	if not radar or radar.get_child_count() != 4:
		printerr("Lotten radar needs a swivel for its scanner, end caps and antenna face")
		quit(1)
		return
	var radar_bounds: AABB = game._model_bounds(radar, radar)
	var helm: Node3D = game.ferry_helm
	var captain := helm.get_node("Driver") as Node3D
	var helm_cushion := helm.get_node("Lotten helm cushion") as MeshInstance3D
	var helm_floor := ferry.find_child("Lotten wheelhouse floor", true, false) as MeshInstance3D
	var helm_roof := ferry.find_child("White wheelhouse roof", true, false) as MeshInstance3D
	for frame in 58:
		game.wave_time = float(frame)
		game._update_moorings(0.0)
		var hull := ferry.global_transform * ferry_bounds
		if not is_equal_approx(radar.rotation.y, fposmod(float(frame), 2.5) * TAU / 2.5):
			printerr("Lotten radar did not rotate with game time")
			quit(1)
			return
		var heading := 0.0 if frame < 29 else PI
		assert(absf(angle_difference(helm.rotation.y, heading)) < .001)
		var head_top := -INF
		for label in ["Face", "Hair"]:
			var part := captain.get_node(label) as MeshInstance3D
			var to_roof := helm_roof.global_transform.affine_inverse() * part.global_transform
			head_top = maxf(head_top, (to_roof * part.get_aabb()).end.y)
		assert(helm_roof.get_aabb().position.y - head_top > .04)
		var rear := helm_cushion.to_local(captain.to_global(Vector3(0,.64,0)))
		assert(absf(rear.y - helm_cushion.get_aabb().end.y) < .02)
		for boot_name in ["Left boot", "Right boot"]:
			var boot := captain.get_node("Ferry skipper legs").get_node(boot_name) as MeshInstance3D
			var sole := boot.get_aabb().get_center()
			sole.y = boot.get_aabb().position.y
			assert(absf(helm_floor.to_local(boot.to_global(sole)).y-helm_floor.get_aabb().end.y) < .005)
		var port: int = 1 if frame < 29 else 0
		if game.ferry_sidelights[port].emission != Color("#dc3936") or game.ferry_sidelights[1-port].emission != Color("#359e64"):
			printerr("Lotten sidelights did not follow the direction of travel")
			quit(1)
			return
		var scanner := radar.global_transform * radar_bounds
		for part: MeshInstance3D in bridge_parts:
			var obstacle := part.global_transform * part.get_aabb()
			if hull.intersects(obstacle) or scanner.intersects(obstacle):
				printerr("Lotten overlaps the northern bridge at ", ferry.position, " on ", part.name)
				quit(1)
				return
		if not check_mooring_lines(game):
			quit(1)
			return
	print("Lotten cleared the northern bridge in both directions. All seven moorings held through 58 wave samples.")
	var original_scale: Vector3 = game.walker.scale
	for departure in game.FERRY_LANDINGS.size():
		# The audio fixture moves the listener independently of the passenger.
		# Keep the walker clear of the new physical transfer/departure hold.
		game.walker.position = Vector3(54, game._foot_height(54, game.FERRY_LANDINGS[departure]), game.FERRY_LANDINGS[departure])
		game.ferry_delay = 0.0
		var saved_listener: Vector3 = game.listener.global_position
		game.listener.global_position = Vector3(-80, 1, game.FERRY_LANDINGS[departure])
		game.wave_time = (departure + 2) * 29.0 - .2
		game._update_moorings(.25)
		assert(game._ferry_stop() == departure and not game.ferry_contact.playing)
		game._update_moorings(2.0)
		assert(game.ferry_boarding_lamps[departure].visible and not game.ferry_boarding_chime.playing)
		game._update_moorings(3.0)
		assert(not game.ferry_departure.playing and not game.ferry_engine.playing)
		game.listener.global_position = Vector3(64.9, 1, game.FERRY_LANDINGS[departure])
		game.ferry_contact.stop()
		game.wave_time = (departure + 2) * 29.0 - .2
		game._update_moorings(.1)
		assert(not game.ferry_contact.playing)
		game._update_moorings(.15)
		assert(game.ferry_contact.playing)
		assert(game.ferry_contact.position == Vector3(65.9, -.76, game.FERRY_LANDINGS[departure]))
		assert(game.ferry_contact.stream.get_length() / game.ferry_contact.pitch_scale < 2.0)
		game.paused = true
		game._sync_ferry_engine()
		assert(not game.ferry_contact.playing)
		game.paused = false
		game._update_moorings(0.0)
		game._update_moorings(.1)
		assert(not game.ferry_contact.playing)
		game.wave_time = departure*29.0 + 1.9
		game._update_moorings(.2)
		var lamp = game.ferry_boarding_lamps[departure]
		if not lamp.visible or game.ferry_boarding_lamps[1-departure].visible or not game.ferry_boarding_chime.playing or game.ferry_boarding_chime.position != lamp.position:
			printerr("Missing local boarding signal before departure ",departure)
			quit(1)
			return
		game.ferry_boarding_chime.stop()
		game._update_moorings(.5)
		if not lamp.visible or game.ferry_boarding_chime.playing:
			printerr("Boarding signal repeated its chime")
			quit(1)
			return
		game.ferry_departure.stop()
		game._update_moorings(2.3)
		assert(not game.ferry_departure.playing)
		game._update_moorings(.2)
		assert(game.ferry_departure.playing and game.ferry_departure.get_parent() == game.ferry)
		game.paused = true
		game._sync_ferry_engine()
		assert(not game.ferry_departure.playing)
		game.paused = false
		game._update_moorings(.1)
		assert(not game.ferry_departure.playing)
		if lamp.visible:
			printerr("Boarding beacon still lit after departure")
			quit(1)
			return
		game.listener.global_position = saved_listener
		var quay_z: float = game.FERRY_LANDINGS[departure]
		game.walker.position = Vector3(64.9, game._foot_height(64.9, quay_z), quay_z)
		game.wave_time = departure * 29.0 + 1.0
		game._update_moorings(0.0)
		if departure == 1:
			var saved_quay_position: Vector3 = game.walker.position
			assert(game._ferry_stop() == departure and not game.ferry_passenger)
			game._save_checkpoint()
			game.queue_free()
			await process_frame
			game = load("res://main.tscn").instantiate()
			root.add_child(game)
			game._resume_road_checkpoint()
			assert(game._ferry_stop() == 0 and not game.ferry_passenger)
			assert(game.walker.visible and game.walker.position.is_equal_approx(saved_quay_position))
			assert(game._near_ferry_landing() == departure and game._feet_supported(game.walker.position))
			assert(game.seat_button.disabled and game._ferry_wait_seconds(departure) > 0)
			game._change_seat()
			assert(not game.ferry_passenger and game.walker.position.is_equal_approx(saved_quay_position))
			game._update_moorings(29.0)
			game._update_entry_button()
			assert(game._ferry_stop() == departure and not game.seat_button.disabled)
			print("Resumed on the quay with Lotten at the opposite landing; boarding became available on arrival.")
		# Let the modeled entrance finish opening before the boarding action enables.
		game._update_moorings(.5)
		assert(game.ferry_access.opening[departure] >= .98)
		if not check_localized_button(game, "Board %s · F", [game._ferry_vessel_name()]):
			return
		var seat_binding := game.find_child("SeatF3", true, false) as CheckButton
		seat_binding.button_pressed = false
		var seat_key := InputEventKey.new()
		seat_key.pressed = true
		seat_key.keycode = KEY_F3
		game._unhandled_key_input(seat_key)
		if game.ferry_passenger:
			printerr("F3 boarded Lotten with the shortcut disabled")
			quit(1)
			return
		var alternate: bool = departure == 1
		seat_binding.button_pressed = alternate
		seat_key.keycode = KEY_F3 if alternate else KEY_F
		if game.tablet_controls:
			game.seat_button.pressed.emit()
		else:
			game._unhandled_key_input(seat_key)
		assert(game.footstep.playing and game.footstep.stream == preload("res://audio/deck_step.wav"))
		game.footstep.stop()
		if not check_localized_button(game, "Step ashore · F"):
			return
		assert(game._listener_velocity().is_zero_approx())
		game._update_moorings(10.0)
		game._update_camera(0.0, true)
		assert(game.listener.global_basis.is_equal_approx(game.camera.global_basis))
		if not check_localized_button(game, "Get off at next landing · F"):
			return
		if game.tablet_controls:
			game.seat_button.pressed.emit()
		else:
			game._unhandled_key_input(seat_key)
		if not check_localized_button(game, "Stay on board · F"):
			return
		assert(not game.footstep.playing)
		if not game.ferry_passenger:
			printerr("Passenger stepped off over open water from landing ", departure)
			quit(1)
			return
		var previous_ferry_position: Vector3 = game.ferry.global_position
		var previous_ferry_pose: Transform3D = game.ferry.global_transform
		var carried_point: Vector3 = game.ferry_walk.local_position
		game._update_moorings(.25)
		if game.ferry.global_position.distance_to(previous_ferry_position) < .05:
			printerr("The save fixture must be underway")
			quit(1)
			return
		var clock: float = game._ferry_clock()
		var measured_z: float = (game._ferry_position_z(clock + .01) - game._ferry_position_z(clock - .01)) / .02
		var underway: Vector3 = game._listener_velocity()
		# A walking passenger follows an offset point, including pitch and roll.
		var point_velocity: Vector3 = (game.ferry.to_global(carried_point) - previous_ferry_pose * carried_point) / .25
		assert(underway.distance_to(point_velocity) < .001 and absf(measured_z) > .1)
		var saved_deck_offset: Vector3 = game.ferry.to_local(game.walker.global_position)
		var deck_position: Vector3 = game.walker.position
		game.map_button.pressed.emit()
		var map: AcceptDialog = game.get_node("TownMap")
		var chart = map.find_child("TownMapChart", true, false)
		var destination: Vector3 = chart.stops[0]
		if not map.visible:
			printerr("Could not open the town map aboard Lotten")
			quit(1)
			return
		var picker := map.find_child("MapAddressPicker", true, false)
		var street: OptionButton = picker.street
		var workshop_index := -1
		for index in range(1, street.item_count):
			if street.get_item_metadata(index) == "Workshop Street":
				workshop_index = index
				break
		if not picker.is_visible_in_tree() or workshop_index < 0:
			printerr("Workshop Street must be available in the address picker aboard Lotten")
			quit(1)
			return
		street.select(workshop_index)
		street.item_selected.emit(workshop_index)
		var found_house := false
		for index in range(1, picker.number.item_count):
			if picker.number.get_item_text(index) == "12":
				found_house = true
				break
		if not found_house:
			printerr("Workshop Street 12 must be listed aboard Lotten")
			quit(1)
			return
		chart.picked.emit(0)
		game.queue_free()
		await process_frame
		game = load("res://main.tscn").instantiate()
		root.add_child(game)
		game._resume_road_checkpoint()
		if game.seat_f3 != alternate:
			printerr("F3 setting did not survive reloading the game aboard Lotten")
			quit(1)
			return
		if not game.ferry_passenger or not game.ferry_exit_requested or not game.walker.position.is_equal_approx(deck_position):
			printerr("Lost passenger position or requested landing during restart")
			quit(1)
			return
		assert(not game.footstep.playing)
		# Resume starts with the known route speed until the first new pose sample.
		assert(absf(game._listener_velocity().z - game.ferry_velocity_z) < .001 and absf(game.ferry_velocity_z) > .1)
		var restored_deck_offset: Vector3 = game.ferry.to_local(game.walker.global_position)
		if not restored_deck_offset.is_equal_approx(saved_deck_offset) or game._ferry_stop() >= 0:
			printerr("The passenger must resume on the same spot of the moving deck")
			quit(1)
			return
		Input.action_press("pad_right")
		game._update_moorings(19.0)
		assert(game.footstep.playing and game.footstep.stream != preload("res://audio/deck_step.wav"))
		assert(game._listener_velocity().is_equal_approx(game.walking_velocity))
		assert(game.listener.get_parent() == game.walker and game.listener.is_current())
		var landing_heading: float = game.walker.rotation.y
		game._walk(.1)
		Input.action_release("pad_right")
		if not is_equal_approx(game.walker.rotation.y, landing_heading):
			printerr("A held stick turned the player when leaving Lotten")
			quit(1)
			return
		if game.ferry_passenger or game._near_ferry_landing() != 1 - departure:
			printerr("Requested exit did not reach the opposite pier")
			quit(1)
			return
		if not game._feet_supported(game.walker.position) or not game.walker.scale.is_equal_approx(original_scale):
			printerr("Disembarkation changed Alma's scale or left her without footing")
			quit(1)
			return
		game._update_route_arrows()
		if game.map_goal != destination or not game.route_arrows.any(func(arrow): return arrow.visible):
			printerr("Walking guidance did not resume after leaving Lotten")
			quit(1)
			return
		game.map_button.pressed.emit()
		var reopened_map: AcceptDialog = game.get_node("TownMap")
		var reopened_chart = reopened_map.find_child("TownMapChart", true, false)
		var route: PackedVector2Array = reopened_chart.route_preview
		var arrival_z: float = game.FERRY_LANDINGS[1 - departure]
		var start := Vector2(game.walker.position.x, game.walker.position.z)
		if route.size() <= 3 or not route[0].is_equal_approx(start) or not route[2].is_equal_approx(Vector2(48, arrival_z)):
			printerr("Map did not route from Lotten's landing through the quay")
			quit(1)
			return
		reopened_map.hide()
	var hull: AABB = game._model_bounds(game.ferry, game.ferry)
	var bridge := []
	for part in game.get_children():
		if part is MeshInstance3D and part.mesh is BoxMesh and absf(part.position.z + 48) < 5 and part.position.x > 50 and part.position.x < 99:
			bridge.append(part)
	var clearance := INF
	for frame in range(580):
		game.wave_time = frame * .1
		game._update_moorings(0)
		var occupied: AABB = game.ferry.global_transform * hull
		for part: MeshInstance3D in bridge:
			var span := part.global_transform * part.get_aabb()
			if occupied.position.x < span.end.x and span.position.x < occupied.end.x and occupied.position.z < span.end.z and span.position.z < occupied.end.z:
				clearance = minf(clearance, span.position.y - occupied.end.y)
	if clearance < .5 or not is_finite(clearance):
		printerr("Unexpected clearance along ferry route: ", clearance)
		quit(1)
		return
	print("Minimum overhead clearance on both crossings: %.2f m" % clearance)
	print("Both Lotten crossings preserved passenger scale and pier footing.")
	game._finish_quit(false)

func check_localized_button(game: Node, key: String, arguments: Array = []) -> bool:
	var original := TranslationServer.get_locale()
	var original_seat_f3: bool = game.seat_f3
	for locale in ["de", "es", "fi", "fr", "nb", "sv", "en"]:
		TranslationServer.set_locale(locale)
		for alternate in [false, true]:
			game.seat_f3 = alternate
			game._update_entry_button()
			game._refresh_status()
			var template := String(TranslationServer.translate(key))
			var translated := (template % arguments) if not arguments.is_empty() else template
			var expected := translated.get_slice(" · ", 0) if game.tablet_controls else translated + (" / F3" if alternate else "")
			var action: String = game.seat_button.atr(game.seat_button.text)
			var status_matches: bool = key != "Step ashore · F" or game.status_label.text == expected
			if game.seat_button.disabled or action != expected or not status_matches or (locale != "en" and template == key):
				printerr("Incorrect ferry action in ", locale, " for ", key, ", F3 enabled: ", alternate)
				quit(1)
				return false
	game.seat_f3 = original_seat_f3
	TranslationServer.set_locale(original)
	return true

func check_mooring_lines(game: Node) -> bool:
	var shore := game.get_node("Pontoon fittings")
	var metal := (shore.get_node("Deck cleats") as MultiMeshInstance3D).multimesh
	var eyes := (shore.get_node("Deck rope eyes") as MultiMeshInstance3D).multimesh
	var silhouettes := (shore.get_node("Distant cleats") as MultiMeshInstance3D).multimesh
	for batch in [metal, eyes, silhouettes]:
		assert(batch.instance_count == 2 * game.moorings.size())
	for berth_index in game.moorings.size():
		var berth: Dictionary = game.moorings[berth_index]
		var buoy: Node3D = berth.buoy
		var boat: Node3D = berth.boat
		var splice: MeshInstance3D = berth.splice
		var eye: MeshInstance3D = berth.eye
		if splice.get_parent() != eye or splice.position != Vector3.ZERO:
			printerr("Bow splice moved on the eye at wave time ", game.wave_time)
			return false
		# The bend crosses the eye plane inside the aperture. The opposite
		# end crosses beyond the metal, so the two loops are linked.
		var vertices: PackedVector3Array = splice.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
		var inside := 0
		var outside := 0
		for station in 32:
			var center := Vector3.ZERO
			for side in 10:
				center += vertices[station * 11 + side]
			center = splice.transform * (center / 10.0)
			if absf(center.z) < .00001:
				if center.length() < .030:
					inside += 1
				elif center.length() > .08:
					outside += 1
		if inside != 1 or outside != 1:
			printerr("Bow line did not pass through the eye at wave time ", game.wave_time)
			return false
		var bow: Vector3 = berth.bow_line.global_position
		var offset: float = game.EAST_QUAY_WATER_EDGE - buoy.position.x
		if offset < 7.0 or offset > 8.0 or buoy.position.x >= bow.x:
			printerr("Mooring buoy is not 7–8 metres out from the quay, beyond the bow")
			return false
		var cleats := boat.get_node("Deck cleats") as MultiMeshInstance3D
		var loops := boat.get_node("Deck rope eyes") as MultiMeshInstance3D
		var distant := boat.get_node("Distant cleats") as MultiMeshInstance3D
		for batch in [cleats, loops, distant]:
			assert(batch.multimesh.instance_count == 3)
			assert(batch.multimesh.mesh.get_surface_count() == 1)
			if batch != distant:
				assert(batch.get_node(batch.visibility_parent) == distant)
		for index in berth.lines.size():
			var line: MeshInstance3D = berth.lines[index]
			var pose: Transform3D = game.deck_cleat_poses[index]
			if DisplayServer.get_name() != "headless":
				assert(cleats.multimesh.get_instance_transform(index).is_equal_approx(pose))
				assert(loops.multimesh.get_instance_transform(index).is_equal_approx(pose))
				var proxy := distant.multimesh.get_instance_transform(index)
				assert(distant.multimesh.mesh.get_aabb().has_point(proxy.affine_inverse() * (pose * game.DECK_EYE_TIP)))
			var plate_base := pose * (Vector3.UP * cleats.multimesh.mesh.get_aabb().position.y)
			assert(absf(plate_base.y - .58) < .0001)
			var tip: Vector3 = pose * game.DECK_EYE_TIP
			var boat_end := boat.to_global(tip)
			if index == 0:
				assert(boat_end.distance_to(bow) < .0001)
			else:
				# Check the full rope radius above the deck until it clears the transom.
				var shore_end: Vector3 = berth.shore_ends[index - 1]
				assert(shore_end.x < 85.1 and shore_end.y > -.505 + .016)
				if DisplayServer.get_name() != "headless":
					var slot: int = 2 * berth_index + index - 1
					var fitting := metal.get_instance_transform(slot)
					assert(eyes.get_instance_transform(slot).is_equal_approx(fitting))
					assert((fitting * game.DECK_EYE_TIP).distance_to(shore_end) < .0001)
					var far_pose := silhouettes.get_instance_transform(slot)
					assert(silhouettes.mesh.get_aabb().has_point(far_pose.affine_inverse() * shore_end))
				var local_end := boat.to_local(shore_end)
				assert(local_end.x > tip.x and tip.x >= 2.55)
				assert(boat_end.x < shore_end.x)
				assert(clears_edge(tip, local_end, Vector2(2.55, .58)))
				assert(clears_edge(boat_end, shore_end, Vector2(85.1, -.505)))
			var anchor: Vector3 = berth.splice_end.global_position if index == 0 else berth.shore_ends[index-1]
			var boat_tip := Vector3.UP if index == 0 else Vector3.DOWN
			if line.to_global(boat_tip*.5).distance_to(boat_end) > .001 or line.to_global(-boat_tip*.5).distance_to(anchor) > .001:
				printerr("Mooring line missed an attachment point at wave time ", game.wave_time)
				return false
	return true

# Both lines start beyond the deck edge. Include the rope radius at oblique angles.
func clears_edge(start: Vector3, end: Vector3, edge: Vector2) -> bool:
	var nearest := Geometry2D.get_closest_point_to_segment(edge,
			Vector2(start.x, start.y), Vector2(end.x, end.y))
	return nearest.distance_to(edge) > .016

func check_fixed_fittings(ferry: Node3D, source: Node3D) -> void:
	var batch := ferry.get_node("Lotten static batch Galvanised fittings") as MeshInstance3D
	assert(batch.is_visible_in_tree() and batch.transform == Transform3D.IDENTITY)
	var arrays := batch.mesh.surface_get_arrays(0)
	var vertices := PackedVector3Array()
	var indices := PackedInt32Array()
	var count := 0
	for part: MeshInstance3D in source.find_children("*", "MeshInstance3D", true, false):
		if part.get_active_material(0).resource_name != "Galvanised fittings":
			continue
		assert(part.get_child_count() == 0 and not ferry.has_node(source.get_path_to(part)))
		# Compare the actual triangle stream, including the life ring pins,
		# before using the named source meshes as geometry references.
		var pose := part.transform
		var parent := part.get_parent() as Node3D
		while parent != source:
			pose = parent.transform * pose
			parent = parent.get_parent() as Node3D
		var original := part.mesh.surface_get_arrays(0)
		var offset := vertices.size()
		vertices.append_array(pose * (original[Mesh.ARRAY_VERTEX] as PackedVector3Array))
		for index in original[Mesh.ARRAY_INDEX]:
			indices.append(offset + index)
		count += 1
	assert(count == 296 and vertices == arrays[Mesh.ARRAY_VERTEX] and indices == arrays[Mesh.ARRAY_INDEX])
	print("All 296 fixed fittings matched the combined ferry surface.")


func check_lifebuoys(ferry: Node3D, source: Node3D) -> void:
	var rings := ferry.find_children("Rescue ring*", "MeshInstance3D", true, false)
	var supports := source.find_children("Rescue ring cradle arm*", "MeshInstance3D", true, false)
	assert(supports.size() == 4)
	var checked := 0
	for ring: MeshInstance3D in rings:
		if not ring.has_node("Ferry grab line"):
			continue
		var shell := TriangleMesh.new()
		shell.create_from_faces(ring.transform * ring.mesh.get_faces())
		var cord := ring.get_node("Ferry grab line") as MeshInstance3D
		var points: PackedVector3Array = ring.transform * cord.transform * cord.mesh.get_faces()
		var pins := 0
		for pin: MeshInstance3D in supports:
			if signf(pin.position.x) != signf(ring.position.x):
				continue
			pins += 1
			var axis := pin.transform * pin.get_aabb()
			var center := axis.get_center()
			var extent := Vector3.RIGHT * axis.size.x * .5
			assert(shell.intersect_segment(center - extent, center + extent).is_empty())
			if center.y > ring.position.y:
				# Sample the bore at its narrowest point along the pin.
				var seat := Vector3(ring.position.x, center.y, center.z)
				assert(absf(seat.x - center.x) < extent.x)
				var hit := shell.intersect_segment(seat, seat + Vector3.UP * .05)
				assert(not hit.is_empty() and absf(hit.position.y - axis.end.y) < .0002)
			else:
				for point in points:
					assert(point.y > axis.end.y)
		assert(pins == 2)
		for direction: Vector3 in [Vector3.UP, Vector3.DOWN, Vector3.BACK, Vector3.FORWARD]:
			var contact := ring.position + direction * .274
			var nearest := INF
			var spread := 0.0
			var diagonal: Vector3 = direction.rotated(Vector3.RIGHT, PI / 4.0)
			for point in points:
				nearest = minf(nearest, point.distance_to(contact))
				spread = maxf(spread, (point - ring.position).dot(diagonal))
			assert(nearest < .009 and spread > .31)
		checked += 1
	assert(checked == 2)
	print("Both ferry rings rest on their upper pins with four grab line attachments.")
