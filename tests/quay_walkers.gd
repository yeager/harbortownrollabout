extends SceneTree

func _initialize() -> void:
	verify.call_deferred()

func check_quay_traffic(game, point: Vector3) -> void:
	var actor := Node3D.new()
	game.add_child(actor)
	var parked: Array[Rect2] = []
	var rail: Array[AABB] = []
	var vehicle := {"actor": actor, "width": 1.0, "length": 3.0}
	game.traffic_data.append(vehicle)
	var radius: float = game.QUAY_TRAFFIC_RADIUS
	var checks := 0
	var denied := 0
	for yaw in [0.0, .35, PI * .5, 2.4]:
		for roll in [0.0, .15]:
			actor.basis = Basis.from_euler(Vector3(0, yaw, roll)).scaled_local(Vector3(.9, 1, 1.15))
			for offset in range(-24, 25):
				actor.position = point + Vector3(offset * .25, 0, .35)
				var exact: bool = game._on_foot_clear(point)
				for center in [point.x - radius, point.x, point.x + radius]:
					var nearby: Array[Dictionary] = game._quay_traffic_candidates(center)
					if actor.basis.y.x != 0.0 or not exact:
						assert(nearby.has(vehicle))
					assert(game._on_foot_clear(point, parked, rail, false, nearby) == exact)
					checks += 1
					if not exact: denied += 1
	assert(denied > 0 and denied < checks)
	actor.transform = Transform3D(Basis.IDENTITY, point + Vector3.RIGHT * 20)
	assert(not game._quay_traffic_candidates(point.x).has(vehicle))
	actor.position = point
	var arrived: Array[Dictionary] = game._quay_traffic_candidates(point.x)
	assert(not game._on_foot_clear(point, parked, rail, false, arrived))
	actor.hide()
	assert(game._on_foot_clear(point, parked, rail, false, arrived))
	game.traffic_data.pop_back()
	actor.free()
	print("Quay traffic checks ", checks, " denied ", denied)

# Reference without the dry-land shortcut. Keep corner comparisons at the
# original precision, including the bridge strips and pier height query.
func full_support(game, p: Vector3) -> bool:
	for dx in [-.18, .18]:
		for dz in [-.18, .18]:
			var x := p.x + float(dx)
			var z := p.z + float(dz)
			var point := Vector2(x, z)
			if not game.CANAL_BOUNDS.has_point(point) and not game.SOUTH_BASIN.has_point(point):
				continue
			if absf(z) > 5.4 and absf(z + 48) > 5.4 and is_nan(game._pier_height(x, z)):
				return false
	return true

func check_water_edges(game) -> void:
	var checked := 0
	var denied := 0
	for water: Rect2 in [game.CANAL_BOUNDS, game.SOUTH_BASIN]:
		for axis in 2:
			for edge: float in [water.position[axis], water.end[axis]]:
				for offset: float in [-.2, -.19, -.18001, -.18, -.17999, 0, .17999, .18, .18001, .19, .2]:
					for i in range(-1, ceili(water.size[1-axis] * 2) + 2):
						var point := water.position
						point[axis] = edge + offset
						point[1-axis] += i * .5
						var feet := Vector3(point.x, 0, point.y)
						var expected := full_support(game, feet)
						assert(game._feet_supported(feet) == expected, str(feet))
						checked += 1
						if not expected:
							denied += 1
	assert(denied > 0 and denied < checked)
	print("Water edge footprint checks ", checked, " denied ", denied)

