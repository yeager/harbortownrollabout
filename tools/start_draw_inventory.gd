extends "res://tools/city_render_attribution.gd"
## Short draw-count diagnostic at the normal playing camera. No timing claims.
func counts() -> Vector2i:
	for frame in 4:
		await process_frame
		await RenderingServer.frame_post_draw
	return Vector2i(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME),
		RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME))

# Compatibility counts shadow draws with visible draws. Only the primitive
# counters distinguish the two passes on the pinned renderer.
func root_primitives() -> Vector2i:
	return Vector2i(root.get_render_info(Viewport.RENDER_INFO_TYPE_VISIBLE, Viewport.RENDER_INFO_PRIMITIVES_IN_FRAME),
		root.get_render_info(Viewport.RENDER_INFO_TYPE_SHADOW, Viewport.RENDER_INFO_PRIMITIVES_IN_FRAME))

func run() -> void:
	var drive_steps := 0
	for option in OS.get_cmdline_user_args():
		if option.begins_with("--drive-steps="):
			drive_steps = option.trim_prefix("--drive-steps=").to_int()
	assert(drive_steps >= 0)
	seed(74)
	game = load("res://main.tscn").instantiate()
	game.traffic_occupant_random.seed = 74
	game.traffic_colour_offset = 0
	root.add_child(game)
	await game._start_game()
	game.set_process(false)
	game.set_physics_process(false)
	game.time_mode = 0 if "--day" in OS.get_cmdline_user_args() else 1
	for tick in 60:
		game._process(1.0/60)
	if drive_steps > 0:
		game.mouse_gas = true
		for step in drive_steps:
			game._process(1.0/60)
		game.mouse_gas = false
	if DisplayServer.get_name() == "headless":
		people_inventory()
		game._finish_quit(false)
		return
	paused = true
	# Let visibility ranges and cached shadows settle before the first removal.
	for frame in 20:
		await RenderingServer.frame_post_draw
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
	var passes := root_primitives()
	print("DRIVE ", drive_steps, " position ", game.ambulance.global_position, " root visible/shadow primitives ", passes)
	print("BASE ",base," camera ",game.camera.global_transform," size ",root.size)
	root.get_texture().get_image().save_png(OS.get_cache_dir().path_join("ax-start.png"))
	var targets := labels.slice(0, 10)
	if groups.has("player") and not targets.has("player"):
		targets.append("player")
	for label in targets:
		select_group(label,true)
		var removed := await counts()
		var hidden_passes := root_primitives()
		select_group(label,false)
		var restored := await counts()
		print("GROUP ",label," candidates ",candidates[label]," reduction ",base - removed," drift ",restored - base)
		var restored_passes := root_primitives()
		if restored == base and restored_passes == passes:
			print("VERIFIED ", label, " draws ", base.x - removed.x, " visible/shadow primitives ", passes - hidden_passes)
		else:
			print("UNSTABLE ", label, " visible/shadow primitive drift ", restored_passes - passes)
		passes = restored_passes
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
