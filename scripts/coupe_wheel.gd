extends RefCounted
## A shared 14-inch stamped wheel with the host's rolling radius.

const Profile = preload("res://scripts/wheel_profile.gd")
const CAP := Color("bdc2c5")
const RIM := Color("b1b5b7")
const DISH := Color("54595a")
const SLOT := Color("15161a")
const TYRE := Color("29282a")
const EDGE := Color("373639")

static var shared: ArrayMesh


static func mesh() -> ArrayMesh:
	if shared:
		return shared
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	Profile.turn(tool, Vector3.ZERO, 32, [
		Vector2(.103, 0), Vector2(.103, .034), Vector2(.092, .042),
		Vector2(.067, .046), Vector2(.067, .078), Vector2(.052, .096),
		Vector2(.036, .144), Vector2(.04, .16), Vector2(.077, .173),
		Vector2(.084, .18), Vector2(.079, .188), Vector2(.086, .204),
		Vector2(.103, .257), Vector2(.102, .292), Vector2(.097, .33),
		Vector2(.082, .348), Vector2(.067, .352), Vector2(-.067, .352),
		Vector2(-.091, .34), Vector2(-.102, .285), Vector2(-.076, .18), Vector2(-.076, 0)
	], [CAP, RIM, DISH, RIM, RIM, RIM, DISH, CAP, CAP, RIM, TYRE,
		EDGE, TYRE, TYRE, EDGE, TYRE, TYRE, TYRE, TYRE, TYRE, SLOT])
	for i in 5:
		var centre := Vector3(.067, .06, 0).rotated(Vector3.RIGHT, TAU * i / 5)
		Profile.turn(tool, centre, 6, [Vector2(.019, 0), Vector2(.019, .01),
			Vector2(.015, .013), Vector2(0, .013)], [CAP, RIM, DISH])
	# Dark discs suggest the stamped openings. The raised bevel catches light as the wheel turns.
	for i in 6:
		var angle := TAU * i / 6
		var centre := Vector3(.045, .12, 0).rotated(Vector3.RIGHT, angle)
		Profile.turn(tool, centre, 12, [Vector2(.009, 0), Vector2(.009, .021),
			Vector2(.011, .023), Vector2(.011, .025), Vector2(-.01, .026)],
			[SLOT, DISH, RIM, DISH])
	tool.index()
	var finish := StandardMaterial3D.new()
	finish.vertex_color_use_as_albedo = true
	finish.metallic = .18
	finish.roughness = .54
	tool.set_material(finish)
	shared = tool.commit()
	return shared
