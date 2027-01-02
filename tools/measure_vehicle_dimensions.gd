extends SceneTree
## Measure assembled exteriors in vehicle coordinates. Run with an isolated user directory.

func _initialize() -> void:
	run.call_deferred()


func measure(actor: Node3D, model: Node3D, key: String, wheels: Array = [], sections: Array = []) -> void:
	var inverse := actor.global_transform.affine_inverse()
	var bounds := AABB()
	var started := false
	var axles: Array[float] = []
	var parts := model.find_children("*", "GeometryInstance3D", true, false)
	for section in sections:
		parts.append_array(section.find_children("*", "GeometryInstance3D", true, false))
	for node: GeometryInstance3D in parts:
		if not node.is_visible_in_tree() or not node.layers or node.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY:
			continue
		var frame := inverse * node.global_transform
		var instances: Array[Transform3D] = []
		var mesh: Mesh
		if node is MeshInstance3D:
			mesh = node.mesh
			instances.append(frame)
		elif node is MultiMeshInstance3D and node.multimesh:
			var multi: MultiMesh = node.multimesh
			mesh = multi.mesh
			var count := multi.visible_instance_count
			for i in multi.instance_count if count < 0 else count:
				instances.append(frame * multi.get_instance_transform(i))
				if key == "crane" and node.name == &"Axle":
					axles.append(snappedf(instances[-1].origin.z * 1000, 0.1))
		if not mesh:
			continue
		var faces := mesh.get_faces()
		for pose in instances:
			for vertex: Vector3 in pose * faces:
				if not started:
					bounds.position = vertex
					started = true
				bounds = bounds.expand(vertex)
	for wheel: Node3D in wheels:
		var z := snappedf(actor.to_local(wheel.global_position).z * 1000, 0.1)
		if z not in axles:
			axles.append(z)
	axles.sort()
	if key == "crane":
		assert(axles.size() == 4 and axles.front() < axles.back(), "Expected four visible carrier axles")
	assert(started, "No visible triangles on " + key)
	var size := bounds.size * 1000
	print("DIM ", JSON.stringify([key, roundi(size.z), roundi(size.x), roundi(size.y), axles]))


func run() -> void:
	if DisplayServer.get_name() == "headless":
		push_error("Headless MultiMesh transforms are identity. Use a graphical renderer for assembled dimensions.")
		quit(1)
		return
	var game = load("res://main.tscn").instantiate()
	root.disable_3d = true
	root.add_child(game)
	await game._start_game()
	game.process_mode = Node.PROCESS_MODE_DISABLED
	game.ui.hide()
	game.paused = true
	var tram: Array = game.tram.sections
	if tram.size() == 3:
		measure(tram[1], tram[1], "tram", [], [tram[0], tram[2]])
	var sites := {
		"crane": game.mobile_crane,
		"combine": game.harvest_landmark.combine, "ice": game.hockey_rink.machine,
		"excavator": game.excavator, "loader": game.warehouse.loader,
		"delivery": game.warehouse.truck, "launch": game.launch, "patrol_launch": game.police_boat,
		"ferry": game.ferry, "medical": game.medical_helicopter, "helicopter": game.helicopter,
	}
	for task in ["road_grader", "telehandler", "forestry_harvester", "baler", "tree_spade",
			"tanker", "wood_chipper", "snow_groomer", "road_rail", "track_tamper",
			"amphibious_rescue", "rescue_hovercraft"]:
		sites[task] = game.get(task + "_job").machine
	for key in sites:
		var actor: Node3D = sites[key]
		if actor and actor.is_inside_tree():
			measure(actor, actor, key)
	for id in game.VEHICLE_NAMES_ALL.size():
		var tile = game.vehicle_selector.get_child(game._road_card(id))
		tile.pressed.emit()
		var cycle = tile.get_node_or_null("Body")
		var seen := {}
		while true:
			var key: String = game.local_bodies.selected.get(id, "")
			if seen.has(key):
				break
			seen[key] = true
			assert(game.vehicle_index == id, "Wrong menu vehicle")
			assert(key.is_empty() or game.local_bodies.shell)
			measure(game.ambulance, game.vehicle_model, str(id) if key.is_empty() else key, game.player_wheels)
			await process_frame
			if not cycle:
				break
			cycle.pressed.emit()
	game._finish_quit(false)
