extends SceneTree

func _initialize() -> void:
	verify.call_deferred()

func verify() -> void:
	var game = preload("res://main.tscn").instantiate()
	root.add_child(game)
	game._start_game()
	var aids: Array[Dictionary] = []
	for item: Dictionary in game.walker_data:
		if item.get("pushing", false):
			aids.append(item)
	if aids.size() != 2 or not check_wheels(game, aids):
		quit(1)
		return
	check_wheel_audio(game, aids)
	check_pivot_audio(game.vehicle_audio)
	print("The stroller and rollator each rolled on all four wheels in both directions.")
	if not check_rollator_turn(game, aids) or not check_stroller_crossing(game, aids):
		quit(1)
		return
	if not await check_dropped_kerb(game, aids):
		quit(1)
		return
	game._finish_quit(false)

func check_dish(pivot: Node3D) -> bool:
	var parts := pivot.find_children("Wheel dish*", "MeshInstance3D", false, false)
	if parts.size() != 1:
		return false
	var dish := parts[0] as MeshInstance3D
	if not dish.visible or dish.position.length() > .0001 or dish.mesh.get_surface_count() != 1:
		return false
	# Count the actual spokes across a circle between the hub and rim.
	var shell := TriangleMesh.new()
	if not shell.create_from_faces(dish.transform * dish.mesh.get_faces()):
		return false
	var radius := float(pivot.get_meta("radius")) * .5
	var previous := false
	var spokes := 0
	for i in 181:
		var angle := TAU * (i % 180) / 180.0
		var point := Vector3(.1, cos(angle) * radius, sin(angle) * radius)
		var filled := not shell.intersect_ray(point, Vector3.LEFT).is_empty()
		if i > 0 and filled and not previous:
			spokes += 1
		previous = filled
	return spokes == 5

func check_wheels(game: Node3D, aids: Array[Dictionary]) -> bool:
	var directions := [{}, {}]
	for item in aids:
		if item.wheels.size() != 4:
			printerr(item.actor.name, " needs four wheel pivots")
			return false
		var solid: bool = item.actor.find_child("Shopping bag", true, false) != null
		if solid and not check_rollator_bag(item.actor):
			return false
		if item.has("stroller") and not check_push_bar(item):
			return false
		var grip: Vector3 = item.actor.get_meta("aid_right_grip")
		var arms: Array = item.actor.get_meta("arms")
		for side in 2:
			var target: Vector3 = item.actor.to_global(grip * Vector3(-1 if side == 0 else 1, 1, 1))
			if arms[side].get_child(1).global_position.distance_to(target) > .02:
				printerr(item.actor.name, " must hold both handles before walking")
				return false
		for pivot: Node3D in item.wheels:
			if not check_dish(pivot):
				printerr(item.actor.name, " needs five spokes attached to each wheel pivot")
				return false
			var tyre := pivot.find_child("Tyre*", false, false) as MeshInstance3D
			var finish := tyre.get_active_material(0) as ShaderMaterial if tyre != null else null
			if finish == null or finish.get_shader_parameter("solid_wheel") != solid \
					or pivot.has_node("Valve stem") == solid:
				printerr(item.actor.name, " has the wrong tyre finish or valve placement")
				return false
		var x: float = item.actor.position.x
		item.stretch = Vector2(x - .5, x + .5)
	for step in 90:
		var positions: Array[float] = []
		var poses: Array = []
		for item in aids:
			positions.append(item.actor.position.x)
			poses.append(item.wheels.map(func(wheel: Node3D): return wheel.basis))
		game._update_pedestrians(.1)
		for index in aids.size():
			var item := aids[index]
			var travel: float = item.actor.position.x - positions[index]
			assert(absf(item.get("roll_speed", 0.0) - absf(travel) / .1) < .001)
			if absf(travel) > .005:
				directions[index][signf(travel)] = true
			for i in item.wheels.size():
				var wheel: Node3D = item.wheels[i]
				var angle := -absf(travel) / float(wheel.get_meta("radius"))
				if not wheel.basis.is_equal_approx(poses[index][i] * Basis(Vector3.RIGHT, angle)):
					printerr(item.actor.name, " wheel ", i, " did not follow walking distance")
					return false
	for index in aids.size():
		if directions[index].size() != 2:
			printerr(aids[index].actor.name, " did not walk both ways")
			return false
	return true

