extends SceneTree
## Rendered particle-collision probe. Requires a graphical rendering device.
## XDG_DATA_HOME=<fresh-cache-dir> godot-4.8 --path . --fixed-fps 60 \
##   --rendering-method gl_compatibility --script res://tests/weather_particle_shelter.gd
## Optional images: -- --output-dir=/absolute/cache/path

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	if DisplayServer.get_name() == "headless":
		printerr("This probe needs a graphical rendering device; headless cannot verify particle collisions.")
		quit(2)
		return
	var output_dir := ""
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--output-dir="):
			output_dir = argument.trim_prefix("--output-dir=")
	if not output_dir.is_empty() and (not output_dir.is_absolute_path() or DirAccess.make_dir_recursive_absolute(output_dir) != OK):
		printerr("Use an absolute, writable --output-dir for the probe images.")
		quit(2)
		return
	var view := SubViewport.new()
	view.size = Vector2i(512, 512)
	view.own_world_3d = true
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(view)
	var holder := Node3D.new()
	view.add_child(holder)
	var environment := WorldEnvironment.new()
	environment.environment = Environment.new()
	environment.environment.background_mode = Environment.BG_COLOR
	environment.environment.background_color = Color.BLACK
	holder.add_child(environment)
	var camera := Camera3D.new()
	holder.add_child(camera)
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = 10
	camera.position = Vector3(0, 8, 0)
	camera.look_at(Vector3.ZERO, Vector3.FORWARD)
	camera.current = true
	var particles := GPUParticles3D.new()
	particles.amount = 4000
	particles.lifetime = 5
	particles.use_fixed_seed = true
	particles.seed = 12345
	particles.visibility_aabb = AABB(Vector3(-5,-5,-5), Vector3(10,10,10))
	var motion := ParticleProcessMaterial.new()
	motion.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	motion.emission_box_extents = Vector3(4, .01, 4)
	motion.direction = Vector3.DOWN
	motion.spread = 0
	motion.gravity = Vector3.ZERO
	motion.initial_velocity_min = 2
	motion.initial_velocity_max = 2
	motion.collision_mode = ParticleProcessMaterial.COLLISION_HIDE_ON_CONTACT
	particles.process_material = motion
	var mesh := SphereMesh.new()
	mesh.radius = .03
	mesh.height = .06
	mesh.radial_segments = 8
	mesh.rings = 4
	var finish := StandardMaterial3D.new()
	finish.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	finish.albedo_color = Color.WHITE
	mesh.material = finish
	particles.draw_pass_1 = mesh
	particles.position.y = 3
	holder.add_child(particles)
	const Weather = preload("res://scripts/city_weather.gd")
	var collider := Weather.add_cabin_shelter(holder, AABB(Vector3(-1.5,-5,-1.5), Vector3(3,10,3)))
	for stage in ["unprotected", "sheltered", "unrelated_effect"]:
		var enabled: bool = stage != "unprotected"
		var protected: bool = stage == "sheltered"
		particles.layers = Weather.PRECIPITATION_LAYER if stage != "unrelated_effect" else 1
		collider.visible = enabled
		particles.restart()
		for frame in 240:
			await process_frame
			await RenderingServer.frame_post_draw
		var picture := view.get_texture().get_image()
		var central := 0
		var exterior := 0
		for y in 512:
			for x in 512:
				if picture.get_pixel(x,y).r > .4:
					if x > 194 and x < 318 and y > 194 and y < 318:
						central += 1
					else:
						exterior += 1
		if not output_dir.is_empty():
			var path := output_dir.path_join("%s-%s.png" % [RenderingServer.get_current_rendering_method(), stage])
			if picture.save_png(path) != OK:
				printerr("Could not save particle shelter probe image.")
				quit(1)
				return
		if exterior < 1000 or (central != 0 if protected else central < 100):
			printerr("Particle shelter failed: stage=%s central=%d exterior=%d" % [stage, central, exterior])
			quit(1)
			return
		print("RESULT %s stage=%s central=%d exterior=%d" % [RenderingServer.get_current_rendering_method(), stage,central,exterior])
	print("PASS: shelter removes interior precipitation, preserves exterior precipitation and leaves unrelated effects alone.")
	quit()
