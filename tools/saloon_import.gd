@tool
extends EditorScenePostImport

func _post_import(scene: Node) -> Object:
	# Two samples describe the transmission through the flat face and the
	# thicker crown of each rib. The beam itself keeps its original colour.
	var transmission := Image.create_empty(2, 1, false, Image.FORMAT_RGB8)
	transmission.set_pixel(0, 0, Color.WHITE)
	transmission.set_pixel(1, 0, Color(.54, .58, .58))
	var profile := ImageTexture.create_from_image(transmission)
	transmission.set_pixel(0, 0, Color(.36, .36, .36))
	transmission.set_pixel(1, 0, Color(.13, .13, .13))
	var emission := ImageTexture.create_from_image(transmission)
	var ribs := scene.find_children("Vertical headlamp flute*", "MeshInstance3D", true, false)
	for lens: MeshInstance3D in scene.find_children("Headlight lens*", "MeshInstance3D", true, false):
		var local: Array[MeshInstance3D] = []
		for rib: MeshInstance3D in ribs:
			if rib.get_parent() == lens.get_parent() and rib.position.distance_to(lens.position) < .12:
				local.append(rib)
		if local.size() == 19:
			_mould_glass(lens, local, profile, emission)
			for rib in local:
				ribs.erase(rib)
				rib.free()
	return scene

func _mould_glass(lens: MeshInstance3D, ribs: Array[MeshInstance3D], profile: Texture2D, emission: Texture2D) -> void:
	# Use the lens surface so that the light reaches the ridges at night.
	var glass := SurfaceTool.new()
	glass.begin(Mesh.PRIMITIVE_TRIANGLES)
	glass.append_from(lens.mesh, 0, Transform3D.IDENTITY)
	glass.deindex()
	var material := lens.get_active_material(0).duplicate() as StandardMaterial3D
	material.albedo_texture = profile
	material.emission_operator = BaseMaterial3D.EMISSION_OP_MULTIPLY
	material.emission_texture = emission
	material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR
	material.texture_repeat = false
	var face := lens.get_aabb().end.z
	for rib in ribs:
		var bounds := lens.transform.affine_inverse() * rib.transform * rib.get_aabb()
		var center := bounds.get_center()
		var half := bounds.size.x * .5
		# A shallow prism with both feet inside the glass. Stop before the rolled edges.
		var a := Vector3(center.x - half, bounds.position.y + .003, face - .0002)
		var b := Vector3(center.x, a.y, face + .0012)
		var c := Vector3(center.x + half, a.y, a.z)
		var up := Vector3.UP * (bounds.size.y - .006)
		_triangle(glass, a, a + up, b)
		_triangle(glass, b, a + up, b + up)
		_triangle(glass, b, b + up, c)
		_triangle(glass, c, b + up, c + up)
		_triangle(glass, a, b, c)
		_triangle(glass, a + up, c + up, b + up)
	glass.index()
	var arrays := glass.commit_to_arrays()
	var points: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var uv := PackedVector2Array()
	uv.resize(points.size())
	for i in points.size():
		uv[i] = Vector2(.75 if points[i].z > face + .0005 else .25, .5)
	arrays[Mesh.ARRAY_TEX_UV] = uv
	var mesh := ArrayMesh.new()
	# SurfaceTool reindexes the lens followed by the ribs. Map the original
	# lens vertices to their new indices to retain its native LODs without ribs.
	var original: PackedInt32Array = lens.mesh.surface_get_arrays(0)[Mesh.ARRAY_INDEX]
	var remap := {}
	for i in original.size():
		remap[original[i]] = arrays[Mesh.ARRAY_INDEX][i]
	var lods := preload("res://scripts/native_mesh_lods.gd").decode(lens.mesh, 0)
	for indices: PackedInt32Array in lods.values():
		for i in indices.size():
			indices[i] = remap[indices[i]]
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays, [], lods)
	mesh.surface_set_material(0, material)
	lens.mesh = mesh

func _triangle(surface: SurfaceTool, a: Vector3, b: Vector3, c: Vector3) -> void:
	var normal := (c - a).cross(b - a).normalized()
	var tangent := (b - a).normalized()
	for point: Vector3 in [a, b, c]:
		surface.set_normal(normal)
		surface.set_tangent(Plane(tangent, 1.0))
		surface.set_uv(Vector2(point.x, point.y))
		surface.add_vertex(point)
