extends SceneTree

# Optional local GLBs. Never substitute untested rigs in the playable scene.
const COATS := ["Blue", "Rust", "Green"]

const Cast := preload("res://characters/quay_cast.gd")

func _initialize() -> void:
	_review.call_deferred()

func _review() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() == 2 and args[0] in ["--play", "--menu"] and args[1].is_absolute_path():
		var live = load("res://main.tscn").instantiate()
		Cast.install(live, args[1])
		root.add_child(live)
		current_scene = live
		if args[0] == "--menu":
			return
		await live._start_game()
		if live.walker_data.filter(func(entry): return entry.has("route_gait")).size() != COATS.size():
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
		var model := Cast._candidate(file, 15 if i == 0 else 65)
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
			var reduced := Cast._candidate(street_folder.path_join(COATS[i] + "-rest.glb"), 15 if i == 0 else 65)
			var distant := Cast._attach_street(model, reduced) if reduced else null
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
