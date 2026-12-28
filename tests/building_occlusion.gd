extends SceneTree
## Every registered static core must occlude conservatively inside its real shell.
func _initialize() -> void:
	verify.call_deferred()

func verify() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game._start_game()
	game.set_process(false)
	assert(game.building_occluder_cores.size() == 30, "Fifteen city cores, thirteen hangar walls and two roof sheets")
	var renamed := 0
	var hangar := 0
	var wings := 0
	for core: MeshInstance3D in game.building_occluder_cores:
		if game.get_node("Rymdhamnen").is_ancestor_of(core):
			if core.name.begins_with("Folded roof sheet"):
				var finish := core.get_active_material(0) as ShaderMaterial
				assert(finish and finish.shader == preload("res://environment/hangar_roof.gdshader"))
				assert("ALPHA" not in finish.shader.code and "discard" not in finish.shader.code)
				continue
			if core.name.begins_with("Entrance wing cladding"):
				wings += 1
			else:
				assert(core.name.begins_with("Corrugated wall") or core.name == "Back wall")
			assert(core.material_override.shader == preload("res://environment/hangar_cladding.gdshader"))
			assert("ALPHA" not in core.material_override.shader.code and "discard" not in core.material_override.shader.code)
			hangar += 1
			continue
		if String(core.name) not in ["Townhouse", "Tower core", "Station shell", "School building", "Shop back wall", "Paint booth side wall"]: renamed += 1
	assert(hangar == 13 and wings == 8)
	assert(renamed == 9, "Exercise generated sibling names rather than only the first matching node")
	var count: int = game._add_building_occluders()
	var instances: Array[Node] = game.find_children("Building occluder*", "OccluderInstance3D", true, false)
	var signs := 4 if "--station-sign-occluders" in OS.get_cmdline_user_args() else 0
	assert(game.station_sign_cores.size() == signs)
	assert(instances.size() == 38 + signs)
	var roofs: Array[Node] = game.get_node("Rymdhamnen").find_children("Roof occluder", "OccluderInstance3D", true, false)
	assert(roofs.size() == 2)
	instances.append_array(roofs)
	var row := game.find_children("Townhouse occluder*", "OccluderInstance3D", true, false) as Array
	assert(row.size() == 2 and game.townhouse_shells.size() == 5)
	var envelope := AABB()
	for shell: MeshInstance3D in game.townhouse_shells:
		assert(shell.mesh is BoxMesh and shell.is_visible_in_tree())
		assert(shell.get_active_material(0).transparency == BaseMaterial3D.TRANSPARENCY_DISABLED)
		var bounds := shell.transform * shell.get_aabb()
		if envelope.has_volume():
			assert(is_equal_approx(envelope.end.x, bounds.position.x))
			assert(is_equal_approx(envelope.position.y, bounds.position.y) and is_equal_approx(envelope.position.z, bounds.position.z))
			assert(is_equal_approx(envelope.size.y, bounds.size.y) and is_equal_approx(envelope.size.z, bounds.size.z))
		envelope = envelope.merge(bounds) if envelope.has_volume() else bounds
	for item: OccluderInstance3D in row:
		assert(item in game.solid_core_camera_guard.cores)
		var bounds := AABB(item.position - item.occluder.size * .5, item.occluder.size)
		assert(bounds.is_equal_approx(item.core_bounds))
		if item.name == "Townhouse occluder walls":
			assert(bounds.is_equal_approx(envelope.grow(-.18)))
			continue
		var roof := game.city_infill.get_node("Townhouse details/Infill clay roofs") as MeshInstance3D
		var faces := roof.mesh.get_faces()
		for corner in 8:
			var point := bounds.get_endpoint(corner)
			assert(envelope.has_point(Vector3(point.x, envelope.get_center().y, point.z)))
			var covered := false
			for i in range(0, faces.size(), 3):
				if Geometry3D.ray_intersects_triangle(roof.to_local(point + Vector3.UP * .1), Vector3.UP,
						faces[i], faces[i+1], faces[i+2]) != null:
					covered = true
					break
			assert(covered, "Attic coverage must stay below the roof")
	var clinics := game.find_children("Clinic occluder", "OccluderInstance3D", true, false) as Array
	var clinic_count := 7 if "--no-clinic-occluders" not in OS.get_cmdline_user_args() else 0
	var police := game.find_children("Police station occluder", "OccluderInstance3D", true, false) as Array
	assert(police.size() == (1 if "--police-occluder" in OS.get_cmdline_user_args() else 0))
	assert(clinics.size() == clinic_count and count == instances.size() + row.size() + clinics.size() + police.size())
	for item: OccluderInstance3D in clinics + police:
		var facade := item.get_parent() as MeshInstance3D
		assert(item in game.solid_core_camera_guard.cores)
		assert(item.core_bounds.get_center().is_equal_approx(item.position))
		assert(facade.is_visible_in_tree() and facade.mesh.get_surface_count() == 1)
		var finish := facade.get_active_material(0) as ShaderMaterial
		var expected := preload("res://environment/library_brick.gdshader") if item in police else preload("res://environment/clinic_plaster.gdshader")
		assert(finish and finish.shader == expected)
		assert("ALPHA" not in finish.shader.code and "discard" not in finish.shader.code)
		var size := (item.occluder as BoxOccluder3D).size
		var bounds := AABB(item.position - size * .5, size).grow(.05)
		assert(facade.get_aabb().encloses(bounds))
		var faces := facade.mesh.get_faces()
		var crossings := 0
		# The recessed doorway makes this shell concave. Test every triangle
		# against the inflated box and require a single exit from its centre.
		for i in range(0, faces.size(), 3):
			var a := faces[i]
			var b := faces[i + 1]
			var c := faces[i + 2]
			assert(not bounds.intersects(AABB(a, Vector3.ZERO).expand(b).expand(c)))
			if Geometry3D.ray_intersects_triangle(item.position, Vector3(.13, .07, -1), a, b, c) != null:
				crossings += 1
		assert(crossings == 1)
	for sign_mesh: MeshInstance3D in game.station_sign_cores:
		var shape := sign_mesh.get_node("Building occluder").occluder as BoxOccluder3D
		assert(shape.size.is_equal_approx(Vector3(5.15, .83, .07)))
		assert(sign_mesh.get_active_material(0).transparency == BaseMaterial3D.TRANSPARENCY_DISABLED)
	for core: MeshInstance3D in game.building_occluder_cores:
		assert(core.find_children("*", "OccluderInstance3D", false, false).size() == (0 if core in game.townhouse_shells else 1))
	for item: OccluderInstance3D in instances:
		var core: MeshInstance3D = item.get_parent()
		var shape := item.occluder as BoxOccluder3D
		assert(shape != null and shape.size.x > 0 and shape.size.y > 0 and shape.size.z > 0)
		var faces := core.mesh.get_faces()
		assert(not faces.is_empty())
		for face in range(0, faces.size(), 3):
			var normal := (faces[face + 1] - faces[face]).cross(faces[face + 2] - faces[face]).normalized()
			if normal.length_squared() < .5: continue
			if normal.dot(item.position - faces[face]) > 0: normal = -normal
			for corner in 8:
				var at := item.position + shape.size * Vector3(1 if corner & 1 else -1, 1 if corner & 2 else -1, 1 if corner & 4 else -1) * .5
				assert(normal.dot(at - faces[face]) <= .0001, "Occluder protrudes through the visible shell: %s" % core.name)
	print("Building occlusion: ", count, " occluders fit inside their visible shells")
	var homes := 0
	for home in game.get_children():
		if home.get_script() == preload("res://environment/stockholm_apartment.gd"):
			homes += 1
	assert(homes == 11, "Actual city Stockholm coverage changed")
	assert(game._add_stockholm_occluders() == homes)
	assert(game._add_stockholm_occluders() == 0, "Registration must be idempotent")
	assert(game.solid_core_camera_guard.cores.size() == homes + clinics.size() + police.size() + row.size())
	var stockholm: Array[Node] = game.find_children("Stockholm core occluder", "OccluderInstance3D", true, false)
	assert(stockholm.size() == homes)
	for item: OccluderInstance3D in stockholm:
		var home = item.get_parent()
		var bounds: AABB = home.opaque_core_bounds.grow(-.18)
		assert(item.position.is_equal_approx(bounds.get_center()))
		assert(item.occluder.size.is_equal_approx(bounds.size))
	print("Stockholm candidate: all 11 actual city houses covered, idempotent, conservative bounds")
	game._finish_quit(false)
