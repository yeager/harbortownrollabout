extends SubViewport

# Render once under the splash. The instanced shader depends on the sun's
# cascade mode, even for this small offscreen sample.
static func schedule(parent: Node, game: Node) -> void:
	if DisplayServer.get_name() == "headless" or RenderingServer.get_current_rendering_method() != "gl_compatibility":
		return
	if not game.excavator or not game.city_sun:
		return
	var view := new()
	if not view.prepare(game.excavator, game.city_env, game.city_sun):
		view.free()
		return
	# The grab line deforms vertices, so it has its own non-instanced
	# shadow program. Share the actual mesh without moving the quay prop.
	var line := game.get_node_or_null("Marina lifebuoy/Life ring/Grab line") as MeshInstance3D
	if line and line.mesh and game.city_sun.shadow_enabled:
		var sample := MeshInstance3D.new()
		sample.mesh = line.mesh
		sample.position = Vector3(0.85, 0, -3)
		sample.rotation.x = PI * 0.5
		sample.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
		view.add_child(sample)
	# The distant police van first needs these two programs during the approach.
	# Use its live finishes so the driver's shader cache matches the current build.
	var van := game.get_node_or_null("Polisstationen/PoliceVehicleYard/PoliceMinibus")
	if van:
		# Sample the illuminated yard with and without the nearby spot beam.
		# Use a separate world so the extra lights cannot change equipment variants.
		var yard := new()
		yard.setup_view(game.city_env, game.city_sun)
		var fill := OmniLight3D.new()
		fill.omni_range = 5.0
		yard.add_child(fill)
		yard.add_beam()
		yard.sample_shader(preload("res://characters/shepherd_coat.gdshader"), Vector3(-1.25, 0, -3))
		for x in [-1.25, 1.25]:
			yard.sample_finish(van, "Headlight projector optic*", Vector3(x, -0.5, -3))
			yard.sample_finish(van, "Rear door reflective panel*", Vector3(x, 0.5, -3))
		parent.add_child(yard)
		RenderingServer.frame_post_draw.connect(yard.queue_free, CONNECT_ONE_SHOT)
	# At dusk the facade and reflector also need spot-only and unlit surroundings.
	var street := new()
	street.setup_view(game.city_env, game.city_sun)
	street.add_beam()
	for x in [-1.25, 1.25]:
		street.sample_shader(preload("res://environment/library_brick.gdshader"), Vector3(x, -0.65, -3))
		street.sample_shader(preload("res://environment/library_granite.gdshader"), Vector3(x, 0, -3))
		street.sample_shader(preload("res://environment/scooter_side_reflector.gdshader"), Vector3(x, 0.65, -3))
	parent.add_child(street)
	RenderingServer.frame_post_draw.connect(street.queue_free, CONNECT_ONE_SHOT)
	parent.add_child(view)
	RenderingServer.frame_post_draw.connect(view.queue_free, CONNECT_ONE_SHOT)

func add_beam() -> void:
	var beam := SpotLight3D.new()
	beam.position = Vector3(1.25, 0, -2)
	beam.spot_angle = 30
	beam.spot_range = 1.8
	add_child(beam)

func sample_shader(shader: Shader, at: Vector3) -> void:
	var material := ShaderMaterial.new()
	material.shader = shader
	sample_material(material, at)

func sample_finish(vehicle: Node, pattern: String, at: Vector3) -> void:
	var part := vehicle.find_child(pattern, true, false) as MeshInstance3D
	if not part or not part.get_surface_override_material(0):
		return
	sample_material(part.get_surface_override_material(0), at)

func sample_material(material: Material, at: Vector3) -> void:
	var sample := MeshInstance3D.new()
	sample.mesh = BoxMesh.new()
	sample.scale = Vector3.ONE * 0.6
	sample.material_override = material
	sample.position = at
	add_child(sample)

func prepare(vehicle: Node, environment: Environment, source: DirectionalLight3D) -> bool:
	for part: MultiMeshInstance3D in vehicle.find_children("*", "MultiMeshInstance3D", true, false):
		if not part.multimesh or not part.multimesh.mesh:
			continue
		var finish := part.material_override
		if not finish:
			finish = part.multimesh.mesh.surface_get_material(0)
		if not finish or finish.resource_name != "Brushed equipment metal":
			continue
		setup_view(environment, source)
		var sample := MultiMeshInstance3D.new()
		var batch := MultiMesh.new()
		batch.transform_format = MultiMesh.TRANSFORM_3D
		batch.use_colors = part.multimesh.use_colors
		batch.mesh = BoxMesh.new()
		batch.instance_count = 1
		batch.set_instance_transform(0, Transform3D.IDENTITY)
		sample.multimesh = batch
		sample.material_override = finish
		sample.position.z = -3
		add_child(sample)
		return true
	return false

func setup_view(environment: Environment, source: DirectionalLight3D) -> void:
	size = Vector2i(16, 16)
	own_world_3d = true
	render_target_update_mode = SubViewport.UPDATE_ONCE
	var camera := Camera3D.new()
	camera.environment = environment
	add_child(camera)
	var sun := DirectionalLight3D.new()
	sun.shadow_enabled = source.shadow_enabled
	sun.directional_shadow_mode = source.directional_shadow_mode
	add_child(sun)
