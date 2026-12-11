extends RefCounted

# Extend two portions of the rescue body, leaving the cab, both axle assemblies
# and the rear lamp and footboard assembly outside the stretch zones.
const FORE_ZONE := Vector2(-1.40, .80)
const AFT_ZONE := Vector2(-3.34, -2.70)
const FORE_EXTENSION := .345
const AFT_EXTENSION := .279
# Width across the fitted locker handles. The cab, mirrors and wheels
# have their own geometry and are excluded from this adjustment.
const BODY_WIDTH_SCALE := 2.550 / 2.523
const BODY_FRONT := .88

static func fit(model: Node3D) -> void:
	for child in model.get_children():
		if child is Node3D:
			_fit_part(child, Transform3D.IDENTITY)

static func _mapped_z(z: float) -> float:
	return z - FORE_EXTENSION * (1.0 - clampf(inverse_lerp(FORE_ZONE.x, FORE_ZONE.y, z), 0.0, 1.0)) \
		- AFT_EXTENSION * (1.0 - clampf(inverse_lerp(AFT_ZONE.x, AFT_ZONE.y, z), 0.0, 1.0))

static func _slope(z: float) -> float:
	if z > FORE_ZONE.x and z < FORE_ZONE.y:
		return 1.0 + FORE_EXTENSION / (FORE_ZONE.y - FORE_ZONE.x)
	if z > AFT_ZONE.x and z < AFT_ZONE.y:
		return 1.0 + AFT_EXTENSION / (AFT_ZONE.y - AFT_ZONE.x)
	return 1.0

static func _fit_part(part: Node3D, parent_to_model: Transform3D) -> void:
	var local_to_model := parent_to_model * part.transform
	if part is MeshInstance3D and part.mesh:
		var bounds: AABB = local_to_model * part.get_aabb()
		var width_scale := _body_width_scale(bounds)
		if bounds.position.z >= FORE_ZONE.y and width_scale == 1.0:
			return
		var crosses_zone_edge := false
		for edge: float in [AFT_ZONE.x, AFT_ZONE.y, FORE_ZONE.x, FORE_ZONE.y]:
			if bounds.position.z < edge and edge < bounds.end.z:
				crosses_zone_edge = true
				break
		if not crosses_zone_edge:
			var slope := _slope(bounds.get_center().z)
			var stretch := Transform3D(Basis.from_scale(Vector3(width_scale,1,slope)),
				Vector3(0,0,_mapped_z(bounds.position.z) - slope * bounds.position.z))
			part.transform = parent_to_model.affine_inverse() * stretch * local_to_model
			return
		_stretch_mesh(part, local_to_model, width_scale)
	elif part.get_child_count() == 0:
		var center := local_to_model.origin
		center.x *= _body_width_scale(AABB(center, Vector3.ZERO))
		center.z = _mapped_z(center.z)
		part.position = parent_to_model.affine_inverse() * center
		return
	for child in part.get_children():
		if child is Node3D:
			_fit_part(child, local_to_model)

static func _body_width_scale(bounds: AABB) -> float:
	if bounds.end.z > BODY_FRONT:
		return 1.0
	# Keep the rear axle, wheel covers, mud flaps and their fittings in their track.
	if bounds.end.y < 1.12 and bounds.position.z >= AFT_ZONE.y and bounds.end.z <= FORE_ZONE.x:
		return 1.0
	return BODY_WIDTH_SCALE

static func _stretch_mesh(part: MeshInstance3D, to_model: Transform3D, width_scale: float) -> void:
	var to_local := to_model.affine_inverse()
	var model_basis := to_model.basis
	var local_basis := to_local.basis
	var normal_to_model := local_basis.transposed()
	var normal_to_local := model_basis.transposed()
	var source := part.mesh
	var stretched := ArrayMesh.new()
	var overrides: Array[Material] = []
	for index in source.get_surface_count():
		var arrays := source.surface_get_arrays(index)
		var points: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL] if arrays[Mesh.ARRAY_NORMAL] != null else PackedVector3Array()
		var tangents: PackedFloat32Array = arrays[Mesh.ARRAY_TANGENT] if arrays[Mesh.ARRAY_TANGENT] != null else PackedFloat32Array()
		for vertex in points.size():
			var point := to_model * points[vertex]
			var slope := _slope(point.z)
			point.x *= width_scale
			point.z = _mapped_z(point.z)
			points[vertex] = to_local * point
			if vertex < normals.size():
				var normal := normal_to_model * normals[vertex]
				normal.x /= width_scale
				normal.z /= slope
				normals[vertex] = (normal_to_local * normal).normalized()
			if vertex * 4 + 3 < tangents.size():
				var offset := vertex * 4
				var tangent := model_basis * Vector3(tangents[offset], tangents[offset + 1], tangents[offset + 2])
				tangent.x *= width_scale
				tangent.z *= slope
				tangent = (local_basis * tangent).normalized()
				tangents[offset] = tangent.x
				tangents[offset + 1] = tangent.y
				tangents[offset + 2] = tangent.z
		arrays[Mesh.ARRAY_VERTEX] = points
		if not normals.is_empty():
			arrays[Mesh.ARRAY_NORMAL] = normals
		if not tangents.is_empty():
			arrays[Mesh.ARRAY_TANGENT] = tangents
		stretched.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
		stretched.surface_set_material(index, source.surface_get_material(index))
		overrides.append(part.get_surface_override_material(index))
	part.mesh = stretched
	for index in overrides.size():
		part.set_surface_override_material(index, overrides[index])
