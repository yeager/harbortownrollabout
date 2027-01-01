extends SceneTree
## Graphical regression. Compare opposite lighting on one pitched roof sample.

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	if DisplayServer.get_name() == "headless":
		quit(2)
		return
	root.size = Vector2i(640, 480)
	var panel := MeshInstance3D.new()
	var sheet := PlaneMesh.new()
	sheet.size = Vector2(3.0, 3.0)
	panel.mesh = sheet
	panel.rotation.z = -.61
	var finish := ShaderMaterial.new()
	finish.shader = preload("res://environment/villa_roof.gdshader")
	finish.set_shader_parameter("roof_color", Color("#815448"))
	panel.material_override = finish
	root.add_child(panel)
	var camera := Camera3D.new()
	root.add_child(camera)
	camera.set_orthogonal(1.2, .1, 10.0)
	var up := panel.basis.y
	camera.look_at_from_position(up * 3.0, Vector3.ZERO, panel.basis.x)
	var sun := DirectionalLight3D.new()
	root.add_child(sun)
	for mode in ["plain", "tiled", "snow"]:
		finish.set_shader_parameter("tiled", mode != "plain")
		finish.set_shader_parameter("snow_cover", 1.0 if mode == "snow" else 0.0)
		var frames: Array[Image] = []
		for side in [-1, 1]:
			sun.look_at_from_position(up + Vector3.BACK * side, Vector3.ZERO)
			for frame in 6:
				await RenderingServer.frame_post_draw
			frames.append(root.get_texture().get_image())
		# The camera views the plane normally. A flat finish is symmetric.
		var change := 0.0
		for x in range(80, 560):
			change += absf(frames[0].get_pixel(x, 240).r - frames[1].get_pixel(x, 240).r)
		change /= 480.0
		print(mode, " mean red response ", change)
		if (change < .04 if mode == "tiled" else change > .01):
			printerr("Incorrect roof response to opposite light directions")
			quit(1)
			return
	quit()
