extends SceneTree

func _initialize() -> void:
	verify.call_deferred()

func verify() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game._start_game()
	game.set_process(false)
	game.set_physics_process(false)
	var site = game.get_node("ConstructionSite")
	site.set_process(false)
	if "--scaffold-only" in OS.get_cmdline_user_args():
		if check_scaffold_walk(game, site):
			game._finish_quit(false)
		else:
			quit(1)
		return
	var beams: Array[Node] = site.mixer.find_children("Mixer traffic headlight*", "SpotLight3D", false, false)
	if beams.size() != 2:
		printerr("The site mixer needs two traffic headlights")
		quit(1)
		return
	for light_mode in [1, 0]:
		game.time_mode = light_mode
		game._update_daylight(0)
		for beam: SpotLight3D in beams:
			if beam.visible != (light_mode == 1) or (beam.light_energy > 0) != (light_mode == 1):
				printerr("The site mixer headlights must follow the day-night cycle")
				quit(1)
				return
	var approach: Vector3 = site.MAP_STOP
	if not game._on_foot_clear(approach) or not game._on_foot_clear(approach + Vector3.FORWARD * 3.0):
		printerr("Construction site approach is blocked")
		quit(1)
		return
	if site.find_children("House foundation *", "MeshInstance3D", false, false).size() != 3:
		printerr("Expected three house plots")
		quit(1)
		return
	for house_x in [0.0, 18.0]:
		for offset in [-.20, 0.0, .20]:
			var doorway: Vector3 = site.to_global(Vector3(house_x, 0, 9.62 + offset))
			doorway.y = game._foot_height(doorway.x, doorway.z)
			if not game._on_foot_clear(doorway):
				printerr("The timber frame must leave the doorway clear at ", doorway)
				quit(1)
				return
	var workers: Array[Node3D] = []
	var workers_per_plot := [0, 0, 0]
	for brim: MeshInstance3D in site.find_children("Helmet brim", "MeshInstance3D", true, false):
		var worker := brim.get_parent_node_3d()
		var band := worker.get_node_or_null("Reflective waist band") as MeshInstance3D
		var feet := worker.global_position
		if not brim.is_visible_in_tree() or band == null or not band.is_visible_in_tree() or absf(feet.y - game._foot_height(feet.x, feet.z)) > .04:
			printerr("A construction worker is hidden, missing high-visibility gear or off the ground: ", feet, " ground ", game._foot_height(feet.x, feet.z), " helmet visible ", brim.is_visible_in_tree(), " band ", band)
			quit(1)
			return
		workers.append(worker)
		var plot := clampi(roundi(worker.position.x / 18.0) + 1, 0, 2)
		workers_per_plot[plot] += 1
	if workers_per_plot != [2, 1, 2]:
		printerr("Expected workers at all three stages: ", workers_per_plot)
		quit(1)
		return
	for sample in range(341):
		var mixer_bounds: AABB = site._mixer_bounds(sample * .1)
		for worker in workers:
			if mixer_bounds.grow(.1).has_point(worker.global_position + Vector3.UP):
				printerr("Concrete delivery encroaches on a worker at second ", sample * .1)
				quit(1)
				return
	if site.mixer.wheels.size() != 6 or site.mixer.reversing_lenses.size() != 2:
		printerr("Mixer wheel or rear light geometry is missing")
		quit(1)
		return
	var occupants: Node3D = site.mixer.find_child("TrafficOccupants", true, false)
	var driver := occupants.get_node_or_null("Driver") as Node3D if occupants else null
	if driver == null or not driver.is_visible_in_tree() or driver.global_basis.z.normalized().dot(site.mixer.global_basis.z) < .99:
		printerr("Mixer must have a driver facing the windscreen")
		quit(1)
		return
	for person: Node3D in occupants.get_children():
		var head: Vector3 = site.mixer.to_local(person.get_node("Face").global_position)
		if absf(head.x) < .4 or absf(head.x) > .7 or (head.x > 0.0) == (person == driver):
			printerr("Mixer occupants must sit on the correct side of the cab")
			quit(1)
			return
	var random: RandomNumberGenerator = game.traffic_occupant_random
	var saved_random_state := random.state
	random.seed = 4518
	var crew_sizes := {}
	const Mixer := preload("res://vehicles/concrete_mixer.gd")
	for sample in 12:
		var mixer := Mixer.new()
		game.add_child(mixer)
		mixer.build(game)
		var crew := mixer.find_child("TrafficOccupants", true, false)
		crew_sizes[crew.get_child_count()] = true
		var has_driver := crew.get_node_or_null("Driver") != null
		mixer.free()
		if not has_driver:
			printerr("Mixer crew generation omitted the driver")
			quit(1)
			return
	random.state = saved_random_state
	if crew_sizes.size() != 2 or not crew_sizes.has(1) or not crew_sizes.has(2):
		printerr("Expected mixers with a driver alone and with one passenger: ", crew_sizes)
		quit(1)
		return
	site.cycle_time = 0.0
	site._update_delivery(0.0)
	var foundation := site.get_node("House foundation 1") as MeshInstance3D
	var foundation_box := foundation.global_transform * foundation.get_aabb()
	var foundation_footprint := Rect2(Vector2(foundation_box.position.x, foundation_box.position.z),
		Vector2(foundation_box.size.x, foundation_box.size.z))
	var rear_meshes: Array[MeshInstance3D] = []
	for wheel: Node3D in site.mixer.wheels:
		if site.mixer.to_local(wheel.global_position).z > 0.0:
			for mesh: MeshInstance3D in wheel.find_children("*", "MeshInstance3D", true, false):
				rear_meshes.append(mesh)
	var chute_parts: Array[Node] = site.mixer.chute.find_children("*", "MeshInstance3D", false, false)
	chute_parts.erase(site.mixer.stream)
	if rear_meshes.is_empty() or chute_parts.size() != 5:
		printerr("Missing mixer clearance meshes: ", rear_meshes.size(), " rear wheel meshes, ", chute_parts.size(), " chute parts")
		quit(1)
		return
	chute_parts.append(site.mixer.chute_ram_barrel)
	chute_parts.append(site.mixer.chute_ram_rod)
	for pattern in ["Chassis tipping hinge*", "Tipping hinge pin retainer*"]:
		for hinge: MeshInstance3D in site.mixer.find_children(pattern, "MeshInstance3D", true, false):
			if hinge.is_visible_in_tree():
				printerr("Tipper hinge hardware obstructs the mixer ladder: ", hinge.name)
				quit(1)
				return
	var carrier: MeshInstance3D = site.mixer.find_child("Drum carrier", false, false)
	for rung: MeshInstance3D in site.mixer.find_children("Rear ladder rung*", "MeshInstance3D", false, false):
		var clearance := (rung.transform * rung.get_aabb()).position.z - (carrier.transform * carrier.get_aabb()).end.z
		if clearance < .13:
			printerr("Insufficient toe clearance behind mixer ladder: ", clearance)
			quit(1)
			return
	var ladder_parts: Array[Node] = []
	for pattern in ["Rear ladder rung*", "Rear ladder grip*", "Round ladder handrail*", "Service platform*", "Upper handrail stay*"]:
		ladder_parts.append_array(site.mixer.find_children(pattern, "MeshInstance3D", false, false))
	if ladder_parts.size() != 74 \
			or site.mixer.find_children("Service platform toe board fastener*", "MeshInstance3D", false, false).size() != 6:
		printerr("Missing mixer ladder or handrail geometry")
		quit(1)
		return
	var extension: Node3D = site.mixer.get_node("Stowed mixer chute extension")
	var extension_parts := extension.find_children("*","MeshInstance3D",false,false)
	assert(extension_parts.size() == 13)
	for tick in range(80, 241):
		site.cycle_time = tick / 10.0
		site._update_delivery(0.0)
		var latch_angle: float = site.mixer.chute_latch.rotation.y
		var chute_stowed := is_equal_approx(site.mixer.chute.rotation.x, PI*.48)
		if not chute_stowed and not is_equal_approx(latch_angle, deg_to_rad(105.0)):
			printerr("Chute moved while its travel latch was engaged at ", site.cycle_time)
			quit(1)
			return
		var rod: MeshInstance3D = site.mixer.chute_ram_rod
		var eye: Vector3 = site.mixer.chute.transform * site.mixer.CHUTE_RAM_EYE
		if not (rod.transform * Vector3(0,.5,0)).is_equal_approx(eye):
			printerr("Chute piston lost contact with its mounting eye at ", site.cycle_time)
			quit(1)
			return
		for fixture: MeshInstance3D in extension_parts:
			var fixture_bounds := fixture.global_transform * fixture.get_aabb()
			for wheel: MeshInstance3D in rear_meshes:
				assert(not fixture_bounds.intersects(wheel.global_transform*wheel.get_aabb()),
					"The stowed extension or its rack overlaps a rear wheel")
			for part: MeshInstance3D in chute_parts:
				assert(not fixture_bounds.intersects(part.global_transform*part.get_aabb()),
					"The stowed extension or its rack overlaps the moving chute")
		for part: MeshInstance3D in chute_parts:
			var channel_bounds := part.global_transform * part.get_aabb()
			for ladder: MeshInstance3D in ladder_parts:
				if channel_bounds.intersects(ladder.global_transform * ladder.get_aabb()):
					printerr("Concrete chute overlaps the service ladder at cycle time ", site.cycle_time)
					quit(1)
					return
			for wheel_mesh in rear_meshes:
				if channel_bounds.intersects(wheel_mesh.global_transform * wheel_mesh.get_aabb()):
					printerr("Concrete chute overlaps a rear wheel at cycle time ", site.cycle_time)
					quit(1)
					return
	assert(site.mixer.drum_rollers.size() == 2)
	for discharging in [false,true]:
		var drum_before: Basis = site.mixer.drum.basis
		var roller_before: Array[Basis] = []
		for roller: Node3D in site.mixer.drum_rollers:
			roller_before.append(roller.basis)
		site.mixer.update_mixer(.1,0.0,discharging,0.0,0.0)
		var drum_turn := (-1.85 if discharging else .65)*.1
		assert(site.mixer.drum.basis.is_equal_approx(drum_before*Basis(Vector3.UP,drum_turn)))
		var roller_turn: float = -drum_turn*site.mixer.DRUM_TRACK_RADIUS/site.mixer.DRUM_ROLLER_RADIUS
		for index in site.mixer.drum_rollers.size():
			var roller: Node3D = site.mixer.drum_rollers[index]
			assert(roller.basis.is_equal_approx(roller_before[index]*Basis(Vector3.UP,roller_turn)))
	for phase in [.08, .50, .08, 0.0]:
		site.mixer.update_mixer(0.0, phase, false, 0.0, 0.0)
		var angle: float = site.mixer.chute_latch.rotation.y
		assert(site.mixer.chute_work_light.visible == (phase >= .50))
		var stowed := is_equal_approx(site.mixer.chute.rotation.x, PI*.48)
		if phase == 0.0:
			assert(stowed and is_zero_approx(angle))
		elif phase < site.mixer.CHUTE_UNLOCK_PHASE:
			assert(stowed and angle > 0.0 and angle < deg_to_rad(105.0))
		else:
			assert(not stowed and is_equal_approx(angle, deg_to_rad(105.0)))
	site.mixer.update_mixer(0.0,1.0,false,0.0,0.0)
	var work_light: SpotLight3D = site.mixer.chute_work_light
	var lit_outlet: Vector3 = site.mixer.chute.to_global(Vector3(0,.065,site.mixer.CHUTE_END))
	for point: Vector3 in [lit_outlet,Vector3(lit_outlet.x,site.mixer.global_position.y,lit_outlet.z)]:
		var ray := point-work_light.global_position
		assert(ray.length() <= work_light.spot_range)
		assert(-work_light.global_basis.z.dot(ray.normalized()) > cos(deg_to_rad(work_light.spot_angle)))
	var poured_area := 0.0
	for time in [0.0, 4.0, 9.0, 15.0, 22.0, 34.0, 39.0]:
		var previous_z: float = site.mixer.position.z
		var previous_wheel_bases: Array[Basis] = []
		for wheel: Node3D in site.mixer.wheels:
			previous_wheel_bases.append(wheel.basis)
		site.cycle_time = time
		site._update_delivery(.5)
		var concrete: MeshInstance3D = site.wet_slab
		var slab_box: AABB = concrete.global_transform * concrete.get_aabb()
		var slab_footprint := Rect2(Vector2(slab_box.position.x, slab_box.position.z),
			Vector2(slab_box.size.x, slab_box.size.z))
		if not concrete.is_visible_in_tree() or not foundation_footprint.encloses(slab_footprint) \
				or slab_box.end.y <= foundation_box.end.y:
			printerr("Fresh concrete is not visible above the correct foundation")
			quit(1)
			return
		var area := slab_footprint.get_area()
		if (time in [15.0, 22.0] and area <= poured_area) or (time > 22.0 and not is_equal_approx(area, poured_area)):
			printerr("The slab must grow during pouring and retain its area after departure")
			quit(1)
			return
		poured_area = area
		var pouring: bool = time == 15.0
		if site.mixer.stream.visible != pouring or site.mixer.falling_concrete.visible != pouring:
			printerr("Concrete flow outside discharge phase")
			quit(1)
			return
		if pouring:
			var falling: MeshInstance3D = site.mixer.falling_concrete
			var stream_box: AABB = falling.global_transform * falling.get_aabb()
			var outlet: Vector3 = site.mixer.chute.to_global(Vector3(0,.065,site.mixer.CHUTE_END))
			if not is_equal_approx(stream_box.end.y, outlet.y) or not is_equal_approx(stream_box.position.y, slab_box.end.y):
				printerr("Concrete fall does not connect chute and slab")
				quit(1)
				return
			if not slab_box.grow(.001).has_point(Vector3(outlet.x, slab_box.end.y, outlet.z)):
				printerr("Concrete is falling outside the poured slab")
				quit(1)
				return
		var expected_z: float = {0.0: -6.0, 4.0: -.5, 34.0: -6.0, 39.0: -6.0}.get(time, 5.0)
		for lens: MeshInstance3D in site.mixer.reversing_lenses:
			if site.mixer.to_local(lens.global_position).z < 4.0 or (lens.material_override != null) != (time in [4.0, 9.0]):
				printerr("Mixer reversing lights did not follow direction")
				quit(1)
				return
		var wheel_angle: float = (previous_z - site.mixer.position.z) / .51
		for i in site.mixer.wheels.size():
			var wheel: Node3D = site.mixer.wheels[i]
			var expected_basis := previous_wheel_bases[i] * Basis(Vector3.RIGHT, wheel_angle)
			if not wheel.basis.is_equal_approx(expected_basis):
				printerr("Mixer wheel ", wheel.name, " did not match travel at ", time)
				quit(1)
				return
		if not is_equal_approx(site.mixer.position.z, expected_z) or game._on_foot_clear(site.mixer.global_position):
			printerr("Mixer position or physical footprint did not follow the delivery cycle")
			quit(1)
			return
	site.cycle_time = 2.0
	site._update_delivery(0.0)
	game.walker.show()
	game.walker.global_position = approach
	var listener_before: Vector3 = game.listener.position
	game.listener.global_position = site.mixer.global_position + Vector3.UP * 2.0
	site._process(1.0)
	var motor: AudioStreamPlayer3D = site.mixer.get_meta("special_motor_player")
	assert(motor.playing and motor.get_parent() == site.mixer)
	assert(motor.stream == game.vehicle_audio.loop(game.vehicle_audio.profile("concrete_mixer").engine))
	if not is_equal_approx(site.cycle_time, 3.0) or not site.reverse_warning.playing:
		printerr("Mixer did not back with its warning active before the route was blocked")
		quit(1)
		return
	game.walker.global_position = site.to_global(Vector3(-18,-.02,3.7))
	site._process(1.0)
	assert(not motor.playing)
	assert(site.drum_sound.playing and not site.pour_sound.playing)
	var waiting_pitch: float = site.drum_sound.pitch_scale
	if not is_equal_approx(site.cycle_time, 3.0) or site.reverse_warning.playing:
		printerr("Mixer moved or kept beeping while the player blocked its route")
		quit(1)
		return
	game.walker.global_position = approach
	site._process(1.0)
	assert(motor.playing)
	if not is_equal_approx(site.cycle_time, 4.0) or not site.reverse_warning.playing:
		printerr("Mixer did not resume backing with its warning after the player moved")
		quit(1)
		return
	game.walker.hide()
	game.ambulance.show()
	game.ambulance.global_position = site.to_global(Vector3(-18,-.02,4.7))
	# The listener is parented to the player vehicle and now rides with it.
	game.listener.position = listener_before
	site._process(1.0)
	if not is_equal_approx(site.cycle_time, 4.0) or site.reverse_warning.playing:
		printerr("Mixer moved or kept beeping while the player vehicle blocked its route")
		quit(1)
		return
	game.ambulance.global_position = approach
	game.vehicle_audio.street_loss_db = 12.0
	site._process(1.0)
	assert(is_equal_approx(site.reverse_warning.volume_db, -21.0))
	game.vehicle_audio.street_loss_db = 0.0
	if not is_equal_approx(site.cycle_time, 5.0) or not site.reverse_warning.playing:
		printerr("Mixer did not resume backing with its warning after the player vehicle moved")
		quit(1)
		return
	game.paused = true
	if site.reverse_warning.playing:
		printerr("The mixer must go quiet immediately on pause")
		quit(1)
		return
	site._process(1.0)
	if not is_equal_approx(site.cycle_time, 5.0) or site.reverse_warning.playing:
		printerr("Mixer moved or kept beeping while paused")
		quit(1)
		return
	game.paused = false
	site._process(1.0)
	if not is_equal_approx(site.cycle_time, 6.0) or not site.reverse_warning.playing:
		printerr("Mixer did not resume backing with its warning after unpausing")
		quit(1)
		return
	assert(is_equal_approx(site.reverse_warning.volume_db, -9.0))
	site.cycle_time = 8.0
	site._update_delivery(0.0)
	game.walker.show()
	game.walker.global_position = site.to_global(Vector3(-18,.20,10.7))
	site._process(2.0)
	assert(not site.pour_sound.playing)
	if not is_equal_approx(site.cycle_time, 8.0) or site.mixer.stream.visible:
		printerr("Mixer opened its chute over the player")
		quit(1)
		return
	game.walker.global_position = approach
	game.paused = true
	site._process(2.0)
	if not is_equal_approx(site.cycle_time, 8.0):
		printerr("Mixer continued while the game was paused")
		quit(1)
		return
	game.paused = false
	game.listener.global_position = site.mixer.global_position + Vector3.UP * 2.0
	site._process(2.0)
	assert(site.pour_sound.playing and site.drum_sound.pitch_scale > waiting_pitch)
	assert(site.pour_sound.global_position.is_equal_approx(site.mixer.falling_concrete.global_position))
	if not is_equal_approx(site.cycle_time, 10.0) or not site.mixer.stream.visible:
		printerr("Mixer did not start pouring once clear")
		quit(1)
		return
	site._process(5.0)
	var partial_pour: Transform3D = site.wet_slab.global_transform
	var delivery_position: Vector3 = site.mixer.global_position
	game.walker.global_position = game.ambulance.global_position
	game.paused = true
	site._process(2.0)
	assert(not site.drum_sound.playing and not site.pour_sound.playing)
	if not is_equal_approx(site.cycle_time, 15.0) or not site.wet_slab.global_transform.is_equal_approx(partial_pour):
		printerr("A paused concrete delivery changed the partially poured foundation")
		quit(1)
		return
	game.walker.global_position = approach
	game.paused = false
	site._process(3.0)
	assert(site.drum_sound.playing and site.pour_sound.playing)
	if not is_equal_approx(site.cycle_time, 18.0) or not site.mixer.stream.visible \
			or not site.mixer.global_position.is_equal_approx(delivery_position) \
			or site.wet_slab.global_basis.x.length() <= partial_pour.basis.x.length():
		printerr("The concrete delivery did not resume pouring into the same foundation")
		quit(1)
		return
	game.walker.position = site.mixer.position + site.position + Vector3.RIGHT * 4.0
	site._process(2.9)
	if site.pour_complete.playing:
		printerr("The completion signal started before the pour ended")
		quit(1)
		return
	game.vehicle_audio.street_loss_db = 12.0
	site._process(.2)
	assert(is_equal_approx(site.pour_complete.volume_db, -24.0))
	game.vehicle_audio.street_loss_db = 0.0
	assert(not site.pour_sound.playing and is_equal_approx(site.drum_sound.pitch_scale, waiting_pitch))
	if not site.pour_complete.playing or site.mixer.stream.visible \
			or site.pour_complete.get_parent() != site.mixer \
			or site.pour_complete.global_position.distance_to(game.walker.global_position) >= site.pour_complete.max_distance:
		printerr("The completed pour must play a nearby signal from the mixer")
		quit(1)
		return
	site.pour_complete.stop()
	site._process(.1)
	if site.pour_complete.playing:
		printerr("The completion signal repeated after the pour")
		quit(1)
		return
	game.listener.global_position = site.mixer.global_position + Vector3.RIGHT * 40.0
	site._process(.01)
	assert(not site.drum_sound.playing and not site.pour_sound.playing)
	game.listener.position = listener_before
	game.walker.position = approach
	var parked: Node3D = game.parked_cars[game.BULLDOZER]
	var parked_size: Vector2 = game.parked_sizes[game.BULLDOZER]
	var boarding_point: Vector3 = parked.to_global(Vector3(parked_size.x + .65, 0, -parked_size.y * .27))
	var walking_route := PackedVector3Array([approach, Vector3(boarding_point.x, 0, approach.z), boarding_point])
	var walking_samples := PackedVector3Array()
	for leg in range(1, walking_route.size()):
		var start := walking_route[leg - 1]
		var end := walking_route[leg]
		var steps := maxi(1, ceili(start.distance_to(end) / .2))
		for step in range(steps + 1):
			var point := start.lerp(end, float(step) / steps)
			point.y = game._foot_height(point.x, point.z)
			walking_samples.append(point + Vector3.UP * 1.55)
			if not game._on_foot_clear(point):
				printerr("The walking route from the gate to the bulldozer is blocked at ", point)
				quit(1)
				return
			for worker in workers:
				if Vector2(point.x, point.z).distance_to(Vector2(worker.global_position.x, worker.global_position.z)) < .75:
					printerr("The walking route passes too close to a worker at ", point)
					quit(1)
					return
	var saved_walker_position: Vector3 = game.walker.position
	boarding_point.y = game._foot_height(boarding_point.x, boarding_point.z)
	game.walker.global_position = boarding_point
	var nearest: int = game._nearest_car()
	game.walker.position = saved_walker_position
	if nearest != game.BULLDOZER:
		printerr("The bulldozer cannot be boarded from the end of the walking route")
		quit(1)
		return
	# Verify the normal menu start and the unused parked machine against the entire delivery route.
	game.mode = "menu"
	game.vehicle_selector.get_child(game.BULLDOZER).pressed.emit()
	game.start_button.pressed.emit()
	var parked_bounds := AABB(
		parked.global_position - Vector3(parked_size.x, 0, parked_size.y),
		Vector3(2 * parked_size.x, 3.5, 2 * parked_size.y))
	var loader := site.get_node("ParkedWheelLoader") as Node3D
	var loader_meshes := loader.find_children("*", "MeshInstance3D", true, false)
	if loader_meshes.is_empty():
		printerr("Missing the parked wheel loader at the construction site")
		quit(1)
		return
	var loader_bounds := AABB()
	for mesh: MeshInstance3D in loader_meshes:
		var mesh_bounds := mesh.global_transform * mesh.get_aabb()
		loader_bounds = loader_bounds.merge(mesh_bounds) if loader_bounds.has_volume() else mesh_bounds
	site.cycle_time = 0.0
	site._update_delivery(0.0)
	var warning: AudioStreamPlayer3D = site.reverse_warning
	game.listener.global_position = warning.global_position + Vector3.RIGHT * 100
	site._process(2.0)
	assert(not warning.playing and is_equal_approx(site.cycle_time, 2.0))
	site._process(site.POUR_END - 2.0 + .1)
	assert(site.cycle_time > site.POUR_END and not site.pour_complete.playing)
	site.cycle_time = 0.0
	site._update_delivery(0.0)
	game.listener.global_position = walking_samples[0]
	var farthest_warning_sample := 0.0
	var warning_frames := 0
	for tick in range(ceili(site.CYCLE * 10.0)):
		var mixer_bounds: AABB = site._mixer_bounds(tick / 10.0)
		if parked_bounds.intersects(mixer_bounds) or site._player_blocks(mixer_bounds) or loader_bounds.intersects(mixer_bounds):
			printerr("A parked work vehicle overlaps the mixer route at ", tick / 10.0)
			quit(1)
			return
		if tick > 0:
			var previous_z: float = site.mixer.position.z
			site._process(.1)
			var backing: bool = site.mixer.position.z - previous_z > .0001
			if warning.playing != backing:
				printerr("Mixer warning did not follow actual reverse motion at ", tick / 10.0)
				quit(1)
				return
			if warning.playing:
				warning_frames += 1
				for ear in walking_samples:
					farthest_warning_sample = maxf(farthest_warning_sample, warning.global_position.distance_to(ear))
		if not is_equal_approx(site.cycle_time, tick / 10.0):
			printerr("The mixer waited unexpectedly with work vehicles in their bays")
			quit(1)
			return
	game.listener.position = listener_before
	if warning_frames == 0 or farthest_warning_sample >= warning.max_distance:
		printerr("The walking route leaves the mixer warning's configured range during a reverse")
		quit(1)
		return
	print("Mixer reverse warning: %d samples, farthest walking point %.2f m, cutoff %.1f m" %
		[warning_frames, farthest_warning_sample, warning.max_distance])
	var start_pose: Transform3D = game.ambulance.global_transform
	var blade_edges: Array[Node] = game.vehicle_model.find_children("Cutting edge knife*", "MeshInstance3D", true, false)
	var corner_bits: Array[Node] = game.vehicle_model.find_children("Cutting corner bit*", "MeshInstance3D", true, false)
	if blade_edges.size() != 6 or corner_bits.size() != 2:
		printerr("The blade needs six centre knives and two corner bits")
		quit(1)
		return
	blade_edges.append_array(corner_bits)
	var panes := 0
	for part: MeshInstance3D in game.vehicle_model.find_children("*", "MeshInstance3D", true, false):
		if part.name.begins_with("Side cab glass") or part.name in ["Rear window", "Windscreen"]:
			var glass := part.get_active_material(0) as StandardMaterial3D
			assert(glass.cull_mode == BaseMaterial3D.CULL_BACK)
			assert(glass.transparency == BaseMaterial3D.TRANSPARENCY_ALPHA)
			assert(glass.albedo_color.a > .2 and glass.albedo_color.a < .4)
			panes += 1
	assert(panes == 4)
	check_drawbar(game.vehicle_model)
	for label in ["Engine bonnet", "Bonnet top panel", "Rear counterweight"]:
		var panel := game.vehicle_model.find_child(label, true, false) as MeshInstance3D
		var paint := panel.get_active_material(0) as StandardMaterial3D
		assert(paint.metallic == 0.0 and paint.normal_enabled and paint.normal_texture)
		assert(paint.roughness_texture and paint.roughness_texture_channel == BaseMaterial3D.TEXTURE_CHANNEL_GREEN)
	var tracks = game.bulldozer_tracks
	var track_length: float = tracks.circuit.get_baked_length()
	if tracks.sprockets.size() != 2 or tracks.belts.size() != 2:
		printerr("The bulldozer needs two animated belts and two drive sprockets")
		quit(1)
		return
	if tracks.dozer_rollers.size() != 18:
		printerr("The bulldozer needs eighteen rolling road wheels and idlers")
		quit(1)
		return
	for roller: Node3D in tracks.dozer_rollers:
		if roller.get_child_count() != 3:
			printerr("A track wheel is missing its rotating hub or cap")
			quit(1)
			return
	var radians_per_metre: float = TAU * tracks.SHOE_COUNT / (tracks.SPROCKET_TEETH * track_length)
	for distance in [.48, -.48, 0.0]:
		var before_offsets: Vector2 = tracks.offsets
		var before_angles: Array = tracks.sprockets.map(func(sprocket: Node3D): return sprocket.rotation.x)
		var roller_angles: Array = tracks.dozer_rollers.map(func(roller: Node3D): return roller.rotation.x)
		tracks.advance(distance, 0.0)
		for i in tracks.dozer_rollers.size():
			var roller: Node3D = tracks.dozer_rollers[i]
			var expected: float = roller_angles[i] + distance / float(roller.get_meta("radius"))
			if absf(wrapf(roller.rotation.x - expected, -PI, PI)) > .0001:
				printerr("Track road wheel ", i, " did not roll with its belt")
				quit(1)
				return
		for side in 2:
			var offset := fposmod(before_offsets[side] + distance, track_length)
			var angle := wrapf(before_angles[side] + distance * radians_per_metre, -PI, PI)
			if not is_zero_approx(wrapf(tracks.offsets[side] - offset, -track_length * .5, track_length * .5)) or absf(wrapf(tracks.sprockets[side].rotation.x - angle, -PI, PI)) > .0001:
				printerr("Bulldozer belt or sprocket did not match: ", [side, distance, tracks.offsets[side], offset, tracks.sprockets[side].rotation.x, angle])
				quit(1)
				return
	var start_angles: Array = tracks.sprockets.map(func(sprocket: Node3D): return sprocket.rotation.x)
	var pivot_start_angles: Array = tracks.dozer_rollers.map(func(roller: Node3D): return roller.rotation.x)
	var start_offsets: Vector2 = tracks.offsets
	game.mouse_steering = .85
	for frame in 45:
		game._drive(1.0 / 60.0)
		for edge: MeshInstance3D in blade_edges:
			var bounds := edge.global_transform * edge.get_aabb()
			var middle := bounds.get_center()
			var clearance: float = bounds.position.y - game._surface_height(middle.x, middle.z)
			if clearance < -.02 or clearance > .25:
				printerr("Bulldozer blade left its expected ground clearance: ", clearance)
				quit(1)
				return
	game.mouse_steering = 0.0
	if game.ambulance.global_position.distance_to(start_pose.origin) > .05 \
			or game.ambulance.global_basis.z.angle_to(start_pose.basis.z) < .25:
		printerr("The bulldozer could not pivot in its construction yard bay")
		quit(1)
		return
	var yaw: float = start_pose.basis.z.signed_angle_to(game.ambulance.global_basis.z, Vector3.UP)
	var left: float = wrapf(tracks.offsets.x - start_offsets.x, -track_length / 2.0, track_length / 2.0)
	var right: float = wrapf(tracks.offsets.y - start_offsets.y, -track_length / 2.0, track_length / 2.0)
	if not is_equal_approx(left, -yaw * tracks.TRACK_CENTER) or not is_equal_approx(right, yaw * tracks.TRACK_CENTER):
		printerr("Bulldozer tracks did not counter-rotate with the hull")
		quit(1)
		return
	for side in 2:
		var travel := left if side == 0 else right
		var angle := wrapf(start_angles[side] + travel * radians_per_metre, -PI, PI)
		if absf(wrapf(tracks.sprockets[side].rotation.x - angle, -PI, PI)) > .0001:
			printerr("Bulldozer sprocket did not turn with its own belt on side ", side)
			quit(1)
			return
	for i in tracks.dozer_rollers.size():
		var roller: Node3D = tracks.dozer_rollers[i]
		var travel := left if roller.position.x < 0.0 else right
		var expected: float = pivot_start_angles[i] + travel / float(roller.get_meta("radius"))
		if absf(wrapf(roller.rotation.x - expected, -PI, PI)) > .0001:
			printerr("Track road wheel ", i, " did not follow its own belt during the pivot")
			quit(1)
			return
	for belt: MultiMeshInstance3D in tracks.belts:
		for shoe in belt.multimesh.instance_count:
			var orientation := belt.multimesh.get_instance_transform(shoe).basis
			if not is_equal_approx(orientation.determinant(), 1.0):
				printerr("Bulldozer track shoe has an invalid orientation after pivoting")
				quit(1)
				return
	game.ambulance.global_transform = start_pose
	game.steering = 0.0
	if not check_blade_pallet_clearance(game, blade_edges):
		quit(1)
		return
	var gravel: MeshInstance3D = site.get_node("Construction gravel")
	var gravel_finish := gravel.material_override as ShaderMaterial
	game.weather.snow = .95
	game.mouse_steering = .85
	for frame in 45:
		game._process(1.0 / 60.0)
	game.mouse_steering = 0.0
	if not game.ambulance.global_position.is_equal_approx(start_pose.origin) or game.snow_marks.visible_instance_count < 2:
		printerr("A stationary bulldozer pivot must leave snow marks from both tracks")
		quit(1)
		return
	game.ambulance.global_transform = start_pose
	game.steering = 0.0
	game._end_skid()
	game.snow_marks.visible_instance_count = 0
	game.snow_cursor = 0
	Input.action_press("ui_up")
	for frame in 45:
		game._process(1.0 / 60.0)
	Input.action_release("ui_up")
	if game.snow_marks.visible_instance_count < 2 or float(gravel_finish.get_shader_parameter("snow_cover")) < .25:
		printerr("Expected track marks and visible snow cover on the construction yard")
		quit(1)
		return
	var straight_start: Transform3D = start_pose.translated_local(Vector3.LEFT * 1.17 + Vector3.BACK * 2.0)
	var straight_end := straight_start.translated_local(Vector3.FORWARD * 4.0)
	game.ground_work.sweep(straight_start, straight_end, Vector3.LEFT * .5, Vector3.RIGHT * .5, false)
	game._end_skid()
	game.ambulance.global_transform = start_pose.translated_local(Vector3.FORWARD * .3)
	var before_snow_marks: int = game.snow_marks.visible_instance_count
	var before_dry_marks: int = game.skid_marks.visible_instance_count
	game._draw_skid(start_pose, .95)
	if game.snow_marks.visible_instance_count != before_snow_marks + 1 \
			or game.skid_marks.visible_instance_count != before_dry_marks:
		printerr("Only the track on uncleared snow should leave a mark")
		quit(1)
		return
	var last_mark: Transform3D = game.snow_marks.get_instance_transform(game.snow_cursor - 1)
	if DisplayServer.get_name() != "headless" and (start_pose.affine_inverse() * last_mark.origin).x < 1.0:
		printerr("The remaining mark must lie under the right track")
		quit(1)
		return
	game.weather.snow = 0.0
	game._process(1.0 / 60.0)
	if game.snow_marks.visible_instance_count != 0 or game.snow_cursor != 0 or not is_zero_approx(float(gravel_finish.get_shader_parameter("snow_cover"))):
		printerr("Construction yard snow and bulldozer marks must clear during thaw")
		quit(1)
		return
	game.ambulance.global_transform = start_pose
	var bay: Vector3 = game.ambulance.global_position
	var stuck_at := bay + Vector3.BACK * 5.0
	game.ambulance.global_position = stuck_at
	if not game._recover_road_vehicle() or not game.ambulance.global_position.is_equal_approx(bay):
		printerr("Bulldozer recovery skipped its clear construction site bay")
		quit(1)
		return
	game.building_bounds.append(AABB(bay - Vector3(1, .2, 1), Vector3(2, 2, 2)))
	game.ambulance.global_position = stuck_at
	if not game._recover_road_vehicle() or game.ambulance.global_position.is_equal_approx(bay):
		printerr("Bulldozer recovery must find another safe spot when the bay is blocked")
		quit(1)
		return
	# Follow the vehicle exit through the gate. The map stop is a pedestrian landmark.
	var gravel_start := Vector3(game.BULLDOZER_YARD_EXIT.x, 0, approach.z + 5.0)
	gravel_start.y = game._surface_height(gravel_start.x, gravel_start.z)
	game.ambulance.global_transform = Transform3D(Basis.IDENTITY, gravel_start)
	game.speed = 0.0
	var asphalt_z := approach.z - 7.0
	var lowest := INF
	var highest := -INF
	Input.action_press("ui_up")
	for tick in 600:
		game._drive(1.0 / 60.0)
		for edge: MeshInstance3D in blade_edges:
			var bounds := edge.global_transform * edge.get_aabb()
			var center := bounds.get_center()
			var clearance: float = bounds.position.y - game._surface_height(center.x, center.z)
			lowest = minf(lowest, clearance)
			highest = maxf(highest, clearance)
		if game.ambulance.global_position.z <= asphalt_z:
			break
	Input.action_release("ui_up")
	if game.ambulance.global_position.z > asphalt_z or lowest < .025 or highest > .16:
		printerr("Bulldozer gravel-to-asphalt crossing failed, pose and blade clearance: ",
			game.ambulance.global_position, " ", lowest, "–", highest, " m")
		quit(1)
		return
	print("Bulldozer blade clearance crossing onto asphalt: %.3f–%.3f m" % [lowest, highest])
	game.building_bounds.pop_back()
	game.ambulance.global_transform = start_pose
	game.speed = 0.0
	var side_distance: float = game.player_half_size.x + .65
	var door_z: float = -parked_size.y * .27
	var preferred: Vector3 = game.ambulance.to_global(Vector3(side_distance, 0, door_z))
	var alternate: Vector3 = game.ambulance.to_global(Vector3(-side_distance, 0, door_z))
	# Represent the solid face of a berm beside each side of the parked machine.
	game.building_bounds.append(AABB(preferred - Vector3(.5, .2, .8), Vector3(1, 2, 1.6)))
	game.building_bounds.append(AABB(alternate - Vector3(.5, .2, .8), Vector3(1, 2, 1.6)))
	game._change_seat()
	var landing: Vector3 = game.walker.global_position
	if not game.walker.visible or game.ambulance.visible or not game._on_foot_clear(landing) \
			or Vector2(landing.x, landing.z).distance_to(Vector2(preferred.x, preferred.z)) < .55 \
			or Vector2(landing.x, landing.z).distance_to(Vector2(alternate.x, alternate.z)) < .55:
		printerr("The bulldozer must use a clear fallback when both doors are blocked: ", landing)
		quit(1)
		return
	game._change_seat()
	if game.walker.visible or not game.ambulance.visible or game.vehicle_index != game.BULLDOZER:
		printerr("The driver could not re-enter the bulldozer at the fallback point")
		quit(1)
		return
	game.building_bounds.pop_back()
	game._change_seat()
	alternate.y = game._foot_height(alternate.x, alternate.z)
	if not game.walker.visible or game.ambulance.visible \
			or not game.walker.global_position.is_equal_approx(alternate) or not game._on_foot_clear(alternate):
		printerr("The driver did not exit onto the clear side of the bulldozer")
		quit(1)
		return
	game.building_bounds.pop_back()
	print("Bulldozer used a clear fallback, could be re-entered, and preferred the clear door when available.")
	# Finish the construction checks before replacing their scene.
	check_walking_checkpoints.call_deferred(game, approach)

