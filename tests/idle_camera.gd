extends SceneTree

func _initialize() -> void:
	check.call_deferred()

func fail(reason: String) -> void:
	printerr(reason)
	quit(1)

func check_cab_sound(game, inside: bool) -> void:
	game.vehicle_audio.update(game, .3)
	game._update_weather_audio(2.0, false, game._inside_road_cab())
	if game.weather.roof_audio.playing != inside or not is_equal_approx(game.vehicle_audio.street_loss_db, 8.0 if inside else 0.0):
		fail("Cab sound mismatch inside=%s, roof=%s, street loss=%s" % [inside, game.weather.roof_audio.playing, game.vehicle_audio.street_loss_db])

func check_stereo(game) -> void:
	var ear: Vector3 = game.listener.global_position
	var right: Vector3 = game.camera.global_basis.x
	game._look_around(Vector2(90, 0))
	game._update_camera(0.0, true)
	assert(right.dot(game.camera.global_basis.x) < .95)
	assert(game.listener.global_position.is_equal_approx(ear))
	assert(game.listener.global_basis.is_equal_approx(game.camera.global_basis))
	game.cockpit_look = Vector2.ZERO
	game._update_camera(0.0, true)

func check_horn_pan(game) -> void:
	var bus := AudioServer.bus_count
	AudioServer.add_bus()
	AudioServer.set_bus_name(bus, "Cab pan")
	var tap := AudioEffectCapture.new()
	tap.buffer_length = 2.0
	AudioServer.add_bus_effect(bus, tap)
	var source := AudioStreamPlayer3D.new()
	source.stream = preload("res://audio/horn_ambulance.wav")
	source.bus = &"Cab pan"
	game.add_child(source)
	source.global_position = game.listener.global_position - game.camera.global_basis.z * 6.0
	for yaw: float in [-1.0, 1.0]:
		game.cockpit_look.x = yaw
		game._update_camera(0.0, true)
		await create_timer(.15).timeout
		tap.clear_buffer()
		source.play()
		await create_timer(.4).timeout
		source.stop()
		var energy := Vector2.ZERO
		for sample in tap.get_buffer(tap.get_frames_available()):
			energy += sample * sample
		print("Cab yaw ", yaw, " horn energy L/R ", energy)
		var near := energy.y if yaw > 0 else energy.x
		var far := energy.x if yaw > 0 else energy.y
		assert(near > .01 and near > far * 2.0 and tap.get_discarded_frames() == 0)
	source.free()
	AudioServer.remove_bus(bus)
	game.cockpit_look = Vector2.ZERO
	game._update_camera(0.0, true)