func verify() -> void:
	var game = load("res://main.tscn").instantiate()
	# Exercise the procedural fallback when a resident cannot be fitted.
	game.quay_resident_factory = func(_actor, _slot): return null
	root.add_child(game)
	await game._start_game()
	game._change_seat()
	game.set_process(false)
	check_water_edges(game)
	# The detailed crowns must clear heads on the promenade even on the
	# shortest tree. The billboard must inherit the same vertical scale.
	var planted := 0
	var lowest := INF
	for tree: Node3D in game.find_children("StreetTree_*", "Node3D", false, false):
		if not is_equal_approx(tree.position.x, 92.0):
			continue
		planted += 1
		var ground: float = game._foot_height(tree.position.x - 1.25, tree.position.z)
		var leaves := 0
		for branch: MeshInstance3D in tree.find_children("*", "MeshInstance3D", true, false):
			if branch.name == "DistantTree":
				assert(is_equal_approx(branch.global_basis.y.length(), tree.scale.y))
				continue
			for surface in branch.mesh.get_surface_count():
				if branch.mesh.surface_get_material(surface).resource_name not in ["Leaf green", "Sunlit leaves", "Deep leaves"]:
					continue
				leaves += 1
				var pose := branch.global_transform
				for point: Vector3 in branch.mesh.surface_get_arrays(surface)[Mesh.ARRAY_VERTEX]:
					lowest = minf(lowest, (pose * point).y - ground)
		assert(leaves == 3)
	print("Promenade trees ", planted, " lowest leaf above paving ", lowest)
	assert(planted == 10 and lowest > 2.05)
	var player: Node3D = game.walker
	player.position = Vector3(88.85, game._foot_height(88.85, -17), -17)
	player.rotation.y = 0.0
	game.walking_velocity = Vector3.ZERO
	var neighbours: Array[Node3D] = []
	for person: Dictionary in game.walker_data:
		if person.has("quay_route"):
			# Check the full lane, including sections beyond the first meeting.
			var sample: Vector3 = person.actor.position
			var span: Vector2 = person.stretch
			var intervals := ceili((span.y - span.x) / .025)
			for j in intervals + 1:
				sample.z = lerpf(span.x, span.y, float(j) / intervals)
				assert(game._on_foot_clear(sample), "Blocked quay route at %s" % sample)
			neighbours.append(person.actor)
	check_quay_traffic(game, neighbours[0].position)
	if neighbours.size() != 3:
		printerr("The quay should have three residents on foot")
		quit(1)
		return
	var profiles := [preload("res://characters/QuayBlueFace.obj"),
			preload("res://characters/QuayRustFace.obj"), preload("res://characters/QuayGreenFace.obj")]
	for i in profiles.size():
		var head := game.get_node("Quay neighbour %d/Face" % (i + 1)) as MeshInstance3D
		assert(head.mesh == profiles[i] and head.mesh.get_faces().size() == 9360 * 3)
		assert(is_equal_approx(head.lod_bias, .55))
		assert(head.mesh.get_aabb().end.y > .158)
		var chin_y: float = [-.124, -.119, -.131][i]
		assert(is_equal_approx(head.mesh.get_aabb().position.y, chin_y))
		# No vertex of the shared portrait should sink under a new cheek or lip corner.
		var skin := TriangleMesh.new()
		assert(skin.create_from_faces(head.mesh.get_faces()))
		for layer in ["EyelidRims", "Facial features"]:
			var detail := head.find_child(layer, true, false) as MeshInstance3D
			assert(detail != null)
			for surface in detail.mesh.get_surface_count():
				for point: Vector3 in detail.mesh.surface_get_arrays(surface)[Mesh.ARRAY_VERTEX]:
					var hit := skin.intersect_ray(Vector3(point.x, point.y, -1.0), Vector3.BACK)
					assert(not hit.is_empty() and hit.position.z >= point.z)
	var resident := game.get_node("Quay neighbour 1") as Node3D
	var hair := resident.get_node("Face/Hair") as MeshInstance3D
	assert(hair.mesh == preload("res://characters/ResidentBob.obj"))
	var locks := hair.material_override as StandardMaterial3D
	assert(locks.albedo_texture == preload("res://characters/resident_hair.png"))
	assert(locks.roughness_texture == locks.albedo_texture)
	assert(locks.roughness_texture_channel == BaseMaterial3D.TEXTURE_CHANNEL_ALPHA)
	for part in resident.find_children("*", "MeshInstance3D", true, false):
		assert(part.mesh != preload("res://characters/Pinna.obj"))
	for number in [2, 3]:
		var short_hair := game.get_node("Quay neighbour %d/Face/Hair" % number) as MeshInstance3D
		assert(short_hair.mesh == preload("res://characters/ResidentCrop.obj"))
		var cut := short_hair.material_override as StandardMaterial3D
		assert(cut.albedo_texture == preload("res://characters/cropped_hair.png"))
		assert(cut.roughness_texture == cut.albedo_texture)
		assert(cut.roughness_texture_channel == BaseMaterial3D.TEXTURE_CHANNEL_ALPHA)
	for neighbour in neighbours:
		var gait = neighbour.get_meta("gait")
		for i in 2:
			assert(gait.arms[i].position.y < 1.35)
			assert(gait.elbows[i].get_bone_pose_rotation(1).get_angle() > .1)
		for label in ["EyelidRims", "Facial features"]:
			var detail := neighbour.find_child(label, true, false) as MeshInstance3D
			assert(detail.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF)
		assert(neighbour.get_node("Face").cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF)
		for pivot: Node3D in neighbour.get_meta("legs"):
			var shoe := pivot.get_child(1) as MeshInstance3D
			var sole := (shoe.global_transform * shoe.get_aabb()).position.y
			assert(absf(sole - neighbour.global_position.y) < .001)
	_check_steps(game, neighbours[0])
	var initial_positions := neighbours.map(func(person: Node3D) -> Vector3: return person.position)
	var encounters: Dictionary = {}
	var minimum_edge := INF
	Input.action_press("ui_up")
	for tick in 960:
		game._walk(1.0 / 60.0)
		game._update_pedestrians(1.0 / 60.0)
		var edge: float = player.position.x - game.EAST_QUAY_WATER_EDGE
		minimum_edge = minf(minimum_edge, edge)
		if edge < 1.6 or not game._feet_supported(player.position):
			Input.action_release("ui_up")
			printerr("The player left the supported quay path")
			quit(1)
			return
		for i in neighbours.size():
			var person := neighbours[i]
			if not game._feet_supported(person.position) or not game._on_foot_clear(person.position):
				Input.action_release("ui_up")
				printerr("A quay resident left the clear path: ", person.name, " ", person.position)
				quit(1)
				return
			var distance := player.position.distance_to(person.position)
			if distance < .55:
				Input.action_release("ui_up")
				printerr("The player overlapped a pedestrian in the adjacent lane")
				quit(1)
				return
			var start: Vector3 = initial_positions[i]
			if distance < 2.4 and start.distance_to(person.position) > .3:
				encounters[person] = true
		if player.position.z <= -37.0:
			break
	Input.action_release("ui_up")
	if encounters.size() < neighbours.size() or player.position.z > -37.0:
		printerr("Expected to complete the quay walk and meet all three moving residents")
		quit(1)
		return
	print("Passed three walking residents. Minimum distance to the water edge: %.2f m." % minimum_edge)
	if not verify_bridge_meeting(game, player):
		quit(1)
		return
	_check_return_pose(game)
	_check_quay_turn(game, neighbours[0])
	game._finish_quit(false)