func check_rollator_bag(person: Node3D) -> bool:
	for label in ["Shopping bag", "Shopping bag flap", "Rounded pocket panel"]:
		var part := person.find_child(label, true, false) as MeshInstance3D
		var cloth := part.get_active_material(0) as StandardMaterial3D if part else null
		if not cloth or not cloth.detail_enabled or not cloth.detail_normal:
			printerr("Missing woven rollator surface on ", label)
			return false
	var teeth := person.find_child("Zipper teeth", true, false) as MeshInstance3D
	if not teeth or teeth.mesh.get_surface_count() != 1:
		printerr("Both zipper rows should share one exported surface")
		return false
	var faces := teeth.mesh.get_faces()
	var front := 0
	for vertex in faces:
		if (teeth.transform * vertex).z < -.8:
			front += 1
	# Each tooth is a closed box, twelve triangles with three corners each.
	if front != 31 * 36 or faces.size() - front != 27 * 36:
		printerr("Incomplete zipper rows on the rollator")
		return false
	return true

func check_push_bar(item: Dictionary) -> bool:
	var person: Node3D = item.actor
	var bar := item.stroller.find_child("Stroller push bar", true, false) as MeshInstance3D
	if not bar:
		printerr("Missing push bar")
		return false
	var local: Transform3D = item.stroller.global_transform.affine_inverse()
	var bounds := local * bar.global_transform * bar.get_aabb()
	var centre := bounds.get_center()
	var radius := bounds.size.y * .5
	for hand: MeshInstance3D in person.get_meta("gait").palms:
		var pose := local * hand.global_transform
		# Sample the thumb and four finger lanes across the gripping hand.
		var lanes := [-.046, -.026, -.006, .014, .034]
		var nearest := [INF, INF, INF, INF, INF]
		for vertex: Vector3 in hand.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
			var point := pose * vertex - centre
			var gap := Vector2(point.y, point.z).length() - radius
			if gap < -.004 or absf(point.x) > bounds.size.x * .5:
				printerr("Hand penetrates or overhangs the push bar at ", point, " gap ", gap)
				return false
			for i in lanes.size():
				if absf(vertex.z - lanes[i]) < .008:
					nearest[i] = minf(nearest[i], gap)
		if nearest.max() > .004:
			printerr("Fingers do not close around push bar: ", nearest)
			return false
	return true

func check_stroller_crossing(game: Node3D, aids: Array[Dictionary]) -> bool:
	var stroller: Dictionary = aids.filter(func(item: Dictionary) -> bool:
		return String(item.actor.name).contains("pushchair"))[0]
	var person: Node3D = stroller.actor
	var crossing_x: float = game.tram.EAST
	person.position.x = crossing_x - 9.2
	person.position.z = 2.35
	person.rotation.y = -PI * .5
	stroller.direction = 1.0
	stroller.stretch = Vector2(crossing_x - 9.2, crossing_x - 5.0)
	game.ambulance.hide()
	game.street_signals.phase = 3
	var front_wheels: Array = stroller.wheels.duplicate()
	front_wheels.sort_custom(func(a: Node3D, b: Node3D) -> bool:
		return person.to_local(a.global_position).z < person.to_local(b.global_position).z)
	front_wheels.resize(2)
	var first_ground := INF
	var last_ground := -INF
	var largest_error := 0.0
	for tick in 170:
		game._update_pedestrians(.05)
		if tick % 10 == 0 and not check_push_bar(stroller):
			return false
		for wheel: Node3D in front_wheels:
			var point := wheel.global_position
			var ground: float = game._foot_height(point.x, point.z)
			var radius := float(wheel.get_meta("radius")) * wheel.global_basis.y.length()
			first_ground = minf(first_ground, ground)
			last_ground = maxf(last_ground, ground)
			largest_error = maxf(largest_error, absf(point.y - radius - ground))
		if person.position.x >= crossing_x - 5.2:
			break
	if person.position.x < crossing_x - 5.2 or last_ground - first_ground < .03:
		printerr("The stroller did not traverse both heights of the crossing: ", person.position, ", ", first_ground, ", ", last_ground)
		return false
	if largest_error > .01:
		printerr("Stroller front wheel lost ground contact by %.3f m" % largest_error)
		return false
	print("Stroller front wheel maximum gap or penetration at the crossing: %.3f m" % largest_error)
	return true

