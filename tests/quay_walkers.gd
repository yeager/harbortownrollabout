extends SceneTree

func _initialize() -> void:
	verify.call_deferred()

func verify() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game._start_game()
	game._change_seat()
	game.set_process(false)
	var player: Node3D = game.walker
	player.position = Vector3(88.85, game._foot_height(88.85, -17), -17)
	player.rotation.y = 0.0
	game.walking_velocity = Vector3.ZERO
	var neighbours: Array[Node3D] = []
	for person: Dictionary in game.walker_data:
		if person.has("quay_route"):
			neighbours.append(person.actor)
	if neighbours.size() != 3:
		printerr("The quay should have three residents on foot")
		quit(1)
		return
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