func verify_bridge_meeting(game: Node3D, player: Node3D) -> bool:
	game._make_walker("Bridge test pedestrian", 75.0, 5.20, -1.0, Color.WHITE, Color.BLACK)
	var resident: Dictionary = game.walker_data.back()
	var neighbour: Node3D = resident.actor
	resident.stretch = Vector2(63.0, 77.0)
	player.position = Vector3(68.0, game._foot_height(68.0, 4.65), 4.65)
	player.rotation.y = -PI * .5
	game.walking_velocity = Vector3.ZERO
	var minimum_gap := INF
	var beyond_deck := Vector3(72.0, player.position.y, 5.9)
	if game._feet_supported(beyond_deck):
		printerr("The bridge footway check allowed walking outside the deck")
		return false
	var supported := true
	Input.action_press("ui_up")
	for tick in 420:
		game._walk(1.0 / 60.0)
		game._update_pedestrians(1.0 / 60.0)
		minimum_gap = minf(minimum_gap, Vector2(player.position.x, player.position.z).distance_to(
			Vector2(neighbour.position.x, neighbour.position.z)))
		supported = supported and game._feet_supported(player.position) and game._on_foot_clear(neighbour.position)
		if player.position.x > 74.0 and neighbour.position.x < 70.0:
			break
	Input.action_release("ui_up")
	if not supported or player.position.x <= 74.0 or neighbour.position.x >= 70.0 or minimum_gap < .54:
		printerr("Bridge meeting failed: ", player.position, ", ", neighbour.position, ", gap ", minimum_gap, ", supported ", supported)
		return false
	print("Both pedestrians continued after passing beside the bridge railing, minimum gap %.2f m." % minimum_gap)
	return true

