extends SceneTree

func _initialize() -> void:
	var deadline := Timer.new()
	deadline.one_shot = true
	deadline.autostart = true
	deadline.wait_time = 50.0
	deadline.timeout.connect(func(): quit(1))
	root.add_child(deadline)
	verify.call_deferred()

func verify() -> void:
	var game = preload("res://main.tscn").instantiate()
	root.add_child(game)
	while not is_instance_valid(game.start_button):
		await process_frame
	game._on_vehicle_selected(game.VACUUM_TRUCK)
	game.start_button.pressed.emit()
	game.set_process(false)
	var car: Node3D = game.ambulance
	var yard = game.work_vehicle_yard
	if game.local_bodies.shell:
		check_bridge_contact(game)
	for drain: Vector3 in [yard.to_global(yard.VACUUM_DRAIN),yard.CITY_VACUUM_DRAIN]:
		var over_grate: float = game._surface_height(drain.x,drain.z)
		var adjacent: float = game._surface_height(drain.x+.45,drain.z)
		assert(is_equal_approx(over_grate, adjacent) and over_grate > -.03)
	var coins: int = game.wallet
	assert(game.phone.current_job == game.VACUUM_JOB)
	var extension := .85 if game.local_bodies.shell else 0.0
	var city_stop: Vector3 = yard.CITY_VACUUM_STOP + Vector3.RIGHT * extension
	var yard_stop: Vector3 = yard.SITE + Vector3(15, .02, -5 - extension)
	# Check the actual paint against each expected stop in world coordinates.
	var north: Vector3 = yard.vacuum_line.global_position - yard_stop
	var east: Vector3 = yard.junction_line.global_position - city_stop
	assert(absf(north.x) < .001 and absf(east.z) < .001)
	assert(absf(-north.z - game.front_reach - .15) < .001)
	assert(absf(east.x - game.front_reach - .15) < .001)
	for pair in [[yard.vacuum_line, "Service yard"], [yard.junction_line, "Junction service lay-by"]]:
		var stripe: MeshInstance3D = pair[0]
		var pavement: MeshInstance3D = yard.get_node(pair[1])
		var slab := pavement.global_transform * pavement.get_aabb()
		var paint := stripe.global_transform * stripe.get_aabb()
		assert(slab.grow(.01).encloses(paint) and paint.position.y > slab.end.y)
	print("Bumper to stop line centres in metres ", -north.z - game.front_reach, " ", east.x - game.front_reach)
	assert(game.mission_marker.visible and game.mission_marker.global_position.is_equal_approx(yard_stop))
	# A longer boom must move the stopping point along each bay, even
	# while the truck itself is still facing a different direction.
	var mount: Vector3 = game.vacuum_hose.position
	game.vacuum_hose.position = mount + Vector3.BACK * .85
	game._update_mission_marker()
	assert(game.mission_marker.global_position.is_equal_approx(yard_stop + Vector3.FORWARD * .85))
	yard.set_vacuum_water(1.0, true)
	game._update_mission_marker()
	assert(game.mission_marker.global_position.is_equal_approx(city_stop + Vector3.RIGHT * .85))
	yard.set_vacuum_water(0.0, true)
	game.vacuum_hose.position = mount
	game._update_mission_marker()
	assert(not game.phone.take_job.visible)
	game._help_at_target()
	assert(is_zero_approx(game.vacuum_elapsed))
	assert(is_equal_approx(yard.vacuum_water,1.0))
	Input.action_press("ui_up", .20)
	for frame in range(720):
		game._drive(1.0/60)
		if car.position.z <= yard_stop.z + .25:
			break
	Input.action_release("ui_up")
	for frame in range(120):
		game._drive(1.0/60)
	assert(absf(car.position.z - yard_stop.z) < .44, str(car.position))
	game._refresh_status()
	assert(game.status_label.text.begins_with(tr("Empty the drain")))
	game.phone.open_button.pressed.emit()
	assert(game.phone.handset.is_visible_in_tree() and game.phone.take_job.is_visible_in_tree())
	game.phone.take_job.pressed.emit()
	assert(not game.phone.handset.visible)
	assert(game.vacuum_elapsed > 0.0)
	game.sound_on = true
	var pos := car.position
	Input.action_press("ui_up")
	for frame in range(145):
		game._process(1.0/60)
	Input.action_release("ui_up")
	assert(car.position.distance_to(pos) < .001)
	var pump: AudioStreamPlayer3D = game.vehicle_audio.vacuum_cycle
	assert(pump.playing and pump.bus == &"Engines")
	assert(pump.global_position.is_equal_approx(game.vacuum_hose.global_position))
	assert(is_equal_approx(pump.stream.get_length(), game.VACUUM_CYCLE_SECONDS))
	assert(game.vacuum_hose.scale.y > 2.2)
	assert(game.arrival_progress.visible and game.arrival_progress.max_value == game.VACUUM_CYCLE_SECONDS)
	assert(is_equal_approx(game.arrival_progress.value, game.vacuum_elapsed))
	assert(game.status_label.text == tr("Emptying the drain. Please wait."))
	game.paused = true
	var elapsed: float = game.vacuum_elapsed
	game._process(.5)
	assert(not game.arrival_progress.visible and game.vacuum_elapsed == elapsed)
	assert(not pump.playing)
	game.paused = false
	game._process(.016)
	assert(pump.playing)
	game.sound_on = false
	game._process(.016)
	assert(not pump.playing)
	game.sound_on = true
	game._process(.016)
	assert(pump.playing)
	assert(yard.vacuum_water > 0.0 and yard.vacuum_water < .95)
	assert(game.wallet == coins)
	game._save_checkpoint()
	assert(is_equal_approx(game.road_checkpoint.vacuum_water, 1.0))
	for frame in range(225):
		game._process(1.0/60)
	assert(is_zero_approx(game.vacuum_elapsed))
	assert(not pump.playing)
	assert(is_equal_approx(game.vacuum_hose.scale.y,1.0))
	assert(not yard.vacuum_puddle.visible and is_zero_approx(yard.vacuum_water))
	assert(is_zero_approx(game.road_checkpoint.vacuum_water))
	assert(game.wallet == coins+15)
	assert(not game.arrival_progress.visible)
	game._help_at_target()
	assert(game.wallet == coins+15 and is_zero_approx(game.vacuum_elapsed))
	assert(game.phone.current_job.is_empty() and not game.mission_marker.visible)
	game.weather.weather_setting = 1
	game.weather.intensity = Vector2.ZERO
	for frame in range(10):
		game._process(.5)
	assert(is_zero_approx(yard.vacuum_water))
	assert(not game.mission_marker.visible)
	game.weather.weather_setting = 2
	game.weather.intensity = Vector2.RIGHT
	game.weather.cloud_cover = 1.0
	for frame in range(6):
		game._process(.5)
	assert(yard.vacuum_puddle.visible and not yard.vacuum_drain_flooded())
	assert(game.phone.current_job.is_empty())
	for frame in range(14):
		game._process(.5)
	assert(yard.vacuum_drain_flooded())
	assert(game.phone.current_job == game.VACUUM_JOB and game.mission_marker.visible)
	game.phone.open_button.pressed.emit()
	game.phone.take_job.pressed.emit()
	assert(game.vacuum_elapsed > 0.0)
	var level: float = yard.vacuum_water
	for frame in range(36):
		game._process(1.0/60)
	assert(is_equal_approx(yard.vacuum_water,level))
	for frame in range(305):
		game._process(1.0/60)
	assert(yard.vacuum_water < .01 and game.phone.current_job.is_empty())
	assert(game.wallet == coins+30)
	assert(game.phone.delivery_receipts.count("The drain is clear.") == 2)
	game.weather.weather_setting = 1
	game.weather.intensity = Vector2.ZERO
	yard.set_vacuum_water(1.0)
	yard.set_vacuum_water(1.0, true)
	game._update_mission_marker()
	game._refresh_dispatch()
	assert(game.phone.current_job == game.CITY_VACUUM_JOB)
	assert(game.mission_marker.global_position.is_equal_approx(city_stop))
	car.position = city_stop + Vector3.RIGHT * 3.2
	car.rotation.y = -PI * .5
	game.speed = 0.0
	Input.action_press("ui_down", .35)
	for frame in 340:
		game._drive(1.0 / 60.0)
		if car.position.x <= city_stop.x + .26:
			break
	Input.action_release("ui_down")
	for frame in 120:
		game._drive(1.0 / 60.0)
		if absf(game.speed) < .12:
			break
	game._refresh_status()
	assert(game._can_start_vacuum(), "City drain alignment: %s, speed %s" % [car.position, game.speed])
	game._help_at_target()
	assert(game.vacuum_at_junction and game.vacuum_elapsed > 0.0)
	for frame in 350:
		game._process(1.0/60)
	assert(yard.city_vacuum_water < .01 and is_equal_approx(yard.vacuum_water, 1.0), "City water: %f; yard water: %f" % [yard.city_vacuum_water, yard.vacuum_water])
	assert(game.wallet == coins+45 and game.phone.delivery_receipts.count("The drain is clear.") == 3)
	assert(not game.arrival_progress.visible and game.mission_marker.visible)
	assert(game.mission_marker.global_position.is_equal_approx(yard_stop) and game.phone.current_job == game.VACUUM_JOB)
	print("Vacuum truck cleared the junction drain, then the marker and phone directed it to the remaining flooded drain.")

	print("Sun did not refill the drain. Heavy rain returned the job and the partial pond drained a second time.")
	print("Vacuum truck reached the drain, lowered and retracted its hose, emptied the water and saved its work.")
	game._finish_quit(false)


