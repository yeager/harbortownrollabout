extends SceneTree

func _initialize() -> void:
	call_deferred("check_landing")

func check_landing() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	var aircraft: Node3D = game.medical_helicopter
	var pad: Vector3 = game.HOSPITAL_HELIPAD
	_check_cabin(aircraft)
	_check_plant(game, pad)
	var deck := game.find_child("Hospital rooftop helipad", true, false) as MeshInstance3D
	var landing := deck.global_transform * deck.get_aabb()
	assert(landing.get_center().is_equal_approx(pad - Vector3.UP * .15))
	assert(is_equal_approx(landing.end.y, pad.y))
	assert(deck.material_override in game.ground_finishes)
	assert(deck.material_override.shader == preload("res://environment/helipad.gdshader"))
	assert(deck.mesh.get_faces().size() == 192 * 3)
	var lamps := game.find_child("Helipad perimeter lights", true, false) as MultiMeshInstance3D
	assert(lamps.multimesh.instance_count == 12)
	var distant := game.find_child("Distant helipad lights", true, false) as MultiMeshInstance3D
	assert(lamps.get_node(lamps.visibility_parent) == distant)
	assert(distant.visibility_range_begin == 16.0 and distant.multimesh.instance_count == 12)
	for i in 12:
		assert(lamps.multimesh.get_instance_transform(i).is_equal_approx(distant.multimesh.get_instance_transform(i)))
	var detailed := lamps.multimesh.mesh
	var simplified := distant.multimesh.mesh
	assert(detailed.get_aabb().is_equal_approx(simplified.get_aabb()))
	assert(simplified.get_surface_count() == 2 and simplified.get_faces().size() <= 96 * 3)
	var faces := []
	for i in simplified.get_surface_count():
		faces.append(simplified.surface_get_material(i))
	assert(detailed.surface_get_material(0) in faces and detailed.surface_get_material(1) in faces)
	var patrol: Node3D = game.helicopter
	if not game.local_bodies.folder.is_empty() and FileAccess.file_exists(game.local_bodies.folder.path_join("helicopter.glb")):
		_check_patrol_lamps(patrol, game.patrol_landing_lights)
	var pod := patrol.find_child("Patrol observation camera", true, false) as MeshInstance3D
	assert(pod and pod.mesh.get_surface_count() == 3)
	var pod_bounds: AABB = patrol.global_transform.affine_inverse() * pod.global_transform * pod.get_aabb()
	assert(pod_bounds.position.y > .2 and pod_bounds.end.y < .9 and pod_bounds.position.z > 2.6)
	var patrol_mesh: AABB = game._model_bounds(patrol, patrol)
	var medical_mesh: AABB = game._model_bounds(aircraft, aircraft)
	if FileAccess.file_exists(game.local_bodies.folder.path_join("medical.glb")) and not game.local_bodies.folder.is_empty():
		var fitted := aircraft.find_child("Local medical fuselage", true, false) as Node3D
		if not fitted or not fitted.is_visible_in_tree() or not aircraft.main_rotor.is_visible_in_tree() or not aircraft.tail_rotor.is_visible_in_tree():
			printerr("Medical body and both animated rotors must be visible together")
			quit(1)
			return
		var panels := fitted.find_children("*", "MeshInstance3D", true, false)
		assert(not panels.is_empty())
		var shell := panels[0] as MeshInstance3D
		assert(shell != null)
		_check_medical_nose(shell, aircraft)
	var initial_patrol := patrol.transform * patrol_mesh
	var initial_medical := aircraft.transform * medical_mesh
	if initial_patrol.position.y - initial_medical.end.y < 8.0 and initial_patrol.position.z - initial_medical.end.z < 8.0:
		printerr("Helicopter models must be separated before the first update")
		quit(1)
		return
	var audio: AudioStreamPlayer3D = aircraft.rotor_audio
	var rotor_loop := audio.stream as AudioStreamWAV
	if not rotor_loop or rotor_loop.loop_mode != AudioStreamWAV.LOOP_FORWARD or audio.bus != &"Traffic and radio" or audio.playing:
		printerr("Rotor sound did not use a spatial loop on the traffic bus, silent at the menu")
		quit(1)
		return
	var patrol_audio: AudioStreamPlayer3D = game.patrol_rotor_audio
	var police_loop := patrol_audio.stream as AudioStreamWAV
	if patrol_audio.get_parent() != patrol or patrol_audio.playing or patrol_audio.bus != audio.bus \
			or police_loop == null or police_loop.loop_mode != AudioStreamWAV.LOOP_FORWARD \
			or police_loop.data == rotor_loop.data:
		printerr("Police rotor audio must be spatial, looped and silent in the menu")
		quit(1)
		return
	game._start_game()
	game._process(0.0)
	if not audio.playing or not patrol_audio.playing:
		printerr("Rotor sound did not start during play")
		quit(1)
		return
	var medical_level := audio.volume_db
	var police_level := patrol_audio.volume_db
	var medical_loop := audio.get_stream_playback()
	var patrol_loop := patrol_audio.get_stream_playback()
	var previous_shop: int = game.shops.inside
	game.shops.inside = 0
	for loss in [6.0, 12.0, 12.0, 6.0, 0.0]:
		if loss < game.vehicle_audio.street_loss_db:
			game.shops.inside = previous_shop
		game.vehicle_audio.update(game, .125)
		game._update_patrol(0.0)
		assert(is_equal_approx(audio.volume_db, medical_level - loss))
		assert(is_equal_approx(patrol_audio.volume_db, police_level - loss))
		assert(audio.get_stream_playback() == medical_loop and patrol_audio.get_stream_playback() == patrol_loop)
	print("Both rotor loops followed shop entry and exit without restarting.")
	var saved_angle: float = game.patrol_angle
	game.patrol_angle = PI * .5
	game._update_patrol(0.0)
	var slow_pitch := patrol_audio.pitch_scale
	var slow_gain := patrol_audio.volume_db
	game.patrol_angle = PI
	game._update_patrol(0.0)
	if patrol_audio.pitch_scale <= slow_pitch or patrol_audio.volume_db <= slow_gain:
		printerr("Police rotor mix did not respond to patrol pace")
		quit(1)
		return
	game.patrol_angle = saved_angle
	game._update_patrol(0.0)
	for helicopter: Node3D in [game.helicopter, aircraft]:
		var crew := helicopter.find_child("FlightCrew", true, false)
		var pilot := crew.get_node_or_null("Driver") as Node3D if crew != null else null
		if pilot == null or not pilot.is_visible_in_tree():
			printerr("Missing pilot during flight for ", helicopter.name)
			quit(1)
			return
		var footboard := helicopter.find_child("Flight deck footboard", true, false) as MeshInstance3D
		for member: Node3D in crew.get_children():
			for boot_name in ["Left boot", "Right boot"]:
				var boot := member.get_node("Seated legs/" + boot_name) as MeshInstance3D
				var sole := boot.get_aabb().get_center()
				sole.y = boot.get_aabb().position.y
				var point := footboard.to_local(boot.to_global(sole))
				var platform := footboard.get_aabb()
				assert(absf(point.y - platform.end.y) < .002)
				assert(point.x >= platform.position.x and point.x <= platform.end.x)
				assert(point.z >= platform.position.z and point.z <= platform.end.z)
	var beacon := aircraft.find_child("Belly beacon lens", true, false) as MeshInstance3D
	var prior_time: float = aircraft.flight_seconds
	aircraft.flight_seconds = floorf(prior_time)
	aircraft.advance(0.0)
	var bright: bool = beacon != null and beacon.material_override is StandardMaterial3D and beacon.material_override.emission_energy_multiplier > 2.0
	aircraft.advance(.5)
	if not bright or beacon.material_override.emission_energy_multiplier > .1:
		printerr("Medical helicopter belly beacon must pulse once per second")
		quit(1)
		return
	aircraft.flight_seconds = prior_time
	aircraft.advance(0.0)
	var skids := aircraft.find_children("Black tubular skid*", "MeshInstance3D", true, false)
	if skids.size() != 2 or aircraft.main_rotor.get_child_count() != 8 or aircraft.tail_rotor.get_child_count() != 11:
		printerr("Medical aircraft is missing skids or working rotor assemblies")
		quit(1)
		return
	for hub: Node3D in [game.main_rotor, game.tail_rotor, aircraft.main_rotor, aircraft.tail_rotor]:
		if not hub.has_node("Rotor motion blur"):
			printerr("An airborne rotor is missing its motion blur")
			quit(1)
			return
	var patrol_blades: Array[Node] = game.tail_rotor.find_children("Tail blade*", "MeshInstance3D", true, false)
	var patrol_blur := game.tail_rotor.get_node("Rotor motion blur") as MeshInstance3D
	var patrol_finish := patrol_blur.material_override as ShaderMaterial
	if patrol_blades.size() != 4 or float(patrol_finish.get_shader_parameter("blade_count")) != 4.0:
		printerr("Police tail rotor needs four blades and matching motion blur")
		quit(1)
		return
	var hubs: Array[Node3D] = [game.main_rotor, game.tail_rotor, aircraft.main_rotor, aircraft.tail_rotor]
	var blade_names := ["Main blade*", "Tail blade*", "Main rotor blade*", "Fenestron blade*"]
	for i in hubs.size():
		if not hubs[i].find_child(blade_names[i], true, false) is MeshInstance3D:
			printerr("A rotor hub is missing its visible blade geometry: ", blade_names[i])
			quit(1)
			return
	for delta in [1.0 / 30, 1.0 / 60, 1.0 / 120]:
		var before: Array = hubs.map(func(hub: Node3D): return hub.basis)
		game._update_patrol(delta)
		for i in hubs.size():
			var axis := Vector3.UP if i % 2 == 0 else Vector3.RIGHT
			if hubs[i].basis.is_equal_approx(before[i]) or not (hubs[i].basis * axis).is_equal_approx(before[i] * axis):
				printerr("A helicopter rotor failed to spin about its hub axis: ", blade_names[i])
				quit(1)
				return
	aircraft.flight_seconds = aircraft.TOUCHDOWN_AT - 8.0
	game._update_patrol(0.0)
	if aircraft.position.y <= pad.y + 3.0 or not is_equal_approx(aircraft.position.x, pad.x):
		printerr("The final descent did not start above the hospital")
		quit(1)
		return
	var before_rotor: float = aircraft.main_rotor.rotation.y
	if aircraft.landing_lights.size() != 2 or not aircraft.landing_lights.all(func(light: SpotLight3D): return light.visible):
		printerr("The two landing beams did not light up on final approach")
		quit(1)
		return
	game._update_patrol(8.0)
	if not aircraft.position.is_equal_approx(pad) or is_equal_approx(aircraft.main_rotor.rotation.y, before_rotor):
		printerr("Landing did not reach the pad with spinning blades")
		quit(1)
		return
	var flight_gain := audio.volume_db
	var flight_pitch := audio.pitch_scale
	game._update_patrol(7.0)
	if aircraft.landing_lights.any(func(light: SpotLight3D): return light.visible) or aircraft.landing_lens_finish.emission_energy_multiplier > .001:
		printerr("The landing beams stayed on after parking")
		quit(1)
		return
	if audio.pitch_scale >= flight_pitch or audio.volume_db >= flight_gain:
		printerr("Rotor sound did not slow and soften on the roof")
		quit(1)
		return
	for motion: MeshInstance3D in aircraft.rotor_blur:
		if float(motion.material_override.get_shader_parameter("power")) >= .17:
			printerr("Rotor blur stayed visible at idle on the helipad")
			quit(1)
			return
	for skid: MeshInstance3D in skids:
		var bounds := skid.global_transform * skid.get_aabb()
		if absf(bounds.position.y - pad.y) > .02:
			printerr("Skid did not meet the pad surface: ", bounds.position.y, " / ", pad.y)
			quit(1)
			return
	var skid_pads := aircraft.find_children("Chamfered polymer skid pad*", "MeshInstance3D", true, false)
	if skid_pads.size() != 2:
		printerr("Medical aircraft must have a flotation pad on each skid")
		quit(1)
		return
	for shoe: MeshInstance3D in skid_pads:
		var bounds := shoe.global_transform * shoe.get_aabb()
		if bounds.position.y < pad.y - .001 or bounds.position.y > pad.y + .008:
			printerr("Skid flotation pad must sit at the landing surface: ", bounds.position.y, " / ", pad.y)
			quit(1)
			return
	game._update_patrol(7.0)
	if not aircraft.position.is_equal_approx(pad):
		printerr("Aircraft did not wait on the roof")
		quit(1)
		return
	game._update_patrol(7.0)
	if aircraft.position.y <= pad.y + 8.0 or not is_equal_approx(aircraft.position.z, pad.z):
		printerr("Aircraft did not depart by climbing over the landing pad")
		quit(1)
		return
	if not aircraft.landing_lights.all(func(light: SpotLight3D): return light.visible) or aircraft.landing_lens_finish.emission_energy_multiplier <= 0.0:
		printerr("Landing lenses and beams did not light together at takeoff")
		quit(1)
		return
	if not is_equal_approx(audio.pitch_scale, flight_pitch) or not is_equal_approx(audio.volume_db, flight_gain):
		printerr("Rotor sound did not recover on takeoff")
		quit(1)
		return
	for motion: MeshInstance3D in aircraft.rotor_blur:
		if not is_equal_approx(float(motion.material_override.get_shader_parameter("power")), 1.0):
			printerr("Rotor blur did not return at flight speed")
			quit(1)
			return
	game._update_patrol(aircraft.CYCLE_SECONDS - aircraft.flight_seconds + aircraft.TOUCHDOWN_AT)
	if not aircraft.position.is_equal_approx(pad):
		printerr("A subsequent circuit did not return to the helipad")
		quit(1)
		return
	print("Medical helicopter descended, rested on both skids, lifted off and returned the next circuit.")
	if game.patrol_landing_lights.size() != 2:
		printerr("The police helicopter must have two landing beams")
		quit(1)
		return
	var original_time_mode: int = game.time_mode
	for time_mode in [0, 1, 0]:
		game.time_mode = time_mode
		game._update_daylight(0.0)
		for beam: SpotLight3D in game.patrol_landing_lights:
			if beam.visible != (time_mode == 1) or (beam.light_energy > 0.0) != (time_mode == 1):
				printerr("The police helicopter landing beams did not follow the day-night cycle")
				quit(1)
				return
	game.time_mode = original_time_mode
	game._update_daylight(0.0)
	var patrol_samples: Array[AABB] = []
	var lowest_patrol := INF
	var highest_medical_mesh := -INF
	var southernmost_medical_mesh := -INF
	# Check both full routes independently of their relative starting phase.
	for step in range(1241):
		game._update_patrol(.1)
		var patrol_bounds := patrol.transform * patrol_mesh
		patrol_samples.append(patrol_bounds)
		lowest_patrol = minf(lowest_patrol, patrol.position.y)
		var medical_bounds := aircraft.transform * medical_mesh
		highest_medical_mesh = maxf(highest_medical_mesh, medical_bounds.end.y)
		southernmost_medical_mesh = maxf(southernmost_medical_mesh, medical_bounds.end.z)
		if aircraft.position.y < pad.y - .001:
			printerr("The medical helicopter descended below the helipad")
			quit(1)
			return
		for beam: SpotLight3D in game.patrol_landing_lights:
			var aim := -beam.global_basis.z.normalized()
			if aim.y >= 0.0 or beam.global_position.y / -aim.y >= beam.spot_range:
				printerr("The patrol beam does not reach ground level")
				quit(1)
				return
		for bounds: AABB in game.building_bounds:
			# Permit skid contact at the helipad without allowing mesh penetration.
			if bounds.grow(-.001).intersects(patrol_bounds) or bounds.grow(-.001).intersects(medical_bounds):
				printerr("A helicopter model overlapped a building: ", bounds)
				quit(1)
				return
	for sample in patrol_samples:
		if sample.position.y - highest_medical_mesh < 8.0 and sample.position.z - southernmost_medical_mesh < 8.0:
			printerr("Helicopter routes must retain vertical or horizontal clearance")
			quit(1)
			return
	if lowest_patrol > 40.0:
		printerr("The police patrol never descended into its low-flight segment")
		quit(1)
		return
	var nearest_separation := INF
	var elapsed := 0.0
	var step_sizes := [.016, .033, .10, .25]
	var step := 0
	var completed_circuits := 0
	while elapsed < aircraft.CYCLE_SECONDS * 3.0:
		var delta: float = step_sizes[step % step_sizes.size()]
		var previous_time: float = aircraft.flight_seconds
		var previous_position := aircraft.position
		var previous_heading := aircraft.rotation.y
		game._update_patrol(delta)
		if patrol.scale.distance_to(Vector3.ONE) > .000001:
			printerr("Patrol helicopter scale drifted during banking: ", patrol.scale)
			quit(1)
			return
		if aircraft.flight_seconds < previous_time:
			completed_circuits += 1
			if aircraft.position.distance_to(previous_position) > .5 or absf(angle_difference(previous_heading, aircraft.rotation.y)) > .45 * delta + .001:
				printerr("Aircraft jumped in position or heading when its flight circuit wrapped")
				quit(1)
				return
		elapsed += delta
		step += 1
		var police_box := patrol.transform * patrol_mesh
		var medical_box := aircraft.transform * medical_mesh
		for bounds: AABB in game.building_bounds:
			var collision_volume := bounds.grow(-.001)
			if collision_volume.intersects(police_box) or collision_volume.intersects(medical_box):
				printerr("A helicopter overlapped a building after ", elapsed, " seconds: ", bounds)
				quit(1)
				return
		var separation := maxf(police_box.position.y - medical_box.end.y, police_box.position.z - medical_box.end.z)
		nearest_separation = minf(nearest_separation, separation)
		if separation < 8.0 or aircraft.position.y < pad.y - .001:
			printerr("Unsafe helicopter separation or altitude after ", elapsed, " seconds")
			quit(1)
			return
	if completed_circuits != 3:
		printerr("Expected three continuous wraps of the medical flight circuit")
		quit(1)
		return
	print("Minimum vertical or lateral separation across three medical circuits: %.2f m." % nearest_separation)
	var paused_patrol_pose := patrol.transform
	var paused_medical_pose := aircraft.transform
	var paused_rotors: Array = hubs.map(func(hub: Node3D): return hub.basis)
	game._toggle_pause()
	if audio.playing or patrol_audio.playing:
		printerr("Both rotor sounds must stop immediately when pausing")
		quit(1)
		return
	for tick in 20:
		game._process(.1)
	if not patrol.transform.is_equal_approx(paused_patrol_pose) or not aircraft.transform.is_equal_approx(paused_medical_pose):
		printerr("Helicopters moved on their flight paths while the game was paused")
		quit(1)
		return
	for i in hubs.size():
		if not hubs[i].basis.is_equal_approx(paused_rotors[i]):
			printerr("A rotor moved while the game was paused")
			quit(1)
			return
	if audio.playing or patrol_audio.playing:
		printerr("Pausing the game did not pause the rotor sound")
		quit(1)
		return
	game._toggle_pause()
	if not audio.playing or not patrol_audio.playing:
		printerr("Both rotor sounds must restart immediately when resuming")
		quit(1)
		return
	game._process(.1)
	if not audio.playing or not patrol_audio.playing or patrol.transform.is_equal_approx(paused_patrol_pose) or hubs[0].basis.is_equal_approx(paused_rotors[0]):
		printerr("Helicopter patrol and rotor sound did not resume from their paused state")
		quit(1)
		return
	game.game_volume_slider.value = 0.0
	if audio.playing or patrol_audio.playing:
		printerr("Muting the game did not stop both rotor sounds")
		quit(1)
		return
	game.game_volume_slider.value = 100.0
	if not audio.playing or not patrol_audio.playing:
		printerr("Unmuting the game did not restore both rotor sounds")
		quit(1)
		return
	print("Spatial rotor audio softened on the pad, ramped up for takeoff and paused with the game.")
	aircraft.flight_seconds = 29.0
	game._update_patrol(0.0)
	var previous_patrol := patrol.position
	var previous_medical := aircraft.position
	const SAMPLE_SECONDS := .05
	game._update_patrol(SAMPLE_SECONDS)
	for pair in [[patrol, previous_patrol], [aircraft, previous_medical]]:
		var craft: Node3D = pair[0]
		var displacement: Vector3 = craft.position - pair[1]
		var speed_kmh := Vector2(displacement.x, displacement.z).length() * 3.6 / SAMPLE_SECONDS
		var attitude := craft.find_child("Flight attitude glass", true, false) as MeshInstance3D
		var horizon := attitude.material_override as ShaderMaterial
		var aircraft_up: Vector3 = horizon.get_shader_parameter("aircraft_up")
		var airframe := attitude.get_parent() as Node3D
		assert((airframe.global_basis.orthonormalized() * aircraft_up).is_equal_approx(Vector3.UP))
		if craft == patrol:
			assert(absf(aircraft_up.x) + absf(aircraft_up.z) > .001)
		var reading := craft.find_child("Flight ground speed", true, false) as Label3D
		var height := craft.find_child("Flight height above helipad", true, false) as Label3D
		assert(absf(float(reading.text) - speed_kmh) < 1.0)
		assert(height.text == "%d m" % roundi(craft.position.y - pad.y))
	aircraft.flight_seconds = aircraft.TOUCHDOWN_AT
	game._update_patrol(0.0)
	assert(game.medical_flight_readouts[0].text == game.tr("%d km/h") % 0)
	assert(game.medical_flight_readouts[1].text == "0 m")
	print("Both flight displays matched route motion. The medical display showed zero speed and height on the helipad.")
	_check_autonomous_landing(game, aircraft)
	game._finish_quit(false)

