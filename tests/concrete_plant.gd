extends SceneTree

func _initialize() -> void:
	verify.call_deferred()

func fail(reason: String) -> void:
	printerr(reason)
	quit(1)

func pedal(game: Node3D, action: String, pressed: bool, strength := 1.0) -> void:
	if game.tablet_controls == null:
		if pressed:
			Input.action_press(action, strength)
		else:
			Input.action_release(action)
		return
	game._refresh_status()
	var pad_name := "pad_accelerate" if action == "ui_up" else "pad_brake"
	var pad := game.tablet_controls.pedals.get_node(pad_name) as TouchScreenButton
	var event := InputEventScreenTouch.new()
	event.position = pad.get_global_transform_with_canvas().origin
	event.pressed = pressed
	root.push_input(event, true)
	Input.flush_buffered_events()
	assert(Input.is_action_pressed(pad_name) == pressed)


func verify() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	game.set_physics_process(false)
	game._on_vehicle_selected(game.MIXER_TRUCK)
	await game._start_game()
	if "--drum-only" in OS.get_cmdline_user_args():
		if check_mixer_drum(game):
			game._finish_quit(false)
		return
	if "--foundation-fields-only" in OS.get_cmdline_user_args():
		if check_foundation_fields(game):
			game._finish_quit(false)
		return
	if "--reverse-delivery-only" in OS.get_cmdline_user_args():
		game.mission_index = 1
		game.free_drive = false
		game.construction_site.set_process(false)
		if check_mixer_reverse_approach(game, game._mission_destination()):
			game._finish_quit(false)
		return
	var plant = game.concrete_plant
	var hardware_sources := 0
	var hardware_groups := 0
	var silo_roots := 0
	for assembly in plant.get_children():
		if not assembly.has_meta(&"silo_fixed_hardware"):
			continue
		silo_roots += 1
		var counts: Vector2i = assembly.get_meta(&"silo_instance_counts")
		hardware_sources += counts.x
		hardware_groups += counts.y
		assert(not assembly.is_ancestor_of(plant.concrete_stream))
		for view: MultiMeshInstance3D in assembly.find_children("*", "MultiMeshInstance3D", false, false):
			assert(view.material_override != plant.loading_signal and view.material_override != plant.complete_signal)
			for source: MeshInstance3D in view.get_meta(&"static_detail_sources"):
				assert(not source.visible and source.mesh == view.multimesh.mesh)
	assert(silo_roots == 3 and hardware_sources == 618 and hardware_groups == 84,
		"Fixed silo hardware must retain three bounded groups of assemblies")
	plant.set_process(false)
	var road_edge: float = game.tram.SOUTH + game.ROAD_HALF
	var entry_x: float = plant.SPAWN.x
	for offset in [-1.25, 0.0, 1.25]:
		for step in range(7):
			var z: float = road_edge + step * .5
			if absf(game._surface_height(entry_x + offset, z) + .018) > .005:
				fail("The concrete plant entrance still has a raised curb across the loading lane")
				return
	var sidewalk_height: float = game._surface_height(entry_x + plant.ENTRY_HALF_WIDTH + 1.0, road_edge + 1.4)
	if sidewalk_height < .05:
		fail("The sidewalk beside the concrete plant entrance is missing")
		return
	if plant.conveyor_loads.size() != 8:
		fail("Both conveyor belts need visible aggregate")
		return
	var gravel: MeshInstance3D = plant.conveyor_loads[0]
	var prior_gravel_z := gravel.position.z
	var previous_listener: Vector3 = game.listener.global_position
	var previous_engine: bool = game.sound_on
	game.sound_on = false
	game.listener.global_position = plant.belt_audio.global_position
	var prior_travel: float = plant.conveyor_travel
	plant._process(.4)
	if not plant.belt_audio.playing or plant.belt_audio.stream.loop_mode != AudioStreamWAV.LOOP_FORWARD \
			or absf(plant.belt_audio.stream.get_length() * plant.BELT_SPEED - 2.4) > .0001:
		fail("The transfer roller loop must match the joint spacing even with the vehicle motor off")
		return
	var conveyor_travel: float = plant.conveyor_travel
	if not is_equal_approx(conveyor_travel,prior_travel+.34) \
			or plant.conveyor_belt_finish.get_shader_parameter("belt_offset") != conveyor_travel \
			or plant.conveyor_return_finish.get_shader_parameter("belt_offset") != -conveyor_travel:
		fail("The conveyor carrying and return faces did not move in opposite directions")
		return
	var gravel_z := gravel.position.z
	if absf(prior_gravel_z-gravel_z-.34) > .0001:
		fail("Aggregate did not travel at the same speed as the conveyor surface")
		return
	game.paused = true
	plant._process(.4)
	game.paused = false
	if plant.belt_audio.playing or plant.conveyor_travel != conveyor_travel or gravel.position.z != gravel_z:
		fail("The conveyor did not stop when the game was paused")
		return
	plant._process(2.5)
	if not plant.belt_audio.playing:
		fail("The roller loop did not resume")
		return
	game.listener.global_position += Vector3.RIGHT * 30
	plant._process(0.0)
	if plant.belt_audio.playing:
		fail("The distant roller loop was still running")
		return
	game.listener.global_position = previous_listener
	game.sound_on = previous_engine
	var wrapped_offset: float = plant.conveyor_belt_finish.get_shader_parameter("belt_offset")
	if not is_equal_approx(wrapped_offset,fposmod(plant.conveyor_travel,2.4)) \
			or absf(gravel_z-gravel.position.z-2.125) > .0001:
		fail("The belt seam wrapped but the aggregate jumped or changed speed")
		return
	var bay_lights: Array[Node] = plant.find_children("Mixer bay work light*", "SpotLight3D", false, false)
	if bay_lights.size() != 2:
		fail("The concrete loading bay needs two work lights")
		return
	var plate_lights := game.vehicle_model.find_children("Mixer plate spotlight*","SpotLight3D",true,false) as Array[Node]
	if plate_lights.size() != 2:
		fail("The mixer needs two rear registration plate lights")
		return
	var side_markers: Array[Node] = game.vehicle_model.find_children(
		"Mixer side marker lens*","MeshInstance3D",true,false)
	if side_markers.size() != 4:
		fail("The mixer needs two marker lenses on each side")
		return
	for night in [false,true,false]:
		game.time_mode = 1 if night else 0
		game._update_daylight(0)
		for lens: MeshInstance3D in side_markers:
			var finish := lens.material_override as StandardMaterial3D
			if (finish.emission_energy_multiplier > 0) != night:
				fail("Concrete mixer side markers disagree with time of day")
				return
		for lamp: SpotLight3D in plate_lights:
			if (lamp.light_energy > 0) != night:
				fail("Concrete mixer registration plate lighting disagrees with time of day")
				return
		for lamp: SpotLight3D in bay_lights:
			var target: Vector3 = plant.to_global(Vector3(-8,0,-4.54))
			var aim := -lamp.global_basis.z
			if lamp.visible != night or (lamp.light_energy > 0) != night \
					or aim.dot(lamp.global_position.direction_to(target)) < .999 \
					or lamp.global_position.distance_to(target) > lamp.spot_range:
				fail("Concrete loading bay lighting disagrees with time of day or misses the loading area")
				return
	if game.free_drive or plant.loaders.size() != 2 or game._vehicle_payload() != 0:
		fail("Concrete mixer or aggregate loaders missing")
		return
	var lenses: Array[Node] = game.vehicle_model.find_children("Mixer headlamp outer lens*", "MeshInstance3D", true, false)
	if lenses.size() != 2 or game.headlights.size() != 2:
		fail("The mixer needs two headlamps and two beams")
		return
	for index in lenses.size():
		var lens: MeshInstance3D = lenses[index]
		var beam: SpotLight3D = game.headlights[index]
		var center := lens.to_global(lens.get_aabb().get_center())
		if beam.global_position.distance_to(center) > .05:
			fail("The mixer headlight beam must originate at its lens")
			return
	for mode in [1, 0]:
		game.time_mode = mode
		game._update_daylight(0)
		for index in lenses.size():
			var lens: MeshInstance3D = lenses[index]
			var beam: SpotLight3D = game.headlights[index]
			var finish := lens.get_active_material(0) as StandardMaterial3D
			if beam.visible != (mode == 1) or (finish.emission_energy_multiplier > 0) != (mode == 1):
				fail("The mixer lenses and beams must follow the day-night cycle")
				return
	var wipers: Array[Node3D] = game.wiper_pivots
	game.weather.intensity = Vector2.RIGHT
	game._advance_wipers(PI / 5.4)
	if wipers.size() != 2 or wipers.any(func(pivot: Node3D): return pivot.basis.is_equal_approx(Basis.IDENTITY)):
		fail("Both mixer wipers must sweep in rain")
		return
	game.weather.intensity = Vector2.ZERO
	game._advance_wipers(2.0)
	if wipers.any(func(pivot: Node3D): return not pivot.basis.is_equal_approx(Basis.IDENTITY)):
		fail("The mixer wipers must park when precipitation ends")
		return
	game._change_seat()
	if not game.walker.visible:
		fail("Could not reach the mixer door on foot")
		return
	game._change_mission_vehicle(3)
	game.free_drive = true
	game._change_seat()
	if game.walker.visible or game.free_drive or game.vehicle_index != game.MIXER_TRUCK \
			or game.phone.current_job != plant.TASKS[0] or not game.mission_marker.visible:
		fail("Boarding the mixer from free exploration must start its pickup task")
		return
	# A short approach still shows arrows, including a reverse cue after an overshoot.
	var spawn_pose: Transform3D = game.ambulance.transform
	for offset in [-1.4, .9]:
		game.ambulance.position = plant.LOAD_STOP + Vector3.BACK * offset
		game._update_route_arrows()
		var arrow: Node3D = game.route_arrows[0]
		var arrow_direction := -arrow.basis.z
		if not arrow.visible or arrow_direction.z * signf(offset) >= -.95 \
				or (offset > 0.0 and (not game.turn_preview.visible or game.turn_preview.text != tr("Reverse"))):
			fail("The loading arrows did not guide the mixer back to the chute at offset %s" % offset)
			return
	game.ambulance.transform = spawn_pose
	pedal(game, "ui_up", true, .3)
	for tick in 800:
		game._process(1.0/60.0)
		if game.ambulance.position.z >= plant.LOAD_STOP.z - .25:
			break
	pedal(game, "ui_up", false)
	pedal(game, "ui_down", true)
	for tick in 100:
		game._process(1.0/60.0)
		if absf(game.speed) < .12:
			break
	pedal(game, "ui_down", false)
	if game.ambulance.position.distance_to(plant.LOAD_STOP) >= .53 or absf(game.speed) >= .12:
		fail("Could not stop the mixer under the chute: %s, speed %s" % [game.ambulance.position, game.speed])
		return
	var stopped_position: Vector3 = game.ambulance.position
	var mixer: Node3D = game.vehicle_model.get_child(0)
	var hopper: Node3D = mixer.find_child("Charging hopper",true,false)
	var stream: MeshInstance3D = plant.concrete_stream
	var stop_line := plant.get_node("Mixer loading stop line") as MeshInstance3D
	var front_at_stop: float = plant.LOAD_STOP.z + game.front_reach
	if absf(stop_line.global_position.z - front_at_stop - .10) > .035:
		fail("The loading stop line must sit just ahead of the correctly aligned mixer")
		return
	var aligned_hopper: Vector3 = hopper.global_position - stopped_position + plant.LOAD_STOP
	if Vector2(aligned_hopper.x,aligned_hopper.z).distance_to(Vector2(stream.global_position.x,stream.global_position.z)) > .03:
		fail("Loading chute does not line up with the truck hopper")
		return
	game._update_concrete_pickup(1.0)
	game.sound_on = true
	game.vehicle_audio.update(game, 1.0)
	assert(game.vehicle_audio.mixer_drum.playing and game.vehicle_audio.concrete_flow.playing)
	assert(game.vehicle_audio.mixer_drum.global_position.is_equal_approx(mixer.drum.global_position))
	assert(game.vehicle_audio.concrete_flow.global_position.is_equal_approx(stream.global_position))
	var mixing_pitch: float = game.vehicle_audio.mixer_drum.pitch_scale
	if not stream.visible or not plant.loading_signal.emission_enabled \
			or plant.complete_signal.emission_enabled or game.mission_index != 0:
		fail("The chute did not load the stopped truck")
		return
	game._refresh_status()
	if not game.arrival_progress.visible or not is_equal_approx(game.arrival_progress.value, game.concrete_load_elapsed) \
			or game.arrival_progress.max_value != plant.LOAD_SECONDS \
			or game.status_label.text != tr("Loading concrete. Stay stopped."):
		fail("The loading stage must show timed progress and a clear instruction")
		return

	game.ambulance.position.x += 1.0
	game._update_concrete_pickup(1.0)
	game.vehicle_audio.update(game, 1.0)
	assert(game.vehicle_audio.mixer_drum.playing and not game.vehicle_audio.concrete_flow.playing)
	if stream.visible or plant.loading_signal.emission_enabled or game.concrete_load_elapsed != 0.0:
		fail("Filling did not stop when the mixer left the chute")
		return
	game._refresh_status()
	if game.arrival_progress.visible:
		fail("Leaving the chute must hide the loading progress")
		return

	game.ambulance.position = stopped_position
	var wallet: int = game.wallet
	game._update_concrete_pickup(plant.LOAD_SECONDS)
	game._update_concrete_pickup(plant.LOAD_SECONDS)
	if plant.loading_signal.emission_enabled or not plant.complete_signal.emission_enabled or game.mission_index != 1 \
			or game._vehicle_payload() <= 0 or game.wallet != wallet+10:
		fail("Concrete pickup did not award and load the truck exactly once")
		return
	if game.phone.current_job != plant.TASKS[1] or game.phone.vehicle_action != game.phone.Action.DELIVER \
			or game.phone.messages.count(plant.TASKS[1]) != 1:
		fail("Finishing pickup must send exactly one delivery instruction to the phone")
		return
	var loaded_destination: Vector3 = game._mission_destination()
	var delivery_bay: Vector3 = game.ConstructionSite.MIXER_DELIVERY_STOP
	if not game.mission_marker.visible \
			or not Vector2(loaded_destination.x, loaded_destination.z).is_equal_approx(Vector2(delivery_bay.x, delivery_bay.z)) \
			or game.mission_label.text != tr(plant.TASKS[1]) \
			or not game.turn_preview.visible or game.turn_preview.text != tr("Reverse"):
		fail("Finishing pickup must immediately show the delivery task, destination and reverse guidance")
		return
	game.ambulance.position.x += 1.0
	game._update_concrete_pickup(.1)
	if plant.complete_signal.emission_enabled or plant.loading_signal.emission_enabled:
		fail("The loading signal stayed on after the full mixer left the bay")
		return
	game.ambulance.position = stopped_position
	var loaded_weight: float = game._vehicle_payload()
	var receipt: String = plant.LOADED_RECEIPT
	game._change_seat()
	if not game.walker.visible:
		fail("Could not park the loaded mixer")
		return
	var loaded_pose: Transform3D = game.parked_cars[game.MIXER_TRUCK].transform
	var second_car: Node3D = game.parked_cars[3]
	game.walker.position = second_car.to_global(Vector3(game.parked_sizes[3].x + .55, 0,
		game._parked_driver_door_z(3)))
	game._change_seat()
	if game.walker.visible or game.vehicle_index != 3:
		fail("Could not switch from the loaded mixer to another car")
		return
	game._save_checkpoint()
	game.queue_free()
	await process_frame
	game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	game.set_physics_process(false)
	var resume := game.find_child("ResumeCheckpoint", true, false) as Button
	if not resume:
		fail("The concrete pickup did not save a checkpoint")
		return
	resume.pressed.emit()
	plant = game.concrete_plant
	plant.set_process(false)
	var parked_mixer: Node3D = game.parked_cars[game.MIXER_TRUCK]
	if game.vehicle_index != 3 or not parked_mixer.visible or not parked_mixer.transform.is_equal_approx(loaded_pose):
		fail("Resuming another vehicle must leave the loaded mixer in its parking position")
		return
	game._change_seat()
	game.walker.position = parked_mixer.to_global(Vector3(game.parked_sizes[game.MIXER_TRUCK].x + .55,
		0, game._parked_driver_door_z(game.MIXER_TRUCK)))
	game._change_seat()
	game._update_concrete_pickup(plant.LOAD_SECONDS)
	if game.vehicle_index != game.MIXER_TRUCK or game.mission_index != 1 \
			or game._vehicle_payload() != loaded_weight or game.wallet != wallet + 10 \
			or game.phone.delivery_receipts.count(receipt) != 1:
		fail("Resuming must preserve the load, reward and receipt without filling again")
		return
	game._update_route_arrows()
	var reverse_arrow: Node3D = game.route_arrows[0]
	if not reverse_arrow.visible or reverse_arrow.position.z >= game.ambulance.position.z \
			or game.turn_preview.text != tr("Reverse") or not game.turn_preview.visible:
		fail("The loaded mixer did not show reverse guidance out of the bay")
		return
	# Back to the staging point with the full load after resuming.
	pedal(game, "ui_down", true, .6)
	for tick in 1000:
		game._process(1.0 / 60.0)
		if game.ambulance.position.z <= plant.SPAWN.z + .3:
			break
	pedal(game, "ui_down", false)
	if game.ambulance.position.z > plant.SPAWN.z + .3 or plant.concrete_stream.visible \
			or game._vehicle_payload() != loaded_weight or game.wallet != wallet + 10:
		fail("The full mixer could not reverse out: pose %s, speed %s, stream %s, weight %s, wallet %s" % [game.ambulance.position, game.speed, plant.concrete_stream.visible, game._vehicle_payload(), game.wallet])
		return
	game.speed = 0.0
	game._change_seat()
	if not game.walker.visible:
		fail("Could not leave the loaded mixer at its staging point")
		return
	var mixer_door: Vector3 = game.walker.global_position
	var patrol: Node3D = game.parked_cars[1]
	var size: Vector2 = game.parked_sizes[1]
	var patrol_door := patrol.to_global(Vector3(size.x + .65, 0, -size.y * .27))
	patrol_door.y = game._foot_height(patrol_door.x, patrol_door.z)
	game.walker.global_position = patrol_door
	game._change_seat()
	if game.walker.visible or game.vehicle_index != 1 or game._vehicle_payload() != 0.0:
		fail("Switching vehicles must leave the concrete in the parked mixer")
		return
	game._change_seat()
	game.walker.global_position = mixer_door
	game._change_seat()
	if game.walker.visible or game.vehicle_index != game.MIXER_TRUCK \
			or game._vehicle_payload() != loaded_weight or game.wallet != wallet + 10 \
			or game.phone.delivery_receipts.count(receipt) != 1:
		fail("Returning to the mixer must restore the same concrete load and receipt")
		return
	var delivery_stop: Vector3 = game.ConstructionSite.MIXER_DELIVERY_STOP
	var destination: Vector3 = game._mission_destination()
	if not game.mission_marker.visible or Vector2(destination.x, destination.z) != Vector2(delivery_stop.x, delivery_stop.z):
		fail("The loaded mixer did not receive a marker at the construction site")
		return
	game.ambulance.position = Vector3(-412, game._surface_height(-412, 41.85), 41.85)
	game.ambulance.rotation.y = -PI * .5
	game._update_route_arrows()
	if not game.route_arrows[0].visible or absf(game.route_arrows[0].position.z - 41.85) > .05:
		fail("The delivery route did not leave room at the tram platform")
		return
	game.ambulance.position = Vector3(-310, game._surface_height(-310, 41), 41)
	game._update_route_arrows()
	if not game.route_arrows[1].visible or game.route_arrows[1].position.z <= 43.0:
		fail("The delivery route did not turn into the construction entrance")
		return
	game.ambulance.position = destination - Vector3.BACK * 14.0
	game.ambulance.position.y = game._surface_height(game.ambulance.position.x, game.ambulance.position.z)
	game.ambulance.rotation.y = PI
	game.speed = 0.0
	pedal(game, "ui_up", true, .3)
	for tick in 800:
		game._process(1.0 / 60.0)
		if game.ambulance.position.z >= destination.z - .5:
			break
	pedal(game, "ui_up", false)
	pedal(game, "ui_down", true)
	for tick in 100:
		game._process(1.0 / 60.0)
		if absf(game.speed) < .12:
			break
	pedal(game, "ui_down", false)
	if game.ambulance.position.distance_to(destination) >= 1.0 or absf(game.speed) >= .12:
		fail("The delivery bay was not reachable from the construction entrance: %s vs %s" % [game.ambulance.position, destination])
		return
	if not check_mixer_reverse_approach(game, destination):
		return
	var construction = game.construction_site
	var foundation_before: Transform3D = construction.wet_slab.global_transform
	game._update_concrete_pickup(1.5)
	game.sound_on = true
	game.vehicle_audio.update(game, 1.0)
	assert(game.vehicle_audio.concrete_flow.playing and game.vehicle_audio.mixer_drum.pitch_scale > mixing_pitch)
	game.paused = true
	game.vehicle_audio.update(game, 0.0)
	assert(not game.vehicle_audio.concrete_flow.playing and not game.vehicle_audio.mixer_drum.playing)
	game.paused = false
	game.vehicle_audio.update(game, .1)
	assert(game.vehicle_audio.concrete_flow.playing)
	var delivery_mixer = game.vehicle_model.get_child(0)
	assert(game.vehicle_audio.concrete_flow.global_position.is_equal_approx(delivery_mixer.falling_concrete.global_position))
	if not delivery_mixer.falling_concrete.visible:
		fail("The unloading chute did not pour at the marked stop")
		return
	game._refresh_status()
	if not game.arrival_progress.visible or not is_equal_approx(game.arrival_progress.value, game.concrete_unload_elapsed) \
			or game.arrival_progress.max_value != plant.UNLOAD_SECONDS \
			or game.status_label.text != tr("Pouring concrete. Stay stopped."):
		fail("The pouring stage must show its own timed progress")
		return

	# A child can roll forward and try the marked stop again without losing the load.
	game.speed = .3
	game._update_concrete_pickup(plant.UNLOAD_SECONDS)
	game._refresh_status()
	game.vehicle_audio.update(game, .1)
	assert(not game.vehicle_audio.concrete_flow.playing and game.vehicle_audio.mixer_drum.playing)
	if game.concrete_unload_elapsed != 0.0 or game.arrival_progress.visible \
			or not construction.wet_slab.global_transform.is_equal_approx(foundation_before) \
			or delivery_mixer.falling_concrete.visible or game.mission_index != 1 \
			or not is_equal_approx(game._vehicle_payload(), loaded_weight) \
			or game.wallet != wallet + 10 or game.phone.delivery_receipts.has(plant.TASKS[2]) \
			or game.phone.current_job != plant.TASKS[1] or not game.mission_marker.visible:
		fail("Rolling during the pour must keep the load and delivery directions without paying")
		return
	game.speed = 0.0
	game._update_concrete_pickup(1.5)
	if not is_equal_approx(game.concrete_unload_elapsed, 1.5) or not delivery_mixer.falling_concrete.visible:
		fail("Stopping again at the delivery marker must restart the pour from zero")
		return

	game._update_concrete_pickup(4.0)
	game._update_concrete_pickup(5.0)
	if game.mission_index != 2 or game._vehicle_payload() != 0.0 \
			or game.wallet != wallet + 30 or game.mission_marker.visible \
			or game.phone.delivery_receipts.count(plant.TASKS[2]) != 1 \
			or game.phone.messages.count(plant.TASKS[2]) != 1:
		fail("Delivery did not empty the drum, pay once and issue a receipt")
		return
	var foundation_after: Transform3D = construction.wet_slab.global_transform
	var concrete_volume := (foundation_after.basis.x.length() - foundation_before.basis.x.length()) * 8.8 * .10
	if not is_equal_approx(concrete_volume, 2.0):
		fail("The visible foundation did not gain the expected 2 cubic metres")
		return
	print("The visible foundation gained %.2f cubic metres." % concrete_volume)
	# Reopen immediately after the receipt, without a second checkpoint save.
	var delivery_receipt: String = plant.TASKS[2]
	game.queue_free()
	await process_frame
	game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	game.set_physics_process(false)
	plant = game.concrete_plant
	plant.set_process(false)
	if game.wallet != wallet + 30 or game.phone.delivery_receipts.count(delivery_receipt) != 1:
		fail("Reopening after delivery must preserve exactly one payout and receipt")
		return
	resume = game.find_child("ResumeCheckpoint", true, false) as Button
	if resume != null and resume.is_visible_in_tree():
		resume.pressed.emit()
		game._update_concrete_pickup(plant.LOAD_SECONDS)
		if game.mission_index != 2 or game._vehicle_payload() != 0.0 or game.wallet != wallet + 30 \
				or not is_equal_approx(game.construction_site.supplied_concrete_kg, 4800.0) \
				or game.phone.delivery_receipts.count(delivery_receipt) != 1:
			fail("Resuming a completed delivery must leave the mixer empty and never pay twice")
			return
	print("Reopened immediately after concrete delivery and verified the saved payout and receipt.")
	game.ambulance.hide()
	game.sound_on = true
	# Run an entire remote cycle. The work continues without starting inaudible voices.
	game.listener.global_position = plant.global_position + Vector3.RIGHT * 100
	var remote_flow := false
	for tick in 300:
		plant._process(.1)
		for loader in plant.loaders:
			remote_flow = remote_flow or loader.fall.visible
			if loader.sound.playing or loader.impact.playing or loader.pump.playing or plant.belt_audio.playing:
				fail("Distant concrete plant equipment started an inaudible sound")
				return
	if not remote_flow:
		fail("Moving the listener away stopped aggregate delivery")
		return
	var material_frequencies: Array[float] = []
	for item in plant.loaders:
		var finish := item.stock.material_override as ShaderMaterial
		if not finish or finish.get_shader_parameter("triplanar_grain") != true \
				or item.cargo.material_override != finish or item.fall.material_override != finish \
				or item.receiving.material_override != finish:
			fail("Each aggregate must retain its own finish throughout loading and tipping")
			return
		material_frequencies.append(float(finish.get_shader_parameter("frequency")))
	if material_frequencies[0] <= material_frequencies[1]:
		fail("The sand must use finer grain than the gravel")
		return
	for item in plant.loaders:
		var flow: MeshInstance3D = item.fall
		var flow_widths: Array[float] = []
		for phase: float in [16.0,16.2,16.55,17.2,17.5]:
			plant._pose_loader(item,phase)
			flow_widths.append(flow.scale.x if flow.visible else 0.0)
		if flow_widths[0] != 0.0 or flow_widths[1] <= 0.0 \
				or flow_widths[1] >= flow_widths[2] or flow_widths[2] < .95 \
				or flow_widths[3] <= 0.0 or flow_widths[3] >= flow_widths[2] \
				or flow_widths[4] != 0.0:
			fail("The tipping stream must grow, narrow and stop")
			return
		plant._pose_loader(item,item.time)
		var seen := Vector3i.ZERO
		var start: Vector3 = item.loader.position
		var bucket: Node3D = item.bucket
		var runners := bucket.find_children("Bucket heel wear runner*", "MeshInstance3D", false, false)
		if runners.size() != 5:
			fail("Each working loader needs five wear runners attached to its bucket")
			return
		var runner := runners[0] as MeshInstance3D
		var runner_start := runner.global_transform
		var plates := bucket.find_children("Bucket side wear plate*", "MeshInstance3D", false, false)
		var bolts := bucket.find_children("Bucket side plate bolt*", "MeshInstance3D", false, false)
		if plates.size() != 2 or bolts.size() != 6:
			fail("Each working loader needs two side plates and six bolts attached to its bucket")
			return
		if item.wheels.size() != 4:
			fail("The working loader needs four wheel pivots")
			return
		game.listener.global_position = item.loader.global_position + Vector3.UP * 2
		var forward_steps := 0
		var reverse_steps := 0
		var stopped_steps := 0
		for tick in 310:
			var before: Vector3 = item.loader.position
			var wheel_bases: Array[Basis] = []
			for wheel: Node3D in item.wheels:
				wheel_bases.append(wheel.basis)
			plant._process(.10)
			var travel: float = (item.loader.position - before).dot(item.loader.basis.z)
			var phase: float = item.time
			if (phase > 4.3 and phase < 6.8) or (phase > 15.2 and phase < 16.4):
				if not item.pump.playing or item.pump.get_parent() != item.arm:
					fail("Stationary loader must sound at the lift arm during lifting and tipping")
					return
			elif (phase > 7.2 and phase < 15.0) or phase > 20.2:
				if item.pump.playing:
					fail("Driving alone must not run the loader hydraulics")
					return
			var motor: AudioStreamPlayer3D = item.loader.get_meta("special_motor_player") if item.loader.has_meta("special_motor_player") else null
			if absf(travel) > .025:
				assert(motor and motor.playing and motor.get_parent() == item.loader)
				assert(motor.stream == game.vehicle_audio.loop(game.vehicle_audio.profile("wheel_loader").engine))
			elif is_zero_approx(travel):
				assert(not motor or not motor.playing)
			forward_steps += int(travel > .025)
			if absf(travel) > .025 and item.sound.playing != (travel < 0):
				fail("Nearby loader warning must follow reverse travel")
				return
			reverse_steps += int(travel < -.025)
			stopped_steps += int(is_zero_approx(travel))
			for index in item.wheels.size():
				var wheel: Node3D = item.wheels[index]
				var contact_motion := wheel.global_basis.x.normalized().cross(Vector3.DOWN)
				var forward := -contact_motion.dot(item.loader.global_basis.z.normalized())
				if absf(forward) < .99:
					fail("Loader wheel axle is out of line with the direction of travel")
					return
				var angle := signf(forward) * travel / float(wheel.get_meta("radius"))
				if not wheel.basis.is_equal_approx(wheel_bases[index] * Basis(Vector3.RIGHT, angle)):
					fail("Loader wheel %d did not match signed travel at tick %d" % [index, tick])
					return
			if item.impact.playing != item.fall.visible:
				fail("Aggregate impact audio must only play during tipping")
				return
			if item.impact.playing and absf(item.impact.position.y - plant.SCREEN_TOP) > .001:
				fail("Aggregate impact audio must originate at the receiving screen")
				return
			if item.cargo.visible: seen.x = 1
			if item.fall.visible:
				if runner.global_transform.basis.is_equal_approx(runner_start.basis):
					fail("The wear runner did not rotate with the lifted bucket")
					return
				var stream_bounds := flow.transform * flow.get_aabb()
				for plate: MeshInstance3D in plates:
					var to_plant: Transform3D = plant.global_transform.affine_inverse()
					var plate_bounds := (to_plant * plate.global_transform) * plate.get_aabb()
					if plate_bounds.intersects(stream_bounds):
						fail("A bucket side plate intersects the aggregate stream")
						return
				if stream_bounds.position.z < plant.SCREEN_BACK or stream_bounds.end.z > plant.SCREEN_FRONT \
					or absf(stream_bounds.position.y-plant.SCREEN_TOP) > .003 or stream_bounds.size.y < .45:
					fail("The aggregate flow must fall from the lifted bucket onto the screen")
					return
				if seen.y == 0:
					var active_time: float = item.time
					game.paused = true
					plant._process(.1)
					if item.pump.playing or item.impact.playing or item.time != active_time:
						fail("Pausing must stop the sound and freeze the tipping cycle")
						return
					game.paused = false
					game.sound_on = false
					plant._process(0.0)
					if not item.impact.playing or not item.fall.visible:
						fail("Disabling the player engine must not silence falling aggregate")
						return
					game.sound_on = true
					plant._process(0.0)
					if not item.impact.playing:
						fail("The tipping sound must continue when the engine is enabled")
						return
				seen.y = 1
			if item.loader.position.distance_to(start) > 4.0: seen.z = 1
		if min(forward_steps, reverse_steps, stopped_steps) == 0:
			fail("Each loader must drive forward, reverse and stop during the wheel check")
			return
		if seen != Vector3i.ONE:
			fail("Aggregate loader did not complete its collection and tipping cycle")
			return
	if plant.loaders[0].impact.stream != plant.loaders[1].impact.stream:
		fail("Sand and gravel should share one audio sample")
		return
	print("Mixer drove into both bays. Pickup, saved payload, a single delivery payout and receipt, and both aggregate cycles verified.")
	game._finish_quit(false)

