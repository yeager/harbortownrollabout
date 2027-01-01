extends SceneTree

func _initialize() -> void:
	verify.call_deferred()

func _hits_shell(faces: PackedVector3Array, start: Vector3, end: Vector3) -> bool:
	for i in range(0, faces.size(), 3):
		if Geometry3D.segment_intersects_triangle(start, end, faces[i], faces[i+1], faces[i+2]) != null:
			return true
	return false

func _check_enamel(vehicle: Node3D) -> void:
	for label in ["Cab roof", "Hopper lid", "Rear discharge hatch"]:
		var panel := vehicle.get_node(label) as MeshInstance3D
		var paint := panel.material_override as StandardMaterial3D
		assert(paint.roughness_texture and paint.detail_normal)
		assert(paint.roughness_texture_channel == BaseMaterial3D.TEXTURE_CHANNEL_GREEN)
		var arrays := panel.mesh.surface_get_arrays(0)
		var points: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var uv: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV]
		assert(uv.size() == points.size() and uv.size() > 0)
		for i in points.size():
			var projected := Vector2(points[i].x, points[i].z) * paint.uv2_scale.x
			assert(uv[i].is_equal_approx(projected), label + " roughness must follow the paint grain")

func _check_hopper(vehicle: Node3D) -> void:
	var hopper := vehicle.get_node("Tapered collection hopper") as MeshInstance3D
	var faces := hopper.mesh.get_faces()
	var gasket := vehicle.get_node("Discharge door gasket") as MeshInstance3D
	var seat := gasket.mesh.get_aabb().position.y
	var checks := 0
	for point in gasket.mesh.get_faces():
		if is_equal_approx(point.y, seat):
			var start := gasket.transform * point
			assert(_hits_shell(faces, start, start + Vector3.BACK * .2), "Hatch gasket misses the hopper")
			checks += 1
	assert(checks > 0)
	var stripe := vehicle.get_node("Municipal stripe") as MeshInstance3D
	var half := stripe.mesh.get_aabb().size * .5
	for y in [-half.y, half.y]:
		for z in [-half.z, half.z]:
			var edge := stripe.transform * Vector3(0, y, z)
			assert(_hits_shell(faces, edge - Vector3.RIGHT * half.x, edge + Vector3.RIGHT * half.x))