func _check_autonomous_landing(game: Node3D, aircraft: Node3D) -> void:
	# Test both doors even though ordinary walking starts at street level.
	assert(aircraft.MODEL.resource_path not in game.VEHICLE_SCENES_ALL)
	game._change_seat()
	assert(game._player_actor() == game.walker)
	for side in [-1, 1]:
		var door := aircraft.to_global(Vector3(side * 1.65, 0, 1.0))
		game.walker.global_position = door
		game._change_seat()
		assert(game._player_actor() == game.walker)
		assert(game.walker.global_position.is_equal_approx(door))
		assert(game.listener.get_parent() == game.walker)
	var waiting: Vector3 = game.walker.global_position
	game._update_patrol(aircraft.LIFTOFF_AT - aircraft.TOUCHDOWN_AT)
	assert(aircraft.position.is_equal_approx(game.HOSPITAL_HELIPAD))
	game._update_patrol(3.0)
	assert(aircraft.position.y > game.HOSPITAL_HELIPAD.y + 1.0)
	assert(game.walker.global_position.is_equal_approx(waiting))
	assert(game._player_actor() == game.walker)
	print("Neither medical helicopter door accepted boarding and the player stayed behind at liftoff.")
	# At the two transitions between forward and vertical flight, altitude
	# should keep changing with no pause or step in vertical speed.
	var descent_start: float = aircraft.TOUCHDOWN_AT - aircraft.SEGMENT_SECONDS[2]
	var climb_end: float = aircraft.LIFTOFF_AT + aircraft.SEGMENT_SECONDS[4]
	for transition in [descent_start, climb_end]:
		aircraft.flight_seconds = transition - .01
		aircraft.advance(0.0)
		var before := aircraft.position.y
		aircraft.advance(.01)
		var middle := aircraft.position.y
		aircraft.advance(.01)
		var after := aircraft.position.y
		var direction := -1.0 if transition == descent_start else 1.0
		assert(direction * (middle - before) > .005 and direction * (after - middle) > .005)
		assert(absf((middle - before) - (after - middle)) < .0002)
	print("Medical approach and climb kept continuous vertical speed over the hospital.")

