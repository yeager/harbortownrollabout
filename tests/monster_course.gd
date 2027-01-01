extends SceneTree

func _initialize() -> void:
	verify.call_deferred()

func fail(reason: String) -> void:
	printerr(reason)
	quit(1)

func verify() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	game.set_physics_process(false)
	var fitted := "--local-pickup" in OS.get_cmdline_user_args()
	if fitted:
		game.local_bodies.selected[game.MONSTER_TRUCK] = "monsterst"
	game._on_vehicle_selected(game.MONSTER_TRUCK)
	game._start_game()
	if fitted:
		if not game.local_bodies.shell or game.player_wheels.size() != 4:
			fail("Expected the local blue pickup and four wheels")
			return
		# Check the finished frame in mesh space before the separate body scale.
		# This catches both an untrimmed undercarriage and a second taper on load.
		var shell: MeshInstance3D = game.local_bodies.shell.find_children("*", "MeshInstance3D", true, false)[0]
		var lower_extent := 0.0
		var shoulder_extent := 0.0
		for point: Vector3 in shell.mesh.get_faces():
			if point.y < 1.87:
				lower_extent = maxf(lower_extent, absf(point.x))
			elif point.y > 1.93 and point.y < 2.0:
				shoulder_extent = maxf(shoulder_extent, absf(point.x))
		if absf(lower_extent - .4271) > .001 or absf(shoulder_extent - .5956) > .001:
			fail("Expected one chassis taper below the monster truck body")
			return
		for cockpit in [false, true, false]:
			game.cockpit_view = cockpit
			game.local_bodies.update(game)
			for axle: Dictionary in game.vehicle_model.get_meta("monster_axles"):
				for group: Dictionary in axle.groups:
					if group.joint.x != 0:
						var expected := .87 if cockpit else (.26 if is_equal_approx(group.fixed.y, 1.75) else .34)
						assert(is_equal_approx(absf(group.joint.x), expected))
					for link: Dictionary in group.parts:
						assert(link.part.layers != 0 and link.part.is_visible_in_tree())
			assert(suspension_aligned(game.vehicle_model, game.player_wheels))
			var radius := 1.04995 if cockpit else .8382
			for pivot: Node3D in game.player_wheels:
				var hub: Vector3 = game.ambulance.to_local(pivot.global_position)
				if absf(float(pivot.get_meta("radius")) - radius) > .001 or absf(hub.y-radius) > .011 \
						or absf(absf(hub.x) - (1.48 if cockpit else 1.2446)) > .001 \
						or absf(pivot.scale.x*.96 - (.96 if cockpit else 1.0922)) > .001 \
						or absf(pivot.scale.y*1.04995 - radius) > .001:
					fail("Incorrect tyre fit after changing camera")
					return
			for wheel in game.local_bodies.monster_wheels:
				var face: MeshInstance3D = wheel.face
				var tyre: MeshInstance3D = wheel.tyre
				assert(face.visible != cockpit and face.get_parent() == wheel.pivot)
				assert(tyre.mesh == (wheel.closed if cockpit else wheel.open))
				assert(wheel.closed.get_surface_count() == wheel.open.get_surface_count())
				assert(wheel.closed.get_faces().size() - wheel.open.get_faces().size() == 46 * 3)
				for surface in wheel.closed.get_surface_count():
					assert(wheel.open.surface_get_material(surface) == wheel.closed.surface_get_material(surface))
				for part in wheel.pivot.find_children("Wheel *", "MeshInstance3D", true, false):
					assert((part.layers != 0) == cockpit)
				if not cockpit:
					assert(face.mesh == game.local_bodies.monster_wheels[0].face.mesh)
					var bounds: AABB = game.ambulance.global_transform.affine_inverse() * face.global_transform * face.get_aabb()
					assert(maxf(absf(bounds.position.x), absf(bounds.end.x)) < 1.791)
					assert(absf(bounds.size.y - .782) < .001)
		check_pickup_clearance(game)
		var prior_night: float = game.last_night
		var prior_flash: bool = game.player_high_beams.visible
		for state: Vector3 in [Vector3.ZERO, Vector3(.5,0,1.5), Vector3(1,0,3), Vector3(0,1,5), Vector3.ZERO]:
			game.last_night = state.x
			game.player_high_beams.visible = state.y > 0
			game.local_bodies.update(game)
			if game.local_bodies.finish.get_shader_parameter("front_beam") != state.z:
				fail("Pickup lenses did not follow dusk, night or high beams")
				return
		game.last_night = prior_night
		game.player_high_beams.visible = prior_flash
		game.local_bodies.update(game)
	var starting_pose: Transform3D = game.ambulance.global_transform
	game.sound_on = true
	game.vehicle_audio.update(game, 0.0)
	var engine: AudioStreamPlayer3D = game.ambulance.get_meta("motor_player")
	var idle_pitch := engine.pitch_scale
	var idle_volume := engine.volume_db
	if not engine.playing or engine.stream != game.vehicle_audio.loop("res://audio/monster_recorded_engine.wav") \
			or engine.stream.loop_mode != AudioStreamWAV.LOOP_FORWARD or game.siren_player.playing:
		fail("The monster truck must play its own looped V8 exhaust")
		return
	game.mouse_gas = true
	for frame in 15:
		game._drive(1.0/60)
		game.vehicle_audio.update(game, 1.0/60)
	game.mouse_gas = false
	if engine.pitch_scale <= idle_pitch + .2 or engine.volume_db <= idle_volume + 2.0:
		fail("The monster truck exhaust did not react to the throttle")
		return
	game.sound_on = false
	game.vehicle_audio.update(game, 0.0)
	if engine.playing:
		fail("The monster truck exhaust ignored the sound toggle")
		return
	game.ambulance.global_transform = starting_pose
	game.speed = 0.0
	var course = game.monster_course
	var bay: Node3D = course.get_node("Race service bay")
	var lights := bay.find_children("Service downlight*", "SpotLight3D", false, false)
	if lights.size() != 3:
		fail("The race service bay needs three working downlights")
		return
	var original_time: int = game.time_mode
	for time_mode: int in [0, 1, 0]:
		game.time_mode = time_mode
		game._update_daylight(0)
		for lamp: SpotLight3D in lights:
			var toward_floor := Vector3(lamp.position.x,.005,lamp.position.z) - lamp.position
			if toward_floor.length() >= lamp.spot_range or rad_to_deg(toward_floor.angle_to(-lamp.basis.z)) > lamp.spot_angle:
				fail("A service downlight misses the concrete slab")
				return
			var should_light := time_mode == 1
			if lamp.visible != should_light or (lamp.light_energy > .001) != should_light:
				fail("A service downlight did not follow the day cycle")
				return
	game.time_mode = original_time
	game._update_daylight(0)
	if not course.can_start():
		fail("The monster truck did not start in its race bay")
		return
	var staging_pose: Transform3D = game.ambulance.global_transform
	game.ambulance.global_position = bay.to_global(Vector3(0,0,9))
	game.ambulance.rotation.y = bay.global_rotation.y
	Input.action_press("ui_up", .4)
	for tick in 400:
		game._drive(1.0/60)
		if bay.to_local(game.ambulance.global_position).z < -6:
			break
	Input.action_release("ui_up")
	if bay.to_local(game.ambulance.global_position).z >= -6:
		fail("The monster truck could not drive through the service bay: %s (%s)" % [bay.to_local(game.ambulance.global_position),game.speed])
		return
	game.speed = 0.0
	var reverse_start: Transform3D = game.ambulance.global_transform
	var reverse_wheel_bases: Array[Basis] = []
	for wheel: Node3D in game.player_wheels:
		reverse_wheel_bases.append(wheel.basis)
	Input.action_press("ui_down")
	for tick in 720:
		game._drive(1.0/60)
		if bay.to_local(game.ambulance.global_position).z > 7:
			break
	Input.action_release("ui_down")
	if bay.to_local(game.ambulance.global_position).z <= 7:
		fail("The monster truck could not reverse out through the service bay: %s (%s)" % [bay.to_local(game.ambulance.global_position),game.speed])
		return
	var reverse_step: Vector3 = game.ambulance.global_position - reverse_start.origin
	var reverse_travel := reverse_step.dot(-reverse_start.basis.z)
	for index in game.player_wheels.size():
		var wheel: Node3D = game.player_wheels[index]
		var expected := Basis(Vector3.RIGHT, reverse_travel / float(wheel.get_meta("radius")))
		if not wheel.basis.is_equal_approx(reverse_wheel_bases[index] * expected):
			fail("A monster truck wheel did not follow reverse travel: " + str(wheel.name))
			return
	game.speed = 0.0
	game.ambulance.global_transform = staging_pose
	for stand: Node3D in course.find_children("Gravel course grandstand*","Node3D",false,false):
		for offset in range(-8,9):
			var path := stand.to_global(Vector3(offset,0,-3.285))
			var height: float = game._foot_height(path.x,path.z)
			if absf(height-(stand.global_position.y+.104)) > .013 or not game._on_foot_clear(Vector3(path.x,height,path.z)):
				fail("The paved approach to the grandstand is blocked or uneven")
				return
		var previous_height := -.18
		for i in range(7):
			var tread := stand.to_global(Vector3(0,0,-2.14+i*.475))
			var height: float = game._foot_height(tread.x,tread.z)
			if not game._on_foot_clear(Vector3(tread.x,height,tread.z)) or height <= previous_height or height-previous_height > .18:
				fail("The middle aisle is blocked or lacks walkable steps")
				return
			previous_height = height
	game._help_at_target()
	if not course.waiting_for_start() or course.rival == null:
		fail("Both trucks were not ready for the countdown")
		return
	var original_avatar: bool = game.play_as_alma
	var player_board: MeshInstance3D = game.vehicle_model.find_child("Monster footboard", true, false)
	var player_seat: MeshInstance3D = game.vehicle_model.find_child("Seat cushion", true, false)
	var wheel_basis: Basis = game.cabin_wheel.basis
	for alma in [false, true]:
		game.play_as_alma = alma
		game._apply_player_appearance()
		game._refresh_ui()
		var driver: Node3D = game.road_driver
		var hips := player_seat.to_local(driver.to_global(Vector3.UP*.64))
		if absf(hips.y-player_seat.get_aabb().end.y) > .02 or absf(hips.z) > .05:
			fail("A playable monster truck driver missed the seat cushion")
			return
		var legs := driver.get_node("AlmaMonsterLegs" if alma else "AxelMonsterLegs") as Node3D
		for boot_name in ["Left boot", "Right boot"]:
			var boot := legs.get_node(boot_name) as MeshInstance3D
			var sole := boot.get_aabb().get_center()
			sole.y = boot.get_aabb().position.y
			var contact := player_board.to_local(boot.to_global(sole))
			if not legs.visible or absf(contact.y - player_board.get_aabb().end.y) > .005 or absf(contact.z) > player_board.get_aabb().size.z * .5:
				fail("A playable monster truck driver's shoe misses the footboard")
				return
		for steering_angle in [-.75, 0.0, .75]:
			game.cabin_wheel.basis = wheel_basis * Basis(Vector3.BACK,steering_angle)
			game._pose_driver_arms()
			for arm: Node3D in driver.get_meta("arms"):
				var hand := arm.get_node("Hand") as Node3D
				var grip: Vector3 = game.cabin_wheel.to_global(Vector3.RIGHT * signf(arm.position.x) * game.grip_radius)
				if hand.to_global(game.PALM_GRIP).distance_to(grip) > .005:
					fail("A playable monster truck driver's hand misses the turned wheel")
					return
	game.cabin_wheel.basis = wheel_basis
	game.play_as_alma = original_avatar
	game._apply_player_appearance()
	game._refresh_ui()
	var rival_driver: Node3D = course.rival.get_node("Driver")
	var footboard: MeshInstance3D = course.rival.find_child("Monster footboard",true,false)
	var rival_seat := course.rival.find_child("Seat cushion", true, false) as MeshInstance3D
	var rival_hips := rival_seat.to_local(rival_driver.to_global(Vector3.UP*.64))
	if absf(rival_hips.y-rival_seat.get_aabb().end.y) > .02 or absf(rival_hips.z) > .05:
		fail("The rival driver missed the seat cushion")
		return
	for boot_name in ["Left boot", "Right boot"]:
		var boot := rival_driver.get_node("Rival driver legs").get_node(boot_name) as MeshInstance3D
		var sole := boot.get_aabb().get_center()
		sole.y = boot.get_aabb().position.y
		var contact := footboard.to_local(boot.to_global(sole))
		if absf(contact.y - footboard.get_aabb().end.y) > .005 or absf(contact.z) > footboard.get_aabb().size.z * .5:
			fail("A rival driver's shoe misses the footboard")
			return
	var rim: Node3D = course.rival.find_child("Steering wheel", true, false)
	for arm: Node3D in rival_driver.get_meta("arms"):
		var hand := arm.get_node("Hand") as Node3D
		var grip := rim.to_global(Vector3.RIGHT * signf(arm.position.x) * -.149)
		if arm.get_child(1).visible or hand.to_global(game.PALM_GRIP).distance_to(grip) > .005:
			fail("A rival driver's hand misses the steering wheel")
			return
	# A race and its countdown already give the free-drive player an activity.
	if not game.free_drive or not game._world_controls_available() \
			or game.map_goal != Vector3.INF or not game.phone.current_job.is_empty():
		fail("The race fixture must otherwise qualify for a timed job offer")
		return
	if game.phone.take_job.visible:
		fail("The monster truck must offer its race instead of generic road jobs")
		return
	# Simulate an available phone job to exercise the race-specific guard.
	game.phone.take_job.show()
	var saved_measured_speed: float = game.measured_speed
	game.measured_speed = 5.0
	game.job_call_driving_time = game.JOB_CALL_DELAY - .01
	game._update_job_call(.1)
	game.measured_speed = saved_measured_speed
	game.phone.take_job.hide()
	if game.job_call_offered or game.phone.job_ringtone.playing or game.job_call_driving_time != 0.0:
		fail("The job phone interrupted an active monster truck race")
		return
	var rival_engine: AudioStreamPlayer3D = course.rival_engine
	var landing: AudioStreamPlayer3D = course.rival_landing
	assert(landing.get_parent() == course.rival and landing.bus == rival_engine.bus)
	assert(landing.max_distance == rival_engine.max_distance and not landing.playing)
	if not rival_engine.playing or rival_engine.stream != engine.stream \
			or rival_engine.get_parent() != course.rival or rival_engine.bus != &"Engines":
		fail("The rival truck needs a positional V8 loop during the countdown")
		return
	var tone: AudioStreamPlayer3D = course.start_tone
	assert(tone.playing and tone.stream == preload("res://audio/race_ready.wav"))
	var countdown_clock: float = course.clock
	game._toggle_pause()
	assert(not tone.playing)
	if rival_engine.playing:
		fail("The rival engine kept playing while paused")
		return
	game._process(1.0)
	if course.clock != countdown_clock or not is_zero_approx(course.rival_distance):
		fail("The countdown or rival advanced while the game was paused")
		return
	game._toggle_pause()
	if not rival_engine.playing:
		fail("The rival engine did not resume")
		return
	for tire: Node3D in game.player_wheels:
		var bottom := tire.global_position.y - float(tire.get_meta("radius"))
		if absf(bottom - course.heights_at(tire.global_position.x, tire.global_position.z)) > .002:
			fail("A tire is off the starting grid during countdown")
			return
	# The farm and forestry plots must stay outside the full racing surface.
	for step in 720:
		var frame: Transform3D = course.pose(course.LAP * step / 720.0)
		for offset in [-8.99, -3.3, 0.0, 3.3, 8.99]:
			var point: Vector3 = course.to_global(frame.origin + frame.basis.x * offset)
			if absf(game._surface_height(point.x, point.z) - course.heights_at(point.x, point.z)) > .002:
				fail("Another surface covers the dirt track at " + str(point))
				return
	var waiting_pose: Transform3D = game.ambulance.global_transform
	var waiting_wheels: Array[Basis] = []
	for wheel: Node3D in game.player_wheels:
		waiting_wheels.append(wheel.basis)
	Input.action_press("ui_up")
	for tick in 60:
		game._drive(1.0 / 60.0)
	Input.action_release("ui_up")
	if not game.ambulance.global_transform.is_equal_approx(waiting_pose) or not is_zero_approx(game.speed):
		fail("Holding the accelerator moved the player's truck before the start")
		return
	for index in game.player_wheels.size():
		if not game.player_wheels[index].basis.is_equal_approx(waiting_wheels[index]):
			fail("A player wheel rotated under throttle before the start")
			return
	for ramp: float in course.RAMPS:
		var crest: Transform3D = course.pose(ramp+6.05)
		var heading := -crest.basis.z
		var point: Vector3 = course.to_global(crest.origin)
		if game._surface_height(point.x,point.z) < 1.65 or course.launch_speed(point-heading*.1,point+heading*.1,.02) <= 0.0:
			fail("A modeled dirt ramp could not launch the truck")
			return
	var saved_pose: Transform3D = game.ambulance.global_transform
	for ramp: float in course.RAMPS:
		for lane in [-3.3, 3.3]:
			for sample in range(-4, 29):
				var offset := sample * .5
				var ramp_pose: Transform3D = course.pose(ramp + offset)
				ramp_pose.origin = course.to_global(ramp_pose.origin + ramp_pose.basis.x * lane)
				ramp_pose.origin.y = game._surface_height(ramp_pose.origin.x,ramp_pose.origin.z)
				game.ambulance.global_transform = ramp_pose
				game._fit_monster_suspension(game.vehicle_model,game.player_wheels,0.0)
				if not suspension_aligned(game.vehicle_model, game.player_wheels):
					return
				for wheel: Node3D in game.player_wheels:
					var contact := wheel.global_position - Vector3.UP*float(wheel.get_meta("radius"))
					var gap: float = contact.y - game._surface_height(contact.x,contact.z)
					if absf(gap) > .12:
						fail("Monster tire lost contact at ramp %.1f, lane %.1f, offset %.1f: %.3f m" % [ramp,lane,offset,gap])
						return
	game.ambulance.global_transform = saved_pose
	for expected in [3,2,1,0]:
		if expected < 3:
			assert(tone.playing)
			assert(tone.stream == (preload("res://audio/race_go.wav") if expected == 0 else preload("res://audio/race_ready.wav")))
			tone.stop()
		var lit := 0
		for lens: MeshInstance3D in course.red_start_lights:
			lit += int(lens.visible)
		if lit != expected or course.green_start_light.visible != (expected == 0):
			fail("Start lights did not match the countdown")
			return
		if not is_zero_approx(course.rival_distance):
			fail("The rival moved before the countdown had elapsed")
			return
		if expected > 0:
			course.advance(.5,game.ambulance.position)
			assert(not tone.playing)
			course.advance(.5,game.ambulance.position)
	if rival_engine.pitch_scale < 1.0:
		fail("The rival engine did not rev at the start")
		return
	course.advance(.1, game.ambulance.position)
	assert(not tone.playing)
	if not is_equal_approx(course.rival_distance, .7):
		fail("The rival did not advance at race speed after the start")
		return
	course.advance((course.RAMPS[0] + 11.6 - 7.0 - course.rival_distance) / 7.0, game.ambulance.position)
	assert(landing.playing)
	course.sync_rival_audio(true)
	assert(not landing.playing)
	course.sync_rival_audio(false)
	assert(not landing.playing)
	course.cancel()
	assert(not course.applause.playing)
	if course.green_start_light.visible or rival_engine.playing:
		fail("The green light or rival audio remained on after the race was stopped")
		return
	course.start()
	course.advance(course.COUNTDOWN + .1, course.STAGING)
	assert(tone.playing and tone.stream == preload("res://audio/race_go.wav"))
	if not is_equal_approx(course.rival_distance, .7):
		fail("The rival included part of the countdown in its driving distance")
		return
	var gate: Transform3D = course.pose(10.0 + course.LAP / course.GATE_COUNT)
	var gate_center: Vector3 = course.to_global(gate.origin)
	var longitudinal := -gate.basis.z
	var lateral := gate.basis.x
	game.ambulance.global_position = gate_center
	course.advance(.016, gate_center)
	if course.next_gate != 0:
		fail("Standing still on a checkpoint counted as crossing it")
		return
	game.ambulance.global_position = gate_center + longitudinal * .2 + lateral * (course.HALF_WIDTH - .1)
	var outside_entry: Vector3 = gate_center - longitudinal * .2 + lateral * (course.HALF_WIDTH + .3)
	course.advance(.016, outside_entry)
	if course.next_gate != 0:
		fail("Entering the track after passing outside the checkpoint counted as a crossing")
		return
	game.ambulance.global_position = gate_center + longitudinal * .2 + lateral * (course.HALF_WIDTH + .1)
	var inside_entry: Vector3 = gate_center - longitudinal * .2 + lateral * (course.HALF_WIDTH - .3)
	course.advance(.016, inside_entry)
	if course.next_gate != 1:
		fail("Crossing inside the checkpoint before drifting outside it did not count")
		return
	course.cancel()
	game.ambulance.position = course.STAGING
	course.start()
	var before: int = game.wallet
	var progress := 7.0
	if course.rival_wheels.size() != 4:
		fail("The rival monster truck must have four moving wheels")
		return
	for wheel: Node3D in game.player_wheels + course.rival_wheels:
		if wheel.find_children("Wheel bolt beadlock*", "MeshInstance3D", false, false).size() != 1:
			fail("Each monster wheel must carry one rotating beadlock fastener mesh")
			return
	var driven_jumps: Array[float] = []
	var landings := 0
	var rival_airborne_ramps: Array[float] = []
	var rival_wheels_differed_in_turn := false
	Input.action_press("ui_up")
	for tick in 3600:
		# Steer toward the driving line, leaving acceleration, collisions,
		# terrain contact, jumps and checkpoint detection in the live game.
		var nearest := INF
		var distance := progress
		for i in range(-4,9):
			var sample := progress+i*.25
			var frame: Transform3D = course.pose(sample)
			var line: Vector3 = course.to_global(frame.origin-frame.basis.x*3.3)
			var error := Vector2(line.x,line.z).distance_squared_to(Vector2(game.ambulance.position.x,game.ambulance.position.z))
			if error < nearest:
				nearest = error
				distance = sample
		progress = distance
		var look: Transform3D = course.pose(progress+2.7)
		var aim: Vector3 = course.to_global(look.origin-look.basis.x*3.3)-game.ambulance.position
		game.ambulance.rotation.y = atan2(-aim.x,-aim.z)
		var player_pose: Transform3D = game.ambulance.global_transform
		var prior_player_wheels: Array[Basis] = []
		for wheel: Node3D in game.player_wheels:
			prior_player_wheels.append(wheel.basis)
		var prior_rival_distance: float = course.rival_distance
		var prior_rival_heading: Vector3 = course.rival.global_basis.z
		var prior_rival_wheels: Array[Transform3D] = []
		var prior_rival_rolls: Array[Basis] = []
		for wheel: Node3D in course.rival_wheels:
			prior_rival_wheels.append(wheel.global_transform)
			prior_rival_rolls.append(wheel.basis)
		game._process(1.0/60)
		var player_step: Vector3 = game.ambulance.global_position - player_pose.origin
		var player_travel := player_step.dot(-player_pose.basis.z)
		for i in game.player_wheels.size():
			var wheel: Node3D = game.player_wheels[i]
			var angle := player_travel / float(wheel.get_meta("radius"))
			if not wheel.basis.is_equal_approx(prior_player_wheels[i] * Basis(Vector3.RIGHT, angle)):
				Input.action_release("ui_up")
				fail("Player wheel %d did not track race progress at tick %d" % [i, tick])
				return
		var heading: Vector3 = prior_rival_heading + course.rival.global_basis.z
		var direction := Vector2(heading.x, heading.z).normalized()
		var wheel_travel: Array[float] = []
		for i in course.rival_wheels.size():
			var wheel: Node3D = course.rival_wheels[i]
			var step := wheel.global_position - prior_rival_wheels[i].origin
			var travel := Vector2(step.x, step.z).dot(direction)
			wheel_travel.append(travel)
			var angle := -travel / float(wheel.get_meta("radius")) if course.rival_distance > prior_rival_distance else 0.0
			if not wheel.basis.is_equal_approx(prior_rival_rolls[i] * Basis(Vector3.RIGHT, angle)):
				Input.action_release("ui_up")
				fail("Rival wheel %d did not track its own ground travel at tick %d" % [i, tick])
				return
		var current_heading: Vector3 = course.rival.global_basis.z
		var previous_planar := Vector2(prior_rival_heading.x, prior_rival_heading.z).normalized()
		var current_planar := Vector2(current_heading.x, current_heading.z).normalized()
		if absf(previous_planar.cross(current_planar)) > .001 and wheel_travel.max() - wheel_travel.min() > .005:
			rival_wheels_differed_in_turn = true
		var rival_progress: float = 7.0 + course.rival_distance
		if landing.playing:
			var ramp: float = course.RAMPS[landings]
			assert(absf(rival_progress - (ramp + 11.55)) < .15)
			landings += 1
			landing.stop()
		var clearance: float = course.rival.position.y - course.altitude(rival_progress, 3.3) - course.pose(rival_progress).origin.y
		for ramp: float in course.RAMPS:
			if absf(fposmod(rival_progress, course.LAP) - ramp - 6.05) > 6.0:
				continue
			if clearance > .20 and ramp not in rival_airborne_ramps:
				rival_airborne_ramps.append(ramp)
			if not suspension_aligned(course.rival, course.rival_wheels):
				Input.action_release("ui_up")
				return
			for tire: Node3D in course.rival_wheels:
				var patch := tire.global_position - Vector3.UP * float(tire.get_meta("radius"))
				var gap: float = patch.y - game._surface_height(patch.x, patch.z)
				if absf(gap - clearance) > .12:
					Input.action_release("ui_up")
					fail("Rival tire clearance at ramp %.1f is %.3f m, expected %.3f m" % [ramp, gap, clearance])
					return
		if game.bridge_jump_left <= 0.0:
			for tire: Node3D in game.player_wheels:
				var patch := tire.global_position - Vector3.UP * float(tire.get_meta("radius"))
				var gap: float = patch.y - game._surface_height(patch.x, patch.z)
				if absf(gap) > .12:
					Input.action_release("ui_up")
					fail("Player tire lost ground contact at tick %d: %.3f m" % [tick, gap])
					return
		else:
			if not suspension_aligned(game.vehicle_model, game.player_wheels):
				Input.action_release("ui_up")
				return
			for tire: Node3D in game.player_wheels:
				var patch := tire.global_position - Vector3.UP * float(tire.get_meta("radius"))
				if patch.y < game._surface_height(patch.x, patch.z) - .12:
					Input.action_release("ui_up")
					fail("Player tire entered the ground during a jump at tick %d" % tick)
					return
			for ramp: float in course.RAMPS:
				if absf(progress-ramp-6.05) < 9.0 and ramp not in driven_jumps:
					driven_jumps.append(ramp)
		if not course.race_active:
			break
	Input.action_release("ui_up")
	if course.race_active or course.next_gate != course.GATE_COUNT or game.wallet != before+course.PRIZE or driven_jumps.size() != course.RAMPS.size():
		fail("Driving a complete lap did not award a win after both jumps. Gates: %s, result: %s, jumps: %s" % [course.next_gate,course.result,driven_jumps])
		return
	if not rival_wheels_differed_in_turn:
		fail("The rival's wheels must cover different distances in turns")
		return
	assert(landings == course.RAMPS.size())
	var crowd: AudioStreamPlayer = course.applause
	assert(crowd.playing and crowd.stream == preload("res://audio/race_victory.wav"))
	var victory_length := crowd.stream.get_length()
	if rival_airborne_ramps.size() != course.RAMPS.size():
		fail("The rival did not show airborne wheel clearance at both ramps")
		return
	if course.rival_distance <= 0.0:
		fail("The rival must actually travel during the wheel check")
		return
	game.speed = 0.0
	game.ambulance.position = course.STAGING
	course.start()
	assert(not crowd.playing)
	course.advance(4.0+course.LAP/7.0,game.ambulance.position)
	assert(crowd.playing and crowd.stream == preload("res://audio/race_finish.wav"))
	assert(crowd.stream.get_length() < victory_length)
	game._toggle_pause()
	assert(not crowd.playing)
	game._toggle_pause()
	assert(not crowd.playing)
	if course.race_active or game.wallet != before+course.PRIZE:
		fail("Finishing behind the other truck awarded a prize")
		return
	course.start()
	course.clock = 1.0
	course.next_gate = course.GATE_COUNT - 1
	course.rival_distance = course.LAP + 3.0 - .2
	var finish_gate: Transform3D = course.pose(10.0 + course.LAP)
	var finish_center: Vector3 = course.to_global(finish_gate.origin)
	var finish_direction := -finish_gate.basis.z
	game.ambulance.global_position = finish_center + finish_direction * .2
	course.advance(.1, finish_center - finish_direction * .8)
	if course.race_active or course.result != "The other truck won" or game.wallet != before + course.PRIZE:
		fail("The rival crossed first within the frame and should win without awarding a prize")
		return
	game.ambulance.position = course.STAGING
	if DisplayServer.get_name() != "headless":
		course.start()
		game.ui.hide()
		game.mission_marker.hide()
		var camera := Camera3D.new()
		root.add_child(camera)
		camera.current = true
		camera.position = course.to_global(Vector3(38,89,82))
		camera.look_at(course.CENTER)
		camera.fov = 62
		await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("/tmp/harbor-monster-course.png")
	print("Two jumps, countdown, twelve ordered checkpoints and winner-only prize verified.")
	var expected_wallet: int = before + course.PRIZE
	game.queue_free()
	await process_frame
	game = preload("res://main.tscn").instantiate()
	root.add_child(game)
	if game.wallet != expected_wallet:
		fail("The prize was lost after reopening the game")
		return
	var receipt: int = game.phone.delivery_receipts.find("Race won · 35 coins")
	if receipt < 0 or game.phone.delivery_receipts.count("Race won · 35 coins") != 1 \
			or game.phone.delivery_receipt_vehicles.get(receipt) != game.VEHICLE_NAMES_ALL[game.MONSTER_TRUCK]:
		fail("The winning race receipt or vehicle was lost after reopening")
		return
	var resume := game.find_child("ResumeCheckpoint", true, false) as Button
	if not resume:
		fail("The race winner could not resume their saved drive")
		return
	resume.pressed.emit()
	if game.wallet != expected_wallet or game.monster_course.race_active:
		fail("Resuming replayed the previous race or changed the prize")
		return
	print("The prize survived reopening and continuing the saved drive.")
	game._finish_quit(false)


