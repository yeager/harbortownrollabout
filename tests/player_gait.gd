extends SceneTree
## Check planted feet and upper-body motion on both playable characters.

func _initialize() -> void:
	call_deferred("check_gait")

func check_gait() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game._start_game()
	for alma in [true, false]:
		game.play_as_alma = alma
		game._apply_player_appearance()
		var figure: Node3D = game.walker
		var face: MeshInstance3D = figure.get_node("Face")
		var crown := (face.transform * face.get_aabb()).end.y
		var sole := INF
		for shoe: MeshInstance3D in figure.find_children("*", "MeshInstance3D", true, false):
			if shoe.mesh != preload("res://characters/Trainer.obj"):
				continue
			var local := figure.global_transform.affine_inverse() * shoe.global_transform
			for vertex: Vector3 in shoe.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
				sole = minf(sole, (local * vertex).y)
		var height := (crown - sole) * figure.scale.y
		assert(absf(height - (1.65 if alma else 1.75)) < .001, str("Standing height ", height))
		print("Standing sole to crown ", height, " Alma=", alma)
	game._change_seat()
	var player: Node3D = game.walker
	var axel_jog_lean := 0.0
	for alma in [false, true]:
		game.play_as_alma = alma
		game._apply_player_appearance()
		var min_shift := 1.0
		var max_shift := -1.0
		var heel_contact := false
		var toe_off := false
		for frame in 140:
			game._animate_steps(player, 1.4 / 60.0, 1.0 / 60.0)
			var gait = player.get_meta("gait")
			if absf(cos(TAU * gait.phase)) > .5 and gait.pelvis.rotation.y * gait.jacket.rotation.y >= 0:
				printerr("Pelvis and shoulders should counterrotate during walking")
				quit(1)
				return
			for shoulder: Node3D in gait.arms:
				if not is_equal_approx(shoulder.rotation.y, gait.jacket.rotation.y):
					printerr("Swinging arm did not turn with the shoulders")
					quit(1)
					return
			min_shift = minf(min_shift, gait.lateral_shift)
			max_shift = maxf(max_shift, gait.lateral_shift)
			for side in 2:
				var cycle := fposmod(gait.phase + side * .5, 1.0)
				if cycle >= gait.STANCE:
					continue
				var shoe: Node3D = gait.shoes[side]
				var ankle := player.to_local(shoe.global_position)
				if absf(ankle.x - gait.hip_centres[side]) > .001:
					printerr("Stance foot slipped sideways as weight shifted")
					quit(1)
					return
				var relative := player.global_basis.inverse() * shoe.global_basis
				var pitch := relative.get_euler().x
				heel_contact = heel_contact or (cycle < .13 and pitch > .10)
				toe_off = toe_off or (cycle > .35 and pitch < -.18)
				if cycle >= .13 and cycle <= .35 and absf(pitch) > .001:
					printerr("Support shoe tilted off the ground")
					quit(1)
					return
		var gait = player.get_meta("gait")
		if not heel_contact or not toe_off or min_shift > -.015 or max_shift < .015 or gait.elbows.size() != 2:
			printerr("Incomplete support transfer or elbow articulation")
			quit(1)
			return
		for frame in 90:
			game._animate_steps(player, 0.0, 1.0 / 60.0)
		if absf(gait.lateral_shift) > .001 or absf(gait.jacket.rotation.y) > .001:
			printerr("Player did not settle into a balanced standing pose")
			quit(1)
			return
		var terrain: Callable = gait.ground_height
		gait.ground_height = func(x: float, z: float) -> float:
			var local := player.to_local(Vector3(x, player.global_position.y, z))
			return player.global_position.y + (.12 if local.z < -.10 else 0.0)
		game._animate_steps(player, 0.0, 1.0 / 60.0)
		for shoe: Node3D in gait.shoes:
			var toe := shoe.to_global(Vector3(0, -gait.SOLE_HEIGHT, -.155))
			if absf(toe.y - player.global_position.y - .12) > .002:
				printerr("Toe did not rest on the higher tread")
				quit(1)
				return
		gait.ground_height = func(_x: float, _z: float) -> float: return player.global_position.y
		for frame in 90:
			game._animate_steps(player, 4.0 / 120.0, 1.0 / 120.0)
		if not alma:
			axel_jog_lean = gait.forward_lean
		elif absf(gait.forward_lean - axel_jog_lean) > .001:
			printerr("Character height changed the lean at the same jogging speed")
			quit(1)
			return
		for speed: float in [game.Gait.WALK_SPEED, game.Gait.RUN_SPEED]:
			var double_support := false
			var flight := false
			var measured_steps := 0
			var min_arm_gap := INF
			var max_arm_gap := -INF
			var elbow_total := 0.0
			for frame in 180:
				var previous_half := floori(gait.phase * 2.0)
				game._animate_steps(player, speed / 120.0, 1.0 / 120.0)
				if frame % 4 == 0 and not cuffs_clear_soles(gait):
					printerr("A trouser cuff passed through a shoe sole at ", speed, " m/s, Alma=", alma)
					quit(1)
					return
				if frame < 30: continue
				var arm_gap: float = gait.arms[0].rotation.x - gait.arms[1].rotation.x
				min_arm_gap = minf(min_arm_gap, arm_gap)
				max_arm_gap = maxf(max_arm_gap, arm_gap)
				elbow_total += gait.elbows[0].get_bone_pose_rotation(1).get_angle()
				if floori(gait.phase * 2.0) != previous_half:
					measured_steps += 1
				var contacts := 0
				for shoe: Node3D in gait.shoes:
					var heel := shoe.to_global(Vector3(0, -gait.SOLE_HEIGHT, .075))
					var toe := shoe.to_global(Vector3(0, -gait.SOLE_HEIGHT, -.155))
					if minf(heel.y, toe.y) <= player.global_position.y + .002:
						contacts += 1
				double_support = double_support or contacts == 2
				flight = flight or contacts == 0
			var average_elbow := elbow_total / 150.0
			var sprinting: bool = speed == game.Gait.RUN_SPEED
			var swing_limit := .95 if sprinting else .45
			if min_arm_gap > -swing_limit or max_arm_gap < swing_limit or (average_elbow > .7) != sprinting:
				printerr("Arm swing or elbow flex did not match the gait at ", speed, " m/s")
				quit(1)
				return
			if speed == game.Gait.WALK_SPEED and (measured_steps < 2 or measured_steps > 4):
				printerr("Unexpected walking cadence: ", measured_steps, " steps in 1.25 seconds")
				quit(1)
				return
			var hand_mesh: Mesh = gait.RUNNING_HAND if speed == game.Gait.RUN_SPEED else gait.RELAXED_HAND
			for palm: MeshInstance3D in gait.palms:
				if palm.mesh != hand_mesh:
					printerr("Hand did not change pose at ", speed, " m/s")
					quit(1)
					return
			if speed == game.Gait.RUN_SPEED:
				if gait.jacket.rotation.x > -.14:
					printerr("The torso did not lean forward during the sprint")
					quit(1)
					return
				print("Sprint contacts over 1.25 seconds: ", measured_steps, " Alma=", alma)
				if measured_steps < 4 or measured_steps > 7:
					printerr("Unexpected sprint cadence")
					quit(1)
					return
			if (speed == game.Gait.WALK_SPEED and (flight or not double_support)) or (speed == game.Gait.RUN_SPEED and not flight):
				printerr("Unexpected foot contact at ", speed, " m/s for Alma=", alma)
				quit(1)
				return
		var last_running_phase: float = gait.phase
		var sprint_elbow: float = gait.elbows[0].get_bone_pose_rotation(1).get_angle()
		game._animate_steps(player, 0.0, 1.0 / 120.0)
		var slowing_elbow: float = gait.elbows[0].get_bone_pose_rotation(1).get_angle()
		if gait.phase != last_running_phase or absf(slowing_elbow - sprint_elbow) > .18:
			printerr("An abrupt stop snapped the running pose or advanced the stride")
			quit(1)
			return
		for frame in 60:
			game._animate_steps(player, 0.0, 1.0 / 120.0)
		if absf(gait.elbows[0].get_bone_pose_rotation(1).get_angle() - .15) > .03:
			printerr("The arm did not relax after stopping")
			quit(1)
			return
		var origin := player.position
		game._animate_steps(player, -1.4 / 120.0, 1.0 / 120.0)
		if gait.travel_direction <= 0.0 or gait.travel_direction >= 1.0:
			printerr("Reversing direction should blend the stride across multiple frames")
			quit(1)
			return
		var samples := 0
		for frame in 150:
			var previous_phase: float = gait.phase
			var old_heel: Vector3 = gait.shoes[0].global_position
			var distance := 1.4 / 120.0
			player.global_position += player.global_basis.z.normalized() * distance
			game._animate_steps(player, -distance, 1.0 / 120.0)
			if frame > 30 and previous_phase > .14 and gait.phase < .34 and gait.phase > previous_phase:
				samples += 1
				if old_heel.distance_to(gait.shoes[0].global_position) > .001:
					printerr("Backward stance foot slid on flat ground")
					quit(1)
					return
		if samples < 5:
			printerr("Backward walk never reached mid-stance")
			quit(1)
			return
		player.position = origin
		gait.ground_height = terrain
	# Residual momentum after a turn should not advance a forward step.
	player.position = Vector3(26.8, game._foot_height(26.8, 40.1), 40.1)
	player.rotation.y = 0.0
	game.walking_velocity = Vector3.RIGHT
	var turn_gait = player.get_meta("gait")
	var start_phase: float = turn_gait.phase
	var start_x := player.position.x
	game._walk(1.0 / 60.0)
	if player.position.x <= start_x or not is_equal_approx(start_phase, turn_gait.phase):
		printerr("Sideways momentum after a turn was counted as a walking step")
		quit(1)
		return
	print("Axel and Alma transfer weight, maintain lateral foot placement and settle at rest.")
	var aids_tested := 0
	for item in game.walker_data:
		if not item.get("pushing", false):
			continue
		var person: Node3D = item.actor
		var grip: Vector3 = person.get_meta("aid_right_grip")
		for frame in 120:
			game._animate_steps(person, item.speed / 60.0, 1.0 / 60.0, true)
			var gait = person.get_meta("gait")
			for side in 2:
				var target := Vector3(-grip.x if side == 0 else grip.x, grip.y, grip.z)
				if person.to_local(gait.palms[side].global_position).distance_to(target) > .005:
					printerr("Hand slipped from the handle on ", person.name)
					quit(1)
					return
		aids_tested += 1
	if aids_tested < 2:
		printerr("Expected both the pushchair and the rollator")
		quit(1)
		return
	print("Pedestrian hands stayed within 5 mm of their grips.")
	if not check_footsteps(game, player):
		quit(1)
		return
	print("Footsteps varied on pavement and snow and grew louder on the transition to running.")
	if not check_quay_stairs(game, player):
		quit(1)
		return
	game._finish_quit()