func _check_cabin(aircraft: Node3D) -> void:
	var cabin := aircraft.find_child("Glazed ambulance fuselage", true, false) as MeshInstance3D
	var windows := aircraft.find_child("Medical cabin windows", true, false) as MeshInstance3D
	var trim := aircraft.find_child("Cabin door seals and lining", true, false) as MeshInstance3D
	assert(cabin and windows and trim)
	var windshield := false
	for surface in cabin.mesh.get_surface_count():
		var glass := cabin.get_active_material(surface) as StandardMaterial3D
		if glass.transparency == BaseMaterial3D.TRANSPARENCY_ALPHA:
			windshield = true
			for vertex: Vector3 in cabin.mesh.surface_get_arrays(surface)[Mesh.ARRAY_VERTEX]:
				assert(vertex.z > 1.82, "Transparent glass must stay in the cockpit")
	assert(windshield)
	var privacy := windows.get_active_material(0) as StandardMaterial3D
	assert(privacy.transparency == BaseMaterial3D.TRANSPARENCY_DISABLED)
	assert(privacy.albedo_color.b > privacy.albedo_color.r)
	var panes := {}
	for vertex: Vector3 in windows.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
		var bay := 0 if vertex.z < -.4 else 1 if vertex.z < .7 else 2
		panes[Vector2i(signi(roundi(vertex.x)), bay)] = true
	assert(panes.size() == 6)
	assert(trim.mesh.get_surface_count() == 1 and trim.mesh.get_faces().size() < 1500 * 3)


