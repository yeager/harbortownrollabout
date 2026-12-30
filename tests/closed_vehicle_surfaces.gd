extends SceneTree
## Inspect the imported scenes before gameplay adds overlays and dynamic lamps.
const Game := preload("res://scripts/main.gd")
const TractorImport := preload("res://tools/a_tractor_import.gd")


func _initialize() -> void:
	_check_shells()
	_check_tractor()
	var total := 0
	for id in Game.TOURING_CARS + [Game.TUK_TUK, Game.MOTOCROSS, Game.TRAIL_BUGGY, Game.GOLF_CART]:
		var path: String = Game.VEHICLE_SCENES_ALL[id]
		var instance := (load(path) as PackedScene).instantiate()
		var count := 0
		for part: MeshInstance3D in instance.find_children("*", "MeshInstance3D", true, false):
			for surface in part.mesh.get_surface_count():
				var material := part.get_active_material(surface) as BaseMaterial3D
				if not material or material.cull_mode != BaseMaterial3D.CULL_BACK:
					printerr("Expected backface culling on ", path, " / ", part.name, " surface ", surface)
					instance.free()
					quit(1)
					return
				count += 1
		instance.free()
		assert(count > 0, path)
		total += count
	print("Verified backface culling on ", total, " imported vehicle surfaces.")
	quit()


func _check_tractor() -> void:
	var model := preload("res://vehicles/a_traktor.glb").instantiate()
	var culled := 0
	var retained := 0
	for part: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
		for surface in part.mesh.get_surface_count():
			var material := part.get_active_material(surface) as StandardMaterial3D
			assert(material)
			if material.cull_mode == BaseMaterial3D.CULL_BACK:
				assert(material.transparency == BaseMaterial3D.TRANSPARENCY_DISABLED)
				assert(material.resource_name != "White satin bodywork")
				assert(part.mesh.get_surface_count() == 1)
				assert(TractorImport._closed_at_all_distances(part.mesh), String(part.name))
				culled += 1
			else:
				assert(material.cull_mode == BaseMaterial3D.CULL_DISABLED)
				retained += 1
	assert(culled == 459 and retained == 71)
	model.free()
	print("A-tractor surfaces with backface culling ", culled, ", double-sided ", retained)


func _check_shells() -> void:
	var vertices := PackedVector3Array([Vector3.ZERO, Vector3.RIGHT, Vector3.UP, Vector3.BACK])
	var welded := PackedInt32Array([0, 1, 2, 3])
	var shell := PackedInt32Array([0, 1, 2, 0, 3, 1, 0, 2, 3, 1, 3, 2])
	assert(TractorImport._closed_shell(vertices, welded, shell))
	assert(not TractorImport._closed_shell(vertices, welded, shell.slice(3)))
	assert(not TractorImport._closed_shell(vertices, welded, shell + shell.slice(0, 3)))
	var reversed := shell.duplicate()
	reversed.reverse()
	assert(not TractorImport._closed_shell(vertices, welded, reversed))
	# A closed source is insufficient if simplification opens a seam.
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_INDEX] = shell
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays, [], {0.01: shell.slice(3)})
	assert(not TractorImport._closed_at_all_distances(mesh))
	var second := shell.duplicate()
	for i in second.size():
		second[i] += 4
	for i in 4:
		vertices.append(vertices[i] + Vector3.RIGHT * 2)
		welded.append(i + 4)
	assert(not TractorImport._closed_shell(vertices, welded, shell + second))
