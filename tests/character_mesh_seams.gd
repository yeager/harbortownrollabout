extends SceneTree
## Check full-detail positions after Godot splits materials into surfaces.

func _initialize() -> void:
	var checked := 0
	for filename in DirAccess.get_files_at("res://characters"):
		if not filename.ends_with(".obj"):
			continue
		var mesh := load("res://characters/" + filename) as Mesh
		var faces := mesh.get_faces()
		assert(not faces.is_empty(), filename)
		var edges := {}
		for i in range(0, faces.size(), 3):
			for j in 3:
				var a := faces[i + j]
				var b := faces[i + (j + 1) % 3]
				assert(a != b and not edges.has([a, b]), filename + " has a collapsed or repeated edge")
				edges[[a, b]] = true
		for edge: Array in edges:
			assert(edges.has([edge[1], edge[0]]), filename + " has an open seam at " + str(edge))
		checked += 1
	assert(checked > 0)
	print("Verified paired edges across %d imported character meshes." % checked)
	quit()
