extends SceneTree
var output:=OS.get_cache_dir().path_join("ax40-playable")

func _initialize() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--output-dir="):
			output = arg.trim_prefix("--output-dir=")
	DirAccess.make_dir_recursive_absolute(output)
	verify.call_deferred()

func capture(game:Node3D,name:String) -> void:
	if not "--capture" in OS.get_cmdline_user_args():return
	root.size=Vector2i(1280,900)
	game._refresh_ui();game._update_camera(0,true)
	for frame in 6:await process_frame
	if game.paused:
		print("AX40_CAPTURE_RESUME after native focus pause; functional fixture only")
		game._toggle_pause()
		for frame in 4:await process_frame
	assert(not game.paused)
	await RenderingServer.frame_post_draw
	assert(root.get_texture().get_image().save_png(output.path_join(name+".png"))==OK)

func check_reverse_stop(game: Node3D) -> void:
	var reverse_speed: float = game.speed
	for hz in [30, 60, 120]:
		game.speed = reverse_speed
		game._update_camera(0, true)
		var start: Vector3 = game.camera.global_basis.z
		var previous := start
		var peak := 0.0
		game.speed = 0.0
		for frame in hz:
			game._update_camera(1.0 / hz)
			var direction: Vector3 = game.camera.global_basis.z
			peak = maxf(peak, rad_to_deg(previous.angle_to(direction)) * hz)
			previous = direction
		var travel := rad_to_deg(start.angle_to(previous))
		game._update_camera(0, true)
		var error := rad_to_deg(previous.angle_to(game.camera.global_basis.z))
		print("AX40_CAMERA ", hz, " Hz, peak deg/s ", peak, ", travel ", travel, ", residual ", error)
		assert(travel > 8 and peak < 100 and error < .15)
	game.speed = reverse_speed

func check_cab(game: Node3D, profile: String, expected_eye: Vector3) -> void:
	var cab: Node3D = game.dumper_vehicle.rig.roles.front
	game._toggle_camera_view()
	assert(game.cockpit_view and not game.road_driver.visible)
	var eye := cab.to_local(game.camera.global_position)
	print("AX40_CAB ",profile," ",eye)
	assert(eye.distance_to(expected_eye) < .005)
	var gaze: Vector3 = -game.camera.global_basis.z
	assert(Vector3(gaze.x,0,gaze.z).normalized().dot(cab.global_basis.z) > .997)
	await capture(game,profile)
	var adapter: RefCounted = game.dumper_vehicle
	var angle: float = adapter.rig.steering_degrees
	assert(adapter.alignment_reading.text == "%d°" % roundi(absf(angle)))
	assert(is_equal_approx(adapter.alignment_panel.get_shader_parameter("joint"),deg_to_rad(angle)))
	game.cockpit_look = Vector2(-1.0, -.17)
	await capture(game,profile+"-panel")
	game._toggle_camera_view()
	assert(not game.cockpit_view and game.road_driver.visible)

func check_instruments(game: Node3D, direction: String) -> void:
	# The fixture steps drive directly, outside the normal displacement sampler.
	game.speedometer_actor = game.ambulance
	game.measured_speed = absf(game.speed)
	game._refresh_status()
	assert(game.dash_direction.text == direction)
	assert(game.dash_speed.text == game.tr("%d km/h") % roundi(absf(game.speed) * 3.6))

