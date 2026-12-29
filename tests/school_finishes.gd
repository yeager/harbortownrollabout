extends SceneTree

func _initialize() -> void:
	var school := preload("res://environment/school.glb").instantiate()
	var facade := school.find_child("Sjöstadsskolan", true, false) as MeshInstance3D
	var profiles := preload("res://environment/school_finishes.gd")
	var glass := profiles.apply(school)
	var surfaces := {}
	for index in facade.mesh.get_surface_count():
		var original := facade.mesh.surface_get_material(index) as StandardMaterial3D
		var active := facade.get_active_material(index)
		assert(active != original and is_equal_approx(original.roughness, .5))
		surfaces[original.resource_name] = active
		if active == glass:
			# The shader derives pane height from the authored sill and head levels.
			var vertices: PackedVector3Array = facade.mesh.surface_get_arrays(index)[Mesh.ARRAY_VERTEX]
			var levels := {}
			for vertex in vertices:
				var upper := vertex.y > 3.0
				if not upper and absf(vertex.x) < 1.0:
					continue
				var sill := (3.368 if absf(vertex.x) > 7.0 else 3.658) if upper else 1.268
				var h := vertex.y - sill
				assert(absf(h) < .002 or absf(h - 1.305) < .002)
				levels[sill] = true
			assert(levels.size() == 3)
	assert(surfaces.size() == profiles.PROFILES.size())
	assert(surfaces["Blue window glass"] == glass)
	assert(glass.shader == preload("res://environment/school_glass.gdshader"))
	assert(is_equal_approx(glass.get_shader_parameter("roughness"), .17))
	var plaster := surfaces["Apricot plaster"] as ShaderMaterial
	assert(plaster.shader == preload("res://environment/school_plaster.gdshader"))
	assert(is_equal_approx(plaster.get_shader_parameter("base_roughness"), .91))
	assert(plaster.get_shader_parameter("mineral") == preload("res://art/surfaces/mineral.png"))
	assert(plaster.get_shader_parameter("grain_normal") == preload("res://art/surfaces/fine_grain_normal.png"))
	assert(plaster.get_shader_parameter("grain_rm") == preload("res://art/surfaces/fine_grain_rm.png"))
	var copper := surfaces["Verdigris copper"] as ShaderMaterial
	assert(copper.shader == preload("res://environment/school_copper.gdshader"))
	assert(is_equal_approx(copper.get_shader_parameter("base_roughness"), .69))
	assert(copper.get_shader_parameter("base_metallic") * 1.75 < surfaces["Copper seam"].metallic)
	assert(surfaces["Plinth limestone"].albedo_color.v < surfaces["Limestone"].albedo_color.v)
	school.free()
	print("School finishes verified on all ", surfaces.size(), " imported surfaces.")
	quit()
