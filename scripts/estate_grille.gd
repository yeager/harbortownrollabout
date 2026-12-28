extends RefCounted
## Local +Z points forward on the imported classic estate.

static var insert: ArrayMesh


static func fit(model: Node3D) -> void:
	var grille := model.find_child("Grille", true, false) as MeshInstance3D
	if not grille or grille.mesh == insert:
		return
	if not insert:
		insert = _build()
	for part in model.find_children("Grille slat*", "MeshInstance3D", true, false):
		part.free()
	model.find_child("Volva grille badge", true, false).free()
	grille.mesh = insert


static func _bar(batch: SurfaceTool, center: Vector3, size: Vector3, angle := 0.0) -> void:
	var bar := BoxMesh.new()
	bar.size = size
	batch.append_from(bar, 0, Transform3D(Basis(Vector3.BACK, angle), center))


static func _finish(batch: SurfaceTool, mesh: ArrayMesh, color: Color, metal: float, rough: float, fin_triangles: int) -> void:
	var finish := StandardMaterial3D.new()
	finish.albedo_color = color
	finish.metallic = metal
	finish.roughness = rough
	# At distance the narrow highlights alias. Retain the frame, badge,
	# diagonal and recessed backing using the same vertices and materials.
	var arrays := batch.commit_to_arrays()
	var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
	var distant := indices.slice(fin_triangles * 3)
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays, [], {.013: distant})
	mesh.surface_set_material(mesh.get_surface_count() - 1, finish)


static func _build() -> ArrayMesh:
	var mesh := ArrayMesh.new()
	var dark := SurfaceTool.new()
	for i in range(-13,14):
		_bar(dark, Vector3(i*.027,0,.022), Vector3(.012,.194,.034))
	_bar(dark, Vector3(0,0,-.009), Vector3(.774,.214,.032))
	_bar(dark, Vector3(0,0,.054), Vector3(.097,.086,.016))
	_finish(dark, mesh, Color("#1b2329"), .14, .43, 27 * 12)

	var trim := SurfaceTool.new()
	# Only the forward face of each metal strip is exposed.
	var edge := QuadMesh.new()
	edge.size = Vector2(.004,.19)
	for i in range(-13,14):
		trim.append_from(edge, 0, Transform3D(Basis.IDENTITY, Vector3(i*.027,0,.0395)))
	for side in [-1,1]:
		_bar(trim, Vector3(0,side*.102,.019), Vector3(.782,.016,.052))
		_bar(trim, Vector3(side*.382,0,.019), Vector3(.018,.188,.052))
	# A brushed diagonal bridges the fins. The centre carries a generic diamond.
	_bar(trim, Vector3(0,0,.043), Vector3(.776,.014,.010), atan2(.19,.75))
	for x in [-1,1]:
		for y in [-1,1]:
			_bar(trim, Vector3(x*.016,y*.016,.063), Vector3(.046,.008,.006), -x*y*PI/4)
	_finish(trim, mesh, Color("#c2c9ce"), .68, .28, 27 * 2)
	return mesh
