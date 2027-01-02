extends "res://tools/review_quay_residents.gd"

# Exercise both direct play and the local source menu.
func _review() -> void:
	var args := OS.get_cmdline_user_args()
	if args.is_empty():
		args = PackedStringArray(["--menu", Cast.ROOT])
		var live = load("res://main.tscn").instantiate()
		root.add_child(live)
		current_scene = live
		assert(live.ferry.has_node("Deckhand"))
	elif args.size() == 2 and args[0] in ["--play", "--menu"] and args[1].is_absolute_path():
		await super._review()
	else:
		printerr("Use the bundled cast or supply --play or --menu and the absolute resident folder")
		quit(2)
		return
	var game = current_scene
	if not game or game.shutting_down:
		return
	if args[0] == "--menu":
		assert(game.start_button.is_visible_in_tree())
		game._on_vehicle_selected(2)
		await game._start_game()
		assert(game.vehicle_index == 2)
	game.set_process(false)
	game._change_seat()
	if FileAccess.file_exists(args[1].path_join("Models/Deckhand.glb")):
		var crew := game.ferry.get_node("Deckhand") as Node3D
		var body := crew.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D
		var deck := game.ferry.find_child("Promenade deck reference", true, false) as Node3D
		var floor_y: float = game.ferry.to_local(deck.global_position).y
		assert(absf(crew.position.y + body.get_aabb().position.y - floor_y) < .001)
		assert(body.is_in_group(&"ferry_crew_body"))
		if FileAccess.file_exists(args[1].path_join("Street/Deckhand.glb")):
			var lod := crew.find_child("Street", true, false) as MeshInstance3D
			assert(lod and lod.is_in_group(&"ferry_crew_lod"))
			assert(body.get_node(body.visibility_parent) == lod)
			assert(lod.mesh.get_faces().size() < body.mesh.get_faces().size())
			assert(lod.get_active_material(0) == body.get_active_material(0))
		var nav := preload("res://scripts/ferry_walk.gd").new()
		assert(nav.build(game))
		assert(not nav.clear(game, crew.position))
		assert(nav.clear(game, Vector3(-1.414, floor_y, crew.position.z)))
		_check_deck_watch(game, crew, nav)
		nav.dispose()
		print("Crew placement and promenade clearance passed")
	var player: Node3D = game.walker
	player.position = Vector3(88.85, game._foot_height(88.85, -17), -17)
	player.rotation.y = 0
	game.walking_velocity = Vector3.ZERO
	var routes: Array[Dictionary] = []
	for entry: Dictionary in game.walker_data:
		if entry.has("route_gait"):
			assert(not entry.actor.has_meta("gait") and not entry.actor.has_node("Jacket"))
			assert(entry.actor.find_children("*", "Skeleton3D", true, false).size() == 1)
			assert(entry.actor.find_children("*", "MeshInstance3D", true, false).size() == 2)
			routes.append(entry)
	assert(routes.size() == 3)
	var reversals := [0, 0, 0]
	var encounters := {}
	var closest := INF
	Input.action_press("ui_up")
	for frame in 1600:
		if player.position.z > -37:
			game._walk(1.0 / 60)
		else:
			Input.action_release("ui_up")
		var positions := routes.map(func(entry): return entry.actor.position)
		var directions := routes.map(func(entry): return entry.direction)
		game._update_pedestrians(1.0 / 60)
		for i in routes.size():
			var entry := routes[i]
			var actor: Node3D = entry.actor
			var distance := player.position.distance_to(actor.position)
			closest = minf(closest, distance)
			if distance < 2.4:
				encounters[i] = true
			assert(game._on_foot_clear(actor.position))
			assert(actor.position.distance_to(positions[i]) <= entry.speed / 60 + .00001)
			if entry.route_gait.turn_time > 0:
				assert(actor.position == positions[i])
			if entry.direction != directions[i]:
				var endpoint: float = entry.stretch.y if directions[i] > 0 else entry.stretch.x
				assert(is_equal_approx(actor.position.z, endpoint))
				reversals[i] += 1
	Input.action_release("ui_up")
	assert(player.position.z <= -37 and closest > .55 and encounters.size() == 3)
	assert(reversals.min() >= 2)
	for entry in routes:
		var actor: Node3D = entry.actor
		var gait = entry.route_gait
		assert(gait.head >= 0)
		var rig: Skeleton3D = gait.rig
		var neutral := rig.get_bone_rest(gait.head).basis.get_rotation_quaternion()
		gait.glance_at_listener(actor, player, false, .4)
		player.position = actor.to_global(Vector3(1.35, 0, -1.65))
		if actor.has_meta(&"greeted"):
			actor.remove_meta(&"greeted")
		game.greeting_timer = 0
		game._greet_nearby_player(actor)
		assert(game.greeting.get_parent() == actor and game.greeting.is_visible_in_tree())
		# Exercise the live speaker selection before isolating the head motion.
		game._update_pedestrians(1.0 / 60)
		assert(gait.glance_yaw < 0 and gait.glance_yaw >= -.041)
		var stance := actor.transform
		var foot := rig.get_bone_global_pose(gait.feet[0])
		for side in [1.0, -1.0]:
			player.position = actor.to_global(Vector3(side * 1.35, 0, -1.65))
			for frame in 36:
				var previous: float = gait.glance_yaw
				gait.glance_at_listener(actor, player, true, 1.0 / 60)
				assert(absf(gait.glance_yaw - previous) <= .04001)
			assert(is_equal_approx(gait.glance_yaw, -.66 * side))
			assert(absf(rig.get_bone_pose_rotation(gait.head).angle_to(neutral) - .66) < .001)
		for frame in 42:
			gait.glance_at_listener(actor, player, true, 1.0 / 60)
		assert(rig.get_bone_pose_rotation(gait.head).is_equal_approx(neutral))
		gait.glance_at_listener(actor, player, false, 1.0 / 60)
		player.position = actor.to_global(Vector3(1.0, 0, 1.0))
		gait.glance_at_listener(actor, player, true, .3)
		assert(gait.glance_yaw == 0.0)
		assert(actor.transform == stance and rig.get_bone_global_pose(gait.feet[0]).is_equal_approx(foot))
	print("Quay greetings passed, reversals ", reversals, ", closest centre distance ", closest)
	game._finish_quit(false)

