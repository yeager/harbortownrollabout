extends SceneTree

func _initialize() -> void:
	var clinic := preload("res://environment/vardcentral.glb").instantiate()
	var panes := {}
	# The dummy renderer returns identity for every MultiMesh transform.
	var graphical := DisplayServer.get_name() != "headless"
	var count := 0
	for part: MeshInstance3D in clinic.find_children("*", "MeshInstance3D", true, false):
		if part.name != "Door sensor lens" and part.get_active_material(0).resource_name == "Reflective blue window glass":
			panes[part.transform] = [part.get_parent(), part.get_aabb(), part.mesh]
	assert(panes.size() == 44)
	var windows := preload("res://scripts/clinic_windows.gd").new()
	var trim := {}
	for title in windows.TRIM:
		for piece: MeshInstance3D in clinic.find_children(title + "*", "MeshInstance3D", true, false):
			trim[piece.transform] = piece.mesh
	assert(trim.size() == 68)
	var ribs := {}
	for rib: MeshInstance3D in clinic.find_children("Tactile paving rib*", "MeshInstance3D", true, false):
		ribs[rib.transform] = rib.mesh
	assert(ribs.size() == 8)
	var markers := {}
	for mark: MeshInstance3D in clinic.find_children("Glazing safety marker*", "MeshInstance3D", true, false):
		markers[mark.transform] = mark.mesh
	assert(markers.size() == 20)
	var sheet := clinic.find_child("Roof membrane", true, false) as MeshInstance3D
	var crown := sheet.position.y + sheet.get_aabb().end.y
	assert(windows.Roofs.clinic_parts(clinic).size() == 24)
	var surrounds: Array[Vector3] = []
	var old_points := 0
	for title in ["Clinic window surround", "Clinic window mullion"]:
		for part: MeshInstance3D in clinic.find_children(title + "*", "MeshInstance3D", true, false):
			if title == "Clinic window surround": surrounds.append(part.position)
			old_points += part.mesh.get_faces().size()
	assert(surrounds.size() == 14)
	windows.install(clinic)
	var front := clinic.find_child("Clinic solar frames", true, false) as MeshInstance3D
	assert(front.mesh.get_surface_count() == 1)
	assert(not clinic.find_child("Clinic window surround*", true, false))
	assert(not clinic.find_child("Clinic window mullion*", true, false))
	var points := front.mesh.get_faces()
	assert(points.size() < old_points / 4)
	_assert_closed(points)
	for x in [-490, -310]:
		var west := preload("res://environment/vardcentral.glb").instantiate()
		west.position.x = x
		windows.install(west)
		var other := west.find_child("Clinic solar frames", true, false) as MeshInstance3D
		assert(other.mesh != front.mesh and other.mesh.get_surface_count() == 1)
		assert(other.mesh.get_faces().size() < old_points / 4)
		_assert_closed(other.mesh.get_faces())
		west.free()
	assert(windows.fronts.size() == 3)
	print("Front triangles ", old_points / 3, " -> ", points.size() / 3)
	for center: Vector3 in surrounds:
		var corners := 0
		var bar := 0
		var shade := 0
		for point in points:
			var delta := (point - center).abs()
			if delta.x > 1 or delta.y > .7: continue
			if delta.is_equal_approx(Vector3(.97,.675,.053)): corners += 1
			if delta.is_equal_approx(Vector3(.0255,.59,.1195)): bar += 1
			if point.z > 6.60: shade += 1
		assert(corners == 36 and bar == 18)
		assert((shade > 0) == (center.y > 2.0))
	assert(windows.Roofs.clinic_parts(clinic).is_empty())
	assert(sheet.transform == Transform3D.IDENTITY and sheet.mesh == windows.deck)
	assert(sheet.mesh.get_surface_count() == 4 and sheet.mesh.get_faces().size() == 938 * 3)
	var deck := sheet.mesh.surface_get_arrays(0)
	for i in deck[Mesh.ARRAY_VERTEX].size():
		assert(is_equal_approx(deck[Mesh.ARRAY_VERTEX][i].y, crown))
		assert(deck[Mesh.ARRAY_NORMAL][i].y > .99)
	var path := sheet.mesh.surface_get_arrays(3)
	var tiles := AABB(path[Mesh.ARRAY_VERTEX][0], Vector3.ZERO)
	for point in path[Mesh.ARRAY_VERTEX]:
		tiles = tiles.expand(point)
	assert(tiles.position.y < crown and tiles.end.y > crown)
	assert(tiles.end.z < -2.80 and tiles.end.x > 3.5 and tiles.end.x < 4.0)
	assert(windows.clinic_glass.get_shader_parameter("sealed_pane"))
	assert(not windows.glass.get_shader_parameter("sealed_pane"))
	windows.set_night(.75)
	for material in [windows.glass, windows.clinic_glass]:
		assert(is_equal_approx(material.get_shader_parameter("night"), .75))
	var strip := clinic.find_child("Clinic safety markers", true, false) as MultiMeshInstance3D
	var marker_batch := strip.multimesh
	assert(marker_batch.instance_count == markers.size())
	assert(clinic.find_children("Glazing safety marker*", "MeshInstance3D", true, false).is_empty())
	for piece: Mesh in markers.values():
		assert(piece.get_aabb().is_equal_approx(marker_batch.mesh.get_aabb()))
		assert(piece.surface_get_material(0) == marker_batch.mesh.surface_get_material(0))
		assert(piece.get_faces() == marker_batch.mesh.get_faces())
	if graphical:
		for i in marker_batch.instance_count:
			assert(markers.erase(marker_batch.get_instance_transform(i)))
		assert(markers.is_empty())
	var paving := clinic.find_child("Clinic tactile paving", true, false) as MultiMeshInstance3D
	assert(paving.multimesh.instance_count == 8)
	if graphical:
		for i in 8:
			var pose := paving.multimesh.get_instance_transform(i)
			var source: Mesh = ribs[pose]
			assert(source.get_aabb().is_equal_approx(paving.multimesh.mesh.get_aabb()))
			assert(source.surface_get_material(0) == paving.multimesh.mesh.surface_get_material(0))
			ribs.erase(pose)
		assert(ribs.is_empty())
	var frames := clinic.find_children("Clinic trim *", "MultiMeshInstance3D", true, false)
	assert(frames.size() == 6)
	var closed := frames.duplicate()
	closed.append(clinic.find_child("Clinic sill courses", true, false))
	var profiles := 0
	for frame: MultiMeshInstance3D in closed:
		if frame.name == "Clinic trim Rear window drip cap":
			continue
		var mesh := frame.multimesh.mesh
		var faces := mesh.get_faces()
		_assert_closed(faces)
		var original := mesh.surface_get_material(0) as StandardMaterial3D
		var finish := frame.material_override as StandardMaterial3D
		assert(original.cull_mode == BaseMaterial3D.CULL_DISABLED)
		assert(finish == windows.exterior_finishes[original])
		assert(finish.cull_mode == BaseMaterial3D.CULL_BACK)
		assert(finish.albedo_color == original.albedo_color and finish.roughness == original.roughness)
		profiles += frame.multimesh.instance_count
	assert(profiles == 59)
	if graphical:
		for frame: MultiMeshInstance3D in frames:
			var trim_mesh := frame.multimesh.mesh
			if frame.name == "Clinic trim Rear window drip cap":
				assert(frame.multimesh.instance_count == 13)
				assert(trim_mesh.get_faces().size() <= 60 * 3)
				for index in 12:
					var hood := frame.multimesh.get_instance_transform(index)
					var match_count := 0
					for pose: Transform3D in trim.keys():
						if not Vector2(pose.origin.x, pose.origin.y).is_equal_approx(Vector2(hood.origin.x, hood.origin.y)): continue
						if not is_equal_approx(pose.origin.z, -6.435): continue
						assert(is_equal_approx(trim[pose].get_aabb().size.x, trim_mesh.get_aabb().size.x))
						trim.erase(pose)
						match_count += 1
					assert(match_count == 1)
				continue
			for index in frame.multimesh.instance_count:
				var transform := frame.multimesh.get_instance_transform(index)
				var original_mesh: Mesh = trim[transform]
				assert(original_mesh.get_aabb().is_equal_approx(trim_mesh.get_aabb()))
				assert(original_mesh.surface_get_material(0) == trim_mesh.surface_get_material(0))
				trim.erase(transform)
		assert(trim.is_empty())
	assert(clinic.find_child("Door sensor lens", true, false) != null)
	var groups := clinic.find_children("Clinic windows *", "MultiMeshInstance3D", true, false)
	assert(groups.size() == 4)
	for group: MultiMeshInstance3D in groups:
		var batch := group.multimesh
		count += batch.instance_count
		assert(group.material_override == windows.clinic_glass)
		if not graphical:
			continue
		for index in batch.instance_count:
			var pose := batch.get_instance_transform(index)
			assert(panes.has(pose))
			var original: Array = panes[pose]
			assert(original[0] == group.get_parent())
			assert(batch.mesh.get_aabb().is_equal_approx(original[1]))
			assert(batch.mesh.get_faces().size() == 36 and batch.mesh.get_faces().size() < original[2].get_faces().size())
			panes.erase(pose)
	assert(not clinic.find_child("Clinic window pane*", true, false))
	assert(not clinic.find_child("Clinic side window pane*", true, false))
	assert(not clinic.find_child("Rear courtyard glazing*", true, false))
	if graphical:
		assert(count == 44 and panes.is_empty())
	var clear := 0
	for part: MeshInstance3D in clinic.find_children("*", "MeshInstance3D", true, false):
		if part.get_active_material(0).resource_name == "Clinic clear entrance glass":
			clear += 1
	assert(clear == 4)
	if graphical:
		_check_service_entrance(clinic)
	clinic.free()
	print("44 panes across four elevations and four separate entrance panes. Transform and bounds readback ", graphical)
	quit()

