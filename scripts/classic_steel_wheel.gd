extends RefCounted
## Steel wheel for the local two-door classic. The host rolls at a 320 mm radius.

const Profile = preload("res://scripts/wheel_profile.gd")
const PAINT := Color("cecfc9")
const SHADE := Color("8b908f")
const LIP := Color("e2e4e6")
const WELL := Color("27292c")
const TYRE := Color("28282b")
const EDGE := Color("343437")

static var shared: ArrayMesh


static func mesh() -> ArrayMesh:
	if shared:
		return shared
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	Profile.turn(tool, Vector3.ZERO, 40, [
		Vector2(.079, .188), Vector2(.083, .213), Vector2(.0875, .233),
		Vector2(.086, .272), Vector2(.079, .302), Vector2(.066, .318),
		Vector2(.057, .32), Vector2(-.057, .32), Vector2(-.074, .312),
		Vector2(-.0875, .272), Vector2(-.075, .19), Vector2(-.075, 0)
	], [TYRE, EDGE, TYRE, EDGE, TYRE, EDGE, TYRE, TYRE, TYRE, TYRE, WELL])
	shared = _surface(tool, null, 0, .87)
	tool = SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	Profile.turn(tool, Vector3.ZERO, 40, [
		Vector2(.096, 0), Vector2(.096, .022), Vector2(.092, .029),
		Vector2(.075, .035), Vector2(.071, .039), Vector2(.068, .075),
		Vector2(.077, .088), Vector2(.082, .1), Vector2(.08, .11),
		Vector2(.069, .122), Vector2(.059, .134), Vector2(.059, .169),
		Vector2(.047, .177), Vector2(.079, .181), Vector2(.088, .199),
		Vector2(.085, .205), Vector2(.076, .205), Vector2(.025, .18), Vector2(.025, 0)
	], [LIP, SHADE, LIP, WELL, SHADE, PAINT, PAINT, PAINT, PAINT, PAINT,
		PAINT, SHADE, SHADE, LIP, LIP, SHADE, WELL, WELL])
	for i in 5:
		var angle := TAU * i / 5
		var lug := Vector3(.068, .054, 0).rotated(Vector3.RIGHT, angle)
		Profile.turn(tool, lug, 8, [Vector2(.025, 0), Vector2(.025, .009),
			Vector2(.02, .012), Vector2(.009, .012), Vector2(.005, .019),
			Vector2(-.003, .023)], [LIP, LIP, SHADE, WELL, PAINT])
		_vent(tool, angle + PI / 5)
	shared = _surface(tool, shared, .48, .34)
	return shared


static func _surface(tool: SurfaceTool, target: ArrayMesh, metal: float, rough: float) -> ArrayMesh:
	tool.index()
	var finish := StandardMaterial3D.new()
	finish.vertex_color_use_as_albedo = true
	finish.metallic = metal
	finish.roughness = rough
	tool.set_material(finish)
	return tool.commit(target)


static func _vent(tool: SurfaceTool, angle: float) -> void:
	# Bend the two rounded ends around the circular pressing.
	var slot := Color("101114").srgb_to_linear()
	var bevel := SHADE.srgb_to_linear()
	var centre := Vector3(.060, .151, 0).rotated(Vector3.RIGHT, angle)
	for i in 16:
		var a := _edge(i, angle, .012, .060)
		var b := _edge((i + 1) % 16, angle, .012, .060)
		var c := _edge(i, angle, .016, .063)
		var d := _edge((i + 1) % 16, angle, .016, .063)
		tool.set_color(slot)
		tool.set_normal(Vector3.RIGHT)
		for point in [centre, b, a]:
			tool.add_vertex(point)
		tool.set_color(bevel)
		tool.set_normal((c - a).cross(b - a).normalized())
		for point in [a, b, c, c, b, d]:
			tool.add_vertex(point)


static func _edge(index: int, angle: float, radius: float, depth: float) -> Vector3:
	var t := TAU * index / 16
	var arc := angle + .22 * sin(t)
	return Vector3(depth, .151 + radius * cos(t), 0).rotated(Vector3.RIGHT, arc)
