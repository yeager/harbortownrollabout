extends "res://tools/start_draw_inventory.gd"
## Compare enclosed hardware shadow cost at fixed poses. Keep wall and door shadows.
const Trim = preload("res://scripts/ambulance_trim_batch.gd")

func run() -> void:
	if DisplayServer.get_name() == "headless":
		quit(2)
		return
	seed(74)
	game = load("res://main.tscn").instantiate()
	game.traffic_occupant_random.seed = 74
	root.add_child(game)
	await game._start_game()
	game.set_process(false)
	game.set_physics_process(false)
	game.ui.hide()
	game.time_mode = 2
	game.weather.season_setting = 2
	game.weather.weather_setting = 1
	game.weather.tick(160)
	game._process(0)
	await process_frame
	paused = true
	var parts: Array[MeshInstance3D] = []
	for part in game.vehicle_model.get_node("Ambulans | Pickup 9310").get_children():
		if part is MeshInstance3D and part.is_visible_in_tree() and part.layers == 1 \
				and Trim.is_patient_fitting(part) and part.name != Trim.EXPOSED_DRAWER:
			parts.append(part)
	print("Enclosed parts ", parts.size())
	if parts.size() != 26 or parts.any(func(p): return p.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF):
		quit(1)
		return
	var isolate := "--isolate" in OS.get_cmdline_user_args()
	if isolate:
		for node in game.find_children("*", "GeometryInstance3D", true, false):
			if not game.ambulance.is_ancestor_of(node):
				node.hide()
		var floor_mesh := MeshInstance3D.new()
		floor_mesh.mesh = PlaneMesh.new()
		floor_mesh.mesh.size = Vector2(40,40)
		game.add_child(floor_mesh)
		floor_mesh.global_position = game.ambulance.global_position
		if is_instance_valid(game.solid_core_camera_guard):
			game.solid_core_camera_guard.requested_enabled = false
		root.use_occlusion_culling = false
	var chase: Transform3D = game.camera.global_transform
	for phase in [0.0, .18, .82, .5]:
		game.day_phase = phase
		game._update_daylight(0)
		for offset in [Vector3.ZERO, Vector3(4,2,-7), Vector3(-5,2,1), Vector3(3,2,7)]:
			game.camera.global_transform = chase
			if offset != Vector3.ZERO:
				game.camera.global_position = game.ambulance.to_global(offset)
				game.camera.look_at(game.ambulance.to_global(Vector3.UP * 1.4))
			for warm in 4:
				await counts()
			var reference: Image
			var baseline: Vector2i
			for casting in [true,false,true]:
				for part in parts:
					part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if casting else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				var sample := await counts()
				var frame := root.get_texture().get_image()
				if reference == null:
					reference = frame
					baseline = sample
					if phase == .18:
						frame.save_png("user://cab%d.png" % offset.z)
				else:
					if isolate and (reference.get_data() != frame.get_data() or (baseline.x == sample.x) != casting):
						printerr("Unexpected shadow result ", phase, offset, baseline, sample)
						quit(1)
						return
					print(phase," ",offset," restored=",casting," saved=",baseline-sample," identical=",reference.get_data()==frame.get_data())
	game._finish_quit(false)