# A crossed axle brings the inner edge of the steered tyre closest to the spring.
func check_pickup_clearance(game) -> void:
	var model: Node3D = game.vehicle_model
	var wheels: Array[Node3D] = game.player_wheels
	var saved: Array[Vector3] = []
	for wheel in wheels:
		saved.append(wheel.position)
	# Isolate mount changes from wheel radius and track changes during a camera switch.
	# Each axle must follow its own anchors even when both hub transforms stay fixed.
	for axle: Dictionary in model.get_meta("monster_axles"):
		for mounts in [axle.wide, axle.narrow]:
			axle.groups = mounts
			game._pose_monster_axles(model, wheels)
			assert(suspension_aligned(model, wheels))
	for side in [-1, 1]:
		for i in wheels.size():
			var x := model.to_local(wheels[i].global_position).x
			wheels[i].position = saved[i] + Vector3(0, .30 if x*side > 0 else -.36, .10*side)
		game._pose_monster_axles(model, wheels)
		assert(suspension_aligned(model, wheels))
		for axle: Dictionary in model.get_meta("monster_axles"):
			for group: Dictionary in axle.groups:
				for link: Dictionary in group.parts:
					var part: MeshInstance3D = link.part
					var local := model.global_transform.affine_inverse() * part.global_transform
					var points: PackedVector3Array = local * part.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
					for wheel in wheels:
						var hub := model.to_local(wheel.global_position)
						if hub.z * axle.rest.z < 0: continue
						for angle in [-33, 33]:
							var inverse := Basis(Vector3.UP, deg_to_rad(angle))
							for point in points:
								var offset := inverse * (point-hub)
								assert(absf(offset.x) > .5461 or Vector2(offset.y,offset.z).length() > .8382)
	for i in wheels.size():
		wheels[i].position = saved[i]
	game._pose_monster_axles(model, wheels)