func check_bridge_contact(game) -> void:
	var actor: Node3D = game.ambulance
	var start := actor.transform
	assert(game.player_wheels.size() == 8)
	assert(absf(game.wash_hall.vehicle_height - 4.2653) < .002 and not game.wash_hall.too_large)
	var rest: Array[Vector3] = []
	for wheel: Node3D in game.player_wheels:
		rest.append(wheel.position)
	var worst := 0.0
	for z in [-48.0, 0.0]:
		for direction in [-1, 1]:
			actor.rotation.y = direction * PI * .5
			for i in range(184, 417):
				var x := i * .25
				actor.position = Vector3(x, game._surface_height(x, z), z)
				game._align_model_to_bridge(actor, game.vehicle_model,
						game.VEHICLE_WHEELBASES[game.vehicle_index], game.player_wheels)
				for wheel: Node3D in game.player_wheels:
					var hub := wheel.global_position
					var slope: float = (game._bridge_rise(hub.x + .01, z) - game._bridge_rise(hub.x - .01, z)) / .02
					var tip := hub - Vector3(-slope, 1, 0).normalized() * .536
					worst = maxf(worst, absf(tip.y - game._surface_height(tip.x, z)))
			assert(not game.vehicle_model.has_meta("bridge_wheel_contact"))
			for j in game.player_wheels.size():
				var wheel: Node3D = game.player_wheels[j]
				assert(not wheel.has_meta("bridge_rest_position"))
				assert(wheel.position == rest[j])
	actor.transform = start
	print("Maximum bridge tyre contact error in metres ", worst)
	assert(worst < .001)
