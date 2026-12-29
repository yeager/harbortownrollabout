extends SceneTree

func _initialize() -> void:
	check.call_deferred()

func check() -> void:
	var car := Node3D.new()
	root.add_child(car)
	var model := preload("res://vehicles/bentli_continentale.glb").instantiate() as Node3D
	car.add_child(model)
	var second := preload("res://vehicles/bentli_continentale.glb").instantiate() as Node3D
	var front_fit := preload("res://scripts/tourer_front.gd")
	front_fit.fit(model)
	front_fit.fit(second)
	var profiles := {}
	var bezels := model.find_children("Inset headlamp bezel*", "MeshInstance3D", true, false)
	for bezel: MeshInstance3D in bezels:
		var other := second.get_node(model.get_path_to(bezel)) as MeshInstance3D
		if bezel.mesh != other.mesh or bezel.material_override == other.material_override:
			printerr("Reflectors must share geometry and keep independent finishes across cars.")
			second.free()
			quit(1)
			return
		profiles[bezel.mesh] = true
	second.free()
	if bezels.size() != 4 or profiles.size() != 2:
		quit(1)
		return
	model.rotation.y = PI
	var bounds := AABB()
	for part: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
		bounds = bounds.merge(part.global_transform * part.get_aabb())
	var signals := preload("res://scripts/turn_indicators.gd").new()
	signals.fit(car, model, bounds)
	var count := 0
	for side in [-1, 1]:
		signals.advance(side, .05, false)
		var lamps := signals.left if side < 0 else signals.right
		var front_count := 0
		for lamp: MeshInstance3D in lamps:
			var lens := lamp.get_parent() as MeshInstance3D
			if not lamp.visible or signf(lens.global_position.x) != side:
				quit(1)
				return
			var center := model.to_local(lens.global_position)
			var front := center.z > 0
			front_count += int(front)
			var panel := model.find_child("Pressed coupe body" if front else "Rear bumper", true, false) as MeshInstance3D
			var triangles := TriangleMesh.new()
			if not triangles.create_from_faces(panel.transform * panel.mesh.get_faces()):
				quit(1)
				return
			var outward := Vector3.BACK if front else Vector3.FORWARD
			var box := lens.get_aabb()
			for i in 4:
				for j in 3:
					var sample := center + box.size * Vector3(i / 3.0 - .5, j / 2.0 - .5, 0)
					var hit := triangles.intersect_ray(sample + outward * .3, -outward)
					if hit.is_empty() or absf(hit.position.z - sample.z) > box.size.z * .5 - .002:
						printerr("Indicator needs at least 2 mm of mounting and exposed lens at ", sample)
						quit(1)
						return
					count += 1
		signals.advance(side, .4, false)
		if lamps.size() != 2 or front_count != 1 or lamps.any(func(lamp): return lamp.visible):
			quit(1)
			return
	print("Verified both flash cycles and ", count, " grand tourer lens contacts.")
	quit()