func suspension_aligned(model: Node3D, wheels: Array[Node3D]) -> bool:
	var axle_pivots: Array[Node] = model.find_children("Suspended axle*", "Node3D", false, false)
	if axle_pivots.size() != 2:
		fail("Monster truck needs two suspended axle assemblies")
		return false
	for axle: Dictionary in model.get_meta("monster_axles"):
		var components := 0
		for group: Dictionary in axle.groups:
			components += group.parts.size()
			for link: Dictionary in group.parts:
				var part: MeshInstance3D = link.part
				var rest_pose: Transform3D = link.pose
				var pivot: Node3D = axle.pivot
				var fixed := model.to_local(part.to_global(rest_pose.affine_inverse() * group.fixed))
				var moving := model.to_local(part.to_global(rest_pose.affine_inverse() * group.joint))
				var axle_joint: Vector3 = pivot.transform * (group.joint-axle.rest)
				if fixed.distance_to(group.fixed) > .01 or moving.distance_to(axle_joint) > .01:
					fail("A suspension component separated from its mounting points")
					return false
		if axle.groups.size() != 5 or components != 9:
			fail("A monster axle is missing a shaft, damper component, spring or suspension link")
			return false
	for wheel: Node3D in wheels:
		var hub := wheel.global_position
		if not axle_pivots.any(func(axle: Node3D) -> bool:
			var relative := axle.to_local(hub)
			return Vector2(relative.y,relative.z).length() < .01):
			fail("A suspended axle no longer lines up with its wheel hub")
			return false
	return true
