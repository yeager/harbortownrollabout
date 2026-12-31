extends RefCounted
## Revolve an axial section around X with a colour per band.

static func turn(tool: SurfaceTool, centre: Vector3, sides: int, profile: Array[Vector2], colours: Array[Color]) -> void:
	for band in profile.size() - 1:
		var a := profile[band]
		var b := profile[band + 1]
		var normal := Vector2(b.y - a.y, a.x - b.x).normalized()
		tool.set_color(colours[band].srgb_to_linear())
		for i in sides:
			var start := Vector3.UP.rotated(Vector3.RIGHT, TAU * i / sides)
			var end := Vector3.UP.rotated(Vector3.RIGHT, TAU * ((i + 1) % sides) / sides)
			var points := [centre + Vector3.RIGHT * a.x + start * a.y,
					centre + Vector3.RIGHT * a.x + end * a.y,
					centre + Vector3.RIGHT * b.x + start * b.y,
					centre + Vector3.RIGHT * b.x + end * b.y]
			var order := [2, 1, 3] if a.y == 0 else ([0, 1, 2] if b.y == 0 else [0, 1, 2, 2, 1, 3])
			for corner in order:
				tool.set_normal(Vector3.RIGHT * normal.x + (start if corner % 2 == 0 else end) * normal.y)
				tool.add_vertex(points[corner])


static func commit_surface(tool: SurfaceTool, target: ArrayMesh, metal: float, rough: float) -> ArrayMesh:
	tool.index()
	var finish := StandardMaterial3D.new()
	finish.vertex_color_use_as_albedo = true
	finish.metallic = metal
	finish.roughness = rough
	tool.set_material(finish)
	return tool.commit(target)


static func vent(tool: SurfaceTool, angle: float, centre: Vector2, arc: float, slot: Color, bevel: Color) -> void:
	# Bend the two rounded ends around the circular pressing.
	slot = slot.srgb_to_linear()
	bevel = bevel.srgb_to_linear()
	var mid := Vector3(centre.x, centre.y, 0).rotated(Vector3.RIGHT, angle)
	for i in 16:
		var a := _edge(i, angle, centre, arc, .012, 0.0)
		var b := _edge((i + 1) % 16, angle, centre, arc, .012, 0.0)
		var c := _edge(i, angle, centre, arc, .016, .003)
		var d := _edge((i + 1) % 16, angle, centre, arc, .016, .003)
		tool.set_color(slot)
		tool.set_normal(Vector3.RIGHT)
		for point in [mid, b, a]:
			tool.add_vertex(point)
		tool.set_color(bevel)
		tool.set_normal((c - a).cross(b - a).normalized())
		for point in [a, b, c, c, b, d]:
			tool.add_vertex(point)


static func _edge(index: int, angle: float, centre: Vector2, sweep: float, radius: float, depth: float) -> Vector3:
	var t := TAU * index / 16
	var arc := angle + sweep * sin(t)
	return Vector3(centre.x + depth, centre.y + radius * cos(t), 0).rotated(Vector3.RIGHT, arc)