func check_drawbar(model: Node3D) -> void:
	var clevis := model.find_child("Rear drawbar clevis", true, false) as MeshInstance3D
	var pin := model.find_child("Tow pin and mounting bolts", true, false) as MeshInstance3D
	assert(clevis and pin and clevis.get_parent() == pin.get_parent())
	var steel := pin.get_active_material(0) as StandardMaterial3D
	assert(steel.normal_enabled and steel.normal_texture and steel.roughness_texture)
	assert(steel.metallic_texture == steel.roughness_texture)
	assert(steel.metallic_texture_channel == BaseMaterial3D.TEXTURE_CHANNEL_BLUE)
	assert(steel.roughness_texture_channel == BaseMaterial3D.TEXTURE_CHANNEL_GREEN)
	var faces := clevis.mesh.get_faces()
	# The shaft must fit through both holes. The adjacent metal must still
	# provide two separate jaws, with room for an eye between them.
	for radius in [0.0, .038, .064]:
		var cuts := PackedFloat32Array()
		var start := pin.position + Vector3(radius, -.25, .003)
		for index in range(0, faces.size(), 3):
			var hit = Geometry3D.segment_intersects_triangle(start, start + Vector3.UP * .5,
				clevis.transform * faces[index], clevis.transform * faces[index + 1],
				clevis.transform * faces[index + 2])
			if hit != null:
				cuts.append(hit.y)
		if radius < .04:
			assert(cuts.is_empty())
		else:
			cuts.sort()
			assert(cuts.size() == 4 and cuts[2] - cuts[1] > .16)
			var bounds := pin.transform * pin.get_aabb()
			assert(bounds.position.y < cuts[0] and bounds.end.y > cuts[3])

