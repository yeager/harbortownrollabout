extends RefCounted
## Cast alloy face and 175 mm tyre on the host's rolling radius.

const Profile = preload("res://scripts/wheel_profile.gd")
const ALLOY := Color("bdc1c4")
const LIP := Color("d4d7d9")
const CAST := Color("64686d")
const SLOT := Color("17181b")
const TYRE := Color("29292c")
const EDGE := Color("343437")

static var shared: ArrayMesh


static func mesh() -> ArrayMesh:
	if shared:
		return shared
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	Profile.turn(tool, Vector3.ZERO, 32, [
		Vector2(.097, 0), Vector2(.097, .03), Vector2(.08, .036),
		Vector2(.078, .07), Vector2(.075, .082), Vector2(.055, .087),
		Vector2(.047, .165), Vector2(.07, .177), Vector2(.079, .19),
		Vector2(.078, .2), Vector2(.068, .205), Vector2(.0875, .25),
		Vector2(.085, .292), Vector2(.069, .315), Vector2(.057, .32),
		Vector2(-.057, .32), Vector2(-.076, .31), Vector2(-.0875, .27),
		Vector2(-.072, .19), Vector2(-.072, 0)
	], [SLOT, CAST, ALLOY, LIP, CAST, CAST, CAST, ALLOY, LIP, SLOT,
		TYRE, EDGE, TYRE, EDGE, TYRE, TYRE, TYRE, TYRE, SLOT])
	# Four groups of parallel, stepped ribs turn at right angles around the hub.
	for i in 4:
		var angle := TAU * i / 4
		var centre := Vector3(.078, .057, 0).rotated(Vector3.RIGHT, angle + PI / 4)
		Profile.turn(tool, centre, 8, [Vector2(.009, 0), Vector2(.009, .008),
			Vector2(.006, .01), Vector2(.003, .017), Vector2(-.008, .017)],
			[LIP, CAST, SLOT, SLOT])
		_rib(tool, angle, .074, [Vector2(.046, -.05), Vector2(.046, .05),
			Vector2(.166, .05), Vector2(.166, -.05)])
		for j in 3:
			var a := .051 + .025 * j
			var b := a + .019
			var inner := sqrt(.174 ** 2 - a * a)
			var outer := sqrt(.174 ** 2 - b * b)
			var height := .081 - .005 * j
			_rib(tool, angle, height, [Vector2(a, a), Vector2(a, inner),
				Vector2(b, outer), Vector2(b, b)])
			_rib(tool, angle, height, [Vector2(a, a), Vector2(b, b),
				Vector2(outer, b), Vector2(inner, a)])
			# Dark recess on the short return.
			var end := minf(a + .052, outer - .002)
			var start := a + .009
			_quad(tool, Vector3(height + .0005, start, a + .003).rotated(Vector3.RIGHT, angle),
				Vector3(height + .0005, start, b - .003).rotated(Vector3.RIGHT, angle),
				Vector3(height + .0005, end, b - .003).rotated(Vector3.RIGHT, angle),
				Vector3(height + .0005, end, a + .003).rotated(Vector3.RIGHT, angle), SLOT)
	tool.index()
	var finish := StandardMaterial3D.new()
	finish.vertex_color_use_as_albedo = true
	finish.metallic = .18
	finish.roughness = .6
	finish.metallic_specular = .32
	# Generate once for all four wheels and parked copies. Keep the full
	# profile near the camera and let the renderer select distant indices.
	var imported := ImporterMesh.new()
	imported.add_surface(Mesh.PRIMITIVE_TRIANGLES, tool.commit_to_arrays(), [], {}, finish)
	imported.generate_lods(60.0, 0.0, [])
	shared = imported.get_mesh()
	return shared


static func _rib(tool: SurfaceTool, angle: float, height: float, face: Array[Vector2]) -> void:
	var corners := PackedVector3Array()
	for depth in [height, .05]:
		for point in face:
			corners.append(Vector3(depth, point.x, point.y).rotated(Vector3.RIGHT, angle))
	_quad(tool, corners[0], corners[1], corners[2], corners[3], ALLOY)
	for j in 4:
		var k := (j + 1) % 4
		_quad(tool, corners[k], corners[j], corners[j + 4], corners[k + 4], CAST)


static func _quad(tool: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3, colour: Color) -> void:
	tool.set_color(colour.srgb_to_linear())
	tool.set_normal((c - a).cross(b - a).normalized())
	for point in [a, b, c, a, c, d]:
		tool.add_vertex(point)
