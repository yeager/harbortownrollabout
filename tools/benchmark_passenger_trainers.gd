extends SceneTree
## Compare the two shared shoe meshes with the materials used in the tram.
## Use a graphical renderer. A headless run cannot measure frame draws.

const Finish := preload("res://art/surfaces/model_finish.gd")
const SAMPLES := 20


func _initialize() -> void:
	run.call_deferred()


func original_shoe(shoe: MeshInstance3D) -> void:
	shoe.mesh = preload("res://characters/Trainer.obj")
	for surface in shoe.mesh.get_surface_count():
		var material := StandardMaterial3D.new()
		var index := ["Canvas", "Midsole", "Outsole"].find(shoe.mesh.surface_get_name(surface))
		assert(index >= 0)
		material.albedo_color = Color(["#514b49", "#8c8580", "#353332"][index])
		material.roughness = [.92, .86, .84][index]
		Finish.apply(material, "denim_fabric_04" if index == 0 else "rubber")
		shoe.set_surface_override_material(surface, material)


func run() -> void:
	if DisplayServer.get_name() == "headless":
		push_error("A graphical display is required.")
		quit(1)
		return
	var sun := DirectionalLight3D.new()
	root.add_child(sun)
	sun.rotation = Vector3(-1, 1, 0)
	var camera := Camera3D.new()
	camera.fov = 52
	root.add_child(camera)
	var sets := [Node3D.new(), Node3D.new()]
	for state in 2:
		root.add_child(sets[state])
		for i in 36:
			var shoe := MeshInstance3D.new()
			shoe.position = Vector3(((i % 6) - 2.5) * .19, 0, (floori(i / 6.0) - 2.5) * .26)
			shoe.scale = Vector3.ONE * .72
			if state == 0:
				original_shoe(shoe)
			else:
				shoe.mesh = preload("res://characters/PassengerTrainer.obj")
				shoe.material_override = preload("res://characters/passenger_trainer.tres")
			sets[state].add_child(shoe)
	Engine.max_fps = 0
	print("SOLE order distance_m candidate frame_ms draws primitives")
	for order in 2:
		for distance in [2, 6, 12]:
			var eye := Vector3(.18, .80, -.57).normalized() * float(distance)
			camera.look_at_from_position(eye, Vector3.ZERO, Vector3.UP)
			for k in [0, 1, 1, 0, 1, 0, 0, 1]:
				var state := int(k) ^ order
				sets[0].visible = state == 0
				sets[1].visible = state == 1
				for j in 6:
					await RenderingServer.frame_post_draw
				var start := Time.get_ticks_usec()
				for j in SAMPLES:
					await RenderingServer.frame_post_draw
				var elapsed := (Time.get_ticks_usec() - start) / (1000.0 * SAMPLES)
				var draws := RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)
				var primitives := RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)
				print("SOLE ", order, " ", distance, " ", state, " ", elapsed, " ", draws, " ", primitives)
	quit()
