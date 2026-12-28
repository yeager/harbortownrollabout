extends RefCounted

# The reader faces local -Z. Positive X is the customer's left.
const SIZE := Vector2(.18, .16)
const CORNERS := [Vector2(1, 1), Vector2(-1, 1), Vector2(-1, -1), Vector2(1, -1)]

static func build() -> ArrayMesh:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for row in 4:
		for column in 3:
			var center := Vector2(.06 - column * .06, .06 - row * .04)
			var top := _outline(center, Vector2(.022, .0145), -.006)
			var base := _outline(center, Vector2(.0245, .017), .005)
			_quad(surface, top[0], top[1], top[2], top[3])
			for i in 4:
				var next := (i + 1) % 4
				_quad(surface, base[i], base[next], top[next], top[i])
	surface.index()
	var finish := StandardMaterial3D.new()
	finish.albedo_texture = preload("res://environment/pump_keys.svg")
	finish.roughness = .46
	surface.set_material(finish)
	return surface.commit()

static func _outline(center: Vector2, half_size: Vector2, depth: float) -> PackedVector3Array:
	var points := PackedVector3Array()
	for corner: Vector2 in CORNERS:
		var point := center + corner * half_size
		points.append(Vector3(point.x, point.y, depth))
	return points

static func _quad(surface: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3) -> void:
	var normal := (c - a).cross(b - a).normalized()
	for point: Vector3 in [a, b, c, a, c, d]:
		surface.set_normal(normal)
		surface.set_uv(Vector2(.5, .5) - Vector2(point.x, point.y) / SIZE)
		surface.add_vertex(point)