func check_walking_checkpoints(game, approach: Vector3) -> void:
	var previous_height := INF
	for offset in [1.3, 0.0]:
		# Use the walking strip west of the bulldozer bay and its blade.
		var saved_step := Vector3(approach.x - 4.0, 0, approach.z + offset)
		saved_step.y = game._foot_height(saved_step.x, saved_step.z)
		if not game._on_foot_clear(saved_step) or is_equal_approx(saved_step.y, previous_height):
			printerr("Expected clear walking surfaces at different heights beside the construction gate: ", saved_step)
			quit(1)
			return
		previous_height = saved_step.y
		game.walker.global_position = saved_step
		game.walker.rotation.y = .45
		game._save_checkpoint()
		game.queue_free()
		await process_frame
		game = load("res://main.tscn").instantiate()
		root.add_child(game)
		game.set_process(false)
		game.find_child("ResumeCheckpoint", true, false).pressed.emit()
		if not game.walker.visible or not game.walker.global_position.is_equal_approx(saved_step) \
				or not is_equal_approx(game.walker.rotation.y, .45):
			printerr("The walking checkpoint lost the saved surface height or heading at the gate")
			quit(1)
			return
	print("Construction approach, 3 plots, 5 workers, mixer delivery cycle, player clearance and bulldozer bay passed")
	game._finish_quit(false)


