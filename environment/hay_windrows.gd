extends MultiMeshInstance3D
## Instanced hay patches with individually removable segments.

var poses: Array[Transform3D] = []

func build(rows: Array, segments: int, finish: Material) -> void:
	var shape := SphereMesh.new()
	shape.radius = .5
	shape.height = 1.0
	shape.radial_segments = 8
	shape.rings = 4
	# Bake the nonuniform scale into the mesh so instanced lighting uses
	# the same normals as a scaled MeshInstance3D.
	var arrays := shape.surface_get_arrays(0)
	var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
	var scale_value := Vector3(.72, .29, 1.08)
	for i in vertices.size():
		vertices[i] *= scale_value
		normals[i] = (normals[i] / scale_value).normalized()
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_NORMAL] = normals
	var scaled := ArrayMesh.new()
	scaled.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	scaled.surface_set_material(0, finish)
	var batch := MultiMesh.new()
	batch.transform_format = MultiMesh.TRANSFORM_3D
	batch.mesh = scaled
	batch.instance_count = rows.size() * segments
	poses.clear()
	for x in rows:
		for segment in segments:
			var pose := Transform3D(Basis.IDENTITY, Vector3(x, .11, -9.0 + segment))
			batch.set_instance_transform(poses.size(), pose)
			poses.append(pose)
	multimesh = batch
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func set_collected(index: int, taken: bool) -> void:
	# Keep the instance slots stable so saved segment indices remain valid.
	var pose := poses[index]
	if taken:
		pose.basis = Basis.IDENTITY * .00001
		pose.origin.y = -1.0
	multimesh.set_instance_transform(index, pose)

func reset() -> void:
	for index in poses.size():
		multimesh.set_instance_transform(index, poses[index])
