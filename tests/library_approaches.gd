extends SceneTree

func _initialize() -> void:
	verify.call_deferred()

func verify() -> void:
	var game = preload("res://main.tscn").instantiate()
	root.add_child(game)
	game._start_game()
	game.set_process(false)
	game.walker.show()
	for frame in 8:
		await process_frame
	await physics_frame
	await physics_frame
	var checked := 0
	var valid := true
	var exterior = game.library_exterior
	var library_count := 0
	for model in game.get_children():
		if model.scene_file_path != "res://environment/bibliotek.glb":
			continue
		library_count += 1
		var panes := model.find_children("Upper glazing*", "MeshInstance3D", true, false)
		assert(panes.size() == 4)
		for pane: MeshInstance3D in panes:
			assert(pane.material_override == exterior.glass)
		var groups := model.find_children("Library copperwork*", "MultiMeshInstance3D", false, false)
		assert(groups.size() == 7)
		var instances := 0
		for group: MultiMeshInstance3D in groups:
			assert(group.multimesh in exterior.batches)
			instances += group.multimesh.instance_count
		assert(instances == 75 and exterior.members.size() == instances)
		for path in exterior.members:
			assert(model.get_node(path).layers == 0)
	assert(library_count == 7)
	for mode in [1, 0]:
		game.time_mode = mode
		game._update_daylight(0)
		var night: float = exterior.glass.get_shader_parameter("night")
		assert(night > .8 if mode == 1 else night < .2)
	var ramps := 0
	for path in get_nodes_in_group("pedestrian_only_pavement"):
		if not path is MeshInstance3D or not ("library sidewalk approach" in path.name.to_lower()):
			continue
		assert(path.material_override == game.library_paving)
		assert(game.library_paving in game.ground_finishes)
		assert(game.library_paving != game.sidewalk_finish)
		var faces: PackedVector3Array = path.mesh.get_faces()
		var a := faces[1] - faces[0]
		var b := faces[2] - faces[0]
		if faces.size() != 36 or b.cross(a).normalized().y < .98:
			print("Paving top must face up ", path.name)
			valid = false
		ramps += 1
	valid = valid and ramps == 7
	for home in game.get_children():
		if home.scene_file_path != "res://environment/bibliotek.glb" or home.position.x >= 0:
			continue
		var x: float = home.position.x
		var side := signf(home.position.z)
		var door: float = home.position.z - side * 6.75
		var street := side * 7.60
		for dx in [-1.4, 1.4]:
			if not game._building_blocks_walking(Vector3(x + dx, 1, door)):
				print("Open wall beside entrance ", home.position)
				valid = false
		if not game._building_blocks_walking(Vector3(x, 1, door + side * .4)):
			print("Walkable interior behind entrance ", home.position)
			valid = false
		for i in range(1, 10):
			var t := i / 10.0
			var z := lerpf(street, door, t)
			var height := lerpf(.065, .35, t)
			var ray := PhysicsRayQueryParameters3D.create(Vector3(x, .6, z), Vector3(x, -.3, z))
			var hit := root.world_3d.direct_space_state.intersect_ray(ray)
			if hit.is_empty() or absf(hit.position.y - height) > .015 or absf(game._foot_height(x, z) - height) > .015:
				print("Unexpected surface at ", Vector3(x, height, z), " ", hit)
				valid = false
		game.walker.position = Vector3(x, .065, street)
		for direction in [side, -side]:
			game.walker.rotation.y = PI if direction > 0 else 0
			game.walking_velocity = Vector3.ZERO
			Input.action_press("ui_up")
			for frame in 340:
				game._walk(1.0 / 60)
				if direction != side and side * game.walker.position.z <= 7.6:
					break
			Input.action_release("ui_up")
			var at: Vector3 = game.walker.position
			print(home.position, " reached ", at)
			if absf(at.x - x) > .1 or absf(at.z - (door if direction == side else street)) > .2:
				valid = false
		checked += 1
	print("Western library approaches checked ", checked, " valid ", valid)
	game.queue_free()
	await process_frame
	await process_frame
	quit(0 if checked == 6 and valid else 1)