func check_quay_stairs(game: Node, player: Node3D) -> bool:
	const LAST_TREAD_HEIGHT := -.45
	var z: float = game.FLOATING_DOCK_ACCESS_Z
	for alma in [false, true]:
		game.play_as_alma = alma
		game._apply_player_appearance()
		var gait = player.get_meta("gait")
		var touched_last_tread := false
		# A footstep need not land on every tread. Vary where the walk begins.
		for approach_x: float in [88.80, 89.05, 89.30]:
			player.position = Vector3(approach_x, game._foot_height(approach_x, z), z)
			player.rotation.y = PI * .5
			game.walking_velocity = Vector3.ZERO
			gait.phase = 0.0
			game._animate_steps(player, 0.0, 1.0 / 60.0)
			var reached_speed := false
			Input.action_press("ui_up")
			for frame in 340:
				game._walk(1.0 / 120.0)
				reached_speed = reached_speed or absf(game.walking_velocity.x) >= game.Gait.WALK_SPEED - .01
				for side in 2:
					if fposmod(gait.phase + side * .5, 1.0) >= gait.STANCE:
						continue
					var shoe: Node3D = gait.shoes[side]
					for sole_z: float in [-.155, .075]:
						var sole := shoe.to_global(Vector3(0, -gait.SOLE_HEIGHT, sole_z))
						var surface: float = game._pier_height(sole.x, sole.z)
						if is_equal_approx(surface, LAST_TREAD_HEIGHT) and absf(sole.y - surface) < .003:
							touched_last_tread = true
				if player.position.x < 86.0:
					break
			Input.action_release("ui_up")
			if not reached_speed or not is_equal_approx(player.position.y, -.505):
				printerr("The player did not walk at full speed down to the pontoon: ", player.position, ", Alma=", alma)
				return false
		if not touched_last_tread:
			printerr("No planted sole on the last quay tread in three approaches, Alma=", alma)
			return false
	print("Axel and Alma made sole contact on the final quay tread at full walking speed and reached the pontoon.")
	return true