func _check_plant(game: Node3D, pad: Vector3) -> void:
	var units := game.find_children("Hospital roof plant *", "Node3D", true, false)
	assert(units.size() == 2)
	for unit: Node3D in units:
		var clearance := AABB(Vector3(-1.71, 0, -2.43), Vector3(3.42, 1.69, 4.86))
		assert(AABB(unit.global_position + clearance.position, clearance.size) in game.building_bounds)
		assert(absf(unit.global_position.x - pad.x) - 1.71 > 8.4)
		var blades := unit.get_node("Weather blades") as MultiMeshInstance3D
		assert(blades.multimesh.instance_count == 32)
		var hardware := unit.get_node("Door hardware") as MultiMeshInstance3D
		assert(hardware.multimesh.instance_count == 18)
		var panels := (unit.get_node("Access doors") as MultiMeshInstance3D).multimesh
		assert(panels.instance_count == 3)
		assert(hardware.visibility_range_end == 65.0 and hardware.visibility_range_end_margin == 3.0)
		var far_unit := unit.get_node("Distant air handler") as MeshInstance3D
		assert(far_unit.visibility_range_begin == 32.0)
		assert(far_unit.mesh.get_surface_count() == 1 and far_unit.mesh.get_faces().size() == 436 * 3)
		assert(clearance.grow(.0001).encloses(far_unit.get_aabb()))
		assert(far_unit.get_aabb().size.y > 1.68)
		for part: GeometryInstance3D in unit.get_children():
			if part != far_unit:
				assert(part.get_node(part.visibility_parent) == far_unit)
		var ducts := (unit.get_node("Roof duct elbows") as MultiMeshInstance3D).multimesh
		assert(ducts.instance_count == 2 and ducts.mesh.get_faces().size() == 96 * 3)
		var zinc := ducts.mesh.surface_get_material(0) as StandardMaterial3D
		assert(zinc.metallic > .5 and zinc.albedo_texture and zinc.roughness_texture)
		if DisplayServer.get_name() == "headless":
			continue
		var cap := (unit.get_node("Folded metal weather cap") as MeshInstance3D).transform
		var side := signf(unit.global_position.x - pad.x)
		var curb := AABB(Vector3(-1.71, 0, -2.43), Vector3(3.42, .24, 4.86))
		var casing := AABB(Vector3(side * .34 - 1.25, .227, -2.285), Vector3(2.50, 1.37, 4.57))
		var shell := (unit.get_node("Air handling casing") as MeshInstance3D).mesh.get_faces()
		assert(Array(shell).any(func(v): return v.distance_to(casing.position) < .001))
		assert(Array(shell).any(func(v): return v.distance_to(casing.end) < .001))
		for i in 2:
			var elbow := ducts.get_instance_transform(i)
			assert(is_equal_approx(elbow.origin.z, -1.12 if i == 0 else 1.12))
			assert(elbow.basis.x.x * side < -.99)
			var neck := false
			var foot := false
			for vertex: Vector3 in ducts.mesh.get_faces():
				var point := elbow * vertex
				neck = neck or (point.y > .74 and casing.has_point(point))
				foot = foot or curb.has_point(point)
			assert(neck and foot, "Each elbow must reach both the casing and roof curb")
		var seams := (unit.get_node("Standing seams") as MultiMeshInstance3D).multimesh
		assert(seams.instance_count == 5)
		assert(cap.basis.z.y < 0.0)
		for i in 5:
			var seam := seams.get_instance_transform(i)
			var offset := cap.orthonormalized().affine_inverse() * seam.origin
			assert(offset.distance_to(Vector3((i - 2) * .78, .048, 0)) < .0001)
			assert(seam.basis.z.normalized().dot(cap.basis.z.normalized()) > .99999)
		for door in 3:
			var start := door * 6
			var batch := hardware.multimesh
			var box := batch.mesh.get_aabb()
			var plate := batch.get_instance_transform(start) * box
			var panel := panels.get_instance_transform(door) * panels.mesh.get_aabb()
			assert(panel.intersects(plate))
			var grip := batch.get_instance_transform(start + 3) * box
			assert(not plate.grow(.035).intersects(grip))
			for foot in [1, 2]:
				var support := batch.get_instance_transform(start + foot) * box
				assert(support.intersects(plate) and support.intersects(grip))
		var forward := 0
		for group: MultiMeshInstance3D in unit.find_children("*", "MultiMeshInstance3D", false, false):
			var batch := group.multimesh
			for i in batch.instance_count:
				var pose := batch.get_instance_transform(i)
				assert(clearance.grow(.0001).encloses(pose * batch.mesh.get_aabb()))
				if group == blades:
					assert(pose.basis.z.y < -.5 and pose.basis.z.z * pose.origin.z > 0)
					forward += int(pose.origin.z > 0)
		assert(forward == 16)