func verify() -> void:
	var game = preload("res://main.tscn").instantiate()
	root.add_child(game)
	while not is_instance_valid(game.start_button):
		await process_frame
	game.set_process(false)
	var sweeper = game.street_sweeper
	_check_hopper(sweeper.vehicle)
	_check_enamel(sweeper.vehicle)
	var beacon := sweeper.vehicle.get_node("Amber beacon") as MeshInstance3D
	if beacon == null or not beacon.mesh.get_aabb().size.is_equal_approx(Vector3(.18,.13,.18)):
		fail("The imported sweeper beacon must retain its modeled dimensions")
		return
	var patrol_driver := sweeper.vehicle.find_child("Driver", true, false) as Node3D
	var patrol_forward: Vector3 = (sweeper.vehicle.global_basis.inverse() * (-patrol_driver.global_basis.z)).normalized()
	if patrol_forward.dot(Vector3.FORWARD) < .99:
		fail("The patrol sweeper driver faces away from the brushes")
		return
	var patrol_wheel: Node3D = sweeper.vehicle.get_node("Steering wheel")
	if sweeper.patrol_knuckles.size() != 2:
		fail("The patrol sweeper must have two steerable front wheels")
		return
	for turn in [.4, -.4]:
		sweeper._pose_patrol_steering(turn, 1.0)
		for joint: Node3D in sweeper.patrol_knuckles:
			if not is_equal_approx(joint.rotation.y, -turn):
				fail("The patrol sweeper front wheels must follow steering")
				return
		for shoulder: Node3D in patrol_driver.get_meta("arms"):
			var palm: Node3D = shoulder.get_node("Hand")
			var grip: Vector3 = patrol_wheel.to_global(Vector3(signf(shoulder.position.x) * .147, 0, 0))
			if palm.to_global(game.PALM_GRIP).distance_to(grip) >= .02:
				fail("The patrol sweeper hands must follow the rotating wheel")
				return
	sweeper._pose_patrol_steering(0.0, 1.0)
	for shoulder: Node3D in patrol_driver.get_meta("arms"):
		var palm: Node3D = shoulder.get_node("Hand")
		var rim_grip: Vector3 = patrol_wheel.to_global(Vector3(signf(shoulder.position.x) * .147, 0, 0))
		if palm.to_global(game.PALM_GRIP).distance_to(rim_grip) > .02:
			fail("The patrol sweeper driver must hold both sides of the steering rim")
			return
	game.vehicle_audio._update_patrol_brush(sweeper, true)
	var wheel_rest: Array[Transform3D] = []
	var checked_car := false
	for wheel in sweeper.wheels:
		wheel_rest.append(wheel.transform)

	# Put a pedestrian on the machine's approach before running the circuit.
	var walker: Node3D = game.walker
	var original_pose := walker.transform
	var was_visible := walker.visible
	var approach: Vector3 = sweeper.route.sample_baked(2.0)
	walker.position = approach
	walker.show()
	sweeper.advance(.1)
	if sweeper.distance > .001:
		fail("The sweeper did not yield to a pedestrian")
		return
	walker.transform = original_pose
	walker.visible = was_visible

	sweeper.advance(.1)
	game.vehicle_audio._update_patrol_brush(sweeper, true)
	assert(game.vehicle_audio.patrol_brush_audio.playing)
	var middle: Vector3 = (sweeper.brushes[0].global_position + sweeper.brushes[1].global_position) * .5
	assert(game.vehicle_audio.patrol_brush_audio.global_position.is_equal_approx(middle))
	game.vehicle_audio._update_patrol_brush(sweeper, true)
	assert(not game.vehicle_audio.patrol_brush_audio.playing)
	if sweeper.brushes[0].rotation.y <= 0.0 or sweeper.brushes[1].rotation.y >= 0.0:
		fail("Front brushes must counter-rotate when the machine moves")
		return
	for i in sweeper.wheels.size():
		if sweeper.wheels[i].transform == wheel_rest[i]:
			fail("A sweeper wheel did not roll")
			return

	var original_listener: Vector3 = game.listener.global_position
	game.mode = "playing"
	game.listener.global_position = sweeper.vehicle.global_position + Vector3.RIGHT * 5.0
	game.vehicle_audio.update(game, .1)
	assert(not sweeper.vehicle.has_meta("special_motor_player"), "A sweeper that has yet to move needs no motor player")
	sweeper.advance(.1)
	game.vehicle_audio.update(game, .1)
	var motor: AudioStreamPlayer3D = sweeper.vehicle.get_meta("special_motor_player")
	assert(motor.playing and motor.stream == game.vehicle_audio.loop("res://audio/street_sweeper_recorded_engine.wav"))
	game.vehicle_audio.update(game, .1)
	assert(not motor.playing, "The stopped sweeper must stop its recorded rolling motor")
	game.listener.global_position += Vector3.RIGHT * 100.0
	sweeper.advance(.1)
	game.vehicle_audio.update(game, .1)
	assert(not motor.playing, "A distant sweeper must not play its motor")
	game.listener.global_position = sweeper.vehicle.global_position + Vector3.RIGHT * 5.0
	sweeper.advance(.1)
	game.vehicle_audio.update(game, .1)
	assert(motor.playing)
	assert(sweeper.debris.size() == 44 and sweeper.job_leaves.size() == 12)
	var leaf_finish := sweeper.debris[0].material_override as ShaderMaterial
	assert(leaf_finish.shader == preload("res://environment/birch_leaf.gdshader"))
	for leaf: MeshInstance3D in sweeper.debris + sweeper.job_leaves:
		var arrays := leaf.mesh.surface_get_arrays(0)
		var coords: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV]
		var points: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var colors: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
		assert(coords.size() == leaf.mesh.get_faces().size())
		var lods: Array = (leaf.mesh as ArrayMesh)._get_surfaces()[0].lods
		assert(lods.size() == 2 and is_equal_approx(lods[0], .0035))
		var packed: PackedByteArray = lods[1]
		assert(packed.size() == points.size() / 66 * 8 * 3 * 2)
		for i in range(0, packed.size(), 48):
			for j in range(0, 48, 2):
				assert(packed.decode_u16(i + j) / 66 == i / 48)
		var blades: Array[Vector3] = []
		for base in range(0, coords.size(), 66):
			assert(coords[base].is_equal_approx(Vector2(.005, 0)))
			assert(coords[base + 31].is_equal_approx(Vector2(.50, 0)))
			for vertex in range(60):
				assert(colors[base + vertex].a == colors[base].a)
			for stem in range(60, 66):
				assert(coords[base + stem].x < -.32)
			# Circumscribed discs include the stalk and curled margins.
			var centre := Vector2(points[base].x, points[base].z)
			var radius := 0.0
			for vertex in range(66):
				var pt := points[base + vertex]
				radius = maxf(radius, centre.distance_to(Vector2(pt.x, pt.z)))
			for other in blades:
				assert(centre.distance_to(Vector2(other.x, other.y)) > radius + other.z)
			blades.append(Vector3(centre.x, centre.y, radius))
	for pile: MeshInstance3D in sweeper.job_leaves:
		assert(pile.mesh.get_surface_count() == 1 and pile.get_child_count() == 0)
		assert(pile.mesh.get_faces().size() == 6 * 22 * 3)
		assert(pile.material_override == sweeper.debris[0].material_override)
		assert(pile.get_aabb().position.y >= -.014, "The pile must stay above the service path")
	for blade: MeshInstance3D in sweeper.debris:
		assert(blade.mesh.get_faces().size() == 22 * 3)
		assert(blade.mesh.surface_get_arrays(0)[Mesh.ARRAY_COLOR] != null)
	var loose: Node3D = sweeper.debris[0]
	var saved_leaf := loose.global_transform
	loose.global_position = sweeper.brushes[0].global_position - Vector3.UP * sweeper.BRUSH_GROUND_OFFSET
	loose.show()
	sweeper.sweep_leaves(sweeper.brushes)
	var rustle: AudioStreamPlayer3D = game.vehicle_audio.leaf_rustle
	assert(rustle.playing and rustle.global_position.is_equal_approx(loose.global_position))
	assert(not loose.visible and rustle.pitch_scale > 1.2)
	loose.show()
	var alternate: Array[Node3D] = []
	sweeper.sweep_leaves(alternate)
	assert(loose.visible, "No brush may reuse the previous contact")
	alternate.append(sweeper.brushes[1])
	sweeper.sweep_leaves(alternate)
	assert(loose.visible, "The opposite brush must miss this leaf")
	alternate[0] = sweeper.brushes[0]
	sweeper.sweep_leaves(alternate)
	assert(not loose.visible, "Replacing a brush must refresh its contact")
	game._toggle_pause()
	assert(not rustle.playing)
	loose.global_transform = saved_leaf
	loose.show()
	assert(not motor.playing, "Pause must silence the automatic sweeper")
	game._toggle_pause()
	game.listener.global_position = original_listener
	game.mode = "menu"

	var straddled_curb := false
	var suction_supports: Array[Node3D] = sweeper.vehicle.get_meta("suction_supports")
	if suction_supports.size() != 2:
		fail("The suction nozzle must have two support wheels")
		return
	var suction_roller: Node3D = suction_supports[0].get_meta("roller")
	var suction_roll_start := suction_roller.rotation.x
	var brushes_straddled_curb := false
	while sweeper.distance + .1 * sweeper.SPEED < sweeper.route.get_baked_length():
		var previous: float = sweeper.distance
		sweeper.advance(.1)
		if sweeper.distance <= previous:
			fail("The sweeper could not complete its block under clear conditions")
			return
		var lowest := INF
		var highest := -INF
		for wheel: Node3D in sweeper.wheels:
			var hub := wheel.global_position
			var ground: float = game._surface_height(hub.x, hub.z)
			if absf(hub.y - float(wheel.get_meta("radius")) - ground) > .001:
				fail("A sweeper wheel lost contact with the crossing surface")
				return
			lowest = minf(lowest, ground)
			highest = maxf(highest, ground)
		straddled_curb = straddled_curb or highest - lowest > .06
		for support in suction_supports:
			var roller: Node3D = support.get_meta("roller")
			var hub := roller.global_position
			var ground: float = game._surface_height(hub.x, hub.z)
			if absf(hub.y - ground - sweeper.SUCTION_CASTER_RADIUS) > .001:
				fail("A suction caster lost contact over the curb")
				return
		var brush_heights: Array[float] = []
		for brush: Node3D in sweeper.brushes:
			var hub := brush.global_position
			var ground: float = game._surface_height(hub.x, hub.z)
			if absf(hub.y - ground - sweeper.BRUSH_GROUND_OFFSET) > .001:
				fail("A brush did not follow its own surface height")
				return
			var arm: Node3D = brush.get_meta("swing_arm")
			var carrier: Node3D = brush.get_meta("motor_carrier")
			var lift: Node3D = brush.get_meta("lift_cylinder")
			var spindle := brush.position + Vector3.UP * .109
			if not carrier.position.is_equal_approx(brush.position) \
					or not (arm.transform * Vector3.FORWARD).is_equal_approx(spindle) \
					or not (lift.transform * Vector3.UP).is_equal_approx(arm.position.lerp(spindle,.60)):
				fail("The brush arm and lift cylinder must stay attached when crossing a curb")
				return
			var hoses: Array[MultiMeshInstance3D] = carrier.get_meta("service_hoses")
			if hoses.size() != 3 or not carrier.has_node("Brass water nozzle"):
				fail("Each brush needs two hydraulic hoses and a water line to its nozzle")
				return
			# The headless rendering backend does not retain MultiMesh transforms.
			if DisplayServer.get_name() != "headless":
				for hose in hoses:
					var first := hose.multimesh.get_instance_transform(0)
					var last := hose.multimesh.get_instance_transform(hose.multimesh.instance_count - 1)
					var inlet: Vector3 = hose.get_meta("inlet")
					var outlet: Vector3 = carrier.position + Vector3(hose.get_meta("outlet"))
					if (first * (Vector3.DOWN * .5)).distance_to(inlet) > .003 \
							or (last * (Vector3.UP * .5)).distance_to(outlet) > .003:
						fail("The brush service hose must stay seated in both fittings over the curb")
						return
			brush_heights.append(ground)
		brushes_straddled_curb = brushes_straddled_curb or absf(brush_heights[0] - brush_heights[1]) > .06
		var shell: AABB = sweeper.vehicle.global_transform * AABB(Vector3(-.8, .03, -1.88), Vector3(1.6, 2.25, 3.55))
		for solid in game.roadside_solids:
			if shell.intersects(solid):
				fail("Sweeper body intersects a fixed obstacle at %s: %s" % [sweeper.vehicle.position, solid])
				return
		if previous > sweeper.route.get_baked_length() * .65 and not checked_car:
			checked_car = true
			var car: Node3D = game.ambulance
			var car_pose := car.transform
			var car_was_visible := car.visible
			var position: Vector3 = sweeper.route.sample_baked(sweeper.distance + 3.35)
			car.position = position
			car.rotation.y = PI * .5
			car.show()
			var stopped_at: float = sweeper.distance
			sweeper.advance(.1)
			if not is_equal_approx(sweeper.distance, stopped_at):
				fail("The sweeper did not yield to the body of a car ahead")
				return
			car.transform = car_pose
			car.visible = car_was_visible
			sweeper.advance(.1)
			if sweeper.distance <= stopped_at:
				fail("The sweeper did not resume after the car left")
				return
	if is_equal_approx(suction_roller.rotation.x, suction_roll_start):
		fail("The suction support wheels did not roll")
		return
	if not straddled_curb or not brushes_straddled_curb:
		fail("The route did not test wheels and brushes on both levels of the curb")
		return
	var cleaned := [0, 0]
	for leaf in sweeper.debris:
		if not leaf.visible:
			var lane := 0 if leaf.position.z > (sweeper.ROAD_Z + sweeper.WALK_Z) * .5 else 1
			cleaned[lane] += 1
	if not checked_car or cleaned != [22, 22]:
		fail("Expected a complete pass on both surfaces, swept %s" % [cleaned])
		return
	if not check_following_traffic(game, sweeper):
		return
	print("Sweeper yielded, rolled all four wheels and cleared 22 leaves per surface. Following traffic stopped and resumed.")
	if not check_player_job(game, sweeper):
		return
	# Let queued light/resource changes reach the graphical renderer before teardown.
	if DisplayServer.get_name() != "headless":
		await process_frame
		await RenderingServer.frame_post_draw
	game._finish_quit(false)

