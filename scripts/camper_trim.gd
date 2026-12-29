extends RefCounted

const GRAPHITE := Color("292e35")
const ALLOY := Color("b5b9ba")

# Both motorhomes use the same unmodified coach before the caravan is attached.
static var _trim_mesh: ArrayMesh
static var _glass_mesh: ArrayMesh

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


# Sections from the windscreen header to the roof unit, in model metres.
# Each row sets longitudinal position, crown height and half width.
const CROWN := [
	Vector3(2.28, 2.18, .835), Vector3(2.245, 2.292, .927),
	Vector3(2.18, 2.385, .982), Vector3(2.09, 2.46, 1.01),
	Vector3(2.055, 2.49, 1.014), Vector3(1.84, 2.659, 1.04),
	Vector3(1.63, 2.794, 1.07), Vector3(1.48, 2.862, 1.092),
	Vector3(1.44, 2.875, 1.096), Vector3(1.29, 2.91, 1.11),
	Vector3(1.07, 2.918, 1.12), Vector3(.69, 2.89, 1.12),
]


static func _cap_row(section: Vector3) -> PackedVector3Array:
	var z := section.x
	var h := section.y
	var w := section.z
	var drop := minf(.18, (h - 2.1) * .75)
	var row := PackedVector3Array()
	for side in [-1, 1]:
		var half := PackedVector3Array([
			Vector3(side * minf(w - .05, .96), 2.055, z),
			Vector3(side * w, h - drop, z),
			Vector3(side * (w - .04), h - drop * .48, z),
			Vector3(side * (w - .11), h - drop * .22, z),
			Vector3(side * .68, h - .018, z),
			Vector3(side * .64, h - .016, z),
		])
		if side > 0:
			half.reverse()
		row.append_array(half)
	return row


static func _build_glass(st: SurfaceTool, windows: Array[MeshInstance3D]) -> ArrayMesh:
	var pane := SurfaceTool.new()
	pane.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rows: Array[PackedVector3Array] = []
	for section in CROWN:
		rows.append(_cap_row(section))
	for i in range(1, rows.size()):
		for column in range(rows[i].size() - 1):
			var window := column == 5 and i in [5, 6, 7]
			var seal := column in [4, 5, 6] and i >= 4 and i <= 8
			var surface := pane if window else st
			if not window:
				st.set_color(GRAPHITE if seal else Color.WHITE)
			for index in [0, 1, 2, 0, 2, 3]:
				var r := i if index in [1, 2] else i - 1
				var c := column if index < 2 else column + 1
				var across := rows[r][mini(c + 1, 11)] - rows[r][maxi(c - 1, 0)]
				var slope := rows[mini(r + 1, rows.size() - 1)][c] - rows[maxi(r - 1, 0)][c]
				surface.set_normal(across.cross(slope).normalized())
				surface.add_vertex(rows[r][c])
	# Keep the six bevelled window faces, but submit all opaque glass together.
	for side in windows:
		var arrays := side.mesh.surface_get_arrays(0)
		var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
		var basis := side.transform.basis.inverse().transposed()
		for index in arrays[Mesh.ARRAY_INDEX]:
			pane.set_normal((basis * normals[index]).normalized())
			pane.add_vertex(side.transform * vertices[index])
	pane.index()
	return pane.commit()


static func _build_meshes(seals: Array[MeshInstance3D], windows: Array[MeshInstance3D]) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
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
	_glass_mesh = _build_glass(st, windows)
	st.index()
	_trim_mesh = st.commit()


static func fit(model: Node3D, glazing: ShaderMaterial) -> void:
	var seals: Array[MeshInstance3D] = []
	var windows: Array[MeshInstance3D] = []
	for part: MeshInstance3D in model.find_children("Living area window*", "MeshInstance3D", true, false):
		if part.name.contains("gasket"):
			seals.append(part)
		else:
			windows.append(part)
	if _trim_mesh == null:
		_build_meshes(seals, windows)
	var glass := MeshInstance3D.new()
	glass.name = "Living area and overcab glass"
	glass.mesh = _glass_mesh
	glass.material_override = glazing
	model.add_child(glass)
	for window in windows:
		window.free()

	var trim := seals.pop_back() as MeshInstance3D
	trim.name = "Coach window seals and vent trim"
	trim.transform = Transform3D.IDENTITY
	trim.mesh = _trim_mesh
	var finish := ShaderMaterial.new()
	finish.shader = preload("res://environment/camper_trim.gdshader")
	trim.material_override = finish
	for seal in seals:
		seal.free()

# The conversion van's closed brightwork, rims and tyre shells share finishes.
static var _van_finishes := {}

static func fit_van(model: Node3D, glazing: ShaderMaterial) -> void:
	for part: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
		if not part.mesh or part.mesh.get_surface_count() != 1:
			continue
		if part.name.begins_with("Rear door privacy glass"):
			part.material_override = glazing
			continue
		var source := part.get_active_material(0) as StandardMaterial3D
		if not source or source.resource_name not in ["Polished brightwork", "Brushed equipment metal", "Tire rubber"]:
			continue
		if not _van_finishes.has(source):
			var finish := source.duplicate() as StandardMaterial3D
			finish.cull_mode = BaseMaterial3D.CULL_BACK
			if source.resource_name == "Brushed equipment metal":
				finish.albedo_color = Color("#e1e4e3")
				finish.metallic = .65
				preload("res://art/surfaces/model_finish.gd").apply(finish, "brushed")
			_van_finishes[source] = finish
		part.material_override = _van_finishes[source]
