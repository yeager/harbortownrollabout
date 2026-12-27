extends SceneTree

func _initialize() -> void:
	var school := preload("res://environment/school.glb").instantiate()
	var facade := school.find_child("Sjöstadsskolan", true, false) as MeshInstance3D
	var profiles := preload("res://environment/school_finishes.gd")
	profiles.apply(school)
	var surfaces := {}
	for index in facade.mesh.get_surface_count():
		var original := facade.mesh.surface_get_material(index) as StandardMaterial3D
		var active := facade.get_active_material(index) as StandardMaterial3D
		assert(active != original and is_equal_approx(original.roughness, .5))
		surfaces[original.resource_name] = active
	assert(surfaces.size() == profiles.PROFILES.size())
	var glass: StandardMaterial3D = surfaces["Blue window glass"]
	assert(glass.metallic == 0.0 and glass.roughness < .2)
	assert(surfaces["Apricot plaster"].roughness > .85)
	assert(surfaces["Verdigris copper"].metallic < surfaces["Copper seam"].metallic)
	assert(surfaces["Plinth limestone"].albedo_color.v < surfaces["Limestone"].albedo_color.v)
	school.free()
	print("School finishes verified on all ", surfaces.size(), " imported surfaces.")
	quit()
