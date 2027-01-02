extends RefCounted

# The reader faces local -Z. Positive X is the customer's left.
const SIZE := Vector2(.18, .16)
const CORNERS := [Vector2(1, 1), Vector2(-1, 1), Vector2(-1, -1), Vector2(1, -1)]

static func build() -> ArrayMesh:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for row in 4:
		for column in 4:
			var center := (Vector2(1.5, 1.5) - Vector2(column, row)) * SIZE / 4
			var top := _outline(center, Vector2(.017, .014), -.006)
			var base := _outline(center, Vector2(.0195, .0165), .0045)
			for i in range(1, 7):
				_triangle(surface, top[0], top[i], top[i + 1])
			for i in 8:
				var next := (i + 1) % 8
				_triangle(surface, base[i], base[next], top[next])
				_triangle(surface, base[i], top[next], top[i])
	# A raised locator on the five key follows the printed mark.
	var tip := Vector3(.0115, .02, -.0075)
	for i in 8:
		var a := Vector2.from_angle(i * TAU / 8) * .002
		var b := Vector2.from_angle((i + 1) * TAU / 8) * .002
		_triangle(surface, tip, tip + Vector3(a.x, a.y, .0015), tip + Vector3(b.x, b.y, .0015))
	surface.index()
	var arrays := surface.commit_to_arrays()
	# At street scale the same print includes the gaps between keys. Keep the
	# distant face 1 mm in front of the rubber without adding a separate draw.
	var first: int = arrays[Mesh.ARRAY_VERTEX].size()
	for corner: Vector2 in CORNERS:
		var point := corner * SIZE * .5
		arrays[Mesh.ARRAY_VERTEX].append(Vector3(point.x, point.y, .003))
		arrays[Mesh.ARRAY_NORMAL].append(Vector3.FORWARD)
		arrays[Mesh.ARRAY_TEX_UV].append(Vector2(.5, .5) - corner * .5)
	var distant := PackedInt32Array([first, first+1, first+2, first, first+2, first+3])
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays, [], {.003: distant})
	var finish := StandardMaterial3D.new()
	finish.albedo_texture = preload("res://environment/pump_keys.svg")
	finish.metallic = .32
	finish.roughness = .36
	mesh.surface_set_material(0, finish)
	return mesh

static func _outline(center: Vector2, half_size: Vector2, depth: float) -> PackedVector3Array:
	var points := PackedVector3Array()
	for corner: Vector2 in CORNERS:
		var point := center + corner * half_size
		var dx := Vector2(corner.x * .003, 0)
		var dy := Vector2(0, corner.y * .003)
		for cut: Vector2 in [dy, dx] if corner.x == corner.y else [dx, dy]:
			points.append(Vector3(point.x - cut.x, point.y - cut.y, depth))
	return points

static func _triangle(surface: SurfaceTool, a: Vector3, b: Vector3, c: Vector3) -> void:
	var normal := Vector3.FORWARD if a.z == b.z and b.z == c.z else (c - a).cross(b - a).normalized()
	for point: Vector3 in [a, b, c]:
		surface.set_normal(normal)
		surface.set_uv(Vector2(.5, .5) - Vector2(point.x, point.y) / SIZE)
		surface.add_vertex(point)
