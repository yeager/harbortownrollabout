extends RefCounted

static func check(job: Node3D, chassis: Node3D) -> void:
	_check_mirrors(chassis)
	# Find the outer edge of each steel tread in the merged truck geometry.
	var step_front := [INF, INF]
	var step_back := [-INF, -INF]
	for part in chassis.get_children():
		if not part is MeshInstance3D: continue
		var finish := part.material_override as StandardMaterial3D
		if not finish or finish.albedo_color != job.Model.STEEL: continue
		for point: Vector3 in part.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
			var p: Vector3 = part.transform * point
			if absf(p.x) < 1.20 or p.y > .80 or p.y < .65 or p.z > -1.3: continue
			var index := 0 if p.x < 0 else 1
			step_front[index] = minf(step_front[index],p.z)
			step_back[index] = maxf(step_back[index],p.z)
	for side in 2:
		assert(is_finite(step_front[side]))
		# Check the space above the last tread ribs and beyond the rear edge.
		var start := Vector3(-1.06 if side == 0 else 1.06, .85, step_front[side])
		var end := Vector3(start.x, start.y, step_back[side] + .05)
		for part: MeshInstance3D in chassis.find_children("*", "MeshInstance3D", false, false):
			var faces := part.mesh.get_faces()
			for i in range(0, faces.size(), 3):
				assert(Geometry3D.segment_intersects_triangle(start, end, part.transform * faces[i],
					part.transform * faces[i+1], part.transform * faces[i+2]) == null)
		var wheel: Node3D = job.wheels[side*3]
		assert(wheel.get_child_count() > 0)
		var knuckle: Node3D = wheel.get_parent()
		assert(knuckle == job.knuckles[side])
		for part: MeshInstance3D in wheel.get_children():
			for point: Vector3 in part.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
				var p: Vector3 = part.transform * point
				# At any wheel rotation, the radial distance bounds longitudinal reach.
				var radius := Vector2(p.y,p.z).length()
				assert(knuckle.position.y + radius < 1.11)
				# The vertex distance bounds rearward travel for every steering angle.
				assert(knuckle.position.z + p.length() + .05 < step_front[side])

static func _check_mirrors(chassis: Node3D) -> void:
	# Inspect the actual merged faces on both sides of the cab.
	for side in [-1, 1]:
		var origin := Vector3(side*1.37, 2.45, -3.38)
		var orientation := Basis(Vector3.UP, .29 if side < 0 else -.47)
		var visible := [false, false]
		for part in chassis.get_children():
			if not part is MeshInstance3D: continue
			var faces: PackedVector3Array = part.mesh.get_faces()
			for i in range(0, faces.size(), 3):
				var a: Vector3 = part.transform * faces[i]
				if a.distance_squared_to(origin) > .09: continue
				var b: Vector3 = part.transform * faces[i+1]
				var c: Vector3 = part.transform * faces[i+2]
				for index in 2:
					var centre := origin + orientation * Vector3(0, .07 if index == 0 else -.132, .059)
					var hit = Geometry3D.segment_intersects_triangle(centre + orientation.z*.01,
							centre - orientation.z*.01, a, b, c)
					if hit == null or hit.distance_to(centre) > .0005: continue
					assert((c-a).cross(b-a).normalized().dot(orientation.z) > .999)
					visible[index] = true
		assert(visible[0] and visible[1], "Both mirror faces must survive cab batching")
