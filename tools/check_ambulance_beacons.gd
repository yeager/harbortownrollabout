extends SceneTree

# Run with a graphical renderer. Measure the actual projected light masks.
const Bodies = preload("res://scripts/local_vehicle_bodies.gd")

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	if DisplayServer.get_name() == "headless":
		printerr("The ambulance beacon check needs a graphical renderer.")
		quit(1)
		return
	var bodies := Bodies.new()
	bodies.folder = ProjectSettings.globalize_path("res://vehicle_bodies")
	var shell := bodies._load_shell("medkl")
	if not shell:
		printerr("Missing fitted ambulance van")
		quit(1)
		return
	var panel := shell.find_child("Ambulance van", true, false) as MeshInstance3D
	if not panel or not panel.get_active_material(0) is StandardMaterial3D:
		printerr("The ambulance body or paint material is missing")
		shell.free()
		quit(1)
		return
	var finish := Bodies._body_finish("medkl", panel, panel.get_active_material(0))
	panel.set_surface_override_material(0, finish)
	var view := SubViewport.new()
	view.size = Vector2i(480, 240)
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(view)
	view.add_child(shell)
	var camera := Camera3D.new()
	view.add_child(camera)
	camera.set_orthogonal(1.2, .03, 6)
	var passed := true
	for end in [-1, 1]:
		var aim := Vector3(-.04, 2.55, -.6) if end < 0 else Vector3(-.155, 2.66, 2.55)
		camera.look_at_from_position(aim + Vector3(0, .35, 3 * end), aim)
		var frames: Array[Image] = []
		for phase in [0, -1, 1, 2]:
			finish.set_shader_parameter("lamps", Vector4(0, 0, 0, phase))
			for j in 3:
				await RenderingServer.frame_post_draw
			frames.append(view.get_texture().get_image())
		passed = check_masks(frames, end) and passed
	quit(0 if passed else 1)

func check_masks(frames: Array[Image], end: int) -> bool:
	var counts := Vector2i.ZERO
	var leaks := 0
	var mismatch := 0
	# 200 pixels per metre. Leave a margin inside the central unlit panel.
	var gap := 50 if end < 0 else 80
	for y in frames[0].get_height():
		for x in frames[0].get_width():
			var off := frames[0].get_pixel(x, y).b
			var left := frames[1].get_pixel(x, y).b - off > .12
			var right := frames[2].get_pixel(x, y).b - off > .12
			var steady := frames[3].get_pixel(x, y).b - off > .12
			var swapped := (left and (x - 240) * end > 0) or (right and (x - 240) * end < 0)
			if swapped or (left and right) or steady != (left or right):
				mismatch += 1
			if steady and abs(x - 240) < gap:
				leaks += 1
			counts.x += int(left)
			counts.y += int(right)
	print("End ", end, " lit pixels ", counts, " middle ", leaks, " phase errors ", mismatch)
	return counts.x > 300 and counts.y > 300 and leaks == 0 and mismatch == 0