func verify() -> void:
	var game=load("res://main.tscn").instantiate()
	root.add_child(game)
	while not game.is_node_ready():await process_frame
	game.set_process(false);game.set_physics_process(false)
	game._on_vehicle_selected(game.DUMPER)
	await game._start_game()
	game.set_process(false);game.set_physics_process(false)
	assert(game.vehicle_index==64 and game.dumper_vehicle!=null and game.free_drive)
	game.vehicle_audio.update(game, 1.0 / 60)
	var motor: AudioStreamPlayer3D = game.ambulance.get_meta("motor_player")
	var engine: AudioStreamWAV = game.vehicle_audio.loop("res://audio/dumper_diesel.wav")
	assert(motor.stream == engine and motor.playing)
	assert(engine.format == AudioStreamWAV.FORMAT_16_BITS and not engine.stereo and engine.mix_rate == 24000)
	assert(engine.loop_mode == AudioStreamWAV.LOOP_FORWARD and engine.loop_end == 67200)
	assert(engine.data.slice(-2) == engine.data.slice(0, 2))
	var idle_pitch := motor.pitch_scale
	assert(game.VEHICLE_SCENES_ALL.size()==game.VEHICLE_NAMES_ALL.size())
	assert(game.ambulance.position.distance_to(Vector3(game.DUMPER_BAY.x,game._surface_height(game.DUMPER_BAY.x,game.DUMPER_BAY.y),game.DUMPER_BAY.y))<.1)
	assert(game.road_driver.get_parent()==game.dumper_vehicle.rig.roles.front and game.road_driver.visible)
	check_indicators(game)
	var legs_id:int=game.dumper_vehicle.driver.legs.get_instance_id()
	for refresh in 3:game._refresh_ui()
	assert(game.dumper_vehicle.driver.legs.get_instance_id()==legs_id,"UI refresh must not rebuild driver geometry")
	if "--measure-idle" in OS.get_cmdline_user_args():
		var initial: Transform3D = game.ambulance.global_transform
		var rails: Array[AABB] = []
		for batch in 6:
			var before := Time.get_ticks_usec()
			for step in 120:
				game._drive_articulated_dumper(1.0/60, rails)
			print("AX40_IDLE_US ", (Time.get_ticks_usec()-before)/120.0)
		assert(game.ambulance.global_transform.is_equal_approx(initial))
	var half := Vector2(.8, 1.9)
	for lane in [-5.8, -3.0, 5.8]:
		var crossing: Transform3D = game.ambulance.transform * Transform3D(Basis(Vector3.UP, -PI/2), Vector3(-8,0,lane))
		var middle := crossing.translated_local(Vector3(0,0,-8))
		var clear: bool = lane == -5.8
		assert(is_inf(game._traffic_gap_to_player(crossing, half)) == clear)
		assert(game._traffic_turn_hits_player(crossing, middle, half) != clear)
	# Both paths cross the tail's former position. Only the early arrival hits.
	var step: Vector3 = -game.ambulance.basis.z * 3.8
	var early: Transform3D = game.ambulance.transform * Transform3D(Basis(Vector3.UP, -PI/2), Vector3(-3.0,0,9.0))
	var late := early.translated_local(Vector3(0,0,2.0))
	assert(game._crosses_moving_dumper(early, Vector2(.35,.8), 4.0, step))
	assert(not game._crosses_moving_dumper(late, Vector2(.35,.8), 4.0, step))
	await capture(game,"bay")
	check_instruments(game,"Stopped")
	var start:Vector3=game.ambulance.global_position
	game.mouse_gas=true
	var samples := PackedInt64Array()
	for frame in 180:
		var tick := Time.get_ticks_usec()
		game._drive(1.0/60)
		samples.append(Time.get_ticks_usec()-tick)
	samples.sort()
	print("AX40_DRIVE_US median=",samples[90]," p95=",samples[170])
	game.mouse_gas=false
	var forward_travel:float=game.ambulance.position.distance_to(start)
	print("AX40_NORMAL_FORWARD ",forward_travel," speed=",game.speed," position=",game.ambulance.position)
	game.vehicle_audio.update(game, 1.0 / 60)
	assert(motor.stream == engine and motor.pitch_scale > idle_pitch)
	check_instruments(game,"Forward")
	await check_cab(game,"axel-cab",Vector3(0,3.248918,1.491481))
	await capture(game,"driving")
	assert(forward_travel>1.0 and game.speed>0,"Normal gas must drive out of the bay")
	game.mouse_brake=true
	for frame in 150:game._drive(1.0/60)
	game.mouse_brake=false;game._drive(1.0/60)
	assert(absf(game.speed)<.01)
	var reverse_start:Vector3=game.ambulance.position
	game.mouse_brake=true
	for frame in 120:game._drive(1.0/60)
	game.mouse_brake=false
	var reverse_travel:float=game.ambulance.position.distance_to(reverse_start)
	print("AX40_REVERSE ",reverse_travel," speed=",game.speed," mode=",game.mode," paused=",game.paused," controls=",game._world_controls_available()," mouseSteer=",game.mouse_steering," current=",game.ambulance.position)
	assert(reverse_travel>.5 and game.speed<0)
	assert(game.dumper_work_beams.size() == 2 and game.dumper_work_lens.emission_enabled)
	for beam: SpotLight3D in game.dumper_work_beams:
		assert(beam.visible and (-beam.global_basis.z).dot(game.ambulance.global_basis.z) > .9)
	game.time_mode = 1
	game._update_daylight(0)
	check_instruments(game,"Reversing")
	await check_cab(game,"reverse-cab",Vector3(0,3.248918,1.491481))
	await capture(game,"reverse-night")
	game.time_mode = 0
	game._update_daylight(0)
	await capture(game,"reverse")
	check_reverse_stop(game)
	game.speed = 0
	game.steering = 1.0
	var empty_rails: Array[AABB] = []
	game._drive_articulated_dumper(.1, empty_rails)
	assert(is_equal_approx(game.dumper_vehicle.rig.steering_degrees, -3.0))
	assert(not game.dumper_work_beams[0].visible)
	game.steering = 0.0
	game._drive_articulated_dumper(.1, empty_rails)
	assert(is_zero_approx(game.dumper_vehicle.rig.steering_degrees))
	game.brake_held=false;game.mouse_gas=true
	Input.action_press("ui_right")
	for frame in 30:game._drive(1.0/60)
	Input.action_release("ui_right");game.mouse_gas=false;game.speed=0
	assert(game.dumper_vehicle.rig.steering_degrees<0)
	game.play_as_alma=true;game._apply_player_appearance();game._refresh_ui()
	assert(game.dumper_vehicle.driver_is_alma and game.road_driver.get_parent()==game.dumper_vehicle.rig.roles.front)
	legs_id=game.dumper_vehicle.driver.legs.get_instance_id()
	game._refresh_ui();assert(game.dumper_vehicle.driver.legs.get_instance_id()==legs_id)
	var front: Node3D = game.dumper_vehicle.rig.roles.front
	# A narrow road user at the outside corner is reached only by the bent cab.
	var corner := Transform3D(Basis.IDENTITY, front.to_global(Vector3(-1.0, 0, 3.9)))
	var approach := corner.translated(Vector3(0,0,9))
	assert(game._traffic_turn_hits_player(approach, corner, Vector2(.18,.18)))
	var clear_side := Transform3D(Basis.IDENTITY, front.to_global(Vector3(2.4, 0, 3.9)))
	assert(not game._traffic_turn_hits_player(approach, clear_side, Vector2(.18,.18)))
	assert(game.headlights.size() == 2 and game.player_high_beams.get_parent() == front)
	var beacon := front.find_child("Amber_roof_beacon_export", true, false) as MeshInstance3D
	assert(beacon and game.amber_optics and beacon.material_override == game.amber_optics)
	game.time_mode = 1
	game._update_daylight(0)
	game.lights_on = true
	game._update_emergency_lights()
	assert(game.amber_optics.get_shader_parameter("strength") == 1.0)
	assert(game.projector_finish and game.projector_finish.emission_energy_multiplier > 0)
	for beam: SpotLight3D in game.headlights:
		assert(beam.visible and beam.get_parent() == front)
		assert(Vector3(absf(beam.position.x), beam.position.y, beam.position.z).distance_to(Vector3(1.065, 1.531, 4.25)) < .001)
		assert((-beam.global_basis.z).dot(front.global_basis.z) > .99)
	assert(not game.dumper_work_lens.emission_enabled and not game.dumper_work_beams[0].visible)
	await capture(game,"night-turn")
	game.lights_on = false
	game._update_emergency_lights()
	assert(game.amber_optics.get_shader_parameter("strength") == 0.0)
	game.time_mode = 0
	game._update_daylight(0)
	assert(not game.headlights[0].visible)
	await capture(game,"alma-turn")
	check_instruments(game,"Stopped")
	await check_cab(game,"alma-cab",Vector3(0,3.154486,1.510532))
	var angle:float=game.dumper_vehicle.rig.steering_degrees
	print("AX40_EXIT_BEFORE ",game.mode," paused=",game.paused," walkjump=",game.walk_jump_left," bridgejump=",game.bridge_jump_left," speed=",game.speed," actor=",game.ambulance.position)
	await game._change_seat()
	print("AX40_EXIT_AFTER message=",game.message," walker=",game.walker.visible," actor=",game.ambulance.visible)
	assert(game.walker.visible and not game.ambulance.visible,"Normal leave action must work")
	var parked_rig:RefCounted=game.parked_cars[game.DUMPER].get_meta("ax40_rig")
	assert(absf(parked_rig.steering_degrees-angle)<.001)
	await game._change_seat()
	assert(not game.walker.visible and game.ambulance.visible and game.vehicle_index==64,"Normal reboarding must work")
	assert(absf(game.dumper_vehicle.rig.steering_degrees-angle)<.001)
	game.paused=true;game._on_vehicle_selected(3)
	await process_frame
	assert(game.dumper_vehicle==null and is_instance_valid(game.road_driver) and game.road_driver.get_parent()==game.road_driver_mount)
	var profile:Dictionary=game.vehicle_audio.profile("res://vehicles/articulated_dumper.glb",64)
	assert(profile.kind=="machine" and profile.mass==31400.0 and profile.power_kw==350.0)
	assert(ResourceLoader.exists(profile.engine) and ResourceLoader.exists(profile.horn))
	var report:={"pass":true,"normal_forward_m":forward_travel,"normal_reverse_m":reverse_travel,"leftover_joint_degrees":angle,"fleet_size":game.VEHICLE_NAMES_ALL.size(),"scope":"normal selection/start, shared gas/brake/steering, UI/profile stability, leaving/reboarding and vehicle swap on flat equipment bay; terrain, dynamic collision and dumping remain"}
	DirAccess.make_dir_recursive_absolute(output)
	FileAccess.open(output.path_join("playable.json"),FileAccess.WRITE).store_string(JSON.stringify(report,"\t")+"\n")
	print("AX40_PLAYABLE ",JSON.stringify(report))
	game._finish_quit(false)

