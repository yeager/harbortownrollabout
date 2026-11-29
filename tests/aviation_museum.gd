extends SceneTree

func _initialize() -> void:
	verify.call_deferred()

func verify() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game._start_game()
	game.set_process(false)
	game.set_physics_process(false)
	var museum: Node3D = game.get_node("AviationMuseum")
	var names := [
		"Douglas DC-3", "Viggen", "Draken",
		"P-51 Mustang", "Mosquito", "P-47 Thunderbolt", "Hawker Hurricane",
		"Spitfire", "Hawker Tempest", "SK 60",
	]
	var labels: Array[String] = []
	for label: Label3D in museum.find_children("*", "Label3D", false, false):
		labels.append(label.text)
	for index in names.size():
		var title: String = names[index]
		var plane := museum.get_node_or_null(title) as Node3D
		if not plane or title not in labels:
			printerr("Exhibit or label missing: ", title)
			quit(1)
			return
		if (absf(plane.position.x) > 20.5) != (index < 3) or (plane.position.y > 5) != (index >= 7):
			printerr("Wrong exhibit placement: ", title)
			quit(1)
			return
		var nose: Vector3 = plane.to_global(Vector3(0, 0, -3.55))
		nose.y = game._foot_height(nose.x, nose.z)
		if game._on_foot_clear(nose) != (index >= 7):
			printerr("Wrong fuselage clearance under the nose of ", title)
			quit(1)
			return
		var expected_cables := 3 if index >= 7 else 0
		if museum.find_children("Suspension cable %s *" % title, "MeshInstance3D", false, false).size() != expected_cables:
			printerr("Wrong cable count: ", title)
			quit(1)
			return
	var dc3: Node3D = museum.get_node("Douglas DC-3")
	var apron: MeshInstance3D = museum.get_node("Side display pad west")
	var wall: MeshInstance3D = museum.get_node("Hangar west wall")
	var footprint: AABB = dc3.global_transform * game._model_bounds(dc3, dc3)
	var pad: AABB = apron.global_transform * apron.get_aabb()
	var wall_bounds: AABB = wall.global_transform * wall.get_aabb()
	var clearance := wall_bounds.position.x - footprint.end.x
	var pad_ground := Rect2(Vector2(pad.position.x, pad.position.z), Vector2(pad.size.x, pad.size.z))
	var aircraft_ground := Rect2(Vector2(footprint.position.x, footprint.position.z), Vector2(footprint.size.x, footprint.size.z))
	if clearance < 2.0 or not pad_ground.encloses(aircraft_ground):
		printerr("DC-3 does not fit its west apron: ", clearance, " ", footprint, " ", pad)
		quit(1)
		return
	print("DC-3 west wall clearance: %.2f m" % clearance)
	var east_apron: MeshInstance3D = museum.get_node("Side display pad east")
	var east_pad: AABB = east_apron.global_transform * east_apron.get_aabb()
	var east_ground := Rect2(Vector2(east_pad.position.x, east_pad.position.z), Vector2(east_pad.size.x, east_pad.size.z))
	for title in ["Viggen", "Draken"]:
		var plane: Node3D = museum.get_node(title)
		var bounds: AABB = plane.global_transform * game._model_bounds(plane, plane)
		var ground := Rect2(Vector2(bounds.position.x, bounds.position.z), Vector2(bounds.size.x, bounds.size.z))
		if not east_ground.encloses(ground):
			printerr(title, " overhangs the east apron: ", ground, " outside ", east_ground)
			quit(1)
			return
	game.walker.show()
	game.walker.rotation.y = PI
	var start: Vector3 = museum.to_global(Vector3(0, 0, -12.5))
	start.y = game._foot_height(start.x, start.z)
	game.walker.position = start
	Input.action_press("ui_up")
	for frame in 1440:
		game._walk(1.0 / 60.0)
		if game.walker.position.z >= museum.global_position.z + 15.0:
			break
	Input.action_release("ui_up")
	if game.walker.position.z < museum.global_position.z + 15.0:
		printerr("Visitor blocked in the main aisle at ", game.walker.position)
		quit(1)
		return
	for side in [-1, 1]:
		game.walker.position = start
		var display_stop := -11.8 if side < 0 else -8.4
		for waypoint in [Vector3(side * 30.0, 0, -12.5), Vector3(side * 30.0, 0, display_stop)]:
			game.walking_velocity = Vector3.ZERO
			var target := museum.to_global(waypoint)
			var offset: Vector3 = target - game.walker.position
			game.walker.rotation.y = atan2(-offset.x, -offset.z)
			Input.action_press("ui_up")
			for frame in 1440:
				game._walk(1.0 / 60.0)
				var remaining: Vector3 = target - game.walker.position
				if Vector2(remaining.x, remaining.z).length() < .24:
					break
			Input.action_release("ui_up")
			var remaining: Vector3 = target - game.walker.position
			if Vector2(remaining.x, remaining.z).length() >= .24:
				printerr("Visitor blocked on the outdoor route towards ", waypoint, " at ", game.walker.position)
				quit(1)
				return
	print("Visitors can walk from the entrance to both outdoor exhibits.")
	print("Ten named exhibits, all placements and suspension cables, and the walking route through the main hangar passed.")
	game._finish_quit(false)
