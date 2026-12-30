extends SceneTree

# Optional local GLBs. Never substitute untested rigs in the playable scene.
const COATS := ["Blue", "Rust", "Green"]

func _initialize() -> void:
	_review.call_deferred()

func _candidate(path: String, bones: int) -> Node3D:
	var doc := GLTFDocument.new()
	var state := GLTFState.new()
	if doc.append_from_file(path, state) != OK:
		return null
	var model := doc.generate_scene(state) as Node3D
	if not model:
		return null
	var rigs := model.find_children("*", "Skeleton3D", true, false)
	var meshes := model.find_children("*", "MeshInstance3D", true, false)
	if rigs.size() != 1 or meshes.size() != 1 or rigs[0].get_bone_count() != bones:
		model.free()
		return null
	var body := meshes[0] as MeshInstance3D
	if not body.skin or not body.mesh or body.mesh.get_surface_count() != 1:
		model.free()
		return null
	var finish := body.get_active_material(0) as StandardMaterial3D
	if not finish or not finish.albedo_texture or not finish.normal_texture or not finish.roughness_texture:
		model.free()
		return null
	# These exports use metre units, with the origin between the feet.
	var soles := Vector2(INF, INF)
	var vertices: PackedVector3Array = body.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	for v in vertices:
		if v.x > 0:
			soles.x = minf(soles.x, v.y)
		else:
			soles.y = minf(soles.y, v.y)
	print(path.get_file(), " soles ", soles, " bones ", bones, " bounds ", body.get_aabb())
	if maxf(absf(soles.x), absf(soles.y)) >= .001:
		model.free()
		return null
	return model

# Share the near skeleton and textures. The reduced export may have a
# different bind order, so retain its own skin after checking the rig.
func _attach_street(model: Node3D, reduced: Node3D) -> MeshInstance3D:
	var rig := model.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
	var other := reduced.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
	if rig.get_bone_count() != other.get_bone_count():
		return null
	for i in rig.get_bone_count():
		if rig.get_bone_name(i) != other.get_bone_name(i) or not rig.get_bone_global_rest(i).is_equal_approx(other.get_bone_global_rest(i)):
			return null
	var near_body := model.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D
	var body := reduced.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D
	var gait := preload("res://tools/quay_resident_gait.gd").new()
	if not gait.setup(rig) or not gait.fit_shoes(body):
		return null
	var distant := MeshInstance3D.new()
	distant.name = "Street"
	distant.mesh = body.mesh
	distant.mesh.surface_set_material(0, near_body.get_active_material(0))
	distant.skin = body.skin
	distant.transform = near_body.transform
	near_body.get_parent().add_child(distant)
	distant.skeleton = distant.get_path_to(rig)
	distant.visibility_range_begin = 9.0
	near_body.visibility_parent = near_body.get_path_to(distant)
	return distant

func _install_routes(game, folder: String) -> bool:
	var i := 0
	for entry: Dictionary in game.walker_data:
		if not entry.has("quay_route"):
			continue
		var actor: Node3D = entry.actor
		var file: String = COATS[i] + "-rest.glb"
		var count := 15 if i == 0 else 65
		var model := _candidate(folder.path_join("Models").path_join(file), count)
		if not model:
			return false
		for child in actor.get_children():
			if child is Node3D and child != game.greeting:
				child.hide()
		actor.add_child(model)
		var gait := preload("res://tools/quay_resident_gait.gd").new()
		if not gait.setup(model.find_children("*", "Skeleton3D", true, false)[0]) \
				or not gait.fit_shoes(model.find_children("*", "MeshInstance3D", true, false)[0]):
			return false
		var reduced := _candidate(folder.path_join("Street").path_join(file), count)
		if not reduced:
			return false
		var distant := _attach_street(model, reduced)
		reduced.free()
		if not distant:
			return false
		gait.fit_route(entry.stretch.y - entry.stretch.x)
		gait.route_pose(actor.position.z, entry.stretch, entry.direction, true)
		entry.route_gait = gait
		i += 1
	return i == COATS.size()

