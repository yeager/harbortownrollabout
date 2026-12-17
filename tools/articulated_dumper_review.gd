extends SceneTree
const Rig = preload("res://scripts/articulated_dumper_rig.gd")
var output := ""
var model_path := ""
var only_view := ""


func _initialize() -> void:
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--model="): model_path = argument.trim_prefix("--model=")
		if argument.begins_with("--output-dir="): output = argument.trim_prefix("--output-dir=")
		if argument.begins_with("--only-view="): only_view = argument.trim_prefix("--only-view=")
	assert(model_path.is_absolute_path() and output.is_absolute_path())
	assert(DisplayServer.get_name() != "headless")
	capture.call_deferred()


func capture() -> void:
	DirAccess.make_dir_recursive_absolute(output)
	root.size = Vector2i(1280, 900)
	root.msaa_3d = Viewport.MSAA_4X
	var stage := Node3D.new()
	root.add_child(stage)
	var document := GLTFDocument.new()
	var state := GLTFState.new()
	assert(document.append_from_file(model_path, state) == OK)
	var model := document.generate_scene(state) as Node3D
	stage.add_child(model)
	var rig := Rig.new()
	rig.bind(model)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-42, -35, 0)
	sun.light_energy = 1.2
	sun.shadow_enabled = true
	stage.add_child(sun)
	var world := WorldEnvironment.new()
	world.environment = Environment.new()
	world.environment.background_mode = Environment.BG_COLOR
	world.environment.background_color = Color(0.13, 0.17, 0.20)
	world.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	world.environment.ambient_light_color = Color(0.8, 0.85, 1)
	world.environment.ambient_light_energy = 0.6
	stage.add_child(world)
	var ground := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(32, 32)
	var finish := StandardMaterial3D.new()
	finish.albedo_color = Color(0.24, 0.26, 0.27)
	finish.roughness = 0.95
	plane.material = finish
	ground.mesh = plane
	ground.position.y = -0.003
	stage.add_child(ground)
	var camera := Camera3D.new()
	stage.add_child(camera)
	camera.current = true
	var views := []
	for pose in [[0, 0], [45, 0], [-45, 35], [0, 69]]:
		for direction in ["front", "back"]:
			views.append({"steer": pose[0], "tip": pose[1], "name": "%s-s%d-t%d" % [direction, pose[0], pose[1]],
				"eye": Vector3(12, 8, 16 if direction == "front" else -17), "target": Vector3(0, 3.0, -1), "fov": 50})
	views.append({"steer": 0, "tip": 69, "name": "hoist-close", "eye": Vector3(6, 4.5, 0), "target": Vector3(1.1, 3, -2.7), "fov": 58})
	views.append({"steer": 45, "tip": 0, "name": "steering-close", "eye": Vector3(3.2, 3.3, -1.2), "target": Vector3(0.4, 1.6, -0.3), "fov": 58})
	views.append({"steer": 45, "tip": 0, "name": "steering-cutaway", "cutaway": true, "eye": Vector3(3.2, 3.3, -1.2), "target": Vector3(0.4, 1.6, -0.3), "fov": 58})
	views.append({"steer": 45, "tip": 1, "name": "roof-transition", "eye": Vector3(2.7, 4.8, -1.4), "target": Vector3(1.0, 3.5, -0.45), "fov": 45})
	if not only_view.is_empty(): views = views.filter(func(view): return view.name == only_view)
	assert(not views.is_empty())
	for view in views:
		rig.pose(view.steer, view.tip)
		var hidden: Array[Node3D] = []
		if view.get("cutaway", false):
			# Clearly labelled inspection view: temporarily hide front/body skins.
			for role in ["front", "tip"]:
				for part: MeshInstance3D in rig.roles[role].find_children("*", "MeshInstance3D", true, false):
					if part.visible: hidden.append(part); part.visible = false
		camera.position = view.eye
		camera.look_at(view.target)
		camera.fov = view.fov
		for frame in 5: await process_frame
		await RenderingServer.frame_post_draw
		assert(root.get_texture().get_image().save_png(output.path_join(view.name + ".png")) == OK)
		for part in hidden: part.visible = true
	FileAccess.open(output.path_join("views.json"), FileAccess.WRITE).store_string(JSON.stringify(views, "\t") + "\n")
	print("AX40_MOTION_REVIEW ", output, " views=", views.size())
	quit()
