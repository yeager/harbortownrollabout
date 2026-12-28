extends SceneTree

func _initialize() -> void:
	verify.call_deferred()

func verify() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	while not game.is_node_ready():
		await process_frame
	game.set_process(false)
	game.set_physics_process(false)
	game.vehicle_selector.get_child(game.CONTAINER_TRUCK).pressed.emit()
	game.start_button.pressed.emit()
	var job = game.container_jobs
	assert(game._vehicle_tasks()==[job.COLLECT,job.DELIVER],"The container truck must advertise its own job, not generic parcels")
	var truck: Node3D = game.ambulance
	if not check(game.vehicle_index == game.CONTAINER_TRUCK and game.player_wheels.size() == 6,
			"The container truck must be selectable and have six rolling wheels."):
		return
	if not check_cab_shell(game.vehicle_model):
		return
	if not check_headlamps(game):
		return
	if not check_rear_lamps(game):
		return
	if not check_wheel_fit(game):
		return
	if not check_driver_fit(game):
		return
	if not check_instruments(game):
		return
	var yard = game.work_vehicle_yard
	var corridors := [
		AABB(Vector3(yard.CONTAINER_ENTRY_X - 1.4, .02, yard.AVENUE_EDGE_Z), Vector3(2.8, 3.42, 39.0)),
		AABB(Vector3(yard.CONTAINER_DROPOFF.x - 4.0, .02, 77.0), Vector3(42.0, 3.42, 23.0)),
	]
	for corridor: AABB in corridors:
		for obstacle: AABB in game.building_bounds + game.roadside_solids:
			if not check(not corridor.intersects(obstacle),
					"Container bay entry is blocked by %s." % obstacle):
				return
		for z in range(ceili(corridor.position.z), floori(corridor.end.z)):
			if not check(absf(game._surface_height(corridor.get_center().x, z) - yard.CONTAINER_PICKUP.y) < .001,
					"Container bay is uneven at %s, %s." % [corridor.get_center().x, z]):
				return
	game.phone.town_activity.pressed.emit()
	if not check(job.stage == job.Stage.PICKUP and game.mission_marker.visible and is_instance_valid(job.cargo),
			"Accepting the job must display the pickup location and create a container."):
		return
	var pickup_bounds: AABB = job.ground_bounds()
	if not check_ground_obstacle(game, pickup_bounds, 1):
		return
	if not check_container_finishes(game.vehicle_model, job.cargo):
		return
	game.phone.town_activity.pressed.emit()
	if not check(job.stage == job.Stage.PICKUP, "The container must stay on the ground until the truck reaches it."):
		return
	if not check_bay_guidance(game, job.target()):
		return
	truck.position = job.target() + Vector3(1.0, 0, -.55)
	truck.rotation.y = .3
	game.speed = 0.0
	game._refresh_ui()
	if not activate_bay_action(game, job.LOAD) or not check(job.stage == job.Stage.LOADING, "Loading did not start."):
		return
	game.sound_on = true
	var audio = game.vehicle_audio
	var pickup_origin: Vector3 = job.cargo.global_position
	for frame in 26:
		job.advance(game, .1)
		audio.update(game, .1)
		if frame == 6:
			assert(not audio.hook_arm or not audio.hook_arm.playing)
		if frame == 12:
			assert(audio.hook_arm.playing and not audio.hook_contact)
		if frame == 20:
			assert(audio.hook_contact.stream == preload("res://audio/hook_contact.wav"))
			assert(audio.hook_arm.global_position.is_equal_approx(game.vehicle_model.get_node("Hooklift rear hinge/Hooklift arm hinge").global_position))
			assert(audio.hook_contact.playing and audio.hook_contact.pitch_scale == 1.0)
			audio.hook_contact.stop()
		if not check_hydraulics(game.vehicle_model):
			return
		if job.elapsed <= job.ALIGN_TIME + job.ENGAGE_TIME + .00001:
			if not check(job.cargo.global_position.distance_to(pickup_origin) < .001,
					"The container must stay still until the hook has reached its pickup bar."):
				return
		if job.elapsed >= job.ALIGN_TIME + job.ENGAGE_TIME - .00001 and not check_hook_contact(game.vehicle_model, job):
			return
	if not check(job.stage == job.Stage.LOADING and job.cargo.rotation.x > .10,
			"The container should tilt during loading."):
		return
	var roller := game.vehicle_model.get_node("Rear guide roller pivot 1") as Node3D
	var lock := game.vehicle_model.get_node("Transport lock pivot 1") as Node3D
	var rotation_before := roller.basis
	var contact_samples := 0
	for frame in 28:
		job.advance(game, .10001)
		audio.update(game, .10001)
		if frame == 27:
			assert(not audio.hook_arm.playing and audio.hook_contact.playing)
			assert(is_equal_approx(audio.hook_contact.pitch_scale, .82))
			assert(audio.hook_contact.stream == preload("res://audio/cargo_latch.wav"))
			var opposite := game.vehicle_model.get_node("Transport lock pivot -1") as Node3D
			assert(audio.hook_contact.global_position.is_equal_approx(lock.global_position.lerp(opposite.global_position, .5)))
			audio.hook_contact.stop()
		if not check_hydraulics(game.vehicle_model) or not check_hook_contact(game.vehicle_model, job):
			return
		if job.elapsed < job.TOTAL_TIME - job.LOCK_TIME:
			if not check(is_equal_approx(lock.rotation.y, PI * .5), "The lock must stay open while loading."):
				return
		if is_finite(job.roller_contact):
			contact_samples += 1
			if not check_roller_contact(job, roller):
				return
	if not check(contact_samples >= 5 and not roller.basis.is_equal_approx(rotation_before),
			"The rear rollers must carry the runner for several frames and turn during loading."):
		return
	if not check(job.stage == job.Stage.DELIVERY and job.cargo.get_parent() == truck and job.cargo.position.is_equal_approx(job.MOUNT),
			"The loaded container must ride on the truck and the job must point to the delivery bay."):
		return
	if not check_ground_obstacle(game, pickup_bounds, 0) or not check_ground_obstacle(game, job.ground_bounds(), 0):
		return
	if not check(is_zero_approx(lock.rotation.y), "The lock must close for transport."):
		return
	var parked: Node3D = game.parked_cars[game.CONTAINER_TRUCK]
	for carrier: Node3D in [parked, truck]:
		var other: Node3D = truck if carrier == parked else parked
		var active_lock := carrier.find_child("Transport lock pivot 1", true, false) as Node3D
		var free_lock := other.find_child("Transport lock pivot 1", true, false) as Node3D
		job.mount_on(game, carrier)
		job.mount_on(game, carrier)
		if not check(job.locked_model == active_lock.get_parent() and job.cargo.get_parent() == carrier
				and job.cargo.position.is_equal_approx(job.MOUNT) and is_zero_approx(active_lock.rotation.y)
				and is_equal_approx(free_lock.rotation.y, PI / 2),
				"Switching carriers must release only the old carrier and preserve the new lock."):
			return
		if "--measure-mount" in OS.get_cmdline_user_args():
			var started := Time.get_ticks_usec()
			for repeat in 500:
				job.mount_on(game, carrier)
			print("500 unchanged mounts, parked=", carrier == parked, " us=", Time.get_ticks_usec() - started)
	if not check_carrier_visibility(game, parked):
		return
	var jaw := lock.get_node("Forged lock jaw") as MeshInstance3D
	var keeper := job.cargo.get_node("Transport lock keeper 1") as MeshInstance3D
	var jaw_bounds := jaw.global_transform * jaw.get_aabb()
	var keeper_bounds := keeper.global_transform * keeper.get_aabb()
	var vertical_gap := jaw_bounds.position.y - keeper_bounds.end.y
	if not check(vertical_gap > 0.0 and vertical_gap < .01
			and jaw_bounds.position.x < keeper_bounds.end.x
			and jaw_bounds.end.x > keeper_bounds.position.x
			and jaw_bounds.position.z < keeper_bounds.end.z
			and jaw_bounds.end.z > keeper_bounds.position.z,
			"The closed jaw should sit immediately above the keeper and overlap it horizontally."):
		return
	if not check_bay_guidance(game, job.target()):
		return
	truck.position = job.target() + Vector3(-.5, 0, .8)
	game._refresh_ui()
	var balance: int = game.wallet
	if not activate_bay_action(game, job.UNLOAD) or not check(job.stage == job.Stage.UNLOADING, "Unloading did not start."):
		return
	for frame in 54:
		job.advance(game, .10001)
		audio.update(game, .10001)
		if frame == 13:
			assert(audio.hook_arm.playing and audio.hook_contact.playing)
			audio.hook_contact.stop()
		if frame == 46:
			assert(audio.hook_contact.playing and is_equal_approx(audio.hook_contact.pitch_scale, .82))
		if frame == 53:
			assert(not audio.hook_arm.playing)
		if not check_hydraulics(game.vehicle_model):
			return
		if job.elapsed >= job.ALIGN_TIME + job.LOCK_TIME:
			if not check(is_equal_approx(lock.rotation.y, PI * .5), "The lock must open before unloading."):
				return
		if job.elapsed >= job.ALIGN_TIME and job.elapsed <= job.ALIGN_TIME + job.TRANSFER_TIME:
			if not check_hook_contact(game.vehicle_model, job):
				return
		if is_finite(job.roller_contact) and not check_roller_contact(job, roller):
			return
	if not check(job.stage == job.Stage.DONE and job.cargo.get_parent() == game and game.wallet == balance + 15,
			"Unloading must leave the container in the delivery bay and reward the player once."):
		return
	var drop_bounds: AABB = job.ground_bounds()
	if not check_ground_obstacle(game, drop_bounds, 1) or not check_ground_obstacle(game, pickup_bounds, 0):
		return
	game.phone.town_activity.pressed.emit()
	if not check_ground_obstacle(game, drop_bounds, 0) or not check_ground_obstacle(game, pickup_bounds, 1):
		return
	if not check(job.stage == job.Stage.PICKUP and game.wallet == balance + 15,
			"The job should be replayable without awarding a second reward."):
		return
	print("Container pickup, loading, delivery, unloading and replay passed.")
	# This fast scenario can create/retire textured models before its first draw.
	# Drain pending renderer work before teardown (also required by the baseline).
	if DisplayServer.get_name()!='headless':
		for frame in 3:
			await process_frame
			await RenderingServer.frame_post_draw
	game._finish_quit(false)