func check_mixer_drum(game: Node3D) -> bool:
	var mixer = game.vehicle_model.get_child(0)
	var drum: Node3D = mixer.drum
	var track := drum.get_node("Mixing drum support track") as MeshInstance3D
	var axle := drum.get_parent_node_3d()
	var rest := drum.transform
	if mixer.drum_rollers.size() != 2:
		fail("Mixing drum needs two support rollers")
		return false
	var max_contact_error := 0.0
	for discharging in [false, true]:
		for tick in 220:
			var drum_before := drum.basis
			var roller_before: Array = mixer.drum_rollers.map(func(roller: Node3D): return roller.basis)
			mixer.update_mixer(.05, 0.0, discharging, 0.0, 0.0)
			var rotation := .05 * (-1.85 if discharging else .65)
			if not drum.basis.is_equal_approx(drum_before * Basis(Vector3.UP, rotation)) \
					or not drum.position.is_equal_approx(rest.origin) or drum.basis.y.dot(rest.basis.y) < .9999:
				fail("Mixing drum drifted or failed to rotate around its own axis")
				return false
			var center := axle.to_local(track.global_position)
			for index in mixer.drum_rollers.size():
				var roller: Node3D = mixer.drum_rollers[index]
				var offset := roller.position - center
				var error := absf(Vector2(offset.x, offset.z).length() - mixer.DRUM_TRACK_RADIUS - mixer.DRUM_ROLLER_RADIUS)
				max_contact_error = maxf(max_contact_error, error)
				var expected := Basis(Vector3.UP, -rotation * mixer.DRUM_TRACK_RADIUS / mixer.DRUM_ROLLER_RADIUS)
				if absf(offset.y) > .001 or error > .008 or not roller.basis.is_equal_approx(roller_before[index] * expected):
					fail("Mixing drum lost contact or the roller turned at the wrong speed")
					return false
	print("Mixer rotated in both modes with no axial drift; maximum roller contact deviation %.1f mm." % (max_contact_error * 1000.0))
	return true

