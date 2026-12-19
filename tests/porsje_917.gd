extends SceneTree

# Use the normal driving code on a flat, unobstructed test straight.
class TestTrack extends "res://scripts/main.gd":
	func _play_bounds() -> Rect2:
		return Rect2(900, 900, 400, 2000)

	func _surface_height(x: float, z: float) -> float:
		if x > 900 and z > 900:
			return 0.0
		return super._surface_height(x, z)

func _initialize() -> void:
	create_timer(90).timeout.connect(func(): quit(1))
	check.call_deferred()

func check() -> void:
	var game = TestTrack.new()
	game.name = "AxelsUtryckning"
	root.add_child(game)
	game.set_process(false)
	game._on_vehicle_selected(game.PORSJE_917)
	game.start_button.pressed.emit()
	game.free_drive = true
	assert(game.vehicle_index==56)
	assert(game.VEHICLE_NAMES_ALL.size()==game.VEHICLE_SCENES_ALL.size())
	assert(game.VEHICLE_WHEELBASES.size()==game.VEHICLE_SCENES_ALL.size())
	assert(game.player_wheels.size()==4,"Four separately rolling road wheels")
	assert(game.front_knuckles.size()==2,"Only front wheels steer")
	assert(game.cabin_wheel!=null,"Authored steering wheel must move")
	assert(game.cabin_wheel.find_children("Steering wheel perforated spoke*", "MeshInstance3D", true, false).size() == 3)
	assert(game.cabin_wheel.find_children("Steering wheel hub fastener*", "MeshInstance3D", true, false).size() == 6)
	assert(game.cabin_wheel.find_child("Steering wheel central hub", true, false) != null)
	assert(game.cabin_wheel.find_child("Steering column", true, false) == null)
	var driver: Node3D = game.road_driver
	var pelvis: Vector3 = game.ambulance.to_local(driver.to_global(Vector3.UP * .66))
	var squab := game.vehicle_model.find_child("Racing seat rounded squab", true, false) as MeshInstance3D
	assert(squab != null)
	var cushion: AABB = (game.ambulance.global_transform.affine_inverse() * squab.global_transform) * squab.get_aabb()
	assert(cushion.grow(.015).has_point(pelvis) and absf(pelvis.y - cushion.end.y) < .02,
		"The reclined driver's pelvis must meet the seat cushion")
	assert((driver.global_basis.y.normalized()).dot(game.ambulance.global_basis.z.normalized()) > .15,
		"The driver's torso must recline toward the seatback")
	var parked: Node3D = game.parked_cars[56]
	for car: Node3D in [parked, game.vehicle_model]:
		var canopy := car.find_child("Low 1969 canopy glazing", true, false) as MeshInstance3D
		assert(canopy != null)
		var reflected_surfaces := 0
		for surface in canopy.mesh.get_surface_count():
			var source_name := canopy.mesh.surface_get_material(surface).resource_name
			if source_name == "917 clear canopy glass":
				assert(canopy.get_surface_override_material(surface) == game.porsje_glazing)
				reflected_surfaces += 1
			else:
				assert(canopy.get_surface_override_material(surface) == null)
		assert(reflected_surfaces == 1, "Only the canopy glass should use the reflection shader")
	var home: AABB = parked.global_transform*game._model_bounds(parked,parked)
	for obstacle in game.building_bounds:
		assert(not home.intersects(obstacle),"Parking overlaps a building")
	for i in game.parked_cars.size():
		if i!=56 and game.parked_cars[i].visible:
			assert(not home.intersects(game._parked_bounds(i)),"Parking covers another vehicle")
	game.gentle_driving=false
	assert(is_equal_approx(game._road_top_speed()*3.6,320.0))
	game.gentle_driving=true
	assert(is_equal_approx(game._road_top_speed()*3.6,30.0))
	var audio = game.vehicle_audio
	var data = audio.profile(game.VEHICLE_SCENES_ALL[56],56)
	assert(data.mass==850.0 and data.power_kw==433.0)
	assert(data.engine=="res://audio/porsje_917_recorded_engine.wav")
	assert(audio.pitch(data, 79.0 / 3.6) > audio.pitch(data, 5.0 / 3.6) * 2)
	for shift_kmh in [80.0, 135.0, 190.0, 250.0]:
		var before_shift := float(audio.pitch(data, (shift_kmh - 1.0) / 3.6))
		var after_shift := float(audio.pitch(data, (shift_kmh + 1.0) / 3.6))
		assert(after_shift < before_shift, "Engine pitch must fall after each upshift")
		game._update_road_speed_needles((shift_kmh - 1.0) / 3.6)
		var before_angle: float = game.porsje_tachometer.rotation_degrees.z
		game._update_road_speed_needles((shift_kmh + 1.0) / 3.6)
		assert(game.porsje_tachometer.rotation_degrees.z < before_angle)
	assert(is_instance_valid(game.porsje_tachometer), "The imported needle needs an axle")
	assert(game.porsje_dial_labels.size() == 21)
	var tachometer_face := game.porsje_tachometer.get_parent_node_3d() as Node3D
	assert(tachometer_face.get_node("Tachometer unit").text == "×1000 r/min")
	assert(tachometer_face.has_node("Tachometer high rev band"))
	game._update_porsje_gauge_light(1.0)
	assert(game.porsje_gauge_marks.emission_energy_multiplier > .4)
	assert(game.porsje_dial_labels[0].modulate.is_equal_approx(Color("#ddc9a7")))
	game._update_porsje_gauge_light(0.0)
	assert(is_zero_approx(game.porsje_gauge_marks.emission_energy_multiplier))
	assert(game.porsje_dial_labels[0].modulate.is_equal_approx(Color.WHITE))
	game._update_road_speed_needles(0.0)
	assert(is_zero_approx(game.porsje_tachometer.rotation_degrees.z))
	assert(is_equal_approx(game.porsje_oil_pressure.rotation_degrees.z, 54.0))
	game._update_road_speed_needles(320.0 / 3.6)
	assert(is_equal_approx(game.porsje_tachometer.rotation_degrees.z, 270.0))
	assert(is_equal_approx(game.porsje_oil_pressure.rotation_degrees.z, 216.0))
	var cold_angle: float = game.porsje_oil_temperature.rotation_degrees.z
	game.speed = 320.0 / 3.6
	game._update_porsje_engine_animation(1.0)
	var warm_angle: float = game.porsje_oil_temperature.rotation_degrees.z
	assert(warm_angle > cold_angle and warm_angle < cold_angle + 5.0)
	assert(is_instance_valid(game.porsje_cooling_fan), "The cooling impeller needs a separate pivot")
	game.speed = 0.0
	game.porsje_cooling_fan.rotation.y = 0.0
	game._update_porsje_engine_animation(0.01)
	var fan_idle: float = game.porsje_cooling_fan.rotation.y
	assert(fan_idle > 0.0)
	game.speed = 75.0 / 3.6
	game._update_porsje_engine_animation(0.01)
	var fan_running: float = game.porsje_cooling_fan.rotation.y
	assert(fan_running - fan_idle > fan_idle)
	game.walker.show()
	game._update_porsje_engine_animation(0.01)
	assert(is_equal_approx(game.porsje_cooling_fan.rotation.y, fan_running))
	game.walker.hide()
	game.speed = 0.0
	var tire_widths: Array[String] = []
	for wheel in game.player_wheels:
		var marking := wheel.get_node("917 tire width") as Label3D
		tire_widths.append(marking.text)
	assert(tire_widths.count("225") == 2 and tire_widths.count("400") == 2)
	var before: Array[Transform3D] = []
	for wheel in game.player_wheels: before.append(wheel.transform)
	var calipers: Array[Node3D] = []
	var caliper_poses: Array[Transform3D] = []
	for wheel in game.player_wheels:
		var caliper := wheel.get_parent().find_child("917 fixed caliper carrier*", false, false) as Node3D
		assert(caliper != null, "The caliper must be on the steering knuckle")
		calipers.append(caliper)
		caliper_poses.append(caliper.global_transform)
	game._roll_wheels(game.player_wheels,1.0, -game.ambulance.global_basis.z)
	for i in 4:
		assert(not game.player_wheels[i].transform.is_equal_approx(before[i]))
		assert(calipers[i].global_transform.is_equal_approx(caliper_poses[i]))
	game._roll_wheels(game.player_wheels,-1.0, -game.ambulance.global_basis.z)
	for i in 4: assert(game.player_wheels[i].transform.is_equal_approx(before[i]))
	game.gentle_driving=false
	game.speed=0
	game.mouse_gas=true
	var start: Vector3 = game.ambulance.position
	for frame in 60: game._drive(1.0/60)
	game.mouse_gas=false
	assert(game.ambulance.position.distance_to(start)>2.0,"Accelerator must actually move the selected racing car")
	var delta := 1.0 / 60.0
	game.ambulance.position = Vector3(1100, 0, 2700)
	game.ambulance.rotation.y = 0.0
	game.speed = 0.0
	game.mouse_gas = true
	var frames := 0
	while frames < 1800 and game.speed < 319.9 / 3.6:
		game._drive(delta)
		frames += 1
	game.mouse_gas = false
	assert(game.speed >= 319.9 / 3.6, "The car must reach its configured top speed on asphalt")
	var brake_start: Vector3 = game.ambulance.position
	var brake_lens: StandardMaterial3D = game.player_brake_lens
	assert(brake_lens != null, "Rear optical lamps must bind to the brake control")
	var running_energy := brake_lens.emission_energy_multiplier
	var signals = game.driven_turn_signals
	assert(signals.left.size() == 2 and signals.right.size() == 2)
	for flash: MeshInstance3D in signals.left + signals.right:
		var lens := flash.get_parent() as MeshInstance3D
		assert(lens.material_override == null, "The lenses keep their authored colour between flashes")
		var center := lens.get_aabb().get_center()
		assert((flash.transform * center).is_equal_approx(center))
	signals.advance(-1.0, .1, false)
	for flash: MeshInstance3D in signals.left:
		assert(flash.visible)
	for flash: MeshInstance3D in signals.right:
		assert(not flash.visible)
	signals.advance(0.0, .1, false)
	game.mouse_brake = true
	for frame in 360:
		game._drive(delta)
		if is_zero_approx(game.speed): break
	assert(brake_lens.emission_energy_multiplier > running_energy)
	game.mouse_brake = false
	var stopping_distance: float = brake_start.distance_to(game.ambulance.position)
	assert(is_zero_approx(game.speed) and stopping_distance > 100.0 and stopping_distance < 250.0)
	print("Track: 320 km/h after %.2f s, stopped in %.1f m" % [frames * delta, stopping_distance])
	for direction in [-1.0, 1.0]:
		game.ambulance.position = Vector3(1100, 0, 2700)
		game.ambulance.rotation.y = 0.0
		game.speed = 0.0
		game.steering = 0.0
		game.mouse_steering = direction
		game.mouse_gas = true
		for frame in 60:
			game._drive(delta)
		assert(is_equal_approx(game.steering, direction), "Full steering input must reach both locks")
		assert(game.road_driver.visible)
		for shoulder: Node3D in game.road_driver.get_meta("arms"):
			var hand := shoulder.get_node("Hand") as Node3D
			var palm: Vector3 = game.cabin_wheel.to_local(hand.to_global(game.PALM_GRIP))
			var cuff: Vector3 = game.cabin_wheel.to_local(hand.to_global(Vector3.UP * .060))
			var axis: Vector3 = game.cabin_wheel_axis
			assert(absf(palm.dot(axis)) < .001 and absf(palm.length() - game.grip_radius) < .001)
			assert((cuff - palm).dot(axis) > .065 * game.road_driver.scale.x, "The cuff must sit behind the steering rim")
		for knuckle in game.front_knuckles:
			assert(is_equal_approx(knuckle.rotation.y, -direction * deg_to_rad(33.0)))
		assert(game.porsje_steering_links.size() == 2, "Both steering links must be bound")
		for link: Dictionary in game.porsje_steering_links:
			var rod: MeshInstance3D = link.rod
			var half_length := Vector3.UP * float(link.length) * .5
			assert(rod.to_global(-half_length).distance_to(link.inner.global_position) < .001)
			assert(rod.to_global(half_length).distance_to(link.outer.global_position) < .001)
		assert((game.ambulance.position.x - 1100.0) * direction > 0.5,
			"The car must turn toward the requested side")
	game.mouse_steering = 0.0
	game.steering = 0.0
	game.mouse_gas = false
	game.speed = 0.0
	game.ambulance.rotation.y = 0.0
	var reverse_start: Vector3 = game.ambulance.position
	game.mouse_brake = true
	for frame in 60:
		game._drive(delta)
	game.mouse_brake = false
	assert(game.speed < 0.0 and game.ambulance.position.z > reverse_start.z + 1.0,
		"The reverse control must move the stationary car backward")
	game.sound_on=true
	game.speed=30
	audio.update(game,.1)
	var motor: AudioStreamPlayer3D = game.ambulance.get_meta("motor_player")
	assert(motor.playing)
	game.road_engine_load = 1.0
	audio.update(game, 1.0)
	var loaded_gain := motor.volume_db
	game.road_engine_load = 0.0
	audio.update(game, 1.0)
	assert(loaded_gain - motor.volume_db > 6.8, "At the same speed, lifting must reduce exhaust gain")
	assert(game._high_beam_lenses(game.vehicle_model,56).size()==4)
	game._toggle_camera_view()
	assert(game.cockpit_view, "The racing prototype must support its real driver camera")
	assert(game.ambulance.to_local(game.camera.global_position).distance_to(Vector3(.22, .727, -.133)) < .001)
	assert(not game.road_driver.visible, "The driver model must not obstruct the player camera")
	game._toggle_camera_view()
	assert(not game.cockpit_view)
	var acrylic_covers: Array[Node] = game.ambulance.find_children(
		"Clear formed acrylic headlamp cover*", "MeshInstance3D", true, false)
	assert(acrylic_covers.size() == 2, "Both headlamp assemblies need their acrylic covers")
	for cover: MeshInstance3D in acrylic_covers:
		var finish := cover.get_active_material(0) as StandardMaterial3D
		assert(finish != null and finish.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED)
		assert(finish.cull_mode == BaseMaterial3D.CULL_BACK, "Only outside faces of the closed clear shell should blend")
	print("PASS: Porsje 917 selection, parking, four wheels/reverse, steering, 320/30 km/h limits, dedicated racing sound and four optical emitters")
	game._start_porsje_trial()
	game.ambulance.position = game.PORSJE_TRIAL_GATE
	game.speed = game.PORSJE_TRIAL_MIN_SPEED - .01
	game._update_arrival(.01)
	assert(game.mission_index == 0 and not audio.trial_signal)
	game.speed = game.PORSJE_TRIAL_MIN_SPEED
	game.ambulance.rotation.y = PI * .5
	game._update_arrival(.01)
	assert(game.mission_index == 0 and not audio.trial_signal)
	game.ambulance.rotation.y = -PI * .5
	game._update_arrival(.01)
	assert(game.mission_index == 1 and audio.trial_signal.playing)
	game.paused = true
	audio.update(game, .01)
	assert(not audio.trial_signal.playing)
	game.paused = false
	game._update_arrival(.01)
	assert(not audio.trial_signal.playing)
	game._start_porsje_trial()
	game.ambulance.position = game.PORSJE_TRIAL_GATE
	game.speed = game.PORSJE_TRIAL_MIN_SPEED + 1
	game._update_arrival(.01)
	assert(audio.trial_signal.playing)
	game._start_porsje_trial()
	assert(not audio.trial_signal.playing)
	print("PASS: braking cue speed threshold, direction, pause, single trigger and restart")
	game._finish_quit(false)