func check_ground_obstacle(game, bounds: AABB, expected: int) -> bool:
	var local_area := Rect2(Vector2(bounds.position.x, bounds.position.z), Vector2(bounds.size.x, bounds.size.z))
	for area: Rect2 in [local_area, Rect2()]:
		var obstacles: Array[AABB] = game._road_obstacles(game._visible_parked_bounds(), null, area)
		if not check(obstacles.count(bounds) == expected,
				"Expected %d ground container(s) in road query %s, got %d." % [expected, area, obstacles.count(bounds)]):
			return false
	return true

func activate_bay_action(game, label: String) -> bool:
	game._refresh_status()
	if not check(game.status_label.text.begins_with(tr(label)),
			"The HUD must announce the action available at the container bay."):
		return false
	if game.tablet_controls:
		var pad: TouchScreenButton = game.tablet_controls.help_pad
		if not check(pad.is_visible_in_tree(), "The container action must be available on touchscreens."):
			return false
		var touch := InputEventScreenTouch.new()
		touch.index = 3
		touch.position = pad.get_global_transform_with_canvas().origin
		touch.pressed = true
		root.push_input(touch, true)
		Input.flush_buffered_events()
		var release := touch.duplicate() as InputEventScreenTouch
		release.pressed = false
		root.push_input(release, true)
		Input.flush_buffered_events()
	else:
		var event := InputEventKey.new()
		event.keycode = KEY_SPACE
		event.pressed = true
		game._unhandled_key_input(event)
	return true

