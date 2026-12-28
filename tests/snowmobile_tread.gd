extends SceneTree
## Requires a graphics driver. The headless renderer returns identity instance transforms.

func _initialize() -> void:
	call_deferred("check")


func check() -> void:
	if DisplayServer.get_name() == "headless":
		printerr("Run this test with a graphical renderer")
		quit(1)
		return
	var model := preload("res://vehicles/snowmobile.glb").instantiate()
	root.add_child(model)
	var tracks := preload("res://vehicles/bulldozer_tracks.gd").new()
	tracks.fit_snowmobile(model)
	var passed := check_clearance(tracks)
	if passed:
		print("PASS: 4096 snowmobile tread positions around the belt")
	else:
		printerr("Snowmobile cleat misses the belt or crosses the ground")
	model.free()
	quit(0 if passed else 1)


func check_clearance(tracks: RefCounted) -> bool:
	var belt: MultiMesh = tracks.belts[0].multimesh
	var vertices := belt.mesh.get_faces()
	# Trace one shoe all the way around both ends. The root must stay
	# inside the 170–200 mm belt and the tips must clear the ground.
	var length: float = tracks.circuit.get_baked_length()
	for step in 4096:
		tracks.offsets.x = step * length / 4096
		tracks._update_belts()
		var pose := belt.get_instance_transform(0)
		for vertex in vertices:
			var p := pose * vertex
			var axis := Vector3(p.x, .23, clampf(p.z, -1.14, .10))
			var radius := p.distance_to(axis)
			if p.y < 0.0 or radius < .17:
				return false
			if vertex.y > 0 and radius > .20:
				return false
			if vertex.y < 0 and radius < .22:
				return false
	return true
