extends SceneTree
## Supply a saved pre-culling PackedScene with -- --baseline=/absolute/path.scn.
## A uses the original import. B and C use the new import with culling off and on.
## Alternate all permutations to balance each position in a three-block comparison.

const ORDERS := ["ABC", "BCA", "CAB", "CBA", "ACB", "BAC"]
const FRAMES := 64

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var baseline := ""
	var reverse := "--reverse" in OS.get_cmdline_user_args()
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--baseline="):
			baseline = argument.trim_prefix("--baseline=")
	if not baseline.is_absolute_path() or not FileAccess.file_exists(baseline) or DisplayServer.get_name() == "headless":
		printerr("A graphical display and an absolute --baseline=<scene> are required.")
		quit(1)
		return
	var before := (load(baseline) as PackedScene).instantiate() as Node3D
	var after := preload("res://vehicles/ladder_truck.glb").instantiate() as Node3D
	var finishes := {}
	var count := 0
	for part: MeshInstance3D in after.find_children("*", "MeshInstance3D", true, false):
		var original := before.get_node_or_null(after.get_path_to(part)) as MeshInstance3D
		if not original or original.transform != part.transform or original.mesh.get_surface_count() != part.mesh.get_surface_count():
			printerr("Incompatible baseline at ", part.name)
			before.free()
			after.free()
			quit(1)
			return
		for surface in part.mesh.get_surface_count():
			var mat := part.get_active_material(surface) as StandardMaterial3D
			var old := original.get_active_material(surface) as StandardMaterial3D
			if mat.cull_mode != old.cull_mode:
				assert(old.cull_mode == BaseMaterial3D.CULL_DISABLED and mat.cull_mode == BaseMaterial3D.CULL_BACK)
				finishes[mat] = true
				count += 1
	if count != 814 or finishes.size() != 17:
		printerr("Unexpected baseline or truck import ", count, " / ", finishes.size())
		before.free()
		after.free()
		quit(1)
		return
	root.add_child(before)
	root.add_child(after)
	var camera := Camera3D.new()
	root.add_child(camera)
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("#455764")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color.WHITE
	env.ambient_light_energy = .42
	camera.environment = env
	var sun := DirectionalLight3D.new()
	root.add_child(sun)
	sun.rotation_degrees = Vector3(-42, 35, 0)
	camera.fov = 39
	var target := Vector3(0, 1.84, 0)
	camera.look_at_from_position(target + Vector3(-6.3, .25, .3) * 2.05, target)
	var start_pose := camera.transform
	Engine.max_fps = 0
	root.grab_focus()
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	var viewport := root.get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(viewport, true)
	var orders := ORDERS.duplicate()
	if reverse:
		orders.reverse()
	for shadows in ([false, true] if reverse else [true, false]):
		sun.shadow_enabled = shadows
		var reference: Image
		var block := 0
		for order in ["ABC"] + orders + orders:
			for mode in order:
				before.visible = mode == "A"
				after.visible = mode != "A"
				if after.visible:
					for material: StandardMaterial3D in finishes:
						material.cull_mode = BaseMaterial3D.CULL_BACK if mode == "C" else BaseMaterial3D.CULL_DISABLED
				camera.transform = start_pose
				for frame in 16:
					await RenderingServer.frame_post_draw
				if block < 3:
					var shot := root.get_texture().get_image()
					if not reference:
						reference = shot
					if reference.get_data() != shot.get_data():
						printerr("Image mismatch ", shadows, " ", mode)
						quit(1)
						return
					block += 1
					continue
				var cpu := 0.0
				var gpu := 0.0
				var focused := 0
				var start := Time.get_ticks_usec()
				for frame in FRAMES:
					camera.translate_object_local(Vector3(.001 if frame % 8 < 4 else -.001, 0, 0))
					await RenderingServer.frame_post_draw
					cpu += RenderingServer.viewport_get_measured_render_time_cpu(viewport)
					gpu += RenderingServer.viewport_get_measured_render_time_gpu(viewport)
					focused += int(DisplayServer.window_is_focused())
				var wall := (Time.get_ticks_usec() - start) / (1000.0 * FRAMES)
				var draws := RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)
				var primitives := RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)
				print("SIDE ", int(shadows), " ", block - 3, " ", mode, " ", wall, " ",
					cpu / FRAMES, " ", gpu / FRAMES, " ", focused, " ", draws, " ", primitives)
				if focused != FRAMES or root.size != Vector2i(960, 760):
					printerr("Check focus and window size")
					quit(1)
					return
				block += 1
	quit()