func check_blade_pallet_clearance(game: Node3D, blade_edges: Array[Node]) -> bool:
	var start: Transform3D = game.ambulance.global_transform
	var vehicle: Node3D = game.ambulance
	var blade := AABB()
	for edge: MeshInstance3D in blade_edges:
		blade = blade.merge((start.affine_inverse() * edge.global_transform) * edge.get_aabb())
	var pallet: Node3D = game.warehouse._pallet(game, Vector3.ZERO, true)
	var prior_crashes: bool = game.allow_crashes
	game.allow_crashes = true
	var bounds: AABB
	var passed := true
	for heading in [Basis.IDENTITY, start.basis]:
		var pose := Transform3D(heading, start.origin)
		for lateral_gap in [.08, -.08]:
			vehicle.global_transform = pose
			game.speed = 0.0
			# Pallets contribute a world-aligned box to the road obstacles.
			pallet.global_rotation.y = 0.0
			pallet.global_position = start.origin
			var boards := pallet.find_children("*", "MeshInstance3D", true, false)
			bounds = boards[0].global_transform * boards[0].get_aabb()
			for board: MeshInstance3D in boards:
				bounds = bounds.merge(board.global_transform * board.get_aabb())
			var half_span := (absf(heading.x.x)*bounds.size.x + absf(heading.x.z)*bounds.size.z)*.5
			var target := pose * Vector3(blade.end.x + half_span + lateral_gap, 0, blade.position.z - 1.65)
			bounds.position += target - pallet.global_position
			pallet.global_position = target
			game.building_bounds.append(bounds)
			Input.action_press("ui_up")
			for frame in 100:
				game._drive(1.0 / 60.0)
			Input.action_release("ui_up")
			game.building_bounds.pop_back()
			var travel := (pose.origin - vehicle.global_position).dot(heading.z)
			var blade_clear := not _blade_intersects_pallet(vehicle.global_transform, blade, bounds)
			var next_pose := vehicle.global_transform
			next_pose.origin -= heading.z*.05
			var blocks_next := _blade_intersects_pallet(next_pose, blade, bounds)
			print("Bulldozer pallet lateral gap %.2f m, travel %.3f m, blade clear %s, next step blocked %s" %
				[lateral_gap, travel, blade_clear, blocks_next])
			if not blade_clear or (lateral_gap > 0.0 and travel < 1.65) \
					or (lateral_gap < 0.0 and not blocks_next):
				printerr("The bulldozer collision did not match the visible blade corner")
				passed = false
			if lateral_gap < 0.0:
				vehicle.global_transform = pose
				game.speed = 0.0
				game.allow_crashes = false
				game.building_bounds.append(bounds)
				Input.action_press("ui_up")
				for frame in 100:
					game._drive(1.0 / 60.0)
				Input.action_release("ui_up")
				game.building_bounds.pop_back()
				game.allow_crashes = true
				var assist_travel := (pose.origin-vehicle.global_position).dot(heading.z)
				next_pose = vehicle.global_transform
				next_pose.origin -= heading.z*.15
				if assist_travel <= .5 or assist_travel >= travel-.15 \
						or _blade_intersects_pallet(next_pose, blade, bounds):
					printerr("The bulldozer driving assist did not leave clearance before the pallet")
					passed = false
	game.allow_crashes = prior_crashes
	vehicle.global_transform = start
	game.speed = 0.0
	pallet.queue_free()
	return passed


