extends RefCounted
## Period coupe wheels with the host rolling radius.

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
	tool.set_material(_finish())
	shared = tool.commit()
	return shared


static func _finish() -> StandardMaterial3D:
	var finish := StandardMaterial3D.new()
	finish.vertex_color_use_as_albedo = true
	finish.metallic = .18
	finish.roughness = .54
	return finish


const GOLD := Color("bd8834")
const BRONZE := Color("785021")
static var alloy: ArrayMesh


## The 15-inch wheel has ten cast branches with narrow machined faces.
static func snowflake() -> ArrayMesh:
	if alloy:
		return alloy
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	Profile.turn(tool, Vector3.ZERO, 40, [
		Vector2(.103, 0), Vector2(.103, .031), Vector2(.1, .035),
		Vector2(.078, .039), Vector2(.068, .077), Vector2(.038, .103),
		Vector2(.032, .15), Vector2(.068, .179), Vector2(.086, .185),
		Vector2(.094, .193), Vector2(.088, .201), Vector2(.096, .214),
		Vector2(.112, .265), Vector2(.11, .306), Vector2(.101, .33),
		Vector2(.085, .348), Vector2(.07, .352), Vector2(-.07, .352),
		Vector2(-.098, .336), Vector2(-.112, .282), Vector2(-.08, .19), Vector2(-.08, 0)
	], [SLOT, CAP, RIM, GOLD, BRONZE, SLOT, BRONZE, GOLD, CAP, RIM,
		TYRE, EDGE, TYRE, TYRE, EDGE, TYRE, TYRE, TYRE, TYRE, TYRE, SLOT])
	for i in 10:
		var angle := TAU * i / 10
		var fork := Vector3(0, .076, 0).rotated(Vector3.RIGHT, angle)
		_rib(tool, fork * .48, fork)
		for side in [-1, 1]:
			var joint := Vector3(0, .112, 0).rotated(Vector3.RIGHT, angle + side * PI / 10)
			var rim := Vector3(0, .186, 0).rotated(Vector3.RIGHT, angle + side * .09)
			_rib(tool, fork, joint)
			_rib(tool, joint, rim)
		if i % 2 == 0:
			var lug := Vector3(.071, .055, 0).rotated(Vector3.RIGHT, angle + PI / 10)
			Profile.turn(tool, lug, 8, [Vector2(.01, 0), Vector2(.01, .01),
				Vector2(.011, .013), Vector2(-.008, .015)], [SLOT, GOLD, BRONZE])
	tool.index()
	tool.set_material(_finish())
	alloy = tool.commit()
	return alloy


static func _rib(tool: SurfaceTool, start: Vector3, end: Vector3) -> void:
	var along := (end - start).normalized()
	var across := Vector3.RIGHT.cross(along)
	var section := [Vector2(.032, -.009), Vector2(.087, -.003),
		Vector2(.087, .003), Vector2(.032, .009)]
	for band in 3:
		var a: Vector2 = section[band]
		var b: Vector2 = section[band + 1]
		var normal := (Vector3.RIGHT * (b.y - a.y) + across * (a.x - b.x)).normalized()
		tool.set_color((CAP if band == 1 else GOLD).srgb_to_linear())
		for corner in [0, 2, 1, 2, 3, 1]:
			var p := a if corner < 2 else b
			var base := start - along * .002 if corner % 2 == 0 else end + along * .002
			tool.set_normal(normal)
			tool.add_vertex(base + Vector3.RIGHT * p.x + across * p.y)
