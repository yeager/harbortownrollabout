extends SceneTree

# Compare a separately imported district against the current scene without
# changing the live asset or letting the canal animation affect the result.
func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() != 1 or not args[0].is_absolute_path():
		printerr("Supply the absolute path to the candidate .scn after --")
		quit(2)
		return
	var candidate := load(args[0]) as PackedScene
	if not candidate:
		quit(2)
		return
	root.msaa_3d = Viewport.MSAA_2X
	root.use_occlusion_culling = false
	var district = load("res://environment/sickla_udde.tscn").instantiate()
	root.add_child(district)
	var other := candidate.instantiate()
	var caster := district.get_node("District").find_child("Block silhouettes", true, false) as MeshInstance3D
	var replacement := other.find_child("Block silhouettes", true, false) as MeshInstance3D
	if not caster or not replacement or not replacement.mesh:
		other.free()
		quit(2)
		return
	var original := caster.mesh
	var alternate := replacement.mesh
	other.free()
	district.show_cart()
	district.set_physics_process(false)
	var canal: ShaderMaterial = district.get_node("Canal").mesh.material
	canal.shader = canal.shader.duplicate()
	canal.shader.code = canal.shader.code.replace("TIME", "1.0")
	await physics_frame
	await physics_frame
	var folder := OS.get_environment("XDG_DATA_HOME")
	if not folder.is_absolute_path() or not root.get_texture():
		quit(2)
		return
	for view in 12:
		if view < 10:
			for step in 360:
				district.cart.drive(1.0, 0.0, 1.0 / 60)
			district.cart.view(district.camera)
		elif view == 10:
			district.show_entrance()
		else:
			district.show_overview()
		var baseline: Image
		for phase in 3:
			caster.mesh = alternate if phase == 1 else original
			for frame in 10:
				await process_frame
				await RenderingServer.frame_post_draw
			var capture := root.get_texture().get_image()
			if phase == 0:
				baseline = capture
			elif phase == 2 and capture.get_data() != baseline.get_data():
				printerr("Baseline changed at view ", view)
				quit(1)
				return
			print("VIEW ", view, " ", phase, " ",
				RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME),
				" ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME))
			if capture.save_png(folder.path_join("%d-%d.png" % [view, phase])) != OK:
				quit(1)
				return
	quit()
