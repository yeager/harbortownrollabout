extends RefCounted
## One unbranded wheel for the glazed sports coupe. Local +Z faces the driver.

const LEATHER := Color("#191c20")
const PAD := Color("#26292c")
const EDGE := Color("#888e94")
const KEYS := Color("#101318")
static var assembly: ArrayMesh


static func mesh() -> ArrayMesh:
	if assembly:
		return assembly
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rim := TorusMesh.new()
	rim.inner_radius = .121
	rim.outer_radius = .151
	rim.rings = 40
	rim.ring_segments = 8
	_append(tool, rim, Basis(Vector3.RIGHT, PI*.5), Vector3.ZERO, LEATHER)
	for side in [-1, 1]:
		var x: float = side * .087
		_block(tool, Vector3(x,-.004,0), Vector3(.089,.043,.019), PAD)
		_block(tool, Vector3(x,-.024,.010), Vector3(.083,.004,.004), EDGE)
		_block(tool, Vector3(x,.001,.011), Vector3(.061,.026,.007), KEYS)
		for j in [-1, 0, 1]:
			_block(tool, Vector3(x+.017*j,.002,.015), Vector3(.013,.010,.003), EDGE if j == 0 else PAD)
		_block(tool, Vector3(side*.073,.023,-.005), Vector3(.014,.013,.012), Color("#94221f"))
	_block(tool, Vector3(0,-.088,0), Vector3(.034,.091,.018), PAD)
	_block(tool, Vector3(0,-.089,.010), Vector3(.013,.074,.004), KEYS)
	for side in [-1, 1]:
		_block(tool, Vector3(side*.010,-.089,.010), Vector3(.003,.074,.004), EDGE)
	_disc(tool, .065, .038, .001, KEYS)
	_disc(tool, .063, .007, .021, PAD, .057)
	_disc(tool, .057, .004, .026, LEATHER, .049)
	_disc(tool, .022, .003, .029, EDGE)
	_disc(tool, .020, .003, .031, KEYS)
	tool.index()
	var finish := StandardMaterial3D.new()
	finish.vertex_color_use_as_albedo = true
	finish.vertex_color_is_srgb = true
	finish.roughness = .68
	var importer := ImporterMesh.new()
	importer.add_surface(Mesh.PRIMITIVE_TRIANGLES, tool.commit_to_arrays(), [], {}, finish)
	importer.generate_lods(60.0, 0.0, [])
	assembly = importer.get_mesh()
	return assembly


static func _disc(tool: SurfaceTool, radius: float, depth: float, z: float, tint: Color, face := 0.0) -> void:
	var shape := CylinderMesh.new()
	shape.top_radius = face if face > 0 else radius
	shape.bottom_radius = radius
	shape.height = depth
	shape.radial_segments = 24
	shape.rings = 0
	_append(tool, shape, Basis(Vector3.RIGHT, PI*.5), Vector3(0,0,z), tint)


static func _block(tool: SurfaceTool, center: Vector3, size: Vector3, tint: Color) -> void:
	var shape := BoxMesh.new()
	shape.size = size
	_append(tool, shape, Basis.IDENTITY, center, tint)


static func _append(tool: SurfaceTool, shape: PrimitiveMesh, rotation: Basis, center: Vector3, tint: Color) -> void:
	var arrays := shape.surface_get_arrays(0)
	var positions: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
	tool.set_color(tint)
	for i in arrays[Mesh.ARRAY_INDEX]:
		tool.set_normal(rotation * normals[i])
		tool.add_vertex(center + rotation * positions[i])
