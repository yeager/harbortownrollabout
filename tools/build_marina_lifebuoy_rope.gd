extends SceneTree

func _initialize() -> void:
	var torus := TorusMesh.new()
	torus.inner_radius = .361
	torus.outer_radius = .379
	torus.rings = 80
	torus.ring_segments = 8
	var arrays := torus.surface_get_arrays(0)
	var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	for i in vertices.size():
		var point := vertices[i]
		var angle := atan2(point.z, point.x)
		var span := .5 + .5 * cos(4.0 * angle)
		var radial := Vector2(point.x, point.z).normalized()
		var displacement := lerpf(-.027, .037, span)
		point.x += radial.x * displacement
		point.z += radial.y * displacement
		point.y -= .008 + .015 * span
		vertices[i] = point
	arrays[Mesh.ARRAY_VERTEX] = vertices
	var baked := ArrayMesh.new()
	baked.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	var result := ResourceSaver.save(baked, "res://environment/marina_lifebuoy_grab_line.res")
	print("ROPE_BAKE ", result, " vertices=", vertices.size(), " triangles=", arrays[Mesh.ARRAY_INDEX].size() / 3)
	quit(0 if result == OK else 1)