func _boxes(clinic: Node, title: String, count: int) -> Array[AABB]:
	var group := clinic.find_child(title, true, false) as MultiMeshInstance3D
	var batch := group.multimesh
	assert(batch.instance_count == count)
	var boxes: Array[AABB] = []
	for i in count:
		boxes.append(batch.get_instance_transform(i) * batch.mesh.get_aabb())
	return boxes

func _check_service_entrance(clinic: Node) -> void:
	var covers := _boxes(clinic, "Clinic trim Rear window drip cap", 13)
	for cover in covers:
		assert(cover.end.z > -6.35 and cover.position.z < -6.76)
	var shelter: AABB = covers.back()
	assert(shelter.position.y > 2.29 and shelter.position.z < -7.3)
	for door in _boxes(clinic, "Clinic service door leaf", 2):
		assert(shelter.position.x < door.position.x and shelter.end.x > door.end.x)
		assert(not shelter.intersects(door))
	var clips := _boxes(clinic, "Clinic pipe brackets", 8)
	for pipe in _boxes(clinic, "Clinic downpipes", 2):
		for sill in _boxes(clinic, "Clinic sill courses", 3):
			assert(not pipe.intersects(sill))
		var mounts := 0
		for clip in clips:
			if clip.intersects(pipe):
				assert(clip.end.z > -6.35)
				mounts += 1
		assert(mounts == 4)
	var triangles := 0
	for title in ["Clinic vent recesses", "Clinic rain louvres", "Clinic service handles"]:
		var group := clinic.find_child(title, true, false) as MultiMeshInstance3D
		triangles += group.multimesh.mesh.get_faces().size() * group.multimesh.instance_count
	assert(triangles == 432 * 3)
	var screens := _boxes(clinic, "Clinic vent recesses", 2)
	var frames := _boxes(clinic, "Clinic vent surrounds", 2)
	var blades := _boxes(clinic, "Clinic rain louvres", 10)
	for screen in screens:
		var attached := 0
		assert(frames.any(func(frame): return frame.intersects(screen)))
		for blade in blades:
			if blade.intersects(screen):
				assert(blade.position.z < screen.position.z - .07)
				attached += 1
		assert(attached == 5)
	var leaves := _boxes(clinic, "Clinic service door leaf", 2)
	var hardware := _boxes(clinic, "Clinic service handles", 6)
	for leaf in leaves:
		var grips := 0
		for bar in hardware:
			if bar.size.y < .2 or absf(bar.get_center().x - leaf.get_center().x) > .41:
				continue
			assert(leaf.position.z - bar.end.z > .06)
			var feet := 0
			for foot in hardware:
				if foot.intersects(bar) and foot.intersects(leaf):
					feet += 1
			assert(feet == 2)
			grips += 1
		assert(grips == 1)

func _assert_closed(faces: PackedVector3Array) -> void:
	var edges := {}
	for i in range(0, faces.size(), 3):
		for j in 3:
			var edge := [faces[i+j], faces[i+(j+1)%3]]
			assert(not edges.has(edge))
			edges[edge] = true
	for edge in edges:
		assert(edges.has([edge[1], edge[0]]), "Backface culling requires closed trim")