func _blade_intersects_pallet(pose: Transform3D, blade: AABB, pallet: AABB) -> bool:
	var tip := PackedVector2Array()
	# Only the cutting edge and the corner bits lead the approach.
	for corner: Vector2 in [
		Vector2(blade.position.x,blade.position.z), Vector2(blade.end.x,blade.position.z),
		Vector2(blade.end.x,blade.position.z+.10), Vector2(blade.position.x,blade.position.z+.10),
	]:
		var point := pose * Vector3(corner.x,0,corner.y)
		tip.append(Vector2(point.x,point.z))
	var footprint := PackedVector2Array([
		Vector2(pallet.position.x,pallet.position.z), Vector2(pallet.end.x,pallet.position.z),
		Vector2(pallet.end.x,pallet.end.z), Vector2(pallet.position.x,pallet.end.z),
	])
	return not Geometry2D.intersect_polygons(tip, footprint).is_empty()

func check_scaffold_walk(game: Node3D, site: Node3D) -> bool:
	game._change_seat()
	var player: Node3D = game.walker
	for portion in [Vector2(21.3, 7.25), Vector2(23.65, 7.25)]:
		player.position = site.to_global(Vector3(portion.x, 0, portion.y))
		player.position.y = game._foot_height(player.position.x, player.position.z)
		player.rotation.y = PI
		game.walking_velocity = Vector3.ZERO
		Input.action_press("ui_up")
		for tick in 120:
			game._walk(1.0 / 60.0)
			if site.to_local(player.position).z >= 9.10:
				break
		Input.action_release("ui_up")
		var walk_end := site.to_local(player.position)
		if portion.x < 22.0 and (walk_end.z < 7.9 or walk_end.z > 8.33):
			printerr("The player did not stop at the scaffold rail: ", walk_end)
			return false
		if portion.x > 23.0 and walk_end.z < 9.1:
			printerr("The player could not pass around the end of the scaffold: ", walk_end)
			return false
	print("The player stopped at the scaffold rail and passed outside its end.")
	return true