func check_dropped_kerb(game: Node3D, aids: Array[Dictionary]) -> bool:
	var stroller: Dictionary = aids.filter(func(item: Dictionary) -> bool:
		return item.has("stroller"))[0]
	var person: Node3D = stroller.actor
	var driveway_x: float = game.WORKSHOP_PLOT.x + float(game.WORKSHOP_SHUTTER_X[0])
	person.position = Vector3(driveway_x, game._foot_height(driveway_x, -44.4), -44.4)
	person.rotation.y = PI
	stroller.quay_route = true
	stroller.direction = 1.0
	stroller.stretch = Vector2(-44.4, -41.0)
	game.traffic_data.clear()
	var capture := "--capture-kerb" in OS.get_cmdline_user_args() and DisplayServer.get_name() != "headless"
	var camera: Camera3D
	if capture:
		camera = Camera3D.new()
		game.add_child(camera)
		camera.current = true
		game.set_process(false)
	var captured := false
	var max_error := 0.0
	for tick in 90:
		game._update_pedestrians(.05)
		if tick % 10 == 0 and not check_push_bar(stroller):
			return false
		for wheel: Node3D in stroller.wheels:
			var center := wheel.global_position
			var radius := float(wheel.get_meta("radius")) * wheel.global_basis.y.length()
			max_error = maxf(max_error, absf(center.y - radius - game._foot_height(center.x, center.z)))
		if capture and not captured and person.position.z >= -43.6:
			camera.position = person.position + Vector3(3.0, 1.4, 2.6)
			camera.look_at(person.position + Vector3(0, .45, .55))
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_jpg(".cache/stroller-dropped-kerb.jpg")
			captured = true
		if person.position.z >= -41.2:
			break
	if person.position.z < -41.2 or max_error > .01:
		printerr("The stroller did not clear the workshop kerb with wheel contact: ", person.position, ", ", max_error)
		return false
	print("Workshop dropped kerb maximum wheel contact error: %.3f m" % max_error)
	return true

func check_rollator_contact(person: Node3D) -> bool:
	var local := person.global_transform.affine_inverse()
	var gait = person.get_meta("gait")
	for i in 2:
		var side := 2 * i - 1
		var grip := person.find_child("Contoured rollator grip %d" % side, true, false) as MeshInstance3D
		if not grip:
			printerr("Missing rollator grip on side ", side)
			return false
		# Measure the cross section at the palm, independently of the wrist target.
		var grip_pose := local * grip.global_transform
		var section := AABB()
		var found := false
		for vertex: Vector3 in grip.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
			var point := grip_pose * vertex
			if absf(point.z + .423) < .003:
				section = section.expand(point) if found else AABB(point, Vector3.ZERO)
				found = true
		if not found or absf(section.size.x - .033) > .002:
			printerr("Unexpected rollator grip section ", section)
			return false
		var palm: Transform3D = local * gait.palms[i].global_transform
		var contact := palm * Vector3(-.031, -.035, 0)
		if contact.distance_to(section.get_center()) > .004:
			printerr("Finger curl missed the rollator handle ", contact, " ", section)
			return false
		# Sleeve.obj ends at local Y -0.350, Z -0.025 on the forearm.
		var arm: Node3D = gait.arms[i]
		var elbow: Vector3 = Vector3.DOWN * gait.UPPER_ARM
		var rest_cuff: Vector3 = arm.get_child(0).position + Vector3(0, -.350, -.025)
		var bend: Quaternion = gait.elbows[i].get_bone_pose_rotation(1)
		var cuff := arm.transform * (elbow + bend * (rest_cuff - elbow))
		if cuff.distance_to(palm * Vector3(0, .042, 0)) > .005:
			printerr("Rollator wrist separated from sleeve")
			return false
		var forearm := (arm.transform * elbow - cuff).normalized()
		if absf((arm.transform * elbow).x) > .34:
			printerr("Rollator elbow flares away from the handle")
			return false
		if forearm.dot(palm.basis.y.normalized()) < .75:
			printerr("Rollator wrist bends out through the sleeve")
			return false
	return true