func check_footsteps(game, player: Node3D) -> bool:
	player.position = Vector3(28, game._foot_height(28, 0), 0)
	for snow in [0.0, 1.0]:
		game.weather.snow = snow
		for speed in [1.5, 6.4]:
			var count := 0
			for frame in 180:
				var previous: AudioStream = game.footstep.stream
				game._animate_steps(player, speed / 60.0, 1.0 / 60.0)
				var current: AudioStream = game.footstep.stream
				if current == previous:
					continue
				var expected: Array = game.SNOW_STEPS if snow > 0.0 else game.DRY_STEPS
				var expected_db := -14.0 if speed < 2.0 else -10.0
				if current not in expected or not is_equal_approx(game.footstep.volume_db, expected_db):
					printerr("Unexpected footstep sample or volume at snow ", snow, " and speed ", speed)
					return false
				count += 1
			if count < 3:
				printerr("Too few footstep changes at snow ", snow, " and speed ", speed)
				return false
	game._play_footstep(true, 1.0)
	if not game.footstep.playing:
		return false
	game._toggle_pause()
	if game.footstep.playing:
		printerr("A footstep continued playing after pausing")
		return false
	game._toggle_pause()
	if game.footstep.playing:
		printerr("Resuming replayed the previous footstep")
		return false
	return true