func check_bay_guidance(game, goal: Vector3) -> bool:
	var truck: Node3D = game.ambulance
	for side in [-1, 1]:
		truck.position = goal + Vector3(0, 0, side * 4.0)
		truck.rotation.y = 0.0 if side > 0 else PI
		game.speed = 0.0
		game._update_route_arrows()
		var arrow: Node3D = game.route_arrows[0]
		if not check(arrow.visible and absf(arrow.position.x - goal.x) < .15 \
				and absf(arrow.position.z - goal.z) < 4.0,
				"An aligned container truck must be guided straight to the bay from either end."):
			return false
		game.mouse_gas = true
		for frame in 120:
			game._drive(1.0 / 60.0)
			if truck.position.distance_to(goal) < 2.6:
				break
		game.mouse_gas = false
		game.mouse_brake = true
		for frame in 60:
			game._drive(1.0 / 60.0)
			if absf(game.speed) < .15:
				break
		game.mouse_brake = false
		if not check(game.container_jobs.ready(game),
				"The truck must be able to follow the arrows into loading range and stop."):
			return false
	return true

func check_rear_lamps(game) -> bool:
	var tail := game.vehicle_model.get_node("Container rear protection") as Node3D
	for side in [-1, 1]:
		var pod := tail.get_node("Rear combination lamp %s" % side) as Node3D
		var brake := pod.get_node("Tail lamp brake lens") as MeshInstance3D
		var position := pod.get_node("Tail lamp position lens") as MeshInstance3D
		var reverse := pod.get_node("Reversing lens") as MeshInstance3D
		if not check(game.player_brake_lens != null and game.reverse_lens != null
				and brake.get_active_material(0) == game.player_brake_lens
				and position.get_active_material(0) == game.player_brake_lens.get_meta("position_lamp")
				and reverse.get_active_material(0) == game.reverse_lens,
				"Both rear pods must use the live brake, position and reversing materials."):
			return false
		var flash := pod.get_node_or_null("Rear indicator lens/Amber flash") as MeshInstance3D
		var signals: Array[MeshInstance3D] = game.driven_turn_signals.left if side < 0 else game.driven_turn_signals.right
		if not check(flash != null and signals.has(flash), "Rear indicators must flash inside their lamp housings."):
			return false
	return true

