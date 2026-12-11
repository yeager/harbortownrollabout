extends SceneTree
## Offline scene inventory, not a draw-call or visibility measurement.
## Run with a fresh XDG_DATA_HOME and -- --output=/absolute/path.json.
## Add --city for the complete city; --shopping-view adds an AABB/frustum proxy.

var branches: Array[Dictionary] = []
var minimum_geometry := 20
var frustum: Array[Plane] = []
var inside_point := Vector3.ZERO
var view_mask := 0

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var output := ""
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--output="):
			output = argument.trim_prefix("--output=")
	if not output.is_absolute_path():
		printerr("Pass --output=/absolute/path.json")
		quit(2)
		return
	if FileAccess.file_exists(preload("res://l10n/localization.gd").SETTINGS_PATH) or FileAccess.file_exists("user://graphics.cfg"):
		printerr("Use an isolated user directory without saved preferences")
		quit(2)
		return
	seed(74)
	var game = load("res://main.tscn").instantiate()
	game.traffic_occupant_random.seed = 74
	root.add_child(game)
	game._start_game()
	game.set_process(false)
	# Let replaced models queued for deletion leave the tree first.
	for frame in 3:
		await process_frame
	var city := "--city" in OS.get_cmdline_user_args()
	var shopping_view := "--shopping-view" in OS.get_cmdline_user_args()
	if shopping_view:
		root.size = Vector2i(960, 600)
		game.ambulance.position = Vector3(-198.247, game._surface_height(-198.247, -42.0), -42.0)
		game.ambulance.rotation.y = -PI / 2.0
		game._update_camera(0, true)
		frustum.assign(game.camera.get_frustum())
		inside_point = game.camera.global_transform * Vector3(0, 0, -1)
		view_mask = game.camera.cull_mask
		assert(game.camera.is_position_in_frustum(inside_point))
		assert(intersects_view(AABB(inside_point - Vector3.ONE * .01, Vector3.ONE * .02)))
		var behind: Vector3 = game.camera.global_transform * Vector3(0, 0, 10)
		assert(not intersects_view(AABB(behind - Vector3.ONE, Vector3.ONE * 2)))
		var beyond: Vector3 = game.camera.global_transform * Vector3(0, 0, -game.camera.far * 2)
		assert(not intersects_view(AABB(beyond - Vector3.ONE, Vector3.ONE * 2)))

	minimum_geometry = 100 if city else 20
	var subject: Node = game if city else game.ambulance
	var totals := inventory(subject, subject)
	branches.sort_custom(func(a: Dictionary, b: Dictionary): return a.geometry > b.geometry)
	var file := FileAccess.open(output, FileAccess.WRITE)
	if file == null:
		printerr("Cannot write inventory: ", error_string(FileAccess.get_open_error()))
		game._finish_quit(false, 1)
		return
	var traffic_roots: Array[String] = []
	var parked_roots: Array[String] = []
	if city:
		for item in game.traffic_data:
			traffic_roots.append(str(subject.get_path_to(item.actor)))
		for car in game.parked_cars:
			parked_roots.append(str(subject.get_path_to(car)))
	file.store_string(JSON.stringify({
		"note": "Tree visibility and nonzero layers are not actual renderer visibility. Optional frustum_candidates uses transformed AABBs and camera layers, ignoring occlusion, visibility distances, mesh LODs and shadow passes. Source surfaces are not draw calls. Parent rows overlap descendants.",
		"scope": "city" if city else "player",
		"traffic_roots": traffic_roots,
		"parked_roots": parked_roots,
		"minimum_branch_geometry": minimum_geometry,
		"shopping_view": shopping_view,
		"viewport_size": str(root.size),
		"vehicle_index": game.vehicle_index,
		"totals": totals,
		"branches": branches
	}, "\t"))
	file.close()
	print("Geometry inventory: ", output, " | ", totals)
	game._finish_quit(false, 0)

func inventory(node: Node, model_root: Node) -> Dictionary:
	var result := {"geometry": 0, "visible_in_tree": 0, "visible_nonzero_layers": 0, "source_surfaces": 0, "frustum_candidates": 0}
	if node is GeometryInstance3D:
		result.geometry = 1
		result.visible_in_tree = int(node.is_visible_in_tree())
		result.visible_nonzero_layers = int(node.is_visible_in_tree() and node.layers != 0)
		if result.visible_nonzero_layers and not frustum.is_empty() and node.layers & view_mask:
			result.frustum_candidates = int(intersects_view(node.global_transform * node.get_aabb()))
		if node is MeshInstance3D and node.mesh != null:
			result.source_surfaces = node.mesh.get_surface_count()
	for child in node.get_children():
		var subtotal := inventory(child, model_root)
		for key in result:
			result[key] += subtotal[key]
	if result.geometry >= minimum_geometry:
		var row := result.duplicate()
		row.path = str(model_root.get_path_to(node))
		row.script = node.get_script().resource_path if node.get_script() != null else ""
		row.scene = node.scene_file_path
		if node is Node3D:
			row.world_position = str(node.global_position)
		branches.append(row)
	return result

func intersects_view(bounds: AABB) -> bool:
	# Determine each plane's inside sign from a known interior camera point.
	# An entire AABB outside any plane cannot intersect the camera frustum.
	for plane in frustum:
		var inside_positive := plane.distance_to(inside_point) >= 0.0
		var any_inside := false
		for corner in 8:
			var distance := plane.distance_to(bounds.get_endpoint(corner))
			if (inside_positive and distance >= 0.0) or (not inside_positive and distance <= 0.0):
				any_inside = true
				break
		if not any_inside:
			return false
	return true
