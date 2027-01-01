extends SceneTree
## Use a fresh profile with --disable-vsync --fixed-fps 60. Repeat with -- --flip.
const OFFSETS := [
	Vector3(10,6,12), Vector3(-8,7,-10), Vector3(12,-2,12),
	Vector3(3.2,3.8,1.4), Vector3(25,6,21), Vector3(8,5,-12),
]
const FRAMES := 24

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	if DisplayServer.get_name() == "headless" or RenderingServer.get_current_rendering_method() != "gl_compatibility":
		printerr("This profile requires a Compatibility display")
		quit(2)
		return
	var flip := int("--flip" in OS.get_cmdline_user_args())
	seed(74)
	root.size = Vector2i(960, 760)
	root.disable_3d = true
	var game = preload("res://main.tscn").instantiate()
	root.add_child(game)
	await game._start_game()
	game.process_mode = Node.PROCESS_MODE_DISABLED
	game.ui.hide()
	game.paused = true
	game.time_mode = 0
	game._update_daylight(0)
	game.graphics_quality.select("adaptive_resolution", 0)
	var camera: Camera3D = game.camera
	camera.far = 47
	camera.fov = 52
	Engine.max_fps = 0
	var villas = game.suburban_villas
	root.disable_3d = false
	for view in OFFSETS.size():
		for index in [2, 3]:
			var lot := villas.get_node("Villa " + str(12 + index * 2)) as Node3D
			var closed: ShaderMaterial = villas.roof_finishes[index]
			var panels := lot.find_children("*", "MeshInstance3D", true, false).filter(
				func(part): return part.get_active_material(0) == closed)
			assert(panels.size() == (3 if index == 2 else 4))
			var original := ShaderMaterial.new()
			original.shader = preload("res://environment/villa_roof.gdshader")
			for key in ["tiled", "coated_steel", "roof_color"]:
				original.set_shader_parameter(key, closed.get_shader_parameter(key))
			for finish in [original, closed]:
				finish.set_shader_parameter("snow_cover", 1.0 if view == 5 else 0.0)
			var target := Vector3(-1.65, 5.6 if index == 3 else 3.8, -4.0)
			if view == 3:
				target = Vector3(.4, 6.65 if index == 3 else 4.1, -4)
			camera.look_at_from_position(lot.to_global(target + OFFSETS[view]), lot.to_global(target))
			if game.solid_core_camera_guard:
				game.solid_core_camera_guard.refresh()
			var captures := {}
			for block in [0,1,1,0,1,0,0,1]:
				var mode := int(block) ^ flip
				for panel in panels:
					panel.material_override = closed if mode else original
				for frame in 7:
					await RenderingServer.frame_post_draw
				var start := Time.get_ticks_usec()
				for frame in FRAMES:
					await RenderingServer.frame_post_draw
				var ms := (Time.get_ticks_usec() - start) / (1000.0 * FRAMES)
				var draws := RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)
				print("SITE ", view * 2 + index - 2, " ", mode, " ", draws, " ", ms)
				if not captures.has(mode):
					captures[mode] = root.get_texture().get_image().get_data()
			print(lot.name, " view ", view, " exact match ", captures[0] == captures[1])
			for panel in panels:
				panel.material_override = closed
	game._finish_quit(false)