func check_roller_contact(job, roller: Node3D) -> bool:
	const Yard := preload("res://environment/work_vehicle_yard.gd")
	var local := job.cargo.to_local(roller.global_position) as Vector3
	return check(absf(local.y + Yard.CONTAINER_ROLLER_RADIUS - Yard.CONTAINER_RUNNER_BOTTOM) < .001
			and absf(local.z) <= 2.76 and absf(absf(local.x) - .53) < .001,
			"The rear roller should touch the underside of its own runner within 1 mm.")

func check_container_finishes(truck: Node3D, container: Node3D) -> bool:
	var floor := container.get_node("Welded steel floor") as MeshInstance3D
	var panel := container.get_node("Steel side panel 1") as MeshInstance3D
	var floor_finish := floor.material_override as ShaderMaterial
	var panel_finish := panel.material_override as ShaderMaterial
	var cap := truck.get_node("Polished guide rail cap 1") as MeshInstance3D
	var beam := truck.get_node("Container guide rail 1") as MeshInstance3D
	var cap_finish := cap.material_override as StandardMaterial3D
	var beam_finish := beam.material_override as StandardMaterial3D
	return check(floor_finish != panel_finish and floor_finish.get_shader_parameter("floor_plate")
			and not panel_finish.get_shader_parameter("floor_plate")
			and cap_finish.metallic > beam_finish.metallic and cap_finish.roughness < beam_finish.roughness,
			"The floor and side wear must be separate, and contact surfaces smoother than the guide rails.")

func check_hook_contact(model: Node3D, job) -> bool:
	var frame := model.get_node("Hooklift rear hinge") as Node3D
	var throat := frame.get_node("Hooklift arm hinge/Hook throat") as Node3D
	var receiver: Vector3 = job.cargo.to_global(job.PICKUP_BAR)
	var gap := receiver.distance_to(throat.global_position)
	return check(gap < .012 and frame.rotation_degrees.x > -5.02,
		"The hook must stay at the pickup bar above the frame stop. Gap %.3f, tilt %.2f." % [gap, frame.rotation_degrees.x])