func check_rollator_turn(game: Node3D, aids: Array[Dictionary]) -> bool:
	var rollator: Dictionary = aids.filter(func(item: Dictionary) -> bool:
		return String(item.actor.name).contains("rollator"))[0]
	var person: Node3D = rollator.actor
	person.position.x = 22.0
	person.rotation.y = PI * .5
	rollator.direction = -1.0
	rollator.stretch = Vector2(21.6, 23.0)
	game.ambulance.hide()
	var gait = person.get_meta("gait")
	var grip: Vector3 = person.get_meta("aid_right_grip")
	var wheel_offsets: Array[Vector3] = []
	for wheel: Node3D in rollator.wheels:
		wheel_offsets.append(person.to_local(wheel.global_position))
	var turn_samples := 0
	var max_grip_error := 0.0
	var handle_pitch := Basis(Vector3.RIGHT, -atan2(.011, .15))
	for tick in 100:
		var heading := person.rotation.y
		game._update_pedestrians(.05)
		if absf(angle_difference(heading, person.rotation.y)) > .01:
			turn_samples += 1
			if not check_rollator_contact(person):
				return false
			for i in rollator.wheels.size():
				var wheel: Node3D = rollator.wheels[i]
				if wheel.global_position.distance_to(person.to_global(wheel_offsets[i])) > .002:
					printerr("A rollator wheel drifted away from the turn")
					return false
			for i in 2:
				var handle := grip * Vector3(-1 if i == 0 else 1, 1, 1)
				max_grip_error = maxf(max_grip_error, gait.palms[i].global_position.distance_to(person.to_global(handle)))
				var expected: Basis = person.global_basis * handle_pitch * gait.palm_rest[i].basis
				if not gait.palms[i].global_basis.is_equal_approx(expected):
					printerr("Rollator hand lost the handle angle during the turn")
					return false
		if turn_samples > 0 and person.position.x > 22.2:
			break
	if turn_samples < 10 or person.position.x <= 22.2 or max_grip_error > .02:
		printerr("Rollator turn incomplete, samples: ", turn_samples, ", x: ", person.position.x, ", grip error: ", max_grip_error)
		return false
	print("Rollator completed the pavement turn across %d turning frames (grip error %.3f m)." % [turn_samples, max_grip_error])
	return true

func check_wheel_audio(game, aids: Array[Dictionary]) -> void:
	var audio = game.vehicle_audio
	for item in aids:
		var point: Vector3 = item.actor.global_position
		item.roll_speed = item.speed
		audio._update_walking_aids(point, true)
		var sound: AudioStreamPlayer3D = item.roll_audio
		assert(sound.playing and sound.get_parent() == item.actor)
		var center := Vector3.ZERO
		for wheel: Node3D in item.wheels:
			center += wheel.global_position
		assert(sound.global_position.is_equal_approx(center / 4.0))
		assert(sound.stream.loop_mode == AudioStreamWAV.LOOP_FORWARD)
		assert(is_equal_approx(sound.pitch_scale, 1.0))
		var full := sound.volume_db
		item.roll_speed = item.speed * .7
		audio._update_walking_aids(point, true)
		assert(is_equal_approx(sound.pitch_scale, .7) and sound.volume_db < full)
		audio._update_walking_aids(point, true)
		assert(not sound.playing)
		item.roll_speed = item.speed
		audio._update_walking_aids(point + Vector3.RIGHT * 15, true)
		assert(not sound.playing)
		item.roll_speed = item.speed
		audio._update_walking_aids(point, true)
		assert(sound.playing)
		audio._update_walking_aids(point, false)
		assert(not sound.playing)
	assert(aids[0].roll_audio.stream != aids[1].roll_audio.stream)
	print("Two distinct rolling loops follow speed, stops, distance and pause.")

func check_pivot_audio(audio) -> void:
	# Two rear wheels and two casters, alternating left and right assemblies.
	var actor := Node3D.new()
	root.add_child(actor)
	var wheels: Array[Node3D] = []
	for side in [-1, 1]:
		for z in [0.0, -.374]:
			var wheel := Node3D.new()
			actor.add_child(wheel)
			wheel.position = Vector3(.272 * side, .2, z)
			wheels.append(wheel)
	var item := {"actor": actor, "chair": {"wheels": wheels}}
	audio.walking_aids.append(item)
	for turn in [-.1, .1]:
		audio.wheelchair_travel(item, 0.0, turn, .05)
		assert(is_equal_approx(item.roll_speed, .544))
		audio._update_walking_aids(Vector3.ZERO, true)
		assert(item.roll_audio.playing and item.roll_audio.stream == audio.loop("res://audio/wheelchair_roll.wav"))
	audio.wheelchair_travel(item, .056, 0, .05)
	audio._update_walking_aids(Vector3.ZERO, true)
	assert(is_equal_approx(item.roll_audio.pitch_scale, 1.0))
	audio.wheelchair_travel(item, 0, 0, .05)
	audio._update_walking_aids(Vector3.ZERO, true)
	assert(not item.roll_audio.playing)
	audio.walking_aids.erase(item)
	actor.free()