func check_foundation_fields(game: Node3D) -> bool:
	var site = game.construction_site
	site.set_process(false)
	var cured: Array[AABB] = []
	for index in [2, 3]:
		var slab := site.get_node("House foundation %d" % index) as MeshInstance3D
		var bounds := slab.global_transform * slab.get_aabb()
		if not is_equal_approx(bounds.end.y, .40):
			fail("A completed foundation is below its planned surface")
			return false
		cured.append(bounds)
	var hose_outlet: Vector3 = site.PUMP_FORM + Vector3.UP
	var initial_wet: Transform3D = site.wet_slab.global_transform
	for step in range(1, 5):
		site.update_pump(1.25, hose_outlet, true)
		var fraction := step / 4.0
		var slab: MeshInstance3D = site.pump_slab
		var bounds := slab.global_transform * slab.get_aabb()
		var volume := bounds.size.x * bounds.size.y * bounds.size.z
		if not is_equal_approx(site.pump_fill, fraction) or not is_equal_approx(volume, 1.22 * 1.22 * .27 * fraction):
			fail("Pump form volume failed at fraction %.2f (measured %.4f cubic metres)" % [fraction, volume])
			return false
		if not is_equal_approx(bounds.position.y, -.02):
			fail("The concrete must rise from the bottom of the pump form")
			return false
	if not site.wet_slab.global_transform.is_equal_approx(initial_wet):
		fail("Pumping its own form changed the mixer delivery field")
		return false
	site.set_foundation_supply(4800.0)
	for index in [2, 3]:
		var slab := site.get_node("House foundation %d" % index) as MeshInstance3D
		if not (slab.global_transform * slab.get_aabb()).is_equal_approx(cured[index - 2]):
			fail("A new pour altered a completed foundation")
			return false
	print("Pump form rose from its base in four equal steps to %.3f cubic metres; both cured slabs remained at their finished level." %
		(1.22 * 1.22 * .27))
	return true

