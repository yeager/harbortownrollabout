extends SceneTree

const Model = preload("res://environment/track_tamper_model.gd")

func _initialize() -> void:
	var yard := preload("res://environment/work_vehicle_yard.gd").new()
	yard.city = preload("res://tools/site_model_views.gd").Studio.new()
	var machine := Node3D.new()
	var rig := Model.new().build(machine, yard)
	assert(rig.tines.size() == 2)
	assert(rig.wheels.size() == 4)
	for wheel: Node3D in rig.wheels:
		var rim := wheel.get_child(0) as MeshInstance3D
		var rail := signf(wheel.position.x) * .7175
		var flange := false
		var tread := Vector2(INF,-INF)
		for point in rim.mesh.get_faces():
			var p: Vector3 = wheel.transform * rim.transform * point
			var offset := signf(rail) * (p.x - rail)
			if p.y < -.001:
				assert(offset < -.0375 and p.y > -.0775, "Flange must clear rail head and foot")
				flange = true
			if absf(p.y) < .0001:
				tread.x = minf(tread.x,offset)
				tread.y = maxf(tread.y,offset)
		assert(tread.x <= -.0375 and tread.y >= .0375 and flange)
	for part in rig.tamp_unit.get_children():
		if part is MeshInstance3D:
			var bounds: AABB = part.transform * part.get_aabb()
			assert(bounds.position.x > -1.02 and bounds.end.x < 1.02)
	for row: Node3D in rig.tines:
		var corners := PackedVector3Array()
		var lanes := {}
		for part: MeshInstance3D in row.find_children("*", "MeshInstance3D", true, false):
			for vertex in part.mesh.get_faces():
				var p: Vector3 = part.transform * vertex
				if p.y < -.77:
					corners.append(p)
					lanes[Vector2(signf(p.x), signf(absf(p.x) - .7175))] = true
		assert(lanes.size() == 4)
		for sample in 57:
			row.rotation.x = float(row.get_meta("squeeze_sign")) * Model.MAX_SQUEEZE * sample / 56.0
			for corner in corners:
				var p: Vector3 = row.transform * corner
				# Sleeper pitch .80, half width .11 and stop tolerance .12.
				assert(absf(p.z) > .23 and absf(p.z) < .57)
				assert(absf(absf(p.x) - .7175) > .09)
	machine.free()
	yard.city.free()
	yard.free()
	print("TRACK_TAMPER_CLEARANCE_PASS")
	quit()