func check() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	game._on_vehicle_selected(3)
	game._start_game()
	game.traffic_data.clear()
	game.ambulance.position = Vector3(12, -.02, 2.35)
	game.ambulance.rotation.y = -PI * .5
	game.cockpit_view = true
	game._update_camera(0.0, true)
	check_stereo(game)
	await check_horn_pan(game)
	game._update_camera(0.0)
	game._update_camera(20.0)
	if game.idle_camera_active:
		fail("The camera must wait longer than 20 seconds")
		return
	var saved_weather: Vector2 = game.weather.intensity
	game.weather.intensity = Vector2.RIGHT
	check_cab_sound(game, true)
	game._update_camera(.1)
	check_cab_sound(game, false)
	for frame in 60:
		game._update_camera(1.0 / 60.0)
	var first: Vector3 = game.camera.global_position - game.ambulance.global_position
	for frame in 60:
		game._update_camera(1.0 / 60.0)
	assert(game.listener.global_basis.is_equal_approx(game.camera.global_basis))
	var second: Vector3 = game.camera.global_position - game.ambulance.global_position
	var turn := Vector2(first.x, first.z).angle_to(Vector2(second.x, second.z))
	if not game.idle_camera_active or absf(turn) < .1:
		fail("The stationary car did not get an orbiting camera")
		return
	Input.action_press("ui_up")
	var stopped_at: Vector3 = game.ambulance.position
	game._drive(1.0 / 60.0)
	game._update_camera(1.0 / 60.0)
	Input.action_release("ui_up")
	var first_step: Vector3 = game.ambulance.position - stopped_at
	if Vector2(first_step.x, first_step.z).length() <= .0002 or game.idle_camera_active \
			or not game.cockpit_view or game.camera.global_position.distance_to(game.ambulance.global_position) > 4.0:
		fail("The first driving frame did not restore the driver view")
		return
	check_cab_sound(game, true)
	game.weather.intensity = saved_weather
	game.speed = 0.0
	game._update_camera(0.0, true)
	game._update_camera(0.0)
	game._update_camera(20.1)
	if not game.idle_camera_active:
		fail("The car did not get a second orbit before the high-frame-rate check")
		return
	stopped_at = game.ambulance.position
	Input.action_press("ui_up")
	game._drive(1.0 / 240.0)
	game._update_camera(1.0 / 240.0)
	Input.action_release("ui_up")
	first_step = game.ambulance.position - stopped_at
	if Vector2(first_step.x, first_step.z).is_zero_approx() or game.idle_camera_active:
		fail("The first actual movement at 240 FPS did not restore the driver view: %s" % first_step)
		return
	game.speed = 0.0
	game._change_seat()
	for alma in [false, true]:
		game.play_as_alma = alma
		game._apply_player_appearance()
		game._update_camera(0.0, true)
		game._update_camera(0.0)
		game._update_camera(20.1)
		if not game.walker.visible or not game.idle_camera_active or game.idle_camera_subject != game.walker:
			fail("The camera did not follow the walking character")
			return
		Input.action_press("ui_up")
		game._walk(1.0 / 60.0)
		game._update_camera(1.0 / 60.0)
		Input.action_release("ui_up")
		if game.idle_camera_active:
			fail("The first walking frame did not stop the orbit")
			return
		game._update_camera(0.0, true)
		game._update_camera(0.0)
		game._update_camera(20.1)
		if not game.idle_camera_active:
			fail("The orbit did not restart before the turning check")
			return
		game.walker.rotate_y(.005)
		game._update_camera(1.0 / 60.0)
		if game.idle_camera_active:
			fail("A small turn in place must stop the orbit on the first frame")
			return
	game._update_camera(0.0, true)
	game._update_camera(0.0)
	game._update_camera(20.1)
	if not game.idle_camera_active:
		fail("The camera did not orbit before manual camera input")
		return
	game._look_around(Vector2(15, -12))
	game._update_camera(1.0 / 60.0)
	if game.idle_camera_active or game.idle_camera_seconds != 0.0:
		fail("Manual camera input did not cancel the idle orbit")
		return
	game._update_camera(20.1)
	game.phone.open_button.pressed.emit()
	game._update_camera(25.0)
	if not game.phone.handset.is_visible_in_tree() or game.idle_camera_active or game.idle_camera_seconds != 0.0:
		fail("The phone did not cancel the idle orbit and suspend its timer")
		return
	game.phone.toggle()
	game._update_camera(0.0)
	game._update_camera(20.0)
	if game.idle_camera_active:
		fail("Closing the phone did not restart the idle timer")
		return
	game._update_camera(.1)
	if not game.idle_camera_active:
		fail("The idle orbit did not return after closing the phone")
		return
	var map := game.get_node("TownMap") as Window
	map.show()
	game._update_camera(25.0)
	if game.idle_camera_active or game.idle_camera_seconds != 0.0:
		fail("The idle camera continued behind the town map")
		return
	map.hide()
	game._update_camera(0.0)
	game._update_camera(19.9)
	if game.idle_camera_active:
		fail("Closing the map did not restart the idle timer")
		return
	game._update_camera(.2)
	if not game.idle_camera_active:
		fail("The camera did not resume orbit after being idle again")
		return
	game.paused = true
	game._update_camera(25.0)
	if game.idle_camera_active or game.idle_camera_seconds != 0.0:
		fail("Paused time counted as inactivity")
		return
	game.paused = false
	if not check_scooter_orbit(game):
		return
	game.walker.hide()
	game._select_gallery_activity(4)
	for police in [false, true]:
		game._select_police_boat(police)
		game.launch.position = Vector3(74, -.94, 25)
		game.launch_speed = 0.0
		game.camera_button.pressed.emit()
		if not game.boat_cab_view or game.skipper.visible:
			fail("The helm view must hide the skipper model")
			return
		game._update_camera(0.0, true)
		game._update_camera(0.0)
		var rest: Vector3 = game.launch.position
		game.boat_wakes.packets = PackedVector4Array([Vector4(rest.x - 6, rest.z, 1.9, .29)])
		game._update_moorings(0.0)
		game._update_camera(20.1)
		if absf(game.launch.position.y - rest.y) <= .01 or not game.idle_camera_active \
				or game.idle_camera_subject != game.launch or not game.skipper.visible:
			fail("A ferry wake prevented the moored boat from getting an orbit")
			return
		var moored: Vector3 = game.launch.position
		game.mouse_gas = true
		game._drive_launch(1.0 / 60.0)
		game._update_camera(1.0 / 60.0)
		game.mouse_gas = false
		var change: Vector3 = game.launch.position - moored
		if Vector2(change.x, change.z).length() <= .0002 or game.idle_camera_active \
				or not game.boat_cab_view or game.skipper.visible or game.camera.fov != 70.0:
			fail("The boat camera did not return on the first frame of sailing (police: %s)" % police)
			return
		game.camera_button.pressed.emit()

	game.boat_wakes.clear()
	if not check_ferry_orbit(game):
		return

	game._select_gallery_activity(3)
	game.weather.intensity = Vector2.RIGHT
	assert(game.tram_mode == 2 and not game.tram_cab_view)
	check_cab_sound(game, false)
	game._toggle_camera_view()
	check_stereo(game)
	check_cab_sound(game, true)
	game._update_camera(0.0, true)
	game._update_camera(0.0)
	game._update_camera(20.1)
	if not game.idle_camera_active or game.idle_camera_subject != game.tram.sections[1]:
		fail("The parked tram did not get its own orbit")
		return
	check_cab_sound(game, false)
	game.tram.distance += 1.0
	game.tram.place_sections()
	game._update_camera(1.0 / 60.0)
	if game.idle_camera_active:
		fail("The tram camera did not return when the train moved")
		return
	check_cab_sound(game, true)
	game._toggle_camera_view()
	check_cab_sound(game, false)
	game.weather.intensity = saved_weather
	game._select_gallery_activity(0)
	game.operating_excavator = true
	game._update_camera(0.0, true)
	game._update_camera(0.0)
	game._update_camera(20.1)
	if not game.idle_camera_active or game.idle_camera_subject != game.cab_turntable:
		fail("The stationary excavator did not get an orbit")
		return
	game.bucket_joint.rotate_x(.08)
	game._update_camera(1.0 / 60.0)
	if game.idle_camera_active:
		fail("Moving the bucket did not restore the excavator work camera")
		return
	game.operating_excavator = false
	game.mobile_crane.working = true
	if not check_tool_motion(game, game.mobile_crane, game.mobile_crane.hook):
		return
	game.mobile_crane.working = false
	game.warehouse.forklift_job = true
	if not check_tool_motion(game, game.warehouse.loader, game.warehouse.carriage):
		return
	game.warehouse.forklift_job = false
	if not check_combine_motion(game):
		return
	for index in [game.PETERBILD, game.AIRSTRIM]:
		if not check_trailer_orbit(game, index):
			return
	if not check_hooklift_orbit(game):
		return
	print("Idle orbit followed the car, boat, tram, Axel and Alma, and framed both coupled vehicles through a full turn after 20 seconds.")
	game._finish_quit(false)