func check_indicators(game: Node3D) -> void:
	var rig = game.dumper_vehicle.rig
	var signals = game.driven_turn_signals
	var cab: Node3D = rig.roles.front
	var chassis := game.vehicle_model.find_child("Rear_frame_export", true, false) as Node3D
	for side in [-1, 1]:
		var lamps: Array = signals.left if side < 0 else signals.right
		signals.advance(side, 0, true)
		assert(lamps.size() == 2)
		for index in 2:
			var frame: Node3D = cab if index == 0 else chassis
			var lens := lamps[index].get_parent() as MeshInstance3D
			assert(lamps[index].visible and lens.get_parent() == frame)
			assert(game.ambulance.to_local(lens.global_position).x * side > 0)
			var start := lens.global_position
			rig.pose(side * rig.STEERING_LIMIT, rig.TIP_LIMIT)
			assert(start.is_equal_approx(lens.global_position) == (index == 1))
			var half: Vector3 = lens.mesh.size * .5
			var depth := Vector3.BACK * half.z
			var contacts := {}
			for part in frame.get_children():
				if not part is MeshInstance3D or part == lens:
					continue
				var relative: Transform3D = lens.global_transform.affine_inverse() * part.global_transform
				if not (relative * part.get_aabb()).intersects(lens.get_aabb()):
					continue
				var faces: PackedVector3Array = relative * part.mesh.get_faces()
				for x in [-1, 0, 1]:
					for y in [-1, 0, 1]:
						var p := Vector3(x * half.x, y * half.y, 0)
						for i in range(0, faces.size(), 3):
							if Geometry3D.segment_intersects_triangle(p-depth, p+depth, faces[i], faces[i+1], faces[i+2]) != null:
								contacts[p] = true
								break
			assert(contacts.size() == 9, "Dumper indicator must meet the lamp housing")
			rig.pose(0, 0)
	signals.advance(0, 0, false)
