extends SceneTree
## Render the fitted shells without moving wheels, traffic or time-dependent lighting.
## Use a graphical Compatibility display. Each view must repeat exactly.
const Bodies := preload("res://scripts/local_vehicle_bodies.gd")
const VIEWS := [
	Vector3(.1, .45, 1.9), Vector3(-1.22, .19, .52), Vector3(1.35, .27, -.67),
	Vector3(.11, .35, -1.7), Vector3(-2, .35, 2.1),
]
const PANELS := {
	"medkl": "medical_van", "redg9": "pumper", "redx9": "roadside", "rallyec": "rally_livery",
	"orange": "orange_registration", "red": "tourer", "roadster": "white_roadster", "car1w": "two_door",
	"refusev": "glazed_loader",
}

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	if DisplayServer.get_name() == "headless":
		printerr("Vehicle panel stability requires a graphical display")
		quit(1)
		return
	root.size = Vector2i(960, 760)
	var camera := Camera3D.new()
	root.add_child(camera)
	camera.fov = 42
	camera.current = true
	var light := DirectionalLight3D.new()
	root.add_child(light)
	light.rotation_degrees = Vector3(-52, 21, 0)
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(.27, .31, .38)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color.WHITE
	env.ambient_light_energy = .75
	camera.environment = env
	for key: String in PANELS:
		var document := GLTFDocument.new()
		var state := GLTFState.new()
		var path := ProjectSettings.globalize_path("res://vehicle_bodies/%s.glb" % key)
		if document.append_from_file(path, state) != OK:
			printerr("Cannot open ", path)
			quit(1)
			return
		var scene := document.generate_scene(state)
		root.add_child(scene)
		var mesh := scene.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D
		var finish := Bodies._body_finish(key, mesh, mesh.get_active_material(0), false, false, false, key == "refusev")
		assert(finish.get_shader_parameter(PANELS[key]) == true)
		var panel: String = {"rallyec": "rally_panel", "orange": "registration_plate", "red": "skyline"}.get(key, "service_panel")
		if key not in ["car1w", "roadster", "refusev"]:
			assert(finish.get_shader_parameter(panel) is Texture2D)
		mesh.set_surface_override_material(0, finish)
		var bounds := mesh.global_transform * mesh.get_aabb()
		var center := bounds.get_center()
		for i in VIEWS.size():
			camera.look_at_from_position(center + VIEWS[i] * bounds.size.z, center)
			for frame in 6:
				await RenderingServer.frame_post_draw
			var first := root.get_texture().get_image()
			var pixels := first.get_data()
			var prefix := "user://panel-%s-%d" % [key, i]
			if "--save-views" in OS.get_cmdline_user_args():
				first.save_png(prefix + ".png")
			# A missing body would also yield identical frames.
			if first.get_size() != root.size or first.get_pixel(480, 380) == first.get_pixel(0, 0):
				printerr("Unexpected size or empty view ", key, " ", i)
				quit(1)
				return
			for repeat in 4:
				for frame in 2:
					await RenderingServer.frame_post_draw
				var next := root.get_texture().get_image()
				if next.get_data() != pixels:
					first.save_png(prefix + "-first.png")
					next.save_png(prefix + "-changed.png")
					printerr("Panel changed on ", key, " view ", i, " repeat ", repeat)
					quit(1)
					return
		print(key, " matched in all five fixed views")
		scene.free()
	quit()