func check_hydraulics(model: Node3D) -> bool:
	var frame := model.get_node("Hooklift rear hinge")
	const BARREL := preload("res://environment/work_vehicle_yard.gd").CONTAINER_RAM_BARREL
	for side in [-1, 1]:
		var suffix := " %s" % side
		var ram := model.get_node("Hooklift cylinder" + suffix) as Node3D
		var pin := frame.get_node("Hooklift rod pin" + suffix) as Node3D
		var rod := ram.get_node("Telescoping rod") as MeshInstance3D
		var barrel := ram.get_node("Fixed hydraulic barrel") as MeshInstance3D
		var rod_begin := rod.to_global(Vector3.DOWN * .5)
		var rod_end := rod.to_global(Vector3.UP * .5)
		if not check(rod_end.distance_to(pin.global_position) < .001
				and rod_begin.distance_to(ram.to_global(Vector3.BACK * (BARREL - .025))) < .001
				and barrel.scale.is_equal_approx(Vector3.ONE) and rod.scale.y > .05 and rod.scale.y < 1.25,
				"Both hooklift rods must connect to their pins throughout the stroke."):
			return false
	return true

func check_headlamps(game) -> bool:
	var model: Node3D = game.vehicle_model
	var covers := model.find_children("Clear headlamp cover*", "MeshInstance3D", true, false)
	var optics := model.find_children("Headlamp projector*", "MeshInstance3D", true, false)
	if not check(covers.size() == 2 and optics.size() == 4 and game.headlights.size() == 2,
			"The front needs two clear covers, four projectors and two beam origins."):
		return false
	var time_mode: int = game.time_mode
	game.time_mode = 1
	game._update_daylight(0.0)
	for index in covers.size():
		var cover := covers[index] as MeshInstance3D
		var beam: SpotLight3D = game.headlights[index]
		if not check(beam.visible and beam.position.is_equal_approx(game.ambulance.to_local(cover.global_position) + Vector3.FORWARD * .035)
				and cover.material_override.transparency == BaseMaterial3D.TRANSPARENCY_ALPHA,
				"Night beams must start at the clear covers."):
			return false
	for optic: MeshInstance3D in optics:
		if not check(optic.get_active_material(0) == game.projector_finish and game.projector_finish.emission_energy_multiplier > 0.0,
				"The projector surface should emit light at night."):
			return false
	for side in [-1, 1]:
		var indicator := model.find_child("Front amber indicator %s" % side, true, false)
		if not check(is_instance_valid(indicator) and indicator.has_node("Amber flash"),
				"The front direction signal should flash through its dedicated lens."):
			return false
	game.time_mode = 0
	game._update_daylight(0.0)
	var daylight: bool = not game.headlights.any(func(beam: SpotLight3D): return beam.visible)
	game.time_mode = time_mode
	game._update_daylight(0.0)
	return check(daylight, "Both dipped beams should switch off in daylight.")

func check_cab_shell(model: Node3D) -> bool:
	var cab := model.get_node("Glazed cab")
	var roof := cab.get_node("Roof cap") as MeshInstance3D
	var roof_bounds := bounds_in(model, roof)
	var visor := cab.get_node("Rounded windscreen visor") as MeshInstance3D
	var visor_bounds := bounds_in(model, visor)
	var screen := cab.get_node("Lift windscreen") as MeshInstance3D
	var screen_bounds := bounds_in(model, screen)
	if not check(roof.mesh is ArrayMesh and visor_bounds.position.y > screen_bounds.end.y - .04,
			"The shaped roof and visor must leave the windscreen opening clear."):
		return false
	var beacons := model.find_children("Amber warning beacon*", "Node3D", false, false)
	if not check(beacons.size() == 2, "Both roof beacons must be present."):
		return false
	for beacon: Node3D in beacons:
		if not check(absf(model.to_local(beacon.global_position).y - roof_bounds.end.y) < .002,
				"The beacon feet should sit on the roof."):
			return false
	for side in [-1, 1]:
		var mirror := cab.get_node("Lift mirror assembly %s" % side) as Node3D
		if not check(absf(model.to_local(mirror.global_position).x) > roof_bounds.size.x * .5,
				"The side mirrors should extend beyond the cab."):
			return false
	return true

func check_rim_trim(mesh: Mesh) -> bool:
	if not check(mesh.get_surface_count() == 2, "Expected steel hardware and dark vent inserts."):
		return false
	var steel: PackedVector3Array = mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	var vents: PackedVector3Array = mesh.surface_get_arrays(1)[Mesh.ARRAY_VERTEX]
	for index in 10:
		var spin := Basis(Vector3.RIGHT, TAU * index / 10)
		var nut := spin * Vector3(.095,.111,0)
		var vent := spin * (Vector3(.0386,.198,0) + Vector3(.043,-.046,0).normalized() * .002)
		var nut_found := false
		var vent_found := false
		for point in steel:
			if point.distance_to(nut) < .0002:
				nut_found = true
		for point in vents:
			if point.distance_to(vent) < .0002:
				vent_found = true
		if not check(nut_found and vent_found, "Missing carrier nut or vent at index %d" % index):
			return false
	return true

