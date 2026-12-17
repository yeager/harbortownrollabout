extends "res://tools/harbor_visibility_attribution.gd"
## Frozen wall projection test with an independent opaque coverage control.
func run() -> void:
	assert(DisplayServer.get_name() != "headless")
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--output-dir="):output_dir=arg.trim_prefix("--output-dir=")
	assert(output_dir.is_absolute_path());DirAccess.make_dir_recursive_absolute(output_dir)
	seed(74);game=preload("res://main.tscn").instantiate();game.traffic_occupant_random.seed=74;root.add_child(game)
	while not is_instance_valid(game.start_button):await process_frame
	await game._start_game();game.set_process(false);game.set_physics_process(false);game.ui.hide();game.radio_enabled=false;game._sync_radio();game.mission_marker.hide()
	for label:Label3D in game.find_children("*","Label3D",true,false):label.hide()
	game.time_mode=1 if "--night" in OS.get_cmdline_user_args() else 0;game._update_daylight(0)
	root.mode=Window.MODE_WINDOWED
	for frame in 4:await process_frame
	root.size=Vector2i(1280,800)
	for frame in 4:await process_frame
	paused=true;Engine.time_scale=0;game.camera.make_current();game.camera.fov=52;game.camera.near=.04
	var boat:Node3D=game.south_moored_vessels[0].boat
	game.camera.global_position=boat.to_global(Vector3(3,3.5,10));game.camera.look_at(boat.to_global(Vector3(0,1,5.5)))
	_refresh_visibility()
	var truck: Node3D = game.parked_cars[game.LADDER_TRUCK]
	var wall: MeshInstance3D
	for section in game.building_occluder_cores:
		if section.global_position.distance_to(Vector3(-8.21,3.54,17.0325)) < .01:
			wall = section
	assert(wall and wall.mesh is BoxMesh)
	var camera: Camera3D = game.camera
	var stern := camera.global_transform
	for label in ["stern","oblique","open"]:
		camera.global_transform = stern
		if label != "stern":
			camera.global_position = Vector3(-6.5,2.4,6) if label=="oblique" else Vector3(-11,3,4)
			camera.look_at(truck.global_position+Vector3.UP*2)
		_refresh_visibility()
		var sources := {}
		var eye := wall.to_local(camera.global_position)
		var inverse := wall.global_transform.affine_inverse()
		var box := wall.get_aabb().grow(-.06)
		for part: MeshInstance3D in truck.find_children("*","MeshInstance3D",true,false):
			if not part.is_visible_in_tree() or not part.layers or not part.mesh: continue
			if part.cast_shadow not in [0,1] or part.custom_aabb.has_volume(): continue
			var local := part.get_aabb().grow(part.extra_cull_margin + .015)
			if covered(eye,box,inverse*part.global_transform,local):
				sources[part] = [part.layers,part.cast_shadow]
		print(label," selected ",sources.size()," viewport ",root.use_occlusion_culling)
		var layers := {}
		for part: MeshInstance3D in truck.find_children("*","MeshInstance3D",true,false):
			if not part.is_visible_in_tree() or not part.layers or not part.mesh: continue
			if part.material_overlay or part.transparency != 0.0: continue
			var opaque := part.mesh.get_surface_count() > 0
			for surface in part.mesh.get_surface_count():
				var finish := part.get_active_material(surface) as BaseMaterial3D
				if not finish or finish.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED or finish.next_pass:
					opaque = false
					break
			if opaque: layers[part] = part.layers
		for state in ["original","wall","restored","hidden","final"]:
			if state in ["hidden","final"]:
				for part: GeometryInstance3D in layers:
					part.layers = 0 if state == "hidden" else layers[part]
			for part: MeshInstance3D in sources:
				if state == "wall":
					if part.cast_shadow == 0: part.layers = 0
					else: part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
				elif state == "restored":
					part.layers = sources[part][0]
					part.cast_shadow = sources[part][1]
			var samples := []
			for frame in 20:
				await RenderingServer.frame_post_draw
				if frame >= 16:
					samples.append([RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME),RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)])
			var stamp: String = label+"-"+state
			print(stamp," ",samples)
			var error := root.get_texture().get_image().save_png(output_dir.path_join(stamp+".png"))
			assert(error == OK)
			results.append({"view":stamp,"opaque":layers.size(),"samples":samples,"selected":sources.size(),"camera":str(camera.global_transform)})
		FileAccess.open(output_dir.path_join("results.json"),FileAccess.WRITE).store_string(JSON.stringify(results,"  "))
	Engine.time_scale=1
	paused=false
	game._finish_quit(false)

static func covered(eye:Vector3,box:AABB,pose:Transform3D,bounds:AABB) -> bool:
	# The wall's local middle rectangle lies entirely inside opaque brick.
	if absf(eye.x) < 1.0: return false
	for i in 8:
		var corner := pose * bounds.get_endpoint(i)
		if corner.x * signf(eye.x) >= -box.size.x*.5: return false
		var point := eye.lerp(corner,eye.x/(eye.x-corner.x))
		if absf(point.y) >= box.size.y*.5 or absf(point.z) >= box.size.z*.5: return false
	return true
