extends SceneTree

const Cab := preload("res://vehicles/construction_truck_cab.gd")

func _initialize() -> void:
	var shared: Mesh
	for scene in [preload("res://vehicles/tipper.glb"), preload("res://vehicles/heavy_recovery.glb")]:
		var truck: Node3D = scene.instantiate()
		var recess := truck.find_child("Recessed grille", true, false) as MeshInstance3D
		var backing := recess.transform * recess.get_aabb()
		var original := truck.find_children("Grille bar*", "MeshInstance3D", true, false)
		assert(original.size() == 5)
		var anchors: Array[Vector3] = []
		for part: MeshInstance3D in original:
			anchors.append(part.position)
		Cab.fit_grille(truck)
		Cab.fit_grille(truck)
		var parts := truck.find_children("Grille bar*", "MeshInstance3D", true, false)
		assert(parts.size() == 1)
		var grille := parts[0] as MeshInstance3D
		assert(grille.get_parent() == recess.get_parent())
		var bounds := grille.transform * grille.get_aabb()
		assert(bounds.position.x > backing.position.x and bounds.end.x < backing.end.x)
		assert(bounds.position.y > backing.position.y and bounds.end.y < backing.end.y)
		assert(absf(backing.end.z - bounds.position.z - .004) < .0001)
		assert(bounds.end.z - backing.end.z < .054)
		if shared:
			assert(shared == grille.mesh)
		shared = grille.mesh
		var vertices := shared.get_faces()
		assert(vertices.size() == 340 * 3)
		for anchor in anchors:
			var band := AABB()
			var found := false
			for vertex in vertices:
				var point := grille.transform * vertex
				if absf(point.y - anchor.y) < .04:
					band = band.expand(point) if found else AABB(point, Vector3.ZERO)
					found = true
			assert(found and band.size.x > 1.2)
			assert(band.position.z < backing.end.z and band.end.z > backing.end.z + .05)
		truck.free()
	print("Five seated vanes on both grille depths with one shared mesh.")
	quit()