func cuffs_clear_soles(gait: RefCounted) -> bool:
	for side in 2:
		var cloth: MeshInstance3D = gait.legs[side].get_child(0)
		var shoe: MeshInstance3D = gait.shoes[side]
		var rig: Skeleton3D = gait.knees[side]
		rig.force_update_all_bone_transforms()
		var shoe_space := shoe.global_transform.affine_inverse() * cloth.global_transform
		var bounds := shoe.get_aabb()
		var bind_transforms: Array[Transform3D] = []
		for bind in cloth.skin.get_bind_count():
			var pose := rig.get_bone_global_pose(cloth.skin.get_bind_bone(bind))
			bind_transforms.append(shoe_space * pose * cloth.skin.get_bind_pose(bind))
		for surface in cloth.mesh.get_surface_count():
			var arrays := cloth.mesh.surface_get_arrays(surface)
			var points: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
			var bones: PackedInt32Array = arrays[Mesh.ARRAY_BONES]
			var weights: PackedFloat32Array = arrays[Mesh.ARRAY_WEIGHTS]
			for vertex in points.size():
				var point := Vector3.ZERO
				for influence in 4:
					var slot := vertex * 4 + influence
					point += (bind_transforms[bones[slot]] * points[vertex]) * weights[slot]
				if point.y < bounds.position.y \
						and point.x >= bounds.position.x and point.x <= bounds.end.x \
						and point.z >= bounds.position.z and point.z <= bounds.end.z:
					return false
	return true
