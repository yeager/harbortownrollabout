extends SceneTree
## Verify the raw assets shared by the vehicle selector and export plugin.

const Catalog := preload("res://scripts/vehicle_body_catalog.gd")


func _initialize() -> void:
	var files := Catalog.files()
	assert(files.size() == 107)
	assert(files.count(Catalog.ROOT.path_join("museum_triplane.glb")) == 1)
	assert(Catalog.BODIES[26] == ["crew", "midsize"])
	assert(Catalog.BODIES[51] == ["sleeper"])
	assert(Catalog.BODIES[73] == ["trail"])
	assert(Catalog.BODIES[76] == ["cart"])
	assert(Catalog.BODIES[85] == ["steel"])
	assert(files.count(Catalog.ROOT.path_join("x5.glb")) == 1)
	assert(Catalog.BODIES[12] == ["patrol", "x5"])
	assert(Catalog.preview(12, "x5") == "x5-patrol.png")
	assert(Catalog.preview(3, "x5") == "x5.png")
	for path in files:
		assert(path.get_base_dir() == Catalog.ROOT)
		var file := FileAccess.open(path, FileAccess.READ)
		assert(file and file.get_length() > 12, path)
		if path.ends_with(".glb"):
			assert(file.get_buffer(4).get_string_from_ascii() == "glTF", path)
			assert(file.get_32() == 2 and file.get_32() == file.get_length(), path)
		else:
			assert(path.ends_with(".png") and file.get_32() == 0x474e5089, path)
	print("Verified %d fitted fleet files." % files.size())
	quit()
