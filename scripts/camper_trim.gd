extends RefCounted

const GRAPHITE := Color("292e35")
const ALLOY := Color("b5b9ba")

# Side coordinates are longitudinal position and height, in metres.
static func _face(st: SurfaceTool, side: int, depth: float, points: Array, tint: Color) -> void:
	st.set_normal(Vector3(side, 0, 0))
	st.set_color(tint)
	for i in range(1, points.size() - 1):
		for index in ([0, i, i + 1] if side > 0 else [0, i + 1, i]):
			var p: Vector2 = points[index]
			st.add_vertex(Vector3(side * depth, p.y, p.x))


static func _strip(st: SurfaceTool, side: int, depth: float, z: float, y: float, width: float, height: float, tint: Color) -> void:
	_face(st, side, depth, [Vector2(z, y), Vector2(z + width, y),
		Vector2(z + width, y + height), Vector2(z, y + height)], tint)


static func _surround(st: SurfaceTool, side: int, bounds: AABB) -> void:
	var a := bounds.position.z
	var b := bounds.end.z
	var low := bounds.position.y
	var high := bounds.end.y
	var rim := [Vector2(a + .03, low), Vector2(b - .03, low), Vector2(b, low + .03),
		Vector2(b, high - .03), Vector2(b - .03, high), Vector2(a + .03, high),
		Vector2(a, high - .03), Vector2(a, low + .03)]
	_face(st, side, 1.155, rim, GRAPHITE)
	for i in rim.size():
		var p: Vector2 = rim[i - 1]
		var q: Vector2 = rim[i]
		var normal := Vector3(0, p.x - q.x, q.y - p.y).normalized()
		st.set_normal(normal)
		for j in ([0, 1, 2, 2, 1, 3] if side < 0 else [0, 2, 1, 2, 3, 1]):
			var v := p if j % 2 == 0 else q
			st.add_vertex(Vector3(side * (1.155 if j < 2 else 1.105), v.y, v.x))


static func fit(model: Node3D) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var seals := model.find_children("Living area window gasket*", "MeshInstance3D", true, false)
	for seal: MeshInstance3D in seals:
		var bounds := seal.transform * seal.get_aabb()
		_surround(st, 1 if bounds.get_center().x > 0 else -1, bounds)
	for side in [-1, 1]:
		# Leave the entry seal and garage hatch clear.
		_face(st, side, 1.151, [Vector2(-1.72, 1.58), Vector2(-.49, 1.52),
			Vector2(-.49, 2.01), Vector2(-2.10, 2.08)], GRAPHITE)
		_face(st, side, 1.151, [Vector2(-2.29, 1.67),
			Vector2(-2.08, 1.51), Vector2(-1.83, 1.51), Vector2(-2.12, 1.76), Vector2(-3.31, 1.70)], GRAPHITE)
		_strip(st, side, 1.151, -2.13, 1.29, 1.64, .034, GRAPHITE)
		# Paired appliance vents between the two rear windows.
		for y in [1.32, 2.17]:
			_strip(st, side, 1.154, -2.15, y - .125, .46, .25, ALLOY)
			_strip(st, side, 1.155, -2.13, y - .105, .42, .21, GRAPHITE)
			for i in 8:
				# The lower edge projects 9 mm from the dark vent recess.
				var low: float = y - .096 + i * .025
				st.set_normal(Vector3(side * .013, .009, 0).normalized())
				st.set_color(ALLOY)
				for corner in ([0, 1, 2, 0, 2, 3] if side > 0 else [0, 2, 1, 0, 3, 2]):
					var top: bool = corner >= 2
					st.add_vertex(Vector3(side * (1.155 if top else 1.164),
							low + (.013 if top else 0.0), -2.13 if corner in [0, 3] else -1.71))
	st.index()
	var trim := seals.pop_back() as MeshInstance3D
	trim.name = "Coach window seals and vent trim"
	trim.transform = Transform3D.IDENTITY
	trim.mesh = st.commit()
	var finish := ShaderMaterial.new()
	finish.shader = preload("res://environment/camper_trim.gdshader")
	trim.material_override = finish
	for seal in seals:
		seal.free()