func check_following_traffic(game: Node3D, sweeper: Node3D) -> bool:
	var length: float = sweeper.route.get_baked_length()
	sweeper.distance = length * .75
	sweeper._place()
	var center: Vector3 = sweeper.vehicle.position
	game.ambulance.hide()
	var car: Dictionary = game.traffic_data[1]
	var route := Curve3D.new()
	route.add_point(center + Vector3.RIGHT * 12.0)
	route.add_point(center + Vector3.LEFT * 15.0)
	car.route = route
	car.distance = 0.0
	car.speed = 5.0
	game._place_traffic(car)
	for frame in range(600):
		game._update_traffic(1.0 / 60.0)
		if car.actor.position.x <= center.x + 1.85 + car.length:
			fail("Traffic drove into the rear of the sweeper")
			return false
	var stop_distance: float = car.distance
	if stop_distance < 3.0 or car.speed > .12:
		fail("The following car did not approach and stop behind the sweeper")
		return false
	sweeper.distance = length * .25
	sweeper._place()
	for frame in range(240):
		game._update_traffic(1.0 / 60.0)
	if car.distance <= stop_distance + 2.0:
		fail("The car did not resume after the sweeper left the lane")
		return false
	return true

func fail(message: String) -> void:
	push_error(message)
	quit(1)


