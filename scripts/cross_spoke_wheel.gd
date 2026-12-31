extends RefCounted
## Local red coupe. Keep the driver's rolling radius while fitting a 205 mm tyre.

const Profile = preload("res://scripts/wheel_profile.gd")
const TYRE := Color("242428")
const EDGE := Color("323236")
const WELL := Color("212024")
const DISC := Color("555456")
const ALLOY := Color("c6c8cb")
const LIP := Color("ecebe5")

static var shared: ArrayMesh


static func mesh() -> ArrayMesh:
	if shared:
		return shared
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	Profile.turn(tool, Vector3.ZERO, 40, [
		Vector2(.079, .19), Vector2(.096, .214), Vector2(.1025, .25),
		Vector2(.101, .278), Vector2(.094, .30), Vector2(.081, .315),
		Vector2(.065, .32), Vector2(-.065, .32), Vector2(-.09, .308),
		Vector2(-.1025, .27), Vector2(-.086, .19), Vector2(-.086, 0)
	], [TYRE, EDGE, TYRE, EDGE, TYRE, EDGE, TYRE, TYRE, TYRE, TYRE, WELL])
	shared = Profile.commit_surface(tool, null, 0, .87)
	tool = SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	Profile.turn(tool, Vector3.ZERO, 48, [
		Vector2(.094, 0), Vector2(.094, .024), Vector2(.098, .028),
		Vector2(.098, .034), Vector2(.088, .042), Vector2(.086, .053),
		Vector2(.078, .058), Vector2(.05, .06), Vector2(.04, .135),
		Vector2(.03, .14), Vector2(.03, .176), Vector2(.085, .182),
		Vector2(.096, .196), Vector2(.096, .202), Vector2(.078, .204),
		Vector2(.022, .19), Vector2(.022, 0)
	], [DISC, WELL, LIP, ALLOY, LIP, ALLOY, WELL, DISC, WELL, WELL,
		DISC, ALLOY, LIP, ALLOY, WELL, WELL])
	for i in 16:
		var angle := TAU * i / 16
		_spoke(tool, angle, 1.0)
		_spoke(tool, angle, -1.0)
	shared = Profile.commit_surface(tool, shared, .55, .32)
	return shared


static func _spoke(tool: SurfaceTool, angle: float, sense: float) -> void:
	# Stagger the two faces at each crossing to avoid coplanar highlights.
	var a := Vector3(.081 + .001 * sense, .049, 0).rotated(Vector3.RIGHT, angle + sense * 1.08)
	var b := Vector3(.082 + .001 * sense, .186, 0).rotated(Vector3.RIGHT, angle)
	var side := (b - a).cross(Vector3.RIGHT).normalized()
	var inset := Vector3.LEFT * .008
	var hub := [a - side * .007 + inset, a - side * .004, a + side * .004, a + side * .007 + inset]
	var rim := [b - side * .005 + inset, b - side * .003, b + side * .003, b + side * .005 + inset]
	for i in 3:
		tool.set_color((LIP if i == 1 else ALLOY).srgb_to_linear())
		tool.set_normal((hub[i + 1] - hub[i]).cross(rim[i] - hub[i]).normalized())
		for point in [hub[i], rim[i], hub[i + 1], hub[i + 1], rim[i], rim[i + 1]]:
			tool.add_vertex(point)