func check_scooter_orbit(game: Node) -> bool:
	game.walker.position = Vector3(71, game._foot_height(71, 0), 0)
	game.walker.rotation.y = PI
	game._toggle_scooter()
	game._update_camera(0.0, true)
	game._update_camera(0.0)
	game._update_camera(20.1)
	if not game.scooter.visible or not game.idle_camera_active or game.idle_camera_subject != game.scooter:
		fail("The scooter was not the stationary camera subject")
		return false
	var parked: Vector3 = game.walker.position
	for tick in 10:
		game.scooter.ride(game, 1.0, 0.0, 1.0 / 60.0)
		if game.walker.position.distance_to(parked) > .0002:
			game._update_camera(1.0 / 60.0)
			break
	if game.walker.position.distance_to(parked) <= .0002 or game.idle_camera_active:
		fail("The first scooter movement did not restore its riding view")
		return false
	game._toggle_scooter()
	return true


func check_ferry_orbit(game: Node) -> bool:
	game._select_gallery_activity(0)
	game.walker.show()
	var z: float = game.FERRY_LANDINGS[0]
	game.walker.position = Vector3(64.9, game._foot_height(64.9, z), z)
	game.wave_time = 1.0
	game.ferry_delay = 0.0
	# Physical gate opening must finish before the boarding shortcut is enabled.
	game._update_moorings(.5)
	game._change_seat()
	assert(game.ferry_passenger and game.ferry_walk.active, "Gate-ready fixture did not board Lotten")
	game._update_moorings(0.0)
	game._update_camera(0.0, true)
	game._update_camera(0.0)
	game._update_camera(20.1)
	if not game.ferry_passenger or not game.idle_camera_active or game.idle_camera_subject != game.ferry:
		fail("The camera did not orbit the stationary ferry")
		return false
	game._update_moorings(5.0)
	game._update_camera(1.0 / 60.0)
	if game.idle_camera_active:
		fail("Departing from the ferry landing did not restore the passenger camera")
		return false
	game.ferry_passenger = false
	return true


