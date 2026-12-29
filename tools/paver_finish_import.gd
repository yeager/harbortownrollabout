@tool
extends EditorScenePostImport

func _post_import(scene: Node) -> Object:
	for part: MeshInstance3D in scene.find_children("*", "MeshInstance3D", true, false):
		var mat := part.mesh.surface_get_material(0) as StandardMaterial3D
		if not mat or mat.roughness_texture:
			continue
		match mat.resource_name:
			"Hopper wear steel":
				mat.cull_mode = BaseMaterial3D.CULL_BACK
				_finish_liner(mat)
			"Petrol blue enamel":
				mat.cull_mode = BaseMaterial3D.CULL_BACK
				mat.albedo_color = Color("#18736c")
				mat.metallic_specular = .32
				mat.metallic = 0.0
				mat.roughness = .42
				mat.normal_enabled = true
				mat.normal_texture = preload("res://art/surfaces/fine_grain_normal.png")
				mat.normal_scale = .24
				mat.roughness_texture = preload("res://art/surfaces/fine_grain_rm.png")
				mat.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_GREEN
				mat.uv1_scale = Vector3.ONE * 12.0
	return scene

func _finish_liner(mat: StandardMaterial3D) -> void:
	# The top face occupies U .625–.875 and V .25–.50. Feed runs along V.
	const SIZE := 256
	var colour := Image.create_empty(SIZE, SIZE, false, Image.FORMAT_RGB8)
	var finish := Image.create_empty(SIZE, SIZE, false, Image.FORMAT_RGB8)
	var random := RandomNumberGenerator.new()
	random.seed = 3407
	for x in SIZE:
		var u := (x + .5) / SIZE
		var groove := random.randf_range(-.09, .09)
		var start := random.randf_range(.04, .72)
		var depth := random.randf() ** 10 * .34
		for y in SIZE:
			var v := (y + .5) / SIZE
			var edge := minf(minf(u, 1.0-u), minf(v, 1.0-v))
			var grit := random.randf_range(-.08, .08)
			var scuff := depth * smoothstep(start, start+.07, v) * (1.0-smoothstep(start+.17, start+.28, v))
			var wear := clampf(.69 * smoothstep(.015, .18, edge + grit*.4) + groove + grit + scuff, 0, 1)
			colour.set_pixel(x, y, Color("#403933").lerp(Color("#a6aaa9"), wear))
			finish.set_pixel(x, y, Color(1, .83 - .47*wear, .16 + .67*wear))
	colour.generate_mipmaps()
	finish.generate_mipmaps()
	mat.albedo_color = Color.WHITE
	mat.albedo_texture = ImageTexture.create_from_image(colour)
	mat.roughness = 1.0
	mat.metallic = 1.0
	mat.roughness_texture = ImageTexture.create_from_image(finish)
	mat.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_GREEN
	mat.metallic_texture = mat.roughness_texture
	mat.metallic_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_BLUE
	mat.normal_enabled = true
	mat.normal_texture = preload("res://art/surfaces/machined_normal.png")
	mat.normal_scale = .31
	mat.uv1_scale = Vector3.ONE * 4.0
	mat.uv1_offset = Vector3(-.5, 0, 0)