func check_wheel_fit(game) -> bool:
	var model: Node3D = game.vehicle_model
	var total_tires := 0
	var hardware: Mesh
	for wheel: Node3D in game.player_wheels:
		var outer := wheel.get_node("Outer wheel assembly")
		var tires := outer.find_children("Rounded grooved tire*", "MeshInstance3D", false, false)
		var rear := model.to_local(wheel.global_position).z > 0.0
		var trim := outer.get_node("Carrier rim hardware") as MeshInstance3D
		var rim := outer.get_node("Dished ten-stud steel wheel") as MeshInstance3D
		if not hardware:
			hardware = trim.mesh
			if not check_rim_trim(hardware):
				return false
		if not check(trim.mesh == hardware and trim.transform.is_equal_approx(rim.transform),
				"All six wheels must share hardware aligned with their own rotating rim."):
			return false
		if not check(tires.size() == (2 if rear else 1), "Incorrect tire count."):
			return false
		total_tires += tires.size()
		for tire: MeshInstance3D in tires:
			var bounds := bounds_in(model, tire)
			if not check(absf(bounds.position.y) < .001 and (not rear or minf(absf(bounds.position.x), absf(bounds.end.x)) > .615),
					"The tire should touch the road and rear duals must clear the chassis rails."):
				return false
	for knuckle: Node3D in game.front_knuckles:
		var side := signi(roundi(knuckle.position.x))
		var arch := model.get_node("Lift front wheel arch %s" % side) as MeshInstance3D
		var tire := knuckle.get_node("Wheel axle/Wheel/Outer wheel assembly/Rounded grooved tire") as MeshInstance3D
		var radii: PackedVector3Array = arch.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
		var inside_radius := INF
		for point in radii:
			inside_radius = minf(inside_radius, Vector2(point.y, point.z).length())
		var vertices: PackedVector3Array = tire.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
		for turn in range(-33, 34, 3):
			knuckle.rotation_degrees.y = turn
			var pose := arch.global_transform.affine_inverse() * tire.global_transform
			for vertex in vertices:
				var point := pose * vertex
				if not check(inside_radius - Vector2(point.y, point.z).length() > .025,
						"The front tire should clear the wheel arch at full steering."):
					return false
		knuckle.rotation.y = 0.0
	return check(total_tires == 10, "A six-wheel-pivot chassis should have ten tires with dual rear axles.")

func check_instruments(game) -> bool:
	var pointer := game.vehicle_model.get_node("Container instrument panel/Speed gauge/Needle pivot") as Node3D
	game._refresh_status()
	if not check(game.dash_speed.text == game.tr("%d km/h") % 0 and is_equal_approx(pointer.rotation_degrees.z, 126.0),
			"The dashboard should start at zero."):
		return false
	game.speedometer_actor = game.ambulance
	game.measured_speed = 10.0
	game._refresh_status()
	var shows_speed: bool = game.dash_speed.text == game.tr("%d km/h") % 36 \
		and is_equal_approx(pointer.rotation_degrees.z, lerpf(126.0, -126.0, .36))
	game.measured_speed = 0.0
	game._refresh_status()
	return check(shows_speed, "The needle and display must follow the same measured speed.")

