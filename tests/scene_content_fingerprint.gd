extends SceneTree
const Fingerprint := preload("res://tools/diagnostics/scene_content_fingerprint.gd")
func _initialize() -> void: run.call_deferred()
func signature(report: Dictionary) -> Dictionary:
	var result := {}
	for key in report.records: result[key] = report.records[key].count
	return result
func run() -> void:
	assert(DisplayServer.get_name() != "headless","MultiMesh pose-readback control requires a real rendering backend")
	var game := Node3D.new()
	root.add_child(game)
	var part := MeshInstance3D.new()
	part.mesh = BoxMesh.new()
	part.material_override = StandardMaterial3D.new()
	game.add_child(part)
	var group := MultiMeshInstance3D.new()
	group.multimesh = MultiMesh.new()
	group.multimesh.transform_format = MultiMesh.TRANSFORM_3D
	group.multimesh.use_colors = true
	group.multimesh.use_custom_data = true
	group.multimesh.mesh = BoxMesh.new()
	group.multimesh.instance_count = 2
	group.multimesh.set_instance_transform(1,Transform3D(Basis.IDENTITY,Vector3.RIGHT))
	group.multimesh.set_instance_color(0,Color(.33,.66,.99,1))
	group.multimesh.set_instance_custom_data(0,Color(.2,.4,.6,.8))
	game.add_child(group)
	var inspector := Fingerprint.new()
	var original := inspector.inspect(game)
	assert(original.unsupported.is_empty(),str(original.unsupported))
	var expected := signature(original)
	var explained := inspector.explain(game,[str(game.get_path_to(part)),str(game.get_path_to(group))])
	assert(explained.missing.is_empty() and explained.unsupported.is_empty() and explained.nodes.size() == 2)
	assert(not explained.resources.is_empty())
	assert(signature(inspector.inspect(game)) == expected)
	var mesh := part.mesh
	var material := part.material_override
	part.mesh = BoxMesh.new()
	part.material_override = StandardMaterial3D.new()
	assert(signature(inspector.inspect(game)) == expected,"Resource identities must not affect content")
	part.mesh = mesh
	part.material_override = material
	part.position.x = .001
	assert(signature(inspector.inspect(game)) != expected,"Subpixel placement changes must be detected")
	part.position.x = 0
	material.albedo_color = Color.RED
	assert(signature(inspector.inspect(game)) != expected,"Same surface count, different finish")
	material.albedo_color = Color.WHITE
	mesh.size.x += .01
	assert(signature(inspector.inspect(game)) != expected,"Same primitive count, different geometry")
	mesh.size.x -= .01
	group.multimesh.set_instance_transform(1,Transform3D(Basis.IDENTITY,Vector3.LEFT))
	assert(signature(inspector.inspect(game)) != expected,"Same instance count, different instance pose")
	group.multimesh.set_instance_transform(1,Transform3D(Basis.IDENTITY,Vector3.RIGHT))
	assert(signature(inspector.inspect(game)) == expected,"Restoration must be exact")
	var color := group.multimesh.get_instance_color(0)
	var custom := group.multimesh.get_instance_custom_data(0)
	group.multimesh.set_instance_color(0,Color.RED)
	assert(signature(inspector.inspect(game)) != expected,"Same instances, changed instance color")
	group.multimesh.set_instance_color(0,color)
	group.multimesh.set_instance_custom_data(0,Color.WHITE)
	assert(signature(inspector.inspect(game)) != expected,"Same instances, changed custom data")
	group.multimesh.set_instance_custom_data(0,custom)
	assert(signature(inspector.inspect(game)) == expected)
	var image := Image.create(2,2,false,Image.FORMAT_RGBA8)
	image.fill(Color.WHITE)
	var texture := ImageTexture.create_from_image(image)
	material.albedo_texture = texture
	var textured := signature(inspector.inspect(game))
	image.set_pixel(0,0,Color.RED)
	texture.update(image)
	assert(signature(inspector.inspect(game)) != textured,"Same texture dimensions, different pixels")
	material.albedo_texture = null
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = PackedVector3Array([Vector3.ZERO,Vector3.RIGHT,Vector3.UP])
	var first := ArrayMesh.new()
	first.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	part.mesh = first
	var vertices := signature(inspector.inspect(game))
	arrays[Mesh.ARRAY_VERTEX][1] = Vector3(1.001,0,0)
	var second := ArrayMesh.new()
	second.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	assert(first.surface_get_array_len(0) == second.surface_get_array_len(0))
	part.mesh = second
	assert(signature(inspector.inspect(game)) != vertices,"Same array sizes, different vertex data")
	part.mesh = mesh
	var shader_material := ShaderMaterial.new()
	shader_material.shader = Shader.new()
	shader_material.shader.code = "shader_type spatial; uniform float amount = 0.0; void fragment(){ ALBEDO=vec3(amount); }"
	part.material_override = shader_material
	shader_material.set_shader_parameter("amount",.25)
	var shaded := signature(inspector.inspect(game))
	shader_material.set_shader_parameter("amount",.5)
	assert(signature(inspector.inspect(game)) != shaded,"Same shader code, different material uniform")
	part.material_override = material
	var skeleton := Skeleton3D.new()
	skeleton.name = "PoseControl"
	game.add_child(skeleton)
	skeleton.add_bone("root")
	part.skeleton = part.get_path_to(skeleton)
	var posed := signature(inspector.inspect(game))
	skeleton.set_bone_pose_position(0,Vector3.UP)
	assert(signature(inspector.inspect(game)) != posed,"Same skeleton topology, different bone pose")
	part.skeleton = NodePath("..")
	skeleton.free()
	assert(signature(inspector.inspect(game)) == expected)
	assert(part.mesh == mesh and part.material_override == material)
	game.free()
	print("PASS: resource-ID-independent content; detects position, finish, mesh, instance pose, texture pixels, shader uniform and skeleton pose with unchanged counts; exact restoration")
	quit()
