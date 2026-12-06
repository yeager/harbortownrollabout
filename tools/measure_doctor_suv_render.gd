extends SceneTree

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	if DisplayServer.get_name() == "headless":
		push_error("Use a graphical renderer for this render-cost probe.")
		quit(1)
		return
	var out := OS.get_environment("DOCTOR_PROFILE")
	assert(not out.is_empty())
	DirAccess.make_dir_recursive_absolute(out)
	root.size = Vector2i(900, 562)
	var viewport := SubViewport.new()
	viewport.size = Vector2i(900, 562)
	viewport.own_world_3d = true
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(viewport)
	var stage := Node3D.new()
	viewport.add_child(stage)
	var environment := WorldEnvironment.new()
	environment.environment = Environment.new()
	environment.environment.background_mode = Environment.BG_COLOR
	environment.environment.background_color = Color(.08,.10,.13)
	environment.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.environment.ambient_light_color = Color(.7,.75,.8)
	environment.environment.ambient_light_energy = .65
	stage.add_child(environment)
	var light := DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-42,-32,0)
	stage.add_child(light)
	var ground := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(200,200)
	ground.mesh = plane
	var finish := StandardMaterial3D.new()
	finish.albedo_color = Color(.19,.21,.23)
	ground.material_override = finish
	ground.position.y = -.01
	stage.add_child(ground)
	var car := load("res://vehicles/doctor_suv.glb").instantiate() as Node3D
	stage.add_child(car)
	var camera := Camera3D.new()
	camera.fov = 55
	stage.add_child(camera)
	camera.current = true
	var report: Dictionary = {"engine": Engine.get_version_info().string, "renderer": RenderingServer.get_current_rendering_method(), "size": [900,562], "measurements": []}
	var meshes := 0
	for node in car.find_children("*", "MeshInstance3D", true, false):
		meshes += 1
	report["mesh_instances"] = meshes
	for lod in [0.0,1.0]:
		viewport.mesh_lod_threshold = lod
		for view in ["front", "rear", "far"]:
			camera.position = {"front": Vector3(3.9,2.3,5.2), "rear": Vector3(3.6,1.94,-4.7), "far": Vector3(21,8,28)}[view]
			camera.look_at(Vector3(0,.9,0))
			for shadows in [false,true]:
				light.shadow_enabled = shadows
				for i in 30:
					await RenderingServer.frame_post_draw
				var frames: Array[Dictionary] = []
				for i in 10:
					await RenderingServer.frame_post_draw
					var rid := viewport.get_viewport_rid()
					frames.append({"visible_calls": RenderingServer.viewport_get_render_info(rid, RenderingServer.VIEWPORT_RENDER_INFO_TYPE_VISIBLE, RenderingServer.VIEWPORT_RENDER_INFO_DRAW_CALLS_IN_FRAME), "shadow_calls": RenderingServer.viewport_get_render_info(rid, RenderingServer.VIEWPORT_RENDER_INFO_TYPE_SHADOW, RenderingServer.VIEWPORT_RENDER_INFO_DRAW_CALLS_IN_FRAME), "primitives": RenderingServer.viewport_get_render_info(rid, RenderingServer.VIEWPORT_RENDER_INFO_TYPE_VISIBLE, RenderingServer.VIEWPORT_RENDER_INFO_PRIMITIVES_IN_FRAME)})
				var label := "%s-lod%d-shadow%d" % [view,int(lod),int(shadows)]
				viewport.get_texture().get_image().save_png(out.path_join(label+".png"))
				report.measurements.append({"view":view,"lod_threshold":lod,"shadows":shadows,"frames":frames})
	var file := FileAccess.open(out.path_join("render-info.json"),FileAccess.WRITE)
	file.store_string(JSON.stringify(report,"\t"))
	file.close()
	print("Doctor SUV render profile: ", meshes, " mesh instances; ", out)
	quit()