func check_hooklift_orbit(game: Node) -> bool:
	game.mode = "menu"
	game._on_vehicle_selected(game.HOOKLIFT_TRUCK)
	game._start_game()
	var job = game.hooklift_jobs
	game.ambulance.position = job.destination()
	game.speed = 0.0
	game._update_camera(0.0, true)
	game._update_camera(0.0)
	game._update_camera(20.1)
	if not game.idle_camera_active:
		fail("The parked container truck did not get an orbit")
		return false
	game._help_at_target()
	game._update_camera(1.0 / 60.0)
	if not job.working or game.idle_camera_active:
		fail("Starting the hooklift must immediately restore the work view")
		return false
	job.advance(2.5)
	game._update_camera(1.0 / 60.0)
	var camera: Camera3D = game.camera
	var frame := root.get_visible_rect()
	for point: Vector3 in [game.ambulance.global_position + Vector3.UP * 2.5, job.rig.hook.global_position,
			job.container.global_position]:
		if camera.is_position_behind(point) or not frame.has_point(camera.unproject_position(point)):
			fail("The loading view lost the truck, hook or container")
			return false
	game._update_camera(25.0)
	if game.idle_camera_active or game.idle_camera_seconds != 0.0:
		fail("Waiting for the hooklift must not count toward the idle orbit")
		return false
	job.advance(job.DURATION + .1)
	game._update_camera(0.0)
	game._update_camera(20.0)
	if game.idle_camera_active:
		fail("After loading, the idle camera must start a new 20-second timer")
		return false
	game._update_camera(.1)
	if not game.idle_camera_active or job.stage != 1:
		fail("The loaded container truck did not return to the idle orbit")
		return false
	return true


func check_combine_motion(game: Node) -> bool:
	var farm = game.harvest_landmark
	if not game.walker.visible:
		game._change_seat()
	game.walker.global_position = farm.combine.to_global(farm.CAB_LADDER_FOOT)
	game._change_seat()
	if not farm.driving:
		fail("The player could not board the combine for the camera check")
		return false
	game._update_camera(0.0, true)
	game._update_camera(0.0)
	game._update_camera(20.1)
	if not game.idle_camera_active or game.idle_camera_subject != farm.combine:
		fail("The stationary combine did not get its own orbit")
		return false
	var position: Vector3 = farm.combine.global_position
	farm.advance(Vector2.UP, 1.0 / 60.0)
	game._update_camera(1.0 / 60.0)
	if farm.combine.global_position.distance_to(position) <= .0002 or game.idle_camera_active \
			or not game.camera.global_position.is_equal_approx(farm.combine.to_global(Vector3(0, 5.4, 8.7))):
		fail("The first combine movement must restore its work camera")
		return false
	game._change_seat()
	return true


func check_tool_motion(game: Node, subject: Node3D, tool: Node3D) -> bool:
	game._update_camera(0.0, true)
	game._update_camera(0.0)
	game._update_camera(20.1)
	if not game.idle_camera_active or game.idle_camera_subject != subject:
		fail("The stationary machine did not get an orbit: " + String(subject.name))
		return false
	var original := tool.position
	tool.position.y += .10
	game._update_camera(1.0 / 60.0)
	tool.position = original
	if game.idle_camera_active:
		fail("Moving the tool did not restore the work camera: " + String(tool.name))
		return false
	return true


func check_trailer_orbit(game: Node, index: int) -> bool:
	game.mode = "menu"
	game._on_vehicle_selected(index)
	game._start_game()
	# Keep fixed scenery outside the view when measuring the complete orbit.
	game.ambulance.position = Vector3(12, 35, 2.35)
	var trailer: Node3D = game.semitrailer.hitch
	trailer.rotation.y = .3
	game._update_camera(0.0, true)
	game._update_camera(0.0)
	game._update_camera(20.1)
	if not game.idle_camera_active:
		fail("The coupled vehicle did not enter the orbit")
		return false
	var frame := root.get_visible_rect().grow(-8.0)
	var convoy: AABB = game._model_bounds(game.ambulance, game.vehicle_model)
	for sample in 144:
		game._update_camera(.2)
		if sample < 16:
			continue
		for x in [convoy.position.x, convoy.end.x]:
			for y in [convoy.position.y, convoy.end.y]:
				for z in [convoy.position.z, convoy.end.z]:
					var corner: Vector3 = game.ambulance.to_global(Vector3(x, y, z))
					if game.camera.is_position_behind(corner) or not frame.has_point(game.camera.unproject_position(corner)):
						fail("The idle orbit cropped the coupled vehicle")
						return false
	trailer.rotation.y += .05
	game._update_camera(1.0 / 60.0)
	if game.idle_camera_active:
		fail("Changing the hitch angle did not stop the orbit")
		return false
	game._update_camera(20.1)
	if not game.idle_camera_active:
		fail("The camera did not resume orbit after the trailer stopped")
		return false
	game.ambulance.position += Vector3(.1, 0, 0)
	game._update_camera(1.0 / 60.0)
	if game.idle_camera_active:
		fail("Moving the coupled vehicle did not stop the orbit")
		return false
	return true
