extends SceneTree
## Render with a graphical driver. The camera looks straight at the running surface.

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	const Game = preload("res://scripts/main.gd")
	var camera := Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = .32
	camera.position.z = 1.0
	root.add_child(camera)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-15, 20, 0)
	root.add_child(sun)
	for id in Game.EVERYDAY:
		var car: Node3D = load(Game.VEHICLE_SCENES_ALL[id]).instantiate()
		var wheel := MeshInstance3D.new()
		wheel.mesh = car.find_child("Tire and alloy*", true, false).mesh
		root.add_child(wheel)
		car.free()
		var frames: Array[Image] = []
		for angle in [0, 15, 360]:
			wheel.rotation_degrees.x = angle
			for i in 3:
				await RenderingServer.frame_post_draw
			frames.append(root.get_texture().get_image())
		var center := frames[0].get_size() / 2
		var scale := frames[0].get_height() / camera.size
		var rib := 0.0
		var groove := 0.0
		var motion := 0.0
		var wrap := 0.0
		for row in range(-60, 60):
			var y := center.y + row
			rib += frames[0].get_pixel(center.x + roundi(.022 * scale), y).r
			groove += frames[0].get_pixel(center.x, y).r
			for mm in range(50, 73):
				var x := center.x + roundi(mm * .001 * scale)
				var first := frames[0].get_pixel(x, y).r
				motion += absf(first - frames[1].get_pixel(x, y).r)
				wrap += absf(first - frames[2].get_pixel(x, y).r)
		print("Tread ", id, " rib ", rib, " groove ", groove, " motion ", motion, " wrap ", wrap)
		assert(rib > groove * 1.25 and motion > 1.0 and wrap < motion * .05)
		wheel.free()
	quit()
