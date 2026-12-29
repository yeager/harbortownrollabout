extends SceneTree
## Inspect the outward wheel face under fixed lighting with a graphical renderer.

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	const Game = preload("res://scripts/main.gd")
	var camera := Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = .48
	root.add_child(camera)
	camera.look_at_from_position(Vector3.RIGHT, Vector3.ZERO)
	var sun := DirectionalLight3D.new()
	root.add_child(sun)
	sun.rotation_degrees = Vector3(-30, 65, 0)
	var wheel := MeshInstance3D.new()
	root.add_child(wheel)
	for id in Game.EVERYDAY:
		var car: Node3D = load(Game.VEHICLE_SCENES_ALL[id]).instantiate()
		wheel.mesh = car.find_child("Tire and alloy*", true, false).mesh
		car.free()
		for angle in [0, 15]:
			wheel.rotation_degrees.x = angle
			for i in 3:
				await RenderingServer.frame_post_draw
			var image := root.get_texture().get_image()
			var center := image.get_size() / 2
			var scale := image.get_height() / camera.size
			var high := 0.0
			var low := 1.0
			for i in 180:
				var ray := Vector2.from_angle(i * TAU / 180) * scale
				var hub := image.get_pixelv(center + Vector2i(.024 * ray)).get_luminance()
				high = maxf(high, hub)
				low = minf(low, hub)
			print("Wheel ", id, " angle ", angle, " hub range ", high - low)
			assert(high - low < .04, "Spokes break through the wheel hub")
	quit()