func _check_return_pose(game) -> void:
	var pair: Array[Node3D] = []
	for label in ["Visible resident", "Returning resident"]:
		game._make_walker(label, 0, 0, 1, Color.BLUE, Color.BLACK)
		pair.append(game.walker_data.pop_back().actor)
	for frame in 181:
		var step := 0.0 if frame in range(60, 85) else .024
		game._animate_steps(pair[0], step, 1.0 / 60.0, false, .17)
		game._animate_steps(pair[1], step, 1.0 / 60.0, false, .17, frame == 0 or frame == 180)
		var reference = pair[0].get_meta("gait")
		var returning = pair[1].get_meta("gait")
		assert(is_equal_approx(reference.phase, returning.phase))
		assert(reference.wrist_angles == returning.wrist_angles)
		if frame == 49:
			assert(not reference.legs[0].transform.is_equal_approx(returning.legs[0].transform))
		if frame == 180:
			for parts in ["legs", "shoes", "arms", "palms"]:
				for side in 2:
					assert(reference[parts][side].global_transform.is_equal_approx(returning[parts][side].global_transform))
			assert(reference.jacket.global_transform.is_equal_approx(returning.jacket.global_transform))
	print("Returning resident matched continuous walking after an off-camera stop and restart.")

func _check_steps(game, person: Node3D) -> void:
	var listener_before: Vector3 = game.listener.global_position
	var random_before: int = game.footstep_random.state
	for distance in [12.0, 2.0]:
		game.listener.global_position = person.global_position + Vector3.RIGHT * distance
		for frame in 100:
			game._animate_steps(person, .026, 1.0 / 60.0, false, .17, false)
		if distance > 8:
			assert(game.neighbour_steps.is_empty())
	assert(game.neighbour_steps.size() in [3, 4])
	for voice in game.neighbour_steps:
		assert(voice.playing and voice.global_position.is_equal_approx(person.global_position))
		assert(voice.stream in game._step_surface(game._snow_underfoot(person.global_position), person.global_position))
	assert(game.footstep_random.state == random_before)
	game._toggle_pause()
	for voice in game.neighbour_steps:
		assert(not voice.playing)
	game._toggle_pause()
	for frame in 60:
		game._animate_steps(person, 0, 1.0 / 60.0)
	for voice in game.neighbour_steps:
		assert(not voice.playing)
	var snow_before: float = game.weather.snow
	game.weather.snow = .5
	game.walk_jump_left = .1
	var gait = person.get_meta("gait")
	var contacts := {}
	for frame in 100:
		game._animate_steps(person, .026, 1.0 / 60.0)
		var voice: AudioStreamPlayer3D = game.neighbour_steps[0]
		if voice.playing:
			var side := 0 if gait.phase < .5 else 1
			var shoe: Node3D = gait.shoes[side]
			assert(voice.global_position.is_equal_approx(shoe.global_position))
			assert(voice.stream in game.SNOW_STEPS)
			contacts[side] = true
			voice.stop()
	assert(contacts.size() == 2)
	game.walk_jump_left = 0.0
	game.weather.snow = snow_before
	game.listener.global_position = listener_before
	print("Nearby off-camera steps, distance, pause and stationary silence verified.")

func _check_quay_turn(game, person: Node3D) -> void:
	var route: Dictionary
	for item in game.walker_data:
		if item.actor == person:
			route = item
			break
	var gait = person.get_meta("gait")
	for direction in [1, -1]:
		var endpoint: float = route.stretch.y if direction == 1 else route.stretch.x
		person.position.z = endpoint - direction * .3
		person.rotation.y = PI if direction == 1 else 0
		route.direction = float(direction)
		var arrived := false
		var resumed := false
		var drift := 0.0
		var steps := 0
		for tick in 150:
			var previous := person.rotation.y
			var stance: bool = gait.phase < .5
			game._update_pedestrians(1.0 / 60)
			if not arrived:
				arrived = route.direction != direction
				continue
			if absf(angle_difference(previous, person.rotation.y)) > .0001:
				drift = maxf(drift, absf(person.position.z - endpoint))
				if stance != (gait.phase < .5):
					steps += 1
			elif absf(person.position.z - endpoint) > .25:
				resumed = true
				break
		print("Quay pivot ", direction, " drift ", drift, " steps ", steps, " resumed ", resumed)
		assert(arrived and resumed and drift < .001 and steps >= 3)
