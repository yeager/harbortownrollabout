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
	var passed := check_clearance(tracks) and check_rollers(model) and check_skis(model)
	if passed:
		print("PASS: 4096 snowmobile tread positions and 67 steering angles per ski")
	else:
		printerr("Snowmobile belt, roller or ski geometry failed")
	model.free()
	quit(0 if passed else 1)


func check_skis(model: Node3D) -> bool:
	var joints := model.find_children("SkiPivot*", "Node3D", true, false)
	if joints.size() != 2:
		return false
	for joint: Node3D in joints:
		var blades := joint.find_children("Upturned runner*", "MeshInstance3D", false, false)
		var loops := joint.find_children("Ski grab loop*", "MeshInstance3D", false, false)
		if blades.size() != 1 or loops.size() != 1:
			return false
		var blade := blades[0] as MeshInstance3D
		var grip := loops[0] as MeshInstance3D
		var vertices := blade.mesh.get_faces()
		var handle := grip.mesh.get_faces()
		if vertices.is_empty() or handle.is_empty() or (vertices.size() + handle.size()) > 3000:
			return false
		# Check the actual mesh at both locks and through the full steering range.
		var rest := joint.transform
		for degrees in range(-33, 34):
			joint.rotation.y = deg_to_rad(degrees)
			var to_model := model.global_transform.affine_inverse() * blade.global_transform
			var ground := INF
			for vertex in vertices:
				var point := to_model * vertex
				ground = minf(ground, point.y)
				if point.x * signf(rest.origin.x) < .02:
					return false
			if absf(ground) > .0001:
				return false
		joint.transform = rest
	return true


func check_rollers(model: Node3D) -> bool:
	var wheels := model.find_children("Bogie tyre*", "MeshInstance3D", true, false)
	var rails := model.find_children("Slide rail*", "MeshInstance3D", true, false)
	if wheels.size() != 8 or rails.size() != 2:
		return false
	var wheel := wheels[0] as MeshInstance3D
	var faces := wheel.mesh.get_faces()
	# The inner belt is a 32-sided circle at each end. Check every
	# rotating vertex against its apothem, including between segments.
	var limit := .17 * cos(PI / 32.0)
	var radius := 0.0
	for point in faces:
		radius = maxf(radius, Vector2(point.x, point.z).length())
	if radius > limit or radius < .1689 or faces.size() > 640 * 3:
		return false
	for rail: MeshInstance3D in rails:
		var bounds := rail.transform * rail.get_aabb()
		if absf(bounds.get_center().y - .23) > .0001 or absf(bounds.get_center().x) + bounds.size.x * .5 > .105:
			return false
	# Count open windows between the hub and rim at mid-spoke radius.
	var previous := false
	var openings := 0
	for i in 121:
		var angle := TAU * i / 120.0
		var point := Vector3(cos(angle), 0, sin(angle)) * .08
		var gap := true
		for j in range(0, faces.size(), 3):
			if Geometry3D.segment_intersects_triangle(point + Vector3.UP, point + Vector3.DOWN,
					faces[j], faces[j + 1], faces[j + 2]) != null:
				gap = false
				break
		if i > 0 and gap and not previous:
			openings += 1
		previous = gap
	return openings == 5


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