func _review() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() == 2 and args[0] == "--play" and args[1].is_absolute_path():
		var live = load("res://main.tscn").instantiate()
		root.add_child(live)
		current_scene = live
		await live._start_game()
		if not _install_routes(live, args[1]):
			printerr("Could not install all three quay residents")
			live._finish_quit(false, 1)
		return
	var turning := args.size() == 3 and args[2] == "--turn"
	var route := args.size() == 3 and args[2] == "--route"
	var street := args.size() == 4 and args[2] == "--street" and args[3].is_absolute_path()
	var street_folder := args[3] if street else ""
	var walking := street or route or turning or (args.size() == 3 and args[2] == "--walk")
	if walking:
		args.resize(2)
	if args.size() != 2 or not args[0].is_absolute_path() or not args[1].is_absolute_path():
		printerr("Supply absolute paths for the model directory and a new capture directory.")
		quit(2)
		return
	if DisplayServer.get_name() == "headless" or DirAccess.dir_exists_absolute(args[1]) \
			or DirAccess.make_dir_recursive_absolute(args[1]) != OK:
		printerr("Use a graphical renderer and a new capture directory.")
		quit(2)
		return
	root.disable_3d = true
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	await game._start_game()
	game.process_mode = Node.PROCESS_MODE_DISABLED
	game.ui.hide()
	var camera := Camera3D.new()
	root.add_child(camera)
	camera.make_current()
	camera.fov = 39
	camera.far = 19
	var residents: Array[Node3D] = []
	for i in COATS.size():
		var file := args[0].path_join(COATS[i] + "-rest.glb")
		var model := _candidate(file, 15 if i == 0 else 65)
		if not model:
			printerr("Invalid resident model ", file)
			game._finish_quit(false, 1)
			return
		var original: Node3D = game.get_node("Quay neighbour %d" % (i + 1))
		original.hide()
		game.add_child(model)
		model.global_transform = original.global_transform
		residents.append(model)
	root.disable_3d = false
	Engine.max_fps = 0
	for i in residents.size():
		var model := residents[i]
		var gait := preload("res://tools/quay_resident_gait.gd").new()
		if walking and (not gait.setup(model.find_children("*", "Skeleton3D", true, false)[0]) \
				or not gait.fit_shoes(model.find_children("*", "MeshInstance3D", true, false)[0])):
			printerr("Unknown walking rig")
			game._finish_quit(false, 1)
			return
		if street:
			var reduced := _candidate(street_folder.path_join(COATS[i] + "-rest.glb"), 15 if i == 0 else 65)
			var distant := _attach_street(model, reduced) if reduced else null
			if reduced:
				reduced.free()
			if not distant:
				printerr("Incompatible street model for ", COATS[i])
				game._finish_quit(false, 1)
				return
		var eye_y: float = [1.555, 1.57, 1.68][i]
		var start := model.global_transform
		for view in 4:
			game.time_mode = int(view >= 2)
			game._update_daylight(0)
			var close := view % 2 == 1
			var target := Vector3(0, eye_y if close else .9, 0)
			var offset := Vector3(-.25, .02, -.73) if close else Vector3(.43, .23, -3.2)
			if walking:
				if street:
					gait.pose_at(gait.STRIDE * (.275 if view < 2 else .775))
				elif route:
					model.global_transform = start * gait.turnaround([-.21, .45, 1.35, 1.71][view], 1.25, -1 if i == 1 else 1)
				elif turning:
					var yaw := gait.pivot([.1, .3, .5, .9][view], 1)
					model.global_transform = start.rotated_local(Vector3.UP, yaw)
				else:
					gait.pose_at(gait.STRIDE * [.025, .275, .525, .775][view])
				target = Vector3(0, .87, 0)
				offset = Vector3(-2.87, .49, -1.12)
				if street:
					# View Green from the water side to clear the promenade trees.
					if i == 2:
						offset.x *= -1
					offset = offset.normalized() * (8.75 if view % 2 == 0 else 9.25)
			camera.look_at_from_position(start * (target + offset), start * target)
			game.solid_core_camera_guard.refresh()
			for j in 6:
				await RenderingServer.frame_post_draw
			var path := args[1].path_join("quay-%d-%d.png" % [i, view])
			if root.get_texture().get_image().save_png(path) != OK:
				printerr("Could not save ", path)
				game._finish_quit(false, 1)
				return
			print(path.get_file())
	game._finish_quit(false)