func check_mixer_reverse_approach(game: Node3D, destination: Vector3) -> bool:
	game.ambulance.rotation.y = PI
	game.speed = 0.0
	game.ambulance.position = destination + Vector3.BACK * 1.65
	game.ambulance.position.y = game._surface_height(game.ambulance.position.x, game.ambulance.position.z)
	game._update_route_arrows()
	var delivery_arrow: Node3D = game.route_arrows[0]
	if not delivery_arrow.visible or delivery_arrow.position.z >= game.ambulance.position.z \
			or game.turn_preview.text != tr("Reverse") or not game.turn_preview.visible:
		fail("The delivery bay did not show reverse guidance after overshooting")
		return false
	game._process(1.0 / 60.0)
	pedal(game, "ui_down", true, .3)
	for tick in 750:
		game._process(1.0 / 60.0)
		if game.ambulance.position.z <= destination.z + .45:
			break
	pedal(game, "ui_down", false)
	for tick in 90:
		game._process(1.0 / 60.0)
		if absf(game.speed) < .12:
			break
	if game.ambulance.position.distance_to(destination) >= 1.0 or absf(game.speed) >= .12:
		fail("The mixer could not reverse back onto the concrete stop: %s vs %s" % [game.ambulance.position, destination])
		return false
	print("The mixer followed the reverse guide to the delivery stop.")
	return true
