extends SceneTree

func _initialize() -> void:
	verify.call_deferred()

func verify() -> void:
	var game = preload("res://main.tscn").instantiate()
	root.add_child(game)
	await game._start_game()
	game.set_process(false)
	game.walker.show()
	for frame in 8:
		await process_frame
	await physics_frame
	await physics_frame
	var checked := 0
	var valid := true
	var exterior = game.library_exterior
	var library_count := 0
	var western_clays := {}
	var blind_layouts := {}
	var source_library := preload("res://environment/bibliotek.glb").instantiate()
	var slopes := source_library.find_children("Pitched copper roof*", "MeshInstance3D", true, false)
	slopes.append(source_library.find_child("Copper ridge cap", true, false))
	var reference_roof := PackedVector3Array()
	for sheet: MeshInstance3D in slopes:
		reference_roof.append_array(sheet.transform * sheet.mesh.get_faces())
	var fold_bounds := (source_library.find_child("Copper standing seam", true, false) as MeshInstance3D).get_aabb()
	source_library.free()
	for model in game.get_children():
		if model.scene_file_path != "res://environment/bibliotek.glb":
			continue
		library_count += 1
		# Western sites inherit surface overrides from the GLB import pass.
		var wall := model.find_child("Brick library", true, false) as MeshInstance3D
		var gable := model.find_child("Brick gable", true, false) as MeshInstance3D
		var brick := wall.get_active_material(0) as ShaderMaterial
		assert(brick and brick.shader == preload("res://environment/library_brick.gdshader"))
		assert(gable.get_active_material(0) == brick)
		var sheets := model.find_child("Library copper sheets", true, false) as MeshInstance3D
		assert(sheets.mesh == exterior.roof and sheets.mesh.get_surface_count() == 1)
		var cover := sheets.mesh.get_faces()
		assert(cover.size() == reference_roof.size())
		for vertex in cover.size():
			assert(cover[vertex].distance_to(reference_roof[vertex]) < .00025)
		var folds := 0
		for group: MultiMeshInstance3D in model.find_children("Library copperwork*", "MultiMeshInstance3D", false, false):
			var batch := group.multimesh
			if batch.mesh is BoxMesh:
				assert(batch.mesh.get_faces().size() == 36)
				assert(batch.mesh.get_aabb().is_equal_approx(fold_bounds))
				folds += batch.instance_count
		assert(folds == 30)
		var display := model.find_child("Book display contents", true, false) as MeshInstance3D
		assert(display.mesh == exterior.books and display.mesh.get_surface_count() == 1)
		var binding := display.get_active_material(0) as ShaderMaterial
		assert(binding and binding.shader == preload("res://environment/book_cloth.gdshader"))
		assert(binding.get_shader_parameter("weave") == preload("res://art/surfaces/weave.png"))
		var arrays := display.mesh.surface_get_arrays(0)
		var sizes: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV2]
		var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
		var paper_faces := 0
		var exposed_tops := 0
		for vertex in arrays[Mesh.ARRAY_INDEX]:
			assert(normals[vertex].z > -.9)
			if sizes[vertex].x < 0:
				paper_faces += 1
			elif sizes[vertex].y > .10 and normals[vertex].y > .9:
				exposed_tops += 1
		assert(paper_faces == 16 * 8 * 3 and exposed_tops == 72 * 6)
		var points := display.transform * display.mesh.get_faces()
		var shelves := model.find_children("Display shelf*", "MeshInstance3D", true, false)
		assert(shelves.size() == 8 and points.size() == 1296 * 3)
		var recesses := model.find_children("Recess behind display*", "MeshInstance3D", true, false)
		assert(recesses.size() == 4)
		var cursor := 0
		for shelf: MeshInstance3D in shelves:
			var bounds := shelf.transform * shelf.get_aabb()
			var occupied: Array[AABB] = []
			for book in 11:
				# Nine spines with labels and two illustrated covers per shelf.
				var count := (12 if book < 9 else 27) * 3
				var volume := AABB(points[cursor], Vector3.ZERO)
				for index in range(cursor, cursor + count):
					volume = volume.expand(points[index])
				cursor += count
				assert(absf(volume.position.y - bounds.end.y) < .0002)
				assert(volume.position.x > bounds.position.x and volume.end.x < bounds.end.x)
				assert(volume.position.z > bounds.position.z and volume.end.z < bounds.end.z)
				assert(volume.end.z < 6.640 and volume.size.y < .45)
				var backed := false
				for recess: MeshInstance3D in recesses:
					var panel := recess.transform * recess.get_aabb()
					if panel.end.z <= volume.position.z and panel.position.x <= volume.position.x \
							and panel.end.x >= volume.end.x and panel.position.y <= volume.position.y \
							and panel.end.y >= volume.end.y:
						backed = true
						break
				assert(backed)
				for other in occupied:
					assert(not volume.intersects(other))
				occupied.append(volume)
		assert(cursor == points.size())
		var portal := model.get_node("Library portal")
		assert(portal.get_child_count() == 7 and game.library_portal_meshes.size() == 7)
		var triangle_counts: Array[int] = []
		var expected := {}
		var to_library: Transform3D = model.global_transform.affine_inverse()
		var glass_count := 0
		for item: MeshInstance3D in model.find_children("Entry *", "MeshInstance3D", true, false):
			if item.name.begins_with("Entry door glass"):
				assert(item.material_override == exterior.glass and item.layers != 0)
				glass_count += 1
			elif item.name == "Entry threshold":
				assert(item.layers != 0)
			else:
				assert(item.layers == 0 and item.mesh.get_surface_count() == 1)
				var finish := item.get_active_material(0)
				var stream: PackedVector3Array = expected.get(finish, PackedVector3Array())
				stream.append_array(to_library * item.global_transform * item.mesh.get_faces())
				expected[finish] = stream
		assert(glass_count == 2 and expected.size() == 3)
		for part: MeshInstance3D in portal.get_children():
			assert(part.mesh in game.library_portal_meshes)
			var triangles := part.mesh.get_faces().size() / 3
			triangle_counts.append(triangles)
			if triangles == 1824:
				assert(part.visibility_range_end == 48.0 and part.visibility_range_end_margin == 4.0)
				assert(part.get_active_material(0) == game.library_fastener_finish)
			else:
				assert(part.visibility_range_end == 0.0)
			if triangles > 144:
				var finish := part.get_active_material(0) as BaseMaterial3D
				assert(finish.cull_mode == BaseMaterial3D.CULL_BACK)
				var original := PackedVector3Array()
				for source: BaseMaterial3D in expected:
					if source.albedo_color == finish.albedo_color:
						assert(source.metallic == finish.metallic and source.roughness == finish.roughness)
						assert(source.cull_mode == BaseMaterial3D.CULL_DISABLED)
						original = expected[source]
				var vertices := part.mesh.get_faces()
				assert(original.size() == vertices.size())
				for index in vertices.size():
					assert(vertices[index].distance_to(original[index]) < .0002)
			var box := part.get_aabb()
			if triangles == 144:
				assert(is_equal_approx(box.position.y, .349) and is_equal_approx(box.end.y, 2.704))
				assert(is_equal_approx(box.size.x, 1.99))
			if triangles == 132:
				assert(is_equal_approx(box.end.y, .361))
				assert(is_equal_approx(box.get_center().z, 6.73))
		triangle_counts.sort()
		assert(triangle_counts == [12, 24, 132, 144, 1600, 1824, 2256])
		var panes := model.find_children("Upper glazing*", "MeshInstance3D", true, false)
		assert(panes.size() == 4)
		for pane: MeshInstance3D in panes:
			assert(pane.layers == 0)
		var front := model.get_node("Reading room glazing") as MeshInstance3D
		assert(front.material_override == exterior.glass)
		var west: bool = model.position.x < 0
		assert(front.mesh.get_faces().size() == (72 if west else 120))
		var layout := 0
		if west:
			western_clays[brick.get_shader_parameter("clay")] = true
			var sign_label := model.get_node("Localized venue name") as Label3D
			var pale := roundi(model.position.x) in [-400, -88]
			assert((sign_label.outline_size > 0) == pale)
		panes.sort_custom(func(a: Node3D, b: Node3D): return a.position.x < b.position.x)
		var face_points := front.transform * front.mesh.get_faces()
		for pane: MeshInstance3D in panes:
			var bounds := pane.transform * pane.get_aabb()
			var count := 0
			for point in face_points:
				if absf(point.x - bounds.get_center().x) > bounds.size.x * .5 + .001:
					continue
				assert(absf(point.z - bounds.end.z) < .001)
				assert(point.y >= bounds.position.y - .001 and point.y <= bounds.end.y + .001)
				count += 1
			assert(count == 30 or (west and count == 6))
			layout = layout * 2 + int(count == 30)
		if west:
			blind_layouts[layout] = true
		var groups := model.find_children("Library copperwork*", "MultiMeshInstance3D", false, false)
		assert(groups.size() == 7)
		var instances := 0
		for group: MultiMeshInstance3D in groups:
			assert(group.multimesh in exterior.batches)
			instances += group.multimesh.instance_count
		assert(instances == 75 and exterior.members.size() == instances + 18)
		var bays := model.find_children("Library window bays*", "MultiMeshInstance3D", false, false)
		assert(bays.size() == 9)
		var panes_in_bays := 0
		var stone_count := 0
		for bay: MultiMeshInstance3D in bays:
			assert(bay.multimesh in exterior.windows)
			var profile := bay.multimesh.mesh
			if profile is ArrayMesh:
				var box := profile.get_aabb()
				assert(is_equal_approx(box.position.x, -.23) and is_equal_approx(box.size.z, 1.63))
				assert(profile.get_faces().size() == 48 * 3)
				for i in bay.multimesh.instance_count:
					# The headless dummy renderer returns identity for every instance.
					if DisplayServer.get_name() != "headless":
						var placement := bay.multimesh.get_instance_transform(i)
						assert(placement.origin.dot(-placement.basis.x) > 6.3)
					stone_count += 1
			else:
				assert(profile is BoxMesh and profile.get_faces().size() == 12 * 3)
			if bay.material_override:
				assert(bay.material_override == game.clinic_windows.glass)
				panes_in_bays += bay.multimesh.instance_count
		assert(panes_in_bays == 12 and stone_count == 12)
		var chute := model.find_child("Book return mounting plate", true, false) as MeshInstance3D
		var sign_board := model.find_child("Library blade sign", true, false) as MeshInstance3D
		assert(game.library_steel and chute.get_active_material(0) == game.library_steel)
		assert(game.library_pages and game.library_pages.shader == preload("res://environment/library_pages.gdshader"))
		var page_count := 0
		for surface in sign_board.mesh.get_surface_count():
			var source := sign_board.mesh.surface_get_material(surface)
			if source.resource_name == "Warm opal":
				assert(sign_board.get_active_material(surface) == game.library_pages)
				assert(game.library_pages.get_shader_parameter("opal") == source.albedo_color)
				assert(game.library_pages.get_shader_parameter("glow") == source.emission)
				page_count += 1
			else:
				assert(sign_board.get_active_material(surface) == source)
		assert(page_count == 1)
		var local: Transform3D = model.global_transform.affine_inverse()
		var chute_bounds := local * chute.global_transform * chute.get_aabb()
		var sign_bounds := local * sign_board.global_transform * sign_board.get_aabb()
		assert(absf(chute_bounds.position.z - 6.35) < .001 and chute_bounds.end.x < -1.1)
		assert(absf(sign_bounds.position.z - 6.35) < .001 and sign_bounds.position.y > 3.0)
		var matched := 0
		for plate: Node3D in get_nodes_in_group("town_addresses"):
			if plate.get_meta("frontage") != Vector2(model.position.x, 0) or plate.position.z * model.position.z <= 0:
				continue
			var backing := plate.get_child(0) as MeshInstance3D
			var bounds := local * backing.global_transform * backing.get_aabb()
			assert(bounds.position.x > 3.0 and bounds.end.y < 1.75)
			assert(absf(bounds.position.z - 6.35) < .05)
			assert(not bounds.intersects(chute_bounds) and not bounds.intersects(sign_bounds))
			matched += 1
		assert(matched == 1)
		for path in exterior.members:
			assert(model.get_node(path).layers == 0)
	assert(library_count == 7)
	assert(western_clays.size() == 6 and blind_layouts.size() == 6)
	for mode in [1, 0]:
		game.time_mode = mode
		game._update_daylight(0)
		var night: float = exterior.glass.get_shader_parameter("night")
		assert(night > .8 if mode == 1 else night < .2)
	var ramps := 0
	for path in get_nodes_in_group("pedestrian_only_pavement"):
		if not path is MeshInstance3D or not ("library sidewalk approach" in path.name.to_lower()):
			continue
		assert(path.material_override == game.library_paving)
		assert(game.library_paving in game.ground_finishes)
		assert(game.library_paving != game.sidewalk_finish)
		var faces: PackedVector3Array = path.mesh.get_faces()
		var a := faces[1] - faces[0]
		var b := faces[2] - faces[0]
		if faces.size() != 36 or b.cross(a).normalized().y < .98:
			print("Paving top must face up ", path.name)
			valid = false
		ramps += 1
	valid = valid and ramps == 7
	for home in game.get_children():
		if home.scene_file_path != "res://environment/bibliotek.glb" or home.position.x >= 0:
			continue
		var x: float = home.position.x
		var side := signf(home.position.z)
		var door: float = home.position.z - side * 6.75
		var street := side * 7.60
		for dx in [-1.4, 1.4]:
			if not game._building_blocks_walking(Vector3(x + dx, 1, door)):
				print("Open wall beside entrance ", home.position)
				valid = false
		if not game._building_blocks_walking(Vector3(x, 1, door + side * .4)):
			print("Walkable interior behind entrance ", home.position)
			valid = false
		for i in range(1, 10):
			var t := i / 10.0
			var z := lerpf(street, door, t)
			var height := lerpf(.065, .35, t)
			var ray := PhysicsRayQueryParameters3D.create(Vector3(x, .6, z), Vector3(x, -.3, z))
			var hit := root.world_3d.direct_space_state.intersect_ray(ray)
			if hit.is_empty() or absf(hit.position.y - height) > .015 or absf(game._foot_height(x, z) - height) > .015:
				print("Unexpected surface at ", Vector3(x, height, z), " ", hit)
				valid = false
		game.walker.position = Vector3(x, .065, street)
		for direction in [side, -side]:
			game.walker.rotation.y = PI if direction > 0 else 0
			game.walking_velocity = Vector3.ZERO
			Input.action_press("ui_up")
			for frame in 340:
				game._walk(1.0 / 60)
				if direction != side and side * game.walker.position.z <= 7.6:
					break
			Input.action_release("ui_up")
			var at: Vector3 = game.walker.position
			print(home.position, " reached ", at)
			if absf(at.x - x) > .1 or absf(at.z - (door if direction == side else street)) > .2:
				valid = false
		checked += 1
	print("Western library approaches checked ", checked, " valid ", valid)
	_check_clinics(game)
	game._finish_quit(false, 0 if checked == 6 and valid else 1)