func check_player_job(game: Node3D, sweeper: Node3D) -> bool:
	game._on_vehicle_selected(game.SWEEPER)
	game._start_game()
	var player_forward: Vector3 = (game.vehicle_model.global_basis.inverse() * (-game.road_driver.global_basis.z)).normalized()
	if player_forward.dot(Vector3.FORWARD) < .99:
		fail("The playable sweeper driver faces away from the brushes")
		return false
	game.road_driver.show()
	game._pose_driver_arms()
	for shoulder: Node3D in game.road_driver.get_meta("arms"):
		var palm: Node3D = shoulder.get_node("Hand")
		var rim_grip: Vector3 = game.cabin_wheel.to_global(Vector3(signf(shoulder.position.x) * .147, 0, 0))
		if palm.to_global(game.PALM_GRIP).distance_to(rim_grip) > .02:
			fail("The playable sweeper driver must hold both sides of the steering rim")
			return false
	for lamps: Array in [game.driven_turn_signals.left, game.driven_turn_signals.right]:
		if lamps.size() != 2 or not lamps.all(func(lamp: Node3D) -> bool:
			var lens := String(lamp.get_parent().name)
			return lens.begins_with("Rear indicator lens") or lens.begins_with("Front amber indicator")
		):
			fail("Sweeper indicators must stay on the authored front and rear lenses")
			return false
	var optics: Array[Node] = game._high_beam_lenses(game.vehicle_model, game.SWEEPER)
	var shields: Array[Node] = game.vehicle_model.find_children("Worklight clear shield*", "MeshInstance3D", true, false)
	if optics.size() != 2 or shields.size() != 2 or game.player_high_beams.get_child_count() != 2:
		fail("Both sweeper lamps need a separate shield, emitter and beam")
		return false
	var cover_finish: Material = shields[0].material_override
	var unlit: Material = optics[0].get_active_material(0)
	game.player_high_beams.show()
	var lit: StandardMaterial3D = optics[0].get_active_material(0)
	if not lit.emission_enabled or shields[0].material_override != cover_finish:
		fail("Only the sweeper emitter should light up")
		return false
	game.player_high_beams.hide()
	if optics[0].get_active_material(0) != unlit:
		fail("The sweeper emitter must recover its original material")
		return false
	if not is_instance_valid(game.dash_speed) or game.dash_speed.text != tr("%d km/h") % 0:
		fail("The sweeper dashboard must show zero before setting off")
		return false
	var coins: int = game.wallet
	var points: int = game.delivery_points
	var zone := game.mission_marker.get_node("ArrivalZone") as MeshInstance3D
	assert(zone.is_visible_in_tree() and is_equal_approx(zone.scale.x, .65))
	assert(zone.mesh.get_faces().size() / 3 <= 1024)
	assert(not game.mission_marker.get_node("Mission beacon").visible)
	var receipt := "Leaves cleared."
	var receipts: int = game.phone.delivery_receipts.count(receipt)
	var previous := 0
	Input.action_press("ui_up", .4)
	for frame in 670:
		if frame == 45:
			game.sound_on = true
			var start: Vector3 = game.ambulance.global_position
			game._process(1.0 / 60.0)
			var travel: Vector3 = game.ambulance.global_position - start
			assert(game.vehicle_audio.brush_audio.playing)
			game.sound_on = false
			game.vehicle_audio.update(game, .016)
			assert(not game.vehicle_audio.brush_audio.playing)
			var speed_kmh := roundi(Vector2(travel.x,travel.z).length() * 216.0)
			if speed_kmh <= 0 or game.dash_speed.text != tr("%d km/h") % speed_kmh:
				Input.action_release("ui_up")
				fail("The sweeper dashboard must show speed measured from actual movement")
				return false
		else:
			game._drive(1.0 / 60.0)
		var count: int = sweeper.cleared_job_piles()
		if count != previous:
			var rustle: AudioStreamPlayer3D = game.vehicle_audio.leaf_rustle
			assert(rustle.playing and rustle.pitch_scale < 1.1)
			assert(rustle.global_position.is_equal_approx(sweeper.job_leaves[count-1].global_position))
			rustle.stop()
			if count < sweeper.JOB_LEAF_COUNT:
				var leaf: Node3D = sweeper.next_job_leaf()
				game._refresh_status()
				if not game.mission_marker.visible or game.mission_marker.global_position.distance_to(leaf.global_position) > .05 \
						or game.status_label.text != tr("%d of %d leaf piles swept") % [count, sweeper.JOB_LEAF_COUNT]:
					Input.action_release("ui_up")
					fail("The marker and count did not follow the remaining leaves")
					return false
			previous = count
		if count == sweeper.JOB_LEAF_COUNT:
			break
	# Keep driving past the final pile to check that completion pays only once.
	for frame in 60:
		game._drive(1.0 / 60.0)
	Input.action_release("ui_up")
	assert(not game.vehicle_audio.leaf_rustle.playing)
	if previous != sweeper.JOB_LEAF_COUNT or game.mission_marker.visible or game.wallet != coins + 15 \
			or game.delivery_points != points + 15 or game.phone.delivery_receipts.count(receipt) != receipts + 1 \
			or game.road_checkpoint.get("sweeper_job_cleared", 0) != sweeper.JOB_LEAF_MASK:
		fail("The player sweeper did not clear the path and receive one reward")
		return false
	print("Player sweeper: all twelve piles cleared, marker, checkpoint and single reward verified.")
	return true