func _check_medical_nose(shell: MeshInstance3D, aircraft: Node3D) -> void:
	# The original skid cut also removed the chin. Count geometric edges
	# across UV splits, since the renderer duplicates vertices at seams.
	var faces := shell.mesh.get_faces()
	var counts := {}
	var step := Vector3.ONE * .00001
	for i in range(0, faces.size(), 3):
		for j in 3:
			var a := faces[i + j]
			var b := faces[i + (j + 1) % 3]
			if minf(a.z, b.z) <= 3.22:
				continue
			a = a.snapped(step)
			b = b.snapped(step)
			if a == b:
				continue
			var edge := [a, b] if a < b else [b, a]
			counts[edge] = counts.get(edge, 0) + 1
	assert(not counts.is_empty())
	for edge in counts:
		assert(counts[edge] == 2, "Expected two faces at nose edge %s" % [edge])
	var lenses := aircraft.find_children("Landing lamp lens*", "MeshInstance3D", true, false)
	assert(lenses.size() == 2)
	for lens: MeshInstance3D in lenses:
		var bounds := shell.global_transform.affine_inverse() * lens.global_transform * lens.get_aabb()
		assert(bounds.end.z < 3.22 and lens.is_visible_in_tree() and lens.layers != 0)
	print("Checked ", counts.size(), " nose edges and both landing lamp lenses.")