func _check_clinics(game: Node) -> void:
	var designs := {}
	var checked := 0
	var entrances := 0
	for home: Node in game.get_children():
		if home.scene_file_path != "res://environment/vardcentral.glb":
			continue
		var clinic := home as Node3D
		var roof := clinic.find_child("Roof membrane", true, false) as MeshInstance3D
		assert(roof.mesh == game.clinic_windows.deck)
		assert(game.ground_finishes.count(roof.get_active_material(0)) == 1)
		var local := clinic.global_transform.affine_inverse()
		var facade := clinic.find_child("Clinic facade", true, false) as MeshInstance3D
		var front := clinic.find_child("Clinic solar frames", true, false) as MeshInstance3D
		var paint := facade.material_override as ShaderMaterial
		var design := [front.mesh, paint.get_shader_parameter("render_tint")]
		assert(not designs.has(design))
		designs[design] = true
		assert(front.mesh.get_faces().size() <= 1056 * 3)
		var wall := local * facade.global_transform * facade.get_aabb()
		var matched := 0
		for plate: Node3D in get_nodes_in_group("town_addresses"):
			if plate.get_meta("frontage") != Vector2(clinic.position.x, 0) or plate.position.z * clinic.position.z <= 0:
				continue
			var backing := plate.get_child(0) as MeshInstance3D
			var rect := local * backing.global_transform * backing.get_aabb()
			assert(rect.position.x > 2.06 and rect.end.x < 3.73)
			assert(absf(rect.position.z - wall.end.z - .001) < .0001)
			matched += 1
		assert(matched == 1)
		var board := clinic.get_node("Clinic entrance board") as MeshInstance3D
		var canopy := clinic.find_child("Entrance canopy", true, false) as MeshInstance3D
		var panel := board.transform * board.get_aabb()
		assert(panel.intersects(local * canopy.global_transform * canopy.get_aabb()))
		var label := clinic.get_node("Localized venue name") as Label3D
		assert(label.text == "Clinic" and label.position.z > panel.end.z)
		assert(label.get_meta("available_width") < panel.size.x)
		entrances += 1
		if clinic.position.x >= 0:
			continue
		var landing := home.find_child("Entrance landing", true, false) as MeshInstance3D
		var bounds := landing.global_transform * landing.get_aabb()
		var x: float = home.position.x
		var side := signf(home.position.z)
		var street := side * 7.60
		var edge := bounds.position.z if side > 0 else bounds.end.z
		var finish := edge + side * .71
		var path_found := false
		for path in get_nodes_in_group("pedestrian_only_pavement"):
			if not path.name.begins_with("West clinic sidewalk approach") or path.position.x != x:
				continue
			var shape: AABB = path.global_transform * path.get_aabb()
			assert(is_equal_approx(shape.end.y, bounds.end.y))
			assert(is_equal_approx(shape.size.z, absf(edge - street)))
			assert(path.material_override == game.library_paving)
			path_found = true
		assert(path_found)
		for offset in [-.8, 0.0, .8]:
			for i in range(1, 21):
				var z := lerpf(street, finish, i / 20.0)
				var height := lerpf(.065, bounds.end.y, clampf(inverse_lerp(street, edge, z), 0, 1))
				var ray := PhysicsRayQueryParameters3D.create(Vector3(x+offset,.6,z), Vector3(x+offset,-.3,z))
				var hit := root.world_3d.direct_space_state.intersect_ray(ray)
				assert(not hit.is_empty() and absf(hit.position.y - height) < .01)
				assert(absf(game._foot_height(x+offset,z) - height) < .01)
		assert(game._building_blocks_walking(Vector3(x, 1, edge + side*1.1)))
		for dx in [-1.4, 1.4]:
			assert(game._building_blocks_walking(Vector3(x+dx, 1, finish)))
		game.walker.position = Vector3(x,.065,street)
		for direction in [side, -side]:
			game.walker.rotation.y = PI if direction > 0 else 0
			game.walking_velocity = Vector3.ZERO
			Input.action_press("ui_up")
			for frame in 340:
				game._walk(1.0 / 60)
				if direction != side and side * game.walker.position.z <= 7.6:
					break
			Input.action_release("ui_up")
			var at: Vector3 = game.walker.position
			assert(absf(at.x-x) < .1 and absf(at.z-(finish if direction == side else street)) < .15)
			assert(absf(at.y-(bounds.end.y if direction == side else .065)) < .01)
		checked += 1
	assert(entrances == 7 and checked == 6)
	assert(designs.size() == 7 and game.clinic_windows.fronts.size() == 3)
	print("Western clinic approaches checked ", checked)
