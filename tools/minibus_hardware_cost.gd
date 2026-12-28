extends SceneTree
## Compare the parked minibus with four merged hardware surfaces on the townhouse approach.
## Run graphically with fresh XDG paths. Add -- --reverse to swap order or -- --images for paired PNGs.

const Batch = preload("res://scripts/parked_vehicle_batch.gd")
const PREFIXES := ["Alloy spoke", "Loading step tread", "Rear door hinge", "Sliding door step traction rib",
		"Cab ventilation slat", "Cab headrest post", "Lower intake louvre", "Horizontal grille slat"]
const AIM := Vector3(-31.2, 2.7, -38)

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	if DisplayServer.get_name() == "headless":
		printerr("A graphical renderer is required")
		quit(1)
		return
	var game = preload("res://main.tscn").instantiate()
	root.add_child(game)
	while not is_instance_valid(game.start_button) or not game.start_button.is_inside_tree():
		await process_frame
	game._on_vehicle_selected(2)
	game._start_game()
	game.set_process(false)
	game.paused = true
	game.ui.hide()
	var camera := Camera3D.new()
	game.add_child(camera)
	camera.make_current()
	camera.far = 56
	Engine.max_fps = 0
	game.time_mode = 0
	game._update_daylight(0)
	game.process_mode = Node.PROCESS_MODE_DISABLED

	var van := game.get_node("Polisstationen/PoliceVehicleYard/PoliceMinibus") as Node3D
	var parts: Array[MeshInstance3D] = []
	var started := Time.get_ticks_usec()
	for part: MeshInstance3D in van.find_children("*", "MeshInstance3D", true, false):
		if part.layers != 1:
			continue
		for prefix in PREFIXES:
			if part.name.begins_with(prefix):
				parts.append(part)
				break
	assert(not parts.is_empty())
	var count := Batch.build(van, "", [], false, true, parts)
	print("Hardware sources and surfaces ", count, " preparation us ", Time.get_ticks_usec() - started)
	var combined := van.get_node("Batched park geometry") as MeshInstance3D
	var sources := parts.filter(func(part): return part.layers == 0)
	assert(count.x == sources.size() and count.y == combined.mesh.get_surface_count())
	var args := OS.get_cmdline_user_args()
	var images := "--images" in args
	var order := [0, 1, 1, 0, 1, 0, 0, 1]
	if "--reverse" in args:
		order.reverse()
	for view in 2:
		var offset := Vector3(0, 6, -21) if view == 0 else Vector3(0, 0, -18)
		for block in range(-2, 2 if images else order.size()):
			var variant: int = order[block]
			for source: MeshInstance3D in sources:
				source.layers = 1 - variant
			combined.visible = variant == 1
			var times := PackedFloat64Array()
			var draws := PackedInt32Array()
			for step in range(-12, 24):
				var eye := AIM + offset + Vector3.RIGHT * lerpf(-12, 12, maxf(step, 0) / 23.0)
				camera.look_at_from_position(eye, AIM)
				game.solid_core_camera_guard.refresh()
				var start := Time.get_ticks_usec()
				await RenderingServer.frame_post_draw
				if step < 0 or block < 0:
					continue
				times.append((Time.get_ticks_usec() - start) * .001)
				draws.append(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
				if images:
					var path := "user://minibus-%d-%02d-%d.png" % [view, step, variant]
					var status := root.get_texture().get_image().save_png(path)
					assert(status == OK)
			if block >= 0 and not images:
				print("TRIAL ", view, " ", variant, " ", times, " | ", draws)
	if images:
		print("Paired minibus captures in ", OS.get_user_data_dir())
	game._finish_quit(false)