func check_driver_fit(game) -> bool:
	var model: Node3D = game.vehicle_model
	var cab := model.get_node("Glazed cab")
	var wheel: Node3D = game.cabin_wheel
	var roof := cab.get_node("Roof cap") as MeshInstance3D
	var roof_faces := roof.mesh.get_faces()
	var cushion := model.get_node("Lift cab seat -1/Seat fabric cushion") as MeshInstance3D
	var cushion_top := bounds_in(model, cushion).end.y
	for alma in [false, true]:
		game.play_as_alma = alma
		game._apply_player_appearance()
		game._refresh_ui()
		var driver: Node3D = game.road_driver
		var head := bounds_in(model, driver.get_node("Face")).merge(bounds_in(model, driver.get_node("Hair")))
		var hips := model.to_local(driver.to_global(Vector3.UP * .66))
		var head_top := Vector3(head.get_center().x, head.end.y, head.get_center().z)
		var roof_origin := roof.to_local(model.to_global(head_top))
		var roof_bottom := INF
		for i in range(0, roof_faces.size(), 3):
			var hit: Variant = Geometry3D.ray_intersects_triangle(roof_origin, Vector3.UP,
				roof_faces[i], roof_faces[i + 1], roof_faces[i + 2])
			if hit is Vector3:
				roof_bottom = minf(roof_bottom, model.to_local(roof.to_global(hit)).y)
		if not check(is_finite(roof_bottom) and roof_bottom - head.end.y > .10 and absf(hips.y - cushion_top) < .02,
				"The driver should sit on the cushion with more than 10 cm of headroom. Headroom %f" % (roof_bottom - head.end.y)):
			return false
		for shoulder: Node3D in driver.get_meta("arms"):
			var hand := shoulder.get_node("Hand") as Node3D
			var palm := wheel.to_local(hand.to_global(game.PALM_GRIP))
			if not check(absf(palm.length() - game.grip_radius) < .003 and absf(palm.y) < .003,
					"The driver's palm must touch the steering rim."):
				return false
		var legs := driver.get_node("Alma work truck legs" if alma else "Axel work truck legs") as Node3D
		var shoes := legs.find_children("*boot*", "MeshInstance3D", true, false)
		if not check(legs.visible and shoes.size() == 2, "Both modelled shoes must be visible."):
			return false
		print("%s driver headroom: %.0f mm." % ["Alma" if alma else "Axel", (roof_bottom - head.end.y) * 1000.0])
		for shoe: MeshInstance3D in shoes:
			if not check(legs.visible and absf(bounds_in(model, shoe).position.y - .912) < .004,
					"Both visible shoes must rest on the mat."):
				return false
	return check(wheel.basis.z.y < 0, "The upper steering rim should lean toward the windscreen.")

func bounds_in(model: Node3D, part: MeshInstance3D) -> AABB:
	return (model.global_transform.affine_inverse() * part.global_transform) * part.get_aabb()

func check(condition: bool, failure: String) -> bool:
	if not condition:
		printerr(failure)
		quit(1)
	return condition

func check_carrier_visibility(game, parked: Node3D) -> bool:
	var job = game.container_jobs
	var part: GeometryInstance3D
	for piece in job.cargo.find_children("*", "GeometryInstance3D", true, false):
		if piece.layers and piece.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_ON:
			part = piece
			break
	assert(part != null)
	var layers := part.layers
	part.layers = 5
	var original_camera: Vector3 = game.camera.global_position
	var limit_view: bool = game.limit_parked_vehicle_view
	var limit_shadow: bool = game.limit_parked_vehicle_shadows
	game.limit_parked_vehicle_view = true
	game.limit_parked_vehicle_shadows = true
	parked.show()
	game.walker.show()
	game._refresh_ui()
	game.camera.global_position = parked.global_position + Vector3.RIGHT * 40
	game._update_parked_render_distance()
	game._update_parked_shadow_distance()
	game.camera.global_position = parked.global_position + Vector3.RIGHT * 90
	game._update_parked_render_distance()
	if not check(part.layers == 0 and part.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF,
			"Parked cargo should follow the distant truck"):
		return false
	for walking in [false, true, false]:
		game.walker.visible = walking
		parked.visible = walking
		game._refresh_ui()
		var expected_shadow := GeometryInstance3D.SHADOW_CASTING_SETTING_OFF if walking else GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		if not check(part.layers == (0 if walking else 5) and part.cast_shadow == expected_shadow
				and game.culled_parked_layers[parked].has(part) == walking
				and game.suppressed_parked_shadows[parked].has(part) == walking,
				"Cargo retained the wrong render layers or shadows after changing carrier"):
			return false
	game.camera.global_position = original_camera
	game.limit_parked_vehicle_view = limit_view
	game.limit_parked_vehicle_shadows = limit_shadow
	game._update_parked_render_distance()
	game._update_parked_shadow_distance()
	part.layers = layers
	return true
