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
		if key in ["redg9", "redx9"] and not await check_truck_lamps(camera, finish, center, key):
			quit(1)
			return
		print(key, " matched in all five fixed views")
		scene.free()
	quit()


func check_truck_lamps(camera: Camera3D, finish: ShaderMaterial, center: Vector3, key: String) -> bool:
	camera.set_orthogonal(4.0, .01, 40)
	camera.look_at_from_position(center + Vector3.FORWARD * 14.0, center)
	# Sample the housings in the 960 x 760 frontal elevation, independent of shader uniforms.
	var off: Image
	for state: Vector3 in [Vector3.ZERO, Vector3(1,0,0), Vector3(-1,0,0), Vector3(2,0,0),
			Vector3(0,1,0), Vector3(0,-1,0), Vector3(0,0,3), Vector3(0,0,5)]:
		finish.set_shader_parameter("lamps", Vector4(0,0,state.y,state.x))
		finish.set_shader_parameter("front_beam", state.z)
		for frame in 3:
			await RenderingServer.frame_post_draw
		var image := root.get_texture().get_image()
		if state == Vector3.ZERO:
			off = image
			continue
		for side in [1, -1]:
			var flash: bool = state.x == 2 or state.x == side
			var outer := 328 if side == 1 else 625
			var inner := 364 if side == 1 else 589
			var samples := [
				[480-side*66,194,flash], [480-side*146,194,flash], [480,194,false],
				[320 if side == 1 else 634,395,state.y == side],
				[outer,430,flash], [inner,430,false], [outer,465,state.z > 0], [inner,465,state.z > 3],
			]
			if key == "redx9":
				# The auxiliary rail is offset. Sample both reflectors on each side.
				samples = [
					[325 if side == 1 else 630,207,flash], [480,207,false],
					[317 if side == 1 else 643,602,state.y == side],
					[292 if side == 1 else 668,551,state.z > 0],
					[302 if side == 1 else 658,568,state.z > 0],
					[398 if side == 1 else 540,547,state.z > 3],
					[444 if side == 1 else 489,547,state.z > 3],
					[421,547,false],
				]
			for sample in samples:
				var idle := off.get_pixel(sample[0],sample[1])
				var lit := image.get_pixel(sample[0],sample[1])
				var gain := maxf(lit.r-idle.r, maxf(lit.g-idle.g, lit.b-idle.b))
				if (sample[2] and gain < .08) or (not sample[2] and absf(gain) > .01):
					printerr("Incorrect ", key, " lamp at ", sample, " for ", state, " gain ", gain)
					return false
	camera.set_perspective(42, .05, 4000)
	print("Verified ", key, " warning, indicator and beam circuits")
	return true
