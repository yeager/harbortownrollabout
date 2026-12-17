extends "res://tools/city_render_attribution.gd"
## Short draw-count diagnostic at the normal playing camera. No timing claims.
func counts() -> Vector2i:
	for frame in 4:
		await process_frame
		await RenderingServer.frame_post_draw
	return Vector2i(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME),
		RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME))

func run() -> void:
	seed(74)
	game = load("res://main.tscn").instantiate()
	game.traffic_occupant_random.seed = 74
	root.add_child(game)
	await game._start_game()
	game.set_process(false)
	game.set_physics_process(false)
	game.time_mode = 0 if "--day" in OS.get_cmdline_user_args() else 1
	for tick in 60:
		game._process(1.0/60)
	if DisplayServer.get_name() == "headless":
		people_inventory()
		game._finish_quit(false)
		return
	paused = true
	await counts()
	await counts()
	var owners := {game.ambulance:"player",game.tram:"tram",game.street_signals:"signals"}
	for i in game.parked_cars.size():
		owners[game.parked_cars[i]] = "parked/" + game.VEHICLE_NAMES_ALL[i]
	for item in game.traffic_data: owners[item.actor] = "traffic"
	for item in game.walker_data: owners[item.actor] = "people"
	var candidates := {}
	var frustum: Array[Plane] = game.camera.get_frustum()
	for part: GeometryInstance3D in game.find_children("*","GeometryInstance3D",true,false):
		if not part.is_visible_in_tree() or part.layers == 0: continue
		var label := classify(part,owners)
		if label.begins_with("world_"): label = owner_key(part,label,{})
		if not groups.has(label):
			groups[label] = []
			candidates[label] = 0
		groups[label].append(part)
		original_layers[part] = part.layers
		var box: AABB = part.global_transform * part.get_aabb()
		if game._traffic_in_view(frustum,box.get_center(),box.size.length()*.5):
			candidates[label] += part.mesh.get_surface_count() if part is MeshInstance3D and part.mesh else 1
	var labels := candidates.keys()
	labels.sort_custom(func(a,b):return candidates[a] > candidates[b])
	var base := await counts()
	print("BASE ",base," camera ",game.camera.global_transform," size ",root.size)
	root.get_texture().get_image().save_png(OS.get_cache_dir().path_join("ax-start.png"))
	for label in labels.slice(0,10):
		select_group(label,true)
		var removed := await counts()
		select_group(label,false)
		var restored := await counts()
		print("GROUP ",label," candidates ",candidates[label]," reduction ",base - removed," drift ",restored - base)
		base = restored
	for part in original_layers: assert(part.layers == original_layers[part])
	paused = false
	game._finish_quit(false)

func people_inventory() -> void:
	var frustum: Array[Plane] = game.camera.get_frustum()
	var totals := {}
	var triangle_counts := {}
	for item in game.walker_data:
		for part: MeshInstance3D in item.actor.find_children("*","MeshInstance3D",true,false):
			if not part.is_visible_in_tree() or not part.mesh: continue
			var box: AABB = part.global_transform * part.get_aabb()
			if not game._traffic_in_view(frustum,box.get_center(),box.size.length()*.5): continue
			var mesh := part.mesh
			if not triangle_counts.has(mesh):
				triangle_counts[mesh] = mesh.get_faces().size()/3
			var key := mesh.resource_path.get_file()
			if key.is_empty(): key = mesh.get_class()
			if key == "ArrayMesh": key += "/" + str(mesh.surface_get_name(0)) + "/" + str(triangle_counts[mesh])
			totals[key] = totals.get(key,Vector2i.ZERO) + Vector2i(1,triangle_counts[mesh])
	var keys := totals.keys()
	keys.sort_custom(func(a,b):return totals[a].y > totals[b].y)
	for key in keys.slice(0,20): print(key," instances and source triangles ",totals[key])
