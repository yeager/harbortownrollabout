extends SceneTree
const Geometry = preload("res://tests/support/render_geometry.gd")

const Trim = preload("res://scripts/ambulance_trim_batch.gd")

func _initialize() -> void:
	var model := preload("res://vehicles/ambulance.glb").instantiate()
	_check_enamel(model)
	_check_rear_vinyl(model)
	var numbers := model.find_children("Enhetsnummer*", "MeshInstance3D", true, false)
	assert(numbers.size() == 3)
	for number: MeshInstance3D in numbers:
		assert(number.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF)
		var size := (number.transform * number.get_aabb()).size
		assert(maxf(size.x, size.z) > .48 and size.y > .08 and minf(size.x, size.z) < .0001, "Expected flat unit number")
		assert(number.mesh.surface_get_array_index_len(0) <= 1200, "Unit number exceeds 400 triangles")
	var count := Trim.build(model, true)
	var body := model.get_node("Ambulans | Pickup 9310")
	var batch := body.get_node(Trim.INTERIOR_NAME) as MeshInstance3D
	var expected := PackedVector3Array()
	var fittings := 0
	var grouped := 0
	var inside := []
	var drawer := body.get_node("Cabinet drawer_002") as MeshInstance3D
	assert(drawer.layers == 1 and drawer.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_ON)
	for part in body.get_children():
		if not part is MeshInstance3D or part == batch or not Trim.is_patient_fitting(part):
			continue
		fittings += 1
		if part == drawer:
			continue
		assert(part.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF)
		if part.layers == 0:
			grouped += 1
			inside.append(part)
			assert(part.get_active_material(0) == batch.get_active_material(0))
			expected.append_array(part.transform * Geometry.triangles(part.mesh))
	var actual := Geometry.triangles(batch.mesh)
	var valid := count == 182 and fittings == 42 and grouped == 16 and actual.size() == expected.size()
	if valid:
		for i in actual.size():
			if actual[i].distance_to(expected[i]) > .00001:
				valid = false
				break
	valid = valid and Geometry.preserves_levels(batch.mesh, 0, inside)
	valid = valid and batch.cast_shadow == 0 and batch.layers == 1 and Trim.build(model) == 0
	print("Patient fittings ", grouped, "/", fittings, " vertices ", actual.size(), " match ", valid)
	var exterior := body.get_node(Trim.BATCH_NAME) as MeshInstance3D
	var by_finish := {}
	var sources := {}
	var grouped_exterior := 0
	for part in body.get_children():
		if not part is MeshInstance3D or part.layers != 0 or Trim.is_patient_fitting(part):
			continue
		var finish: Material = part.get_active_material(0)
		if not by_finish.has(finish):
			by_finish[finish] = PackedVector3Array()
			sources[finish] = []
		sources[finish].append(part)
		by_finish[finish].append_array(part.transform * Geometry.triangles(part.mesh))
		grouped_exterior += 1
	var corners := 0
	for index in exterior.mesh.get_surface_count():
		var finish := exterior.get_active_material(index)
		var points := Geometry.surface_triangles(exterior.mesh, index)
		if not by_finish.has(finish) or by_finish[finish].size() != points.size():
			valid = false
			break
		valid = valid and Geometry.preserves_levels(exterior.mesh, index, sources[finish])
		var source: PackedVector3Array = by_finish[finish]
		for i in points.size():
			if points[i].distance_to(source[i]) > .00001:
				valid = false
				break
		corners += points.size()
		by_finish.erase(finish)
	valid = valid and grouped_exterior == 166 and by_finish.is_empty()
	print("Exterior parts ", grouped_exterior, " vertices ", corners, " match ", valid)
	var live := preload("res://vehicles/ambulance.glb").instantiate()
	var live_body := live.get_node("Ambulans | Pickup 9310")
	valid = valid and Trim.build(live) == count and Trim.build(live) == 0
	valid = valid and live_body.get_child_count() == body.get_child_count() - count
	for child in body.get_children():
		var counterpart := live_body.get_node_or_null(NodePath(child.name))
		if child is MeshInstance3D and child.layers == 0:
			valid = valid and counterpart == null
		else:
			valid = valid and counterpart != null
	for merged in [batch, exterior]:
		var result := live_body.get_node(NodePath(merged.name)) as MeshInstance3D
		valid = valid and result.mesh.get_surface_count() == merged.mesh.get_surface_count()
		for i in merged.mesh.get_surface_count():
			valid = valid and result.mesh.surface_get_arrays(i) == merged.mesh.surface_get_arrays(i)
			valid = valid and result.get_active_material(i) == merged.get_active_material(i)
	print("Fixed sources removed with identical surfaces ", valid)
	live.free()
	model.free()
	quit(0 if valid else 1)


func _check_enamel(model: Node3D) -> void:
	var panels := 0
	var textured := 0
	for part: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
		for i in part.mesh.get_surface_count():
			var paint := part.get_active_material(i) as StandardMaterial3D
			if not paint or paint.resource_name != "Ambulans citrongul":
				continue
			panels += 1
			assert(paint.metallic == 0.0 and is_equal_approx(paint.roughness, .4))
			assert(paint.albedo_color.is_equal_approx(Color("#a6b63c")))
			if part.mesh.surface_get_format(i) & Mesh.ARRAY_FORMAT_TEX_UV:
				textured += 1
				assert(paint.normal_enabled and paint.normal_texture and paint.roughness_texture)
			else:
				assert(not paint.normal_enabled and not paint.roughness_texture)
	assert(panels == 7 and textured == 2)

func _check_rear_vinyl(model: Node3D) -> void:
	var decal := model.find_child("Bakre ambulansmärkning", true, false) as MeshInstance3D
	assert(decal.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF)
	var vertices := decal.transform * Geometry.triangles(decal.mesh)
	assert(vertices.size() <= 600)
	var sides := [0, 0]
	for i in range(0, vertices.size(), 3):
		var direction := signf(vertices[i].x)
		for point in [vertices[i], vertices[i + 1], vertices[i + 2]]:
			assert(point.x * direction > .044 and absf(point.x) < .78)
			assert(absf(point.z + 3.112) < .0001 and point.y > 1.50 and point.y < 1.71)
		sides[int(direction > 0)] += 1
	assert(sides.min() > 0)
	var number := model.find_child("Enhetsnummer bak", true, false) as MeshInstance3D
	var header := number.transform * number.get_aabb()
	assert(header.position.x < -.68 and header.end.x > .68)
	assert(header.position.y > 2.43 and header.end.y < 2.535)