func _check_patrol_lamps(patrol: Node3D, beams: Array[SpotLight3D]) -> void:
	var body := patrol.get_node("Local patrol fuselage")
	var panel: MeshInstance3D = body.find_children("*", "MeshInstance3D", true, false)[0]
	var skin := TriangleMesh.new()
	assert(skin.create_from_faces(panel.mesh.get_faces()))
	var paired := patrol.get_node("Paired landing lamps") as MeshInstance3D
	assert(paired.visible and paired.layers and paired.mesh.get_surface_count() == 3)
	var components := ["housing", "reflector", "lens"]
	for index in components.size():
		var sources := patrol.find_children("Landing lamp " + components[index] + "*", "MeshInstance3D", true, false)
		assert(sources.size() == 2)
		var merged: PackedVector3Array = paired.mesh.surface_get_arrays(index)[Mesh.ARRAY_VERTEX]
		var cursor := 0
		for source: MeshInstance3D in sources:
			assert(source.layers == 0 and not source.is_transform_notification_enabled())
			assert(source.get_active_material(0) == paired.get_active_material(index))
			for point: Vector3 in source.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
				assert(merged[cursor].distance_to(source.transform * point) < .001)
				cursor += 1
		assert(cursor == merged.size())
	var mounts := patrol.find_children("Landing lamp housing*", "MeshInstance3D", true, false)
	assert(mounts.size() == 2 and beams.size() == 2)
	for mount: MeshInstance3D in mounts:
		var suffix := String(mount.name).trim_prefix("Landing lamp housing")
		var lens := patrol.find_child("Landing lamp lens" + suffix, true, false) as MeshInstance3D
		var reflector := patrol.find_child("Landing lamp reflector" + suffix, true, false) as MeshInstance3D
		var axis := mount.basis.y
		var beam := beams[0] if beams[0].position.x * mount.position.x > 0 else beams[1]
		assert(beam.position.is_equal_approx(lens.position) and -beam.basis.z.dot(axis) > .9999)
		for piece in [mount, reflector, lens]:
			assert(piece.basis.y.is_equal_approx(axis))
		assert(lens.position.is_equal_approx(mount.position + axis * .094))
		assert(reflector.position.is_equal_approx(mount.position + axis * .071))
		# Each housing must straddle the skin all around its rim.
		var to_panel := panel.global_transform.affine_inverse() * mount.global_transform
		for i in 24:
			var rim := Vector3.RIGHT.rotated(Vector3.UP, TAU * i / 24) * .122
			var face := to_panel * (rim + Vector3.UP * .058)
			assert(skin.intersect_segment(face, to_panel * (rim - Vector3.UP * .058)))
			assert(skin.intersect_segment(face, to_panel * (rim + Vector3.UP)).is_empty())
	print("Checked both patrol landing lamp mounts, reflectors and beam origins.")
