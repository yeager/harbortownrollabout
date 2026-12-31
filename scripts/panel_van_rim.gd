extends RefCounted
## A pressed steel face for the local panel van's existing tread.

const Profile = preload("res://scripts/wheel_profile.gd")
const STEEL := Color("a4a8ac")
const EDGE := Color("c2c6cb")
const DISH := Color("646971")
const CAP := Color("28292d")
const SLOT := Color("141517")

static var shared: ArrayMesh


static func mesh() -> ArrayMesh:
	if shared:
		return shared
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	Profile.turn(tool, Vector3.ZERO, 28, [
		Vector2(.129, 0), Vector2(.129, .049), Vector2(.124, .055),
		Vector2(.116, .087), Vector2(.106, .091), Vector2(.106, .112),
		Vector2(.091, .124), Vector2(.091, .171), Vector2(.084, .185),
		Vector2(.115, .204), Vector2(.118, .213), Vector2(.11, .219),
		Vector2(.094, .225), Vector2(.088, 0)
	], [CAP, DISH, CAP, SLOT, EDGE, STEEL, STEEL, DISH, STEEL, EDGE, STEEL, DISH, SLOT])
	for i in 12:
		var centre := Vector3(.091, .148, 0).rotated(Vector3.RIGHT, TAU * i / 12)
		Profile.turn(tool, centre, 8, [Vector2(.001, 0), Vector2(.001, .018),
			Vector2(.004, .021), Vector2(0, .024)], [SLOT, DISH, EDGE])
	tool.index()
	var finish := StandardMaterial3D.new()
	finish.vertex_color_use_as_albedo = true
	finish.metallic = .32
	finish.roughness = .52
	tool.set_material(finish)
	shared = tool.commit()
	return shared
