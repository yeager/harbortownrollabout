extends SceneTree

func _initialize() -> void:
	create_timer(90).timeout.connect(func():quit(1))
	check.call_deferred()

func check() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	game.start_button.pressed.emit()
	var saved_listener: Vector3 = game.listener.global_position
	game.listener.global_position = Vector3(68, 1, game.FERRY_LANDINGS[0])
	game.wave_time=game.ferry_delay
	game._update_moorings(0)
	assert(game.ferry_engine.playing)
	assert(game.ferry_engine.stream == game.vehicle_audio.loop("res://audio/ferry_marine_diesel.wav"))
	assert(game.ferry_engine.stream.loop_mode == AudioStreamWAV.LOOP_FORWARD)
	assert(not game.ferry_wash.playing)
	var dock_pitch: float = game.ferry_engine.pitch_scale
	game.listener.global_position = Vector3(68, 1, -42)
	game.wave_time=game.ferry_delay+17
	game._update_moorings(0)
	assert(game.ferry_engine.pitch_scale>dock_pitch,"Ferry engine should respond to crossing speed")
	assert(game.ferry_wash.playing and game.ferry_wash.position.z < 0.0)
	var crossing_position: Vector3 = game.ferry.global_position
	game.listener.global_position = crossing_position + Vector3.RIGHT * 32
	game._sync_ferry_engine()
	assert(game.ferry_engine.playing and not game.ferry_wash.playing)
	game.listener.global_position = crossing_position + Vector3.RIGHT * 80
	game._sync_ferry_engine()
	assert(not game.ferry_engine.playing and not game.ferry_wash.playing)
	game.listener.global_position = crossing_position + Vector3.UP
	game._sync_ferry_engine()
	assert(game.ferry_engine.playing and game.ferry_wash.playing)
	game.notification(Node.NOTIFICATION_APPLICATION_PAUSED if game.tablet_controls != null
		else Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	assert(game.paused and not game.ferry_engine.playing and not game.ferry_wash.playing, "Suspension must silence the ferry without another frame")
	game.notification(Node.NOTIFICATION_APPLICATION_RESUMED)
	assert(game.paused and not game.ferry_engine.playing and not game.ferry_wash.playing, "The ferry must stay silent until the player continues")
	game._toggle_pause()
	assert(game.ferry_engine.playing and game.ferry.global_position == crossing_position,
		"Continuing must restore the ferry audio without moving it")
	assert(game.ferry_wash.playing)
	game.wave_time = game.ferry_delay + 29.0 + 17.0
	game._update_moorings(0)
	assert(game.ferry_wash.playing and game.ferry_wash.position.z > 0.0)
	game.wave_time = game.ferry_delay + 29.0
	game._update_moorings(0)
	assert(not game.ferry_wash.playing)
	game.listener.global_position = saved_listener
	game.boating=true
	game.police_boating=false
	game._update_siren()
	assert(game.siren_player.playing and game.siren_player.stream == game.vehicle_audio.loop("res://audio/outboard.wav"))
	assert(game.siren_player.stream.loop_mode == AudioStreamWAV.LOOP_FORWARD)
	var dock: Transform3D = game.launch.transform
	game._drive_launch(.2)
	var idle_db: float = game.siren_player.volume_db
	assert(is_equal_approx(game.launch_engine_rpm, game.LAUNCH_IDLE_RPM))
	game.mouse_gas = true
	for frame in 24:
		game._drive_launch(.05)
		if frame == 11:
			assert(game.siren_player.pitch_scale < 1.5 and game.siren_player.volume_db > idle_db)
	game.mouse_gas = false
	assert(is_equal_approx(game.launch_engine_rpm, game.LAUNCH_MAX_RPM))
	assert(is_equal_approx(game.siren_player.pitch_scale, 1.65))
	game._drive_launch(.35)
	var coasting_pitch: float = game.siren_player.pitch_scale
	assert(coasting_pitch > .8 and coasting_pitch < 1.65)
	game._toggle_pause()
	game._toggle_pause()
	assert(is_equal_approx(game.siren_player.pitch_scale, coasting_pitch))
	game.mouse_brake = true
	for frame in 10:
		game._drive_launch(.05)
	game.mouse_brake = false
	assert(is_equal_approx(game.siren_player.pitch_scale, lerpf(.8, 1.65, smoothstep(0, 1, .55))))
	for frame in 20:
		game._drive_launch(.05)
	assert(is_equal_approx(game.siren_player.volume_db, idle_db))
	game.launch.transform = dock
	game.launch_speed = 0.0
	game._honk()
	assert(game.horn.playing and game.horn.stream.resource_path.ends_with("horn_motorboat.wav"))
	game.horn.stop()
	game._set_launch_thrust(-.6)
	assert(game.launch_wash.playing and game.launch_wash.global_position.is_equal_approx(game.launch_propeller.global_position))
	var shift: AudioStreamPlayer3D = game.launch_shift
	assert(shift.playing and shift.global_position.is_equal_approx(game.launch_propeller.global_position))
	var reverse_pitch := shift.pitch_scale
	shift.stop()
	game._set_launch_thrust(-.9)
	assert(not shift.playing)
	game._set_launch_thrust(.6)
	assert(shift.playing and shift.pitch_scale > reverse_pitch)
	shift.stop()
	assert(not game.hull_wave.playing)
	game._set_launch_thrust(0.0, -1.5)
	assert(not shift.playing)
	assert(game.hull_wave.playing and not game.launch_wash.playing)
	assert(game.launch.to_local(game.hull_wave.global_position).z > 0)
	game._set_launch_thrust(-.6)
	assert(not game.hull_wave.playing)
	var civilian_wash: AudioStream = game.launch_wash.stream
	assert(civilian_wash == game.vehicle_audio.loop("res://audio/motorboat_wash.wav"))
	assert(civilian_wash != game.ferry_wash.stream)
	var civilian_wash_pitch: float = game.launch_wash.pitch_scale
	game._set_launch_thrust(.6)
	assert(game.launch_wash.pitch_scale < civilian_wash_pitch)
	game._set_launch_thrust(0.0)
	assert(not game.launch_wash.playing)
	game._set_launch_thrust(.3)
	game._select_police_boat(true)
	assert(not shift.playing)
	assert(not game.launch_wash.playing and game.launch_propeller_thrust == 0.0)
	assert(game.launch_wash.stream == game.vehicle_audio.loop("res://audio/police_boat_wash.wav"))
	assert(game.launch_wash.stream != civilian_wash and game.launch_wash.stream != game.ferry_wash.stream)
	game._update_siren()
	assert(game.siren_player.playing)
	assert(game.siren_player.stream == game.vehicle_audio.loop("res://audio/police_boat_outboards.wav"))
	assert(game.siren_player.stream.loop_mode == AudioStreamWAV.LOOP_FORWARD)
	assert(game.siren_player.stream != game.ferry_engine.stream)
	game._honk()
	assert(game.horn.playing and game.horn.stream.resource_path.ends_with("horn_police_boat.wav"))
	game.horn.stop()
	assert(game._launch_at_berth())
	var berth_position: Vector3 = game.launch.position
	var idle_pitch: float = game.siren_player.pitch_scale
	var idle_boat_volume: float = game.siren_player.volume_db
	game.mouse_gas = true
	for frame in 30:
		game._drive_launch(.05)
	game.mouse_gas = false
	assert(game.launch_wash.playing and game.launch_wash.pitch_scale < civilian_wash_pitch)
	assert(game.launch.to_local(game.launch_wash.global_position).z > game.POLICE_HULL_STERN_Z)
	assert(game.siren_player.pitch_scale > idle_pitch and game.launch_speed > .1)
	assert(game.launch.position.distance_to(berth_position) > 1.0)
	assert(game.siren_player.volume_db >= idle_boat_volume + 4.0)
	assert(game.hull_wave.playing and game.launch.to_local(game.hull_wave.global_position).z < 0)
	var fast_pitch: float = game.siren_player.pitch_scale
	var fast_volume: float = game.siren_player.volume_db
	game._toggle_pause()
	assert(not game.siren_player.playing)
	game._toggle_pause()
	assert(game.siren_player.playing and is_equal_approx(game.siren_player.pitch_scale, fast_pitch))
	assert(is_equal_approx(game.siren_player.volume_db, fast_volume))
	game._drive_launch(.05)
	assert(game.hull_wave.playing)
	var fast_wave: float = game.hull_wave.volume_db
	for frame in 15:
		game._drive_launch(.05)
	assert(game.hull_wave.playing and game.hull_wave.volume_db < fast_wave)
	assert(is_equal_approx(game.siren_player.volume_db, idle_boat_volume))
	assert(not game.launch_wash.playing)
	game._set_launch_thrust(.7, 3.0)
	assert(shift.playing and shift.pitch_scale < reverse_pitch)
	assert(shift.global_position.is_equal_approx(game.launch_wash.global_position))
	game._toggle_pause()
	assert(not shift.playing)
	assert(not game.hull_wave.playing)
	assert(not game.launch_wash.playing)
	game._toggle_pause()
	assert(not game.launch_wash.playing)
	game._select_police_boat(false)
	assert(game.launch_wash.stream == civilian_wash and not game.launch_wash.playing)
	game.boating=false
	game.operating_excavator=true
	game._update_siren()
	assert(game.siren_player.playing)
	assert(game.siren_player.stream == game.vehicle_audio.loop("res://audio/crawler_excavator_diesel.wav"))
	assert(game.siren_player.stream != game._vehicle_preview_stream(game.WHEEL_LOADER))
	game.horn.stop()
	game._honk()
	assert(game.horn.playing and game.horn.stream.resource_path.ends_with("horn_excavator.wav"))
	var idle_volume: float = game.siren_player.volume_db
	var idle_excavator_pitch: float = game.siren_player.pitch_scale
	game.mouse_steering = .2
	game._drive_excavator(.12)
	var gentle_pitch: float = game.siren_player.pitch_scale
	var gentle_gain: float = game.siren_player.volume_db
	assert(gentle_pitch > idle_excavator_pitch and gentle_gain > idle_volume)
	game.mouse_steering = -.2
	game._drive_excavator(.12)
	game.mouse_steering = 0.0
	game._drive_excavator(.12)
	Input.action_press("ui_right")
	game._drive_excavator(.12)
	Input.action_release("ui_right")
	game.vehicle_audio.update(game, .12)
	print("Pivot pitch and gain ", gentle_pitch, " / ", gentle_gain, " to ", game.siren_player.pitch_scale, " / ", game.siren_player.volume_db)
	assert(game.siren_player.pitch_scale > gentle_pitch and game.siren_player.volume_db > gentle_gain)
	assert(game.crawler_contact_speed > .35, "Pivoting must move the tracks")
	assert(game.vehicle_audio.track_roll.playing)
	game._drive_excavator(.12)
	game.vehicle_audio.update(game, .12)
	assert(not game.vehicle_audio.track_roll.playing)
	game.tablet_excavator_arm = true
	var boom_angle: float = game.boom_joint.rotation.x
	game.tablet_arm_motion = Vector2(0, -25)
	game._drive_excavator(.12)
	assert(not is_equal_approx(game.boom_joint.rotation.x, boom_angle))
	assert(game.excavator_hydraulics.playing, "Moving the arm must start the hydraulic sound")
	assert(game.excavator_hydraulics.stream.loop_mode == AudioStreamWAV.LOOP_FORWARD)
	assert(game.siren_player.volume_db > idle_volume and game.siren_player.pitch_scale > idle_excavator_pitch)
	game.tablet_excavator_arm = false
	for frame in 15:
		game._drive_excavator(.05)
	assert(is_equal_approx(game.siren_player.volume_db, idle_volume))
	assert(is_equal_approx(game.siren_player.pitch_scale, idle_excavator_pitch))
	assert(not game.excavator_hydraulics.playing, "The hydraulics must be silent at rest")
	game.tablet_excavator_arm = true
	game.tablet_arm_motion = Vector2(2, 0)
	game._drive_excavator(.12)
	var slow_slew: float = game.siren_player.pitch_scale
	assert(slow_slew > idle_excavator_pitch)
	var pump: AudioStreamPlayer3D = game.excavator_hydraulics
	assert(pump.playing)
	var slow_pitch := pump.pitch_scale
	var slow_gain := pump.volume_db
	var playback := pump.get_stream_playback()
	game.tablet_arm_motion = Vector2(8, 0)
	game._drive_excavator(.12)
	assert(game.siren_player.pitch_scale > slow_slew)
	assert(pump.get_stream_playback() == playback)
	assert(pump.pitch_scale > slow_pitch and pump.volume_db > slow_gain)
	print("Hydraulics ", slow_pitch, " / ", slow_gain, " to ", pump.pitch_scale, " / ", pump.volume_db)
	assert(game.excavator_hydraulics.playing, "Slewing must also sound")
	var loaded_pitch: float = game.siren_player.pitch_scale
	var loaded_gain: float = game.siren_player.volume_db
	game._toggle_pause()
	assert(not game.siren_player.playing)
	assert(not game.excavator_hydraulics.playing, "Pause must silence the hydraulics immediately")
	game._toggle_pause()
	assert(not game.excavator_hydraulics.playing, "Continuing while idle must stay silent")
	assert(game.siren_player.playing and is_equal_approx(game.siren_player.pitch_scale, loaded_pitch))
	assert(is_equal_approx(game.siren_player.volume_db, loaded_gain))
	game.tablet_excavator_arm = false
	game._drive_excavator(.02)
	assert(game.siren_player.pitch_scale < loaded_pitch and game.siren_player.pitch_scale > idle_excavator_pitch)
	assert(not pump.playing)
	game.operating_excavator = false
	game.operating_excavator = true
	game.siren_player.stop()
	game._update_siren()
	assert(is_equal_approx(game.siren_player.pitch_scale, idle_excavator_pitch))
	assert(is_equal_approx(game.siren_player.volume_db, idle_volume))
	game.horn.stop()
	game.operating_excavator=false
	game.walker.show()
	game.scooter.show()
	game.harvest_landmark.driving=true
	var actors: Array[Node3D] = [game.scooter,game.harvest_landmark.combine,game.warehouse.truck,game.warehouse.loader]
	for actor in actors: actor.show()
	game.listener.global_position = game.warehouse.truck.global_position
	game.vehicle_audio.update(game,.1)
	for actor in actors: actor.position.x+=.1
	game.vehicle_audio.update(game,.1)
	for actor in actors:
		var player: AudioStreamPlayer3D = actor.get_meta("special_motor_player")
		assert(player.playing,"No moving motor for "+actor.name)
		assert(player.bus==&"Engines")
	var scooter_motor: AudioStreamPlayer3D = game.scooter.get_meta("special_motor_player")
	assert(scooter_motor.stream==game.vehicle_audio.loop("res://audio/scooter_drive.wav"))
	game.vehicle_audio.update(game,.1)
	for actor in actors: assert(not actor.get_meta("special_motor_player").playing,"Stationary special vehicle must be silent")
	for actor in actors: actor.position.x+=.1
	game.paused=true
	game.vehicle_audio.update(game,.1)
	for actor in actors: assert(not actor.get_meta("special_motor_player").playing)
	game._update_siren()
	assert(not game.siren_player.playing)
	game.paused=false
	game.walker.show()
	game._honk()
	assert(game.horn.playing and game.horn.stream.resource_path.ends_with("horn_scooter.wav"))
	game.horn.stop()
	game.scooter.hide()
	game.harvest_landmark.driving = false
	var forklift: Node3D = game.warehouse.loader
	var forklift_motor: AudioStreamPlayer3D = forklift.get_meta("special_motor_player")
	var truck_motor: AudioStreamPlayer3D = game.warehouse.truck.get_meta("special_motor_player")
	assert(truck_motor.stream == game.vehicle_audio.loop("res://audio/warehouse_truck_diesel.wav"))
	game.listener.global_position = game.warehouse.truck.global_position + Vector3.RIGHT * 100.0
	for actor in [game.warehouse.truck, forklift]:
		actor.position.x += .1
	game.vehicle_audio.update(game, .1)
	assert(not truck_motor.playing and not forklift_motor.playing, "Distant warehouse motors must stay silent")
	game.warehouse.forklift_job = true
	game.warehouse._set_forklift_height(0.0)
	game.vehicle_audio.update(game, .1)
	var parked_pose := forklift.global_transform
	game.warehouse.move_job_forklift(Vector2.RIGHT, .25)
	game.vehicle_audio.update(game, .25)
	assert(forklift.global_transform.is_equal_approx(parked_pose))
	assert(not forklift_motor.playing)
	var lift: AudioStreamPlayer3D = game.vehicle_audio.fork_lift
	assert(lift.playing and lift.stream == game.vehicle_audio.loop("res://audio/fork_raise.wav"))
	game.warehouse.move_job_forklift(Vector2.UP, .1)
	game.vehicle_audio.update(game, .1)
	assert(not forklift.global_transform.is_equal_approx(parked_pose))
	assert(not lift.playing and forklift_motor.playing)
	assert(forklift_motor.stream == game.vehicle_audio.loop("res://audio/warehouse_forklift_electric.wav"))
	game.vehicle_audio.update(game, .1)
	assert(not forklift_motor.playing)
	game._refresh_ui()
	assert(game.horn_button.visible and game.walker.visible)
	game.horn_button.pressed.emit()
	assert(game.horn.playing and game.horn.stream.resource_path.ends_with("horn_forklift.wav"))
	print("PASS: warehouse truck sound, stationary forklift lift and forklift horn control")
	print("PASS: distinct boat motors, excavator, four moving special vehicles, stationary/pause and scooter bell")
	game._finish_quit(false)
