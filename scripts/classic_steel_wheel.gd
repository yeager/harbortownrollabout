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
static var pickup_wheel: ArrayMesh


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
	shared = Profile.commit_surface(tool, null, 0, .87)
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
		Profile.vent(tool, angle + PI / 5, Vector2(.060, .151), .22, Color("101114"), SHADE)
	shared = Profile.commit_surface(tool, shared, .48, .34)
	return shared


## Domed cap, dished rim and thin ivory sidewall on a 373 mm rolling radius.
static func stepside() -> ArrayMesh:
	if pickup_wheel:
		return pickup_wheel
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	Profile.turn(tool, Vector3.ZERO, 36, [
		Vector2(.126, 0), Vector2(.118, .067), Vector2(.10, .105),
		Vector2(.078, .119), Vector2(.056, .122), Vector2(.046, .148),
		Vector2(.045, .18), Vector2(.089, .193), Vector2(.092, .208),
		Vector2(.097, .238), Vector2(.10, .253), Vector2(.101, .276),
		Vector2(.099, .307), Vector2(.082, .356), Vector2(.061, .373),
		Vector2(-.061, .373), Vector2(-.09, .345), Vector2(-.101, .278),
		Vector2(-.08, .196), Vector2(-.063, 0)
	], [LIP, PAINT, SHADE, WELL, Color("536471"), WELL, SHADE, LIP, TYRE,
		EDGE, Color("e4dfce"), TYRE, EDGE, TYRE, TYRE, TYRE, EDGE, TYRE, WELL])
	pickup_wheel = Profile.commit_surface(tool, null, .22, .52)
	return pickup_wheel
