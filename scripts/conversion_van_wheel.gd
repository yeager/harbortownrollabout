extends RefCounted
## Dished van wheels with a bright trim ring and recessed slots.

const Profile = preload("res://scripts/wheel_profile.gd")
const RUBBER := Color("242427")
const EDGE := Color("343437")
const DARK := Color("19191b")
const STEEL := Color("b4b6b9")
const PLATE := Color("e5e6e9")
const SHADE := Color("707379")

static var shared: ArrayMesh
static var eight_lug: ArrayMesh


static func mesh() -> ArrayMesh:
	if shared:
		return shared
	shared = _build(5)
	return shared


static func ambulance() -> ArrayMesh:
	if not eight_lug:
		eight_lug = _build(8)
	return eight_lug


static func _build(lugs: int) -> ArrayMesh:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	Profile.turn(tool, Vector3.ZERO, 40, [
		Vector2(.091, .19), Vector2(.108, .22), Vector2(.116, .263),
		Vector2(.116, .277), Vector2(.113, .304), Vector2(.104, .332),
		Vector2(.092, .354), Vector2(.078, .365), Vector2(.057, .365),
		Vector2(.054, .358), Vector2(.049, .365), Vector2(-.049, .365),
		Vector2(-.054, .358), Vector2(-.057, .365), Vector2(-.078, .365),
		Vector2(-.104, .342), Vector2(-.116, .291), Vector2(-.096, .188),
		Vector2(-.096, 0)
	], [RUBBER, EDGE, RUBBER, EDGE, RUBBER, EDGE, RUBBER, RUBBER, DARK,
		DARK, RUBBER, DARK, DARK, RUBBER, RUBBER, RUBBER, RUBBER, DARK])
	var wheel := Profile.commit_surface(tool, null, 0, .86)
	tool = SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	Profile.turn(tool, Vector3.ZERO, 40, [
		Vector2(.128, 0), Vector2(.125, .035), Vector2(.119, .042),
		Vector2(.101, .046), Vector2(.097, .05), Vector2(.083, .053),
		Vector2(.083, .088), Vector2(.078, .102), Vector2(.061, .128),
		Vector2(.061, .166), Vector2(.053, .172), Vector2(.093, .182),
		Vector2(.109, .198), Vector2(.11, .206), Vector2(.092, .209),
		Vector2(.037, .182), Vector2(.037, 0)
	], [STEEL, PLATE, SHADE, PLATE, DARK, SHADE, PLATE, STEEL, STEEL,
		SHADE, STEEL, PLATE, PLATE, SHADE, DARK, DARK])
	for i in lugs:
		var angle := TAU * i / lugs
		var lug := Vector3(.083, .065, 0).rotated(Vector3.RIGHT, angle)
		Profile.turn(tool, lug, 6, [Vector2(.024, 0), Vector2(.024, .009),
			Vector2(.021, .012), Vector2(.003, .012), Vector2(-.002, .016)],
			[PLATE, STEEL, SHADE, DARK])
		Profile.vent(tool, angle + PI / lugs, Vector2(.062, .147), .16 if lugs == 8 else .27, DARK, SHADE)
	return Profile.commit_surface(tool, wheel, .58, .34)