func _check_deck_watch(game, crew: Node3D, nav) -> void:
	var watch := crew.get_node("DeckWatch") as Cast.DeckWatch
	var walk = game.ferry_walk
	var saved := [game.paused, walk.active, walk.deck, walk.local_position]
	var rest := watch.rig.get_bone_pose_rotation(watch.head)
	game.paused = false
	walk.active = true
	for side in [-1, 1]:
		walk.local_position = crew.transform * Vector3(.58 * side, 0, -.64)
		assert(nav.clear(game, walk.local_position))
		walk.deck = "lower"
		watch._process(.5)
		assert(watch.rig.get_bone_pose_rotation(watch.head).is_equal_approx(rest))
		walk.deck = "promenade"
		for frame in 30:
			var prior := watch.yaw
			watch._process(1.0 / 60.0)
			assert(absf(watch.yaw - prior) <= .034)
		assert(is_equal_approx(watch.yaw, -.62 * side))
		var turn := watch.rig.get_bone_pose_rotation(watch.head)
		assert(turn.angle_to(rest) > .6)
		game.paused = true
		watch._process(2.0)
		assert(is_equal_approx(watch.elapsed, .5))
		game.paused = false
		for frame in 120:
			watch._process(1.0 / 60.0)
		assert(watch.rig.get_bone_pose_rotation(watch.head).is_equal_approx(rest))
		walk.local_position = crew.transform * Vector3(.58 * side, 0, .64)
		watch._process(.5)
		assert(watch.elapsed == 0.0 and watch.yaw == 0.0)
	game.paused = saved[0]
	walk.active = saved[1]
	walk.deck = saved[2]
	walk.local_position = saved[3]
