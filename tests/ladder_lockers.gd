extends SceneTree

func _initialize() -> void:
	check_clearance.call_deferred()

func check_clearance() -> void:
	var truck := preload("res://vehicles/ladder_truck.glb").instantiate()
	root.add_child(truck)
	var feet := truck.find_children("Outrigger foot*", "MeshInstance3D", true, false)
	var covers := truck.find_children("Outrigger cover*", "MeshInstance3D", true, false)
	var guides := truck.find_children("Locker guide rail*", "MeshInstance3D", true, false)
	var handles := truck.find_children("Locker handle*", "MeshInstance3D", true, false)
	var valid := feet.size() == 4 and covers.size() == 20 and guides.size() == 12 and handles.size() == 12
	var lower := -INF
	var upper := INF
	for foot: MeshInstance3D in feet:
		var bounds := foot.global_transform * foot.get_aabb()
		lower = maxf(lower, bounds.end.y)
	for part: MeshInstance3D in guides + handles:
		var bounds := part.global_transform * part.get_aabb()
		upper = minf(upper, bounds.position.y)
	# Keep all four cover assemblies in the clear strip between feet and lockers.
	for cover: MeshInstance3D in covers:
		var bounds := cover.global_transform * cover.get_aabb()
		if bounds.position.y < lower + .009 or bounds.end.y > upper - .009:
			push_error("Insufficient clearance at %s" % cover.name)
			valid = false
	print("Ladder locker clearance ", valid, " parts ", covers.size(), " limits ", lower, " ", upper)
	truck.free()
	quit(0 if valid else 1)
