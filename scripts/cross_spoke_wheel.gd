extends RefCounted
## Base tyre is 205 mm wide with a 320 mm rolling radius. Scale at the pivot.

const Profile = preload("res://scripts/wheel_profile.gd")
const TYRE := Color("242428")
const EDGE := Color("323236")
const WELL := Color("212024")
const DISC := Color("555456")
const ALLOY := Color("c6c8cb")
const LIP := Color("ecebe5")

static var shared: ArrayMesh
static var suv: ArrayMesh
static var finned: ArrayMesh
static var monoblock: ArrayMesh


static func mesh() -> ArrayMesh:
	if not shared:
		shared = _build(false)
	return shared


static func split_spoke() -> ArrayMesh:
	if not suv:
		suv = _build(true)
	return suv


static func radial() -> ArrayMesh:
	if not finned:
		finned = _build(false, true)
	return finned


static func aero() -> ArrayMesh:
	if not monoblock:
		monoblock = _build_aero()
	return monoblock


static func _tyre(split: bool) -> ArrayMesh:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rubber: Array[Vector2] = [
		Vector2(.079, .19), Vector2(.096, .214), Vector2(.1025, .25),
		Vector2(.101, .278), Vector2(.094, .30), Vector2(.081, .315),
		Vector2(.065, .32), Vector2(-.065, .32), Vector2(-.09, .308),
		Vector2(-.1025, .27), Vector2(-.086, .19), Vector2(-.086, 0)
	]
	if split:
		rubber[0].y = .218
		rubber[1].y = .236
		rubber[10].y = .218
	Profile.turn(tool, Vector3.ZERO, 40, rubber, [TYRE, EDGE, TYRE, EDGE, TYRE, EDGE, TYRE, TYRE, TYRE, TYRE, WELL])
	return Profile.commit_surface(tool, null, 0, .87)


static func _build_aero() -> ArrayMesh:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var platinum := Color("969aa6")
	# The 20-inch bead seat scales to a radius of 254 mm on a 712 mm tyre.
	var hub: Array[Vector2] = [
		Vector2(.102, 0), Vector2(.102, .022), Vector2(.098, .027),
		Vector2(.098, .032), Vector2(.085, .042), Vector2(.086, .071),
		Vector2(.096, .148)
	]
	var lip: Array[Vector2] = [
		Vector2(.096, .216), Vector2(.099, .223), Vector2(.098, .229),
		Vector2(.086, .232), Vector2(.074, .218), Vector2(.040, .185), Vector2(.040, 0)
	]
	Profile.turn(tool, Vector3.ZERO, 60, hub, [ALLOY, LIP, WELL, DISC, platinum, platinum])
	Profile.turn(tool, Vector3.ZERO, 60, lip, [platinum, LIP, ALLOY, DISC, WELL, WELL])
	# Sink eight of every twelve sectors into the face. The surrounding
	# sectors form the bevels and the bridges between the five vents.
	var radii := [.148, .160, .204, .216]
	for i in 60:
		var vertices := PackedVector3Array()
		for j in [i, (i + 1) % 60]:
			var radial := Vector3.UP.rotated(Vector3.RIGHT, TAU * j / 60)
			for k in 4:
				var inset: bool = j % 12 >= 2 and j % 12 <= 10 and k in [1, 2]
				vertices.append(radial * radii[k] + Vector3.RIGHT * (.064 if inset else .096))
		for k in 3:
			var colour := platinum
			if i % 12 >= 2 and i % 12 < 10:
				colour = Color("10121a") if k == 1 else WELL
			tool.set_color(colour.srgb_to_linear())
			for triangle in [[k, k+4, k+1], [k+1, k+4, k+5]]:
				var a := vertices[triangle[0]]
				tool.set_normal((vertices[triangle[2]] - a).cross(vertices[triangle[1]] - a).normalized())
				for index in triangle:
					tool.add_vertex(vertices[index])
	return Profile.commit_surface(tool, _tyre(true), .57, .27)


static func _build(split: bool, radial_fins := false) -> ArrayMesh:
	var tyre := _tyre(split)
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var metal: Array[Vector2] = [
		Vector2(.094, 0), Vector2(.094, .024), Vector2(.098, .028),
		Vector2(.098, .034), Vector2(.088, .042), Vector2(.086, .053),
		Vector2(.078, .058), Vector2(.05, .06), Vector2(.04, .135),
		Vector2(.03, .14), Vector2(.03, .176), Vector2(.085, .182),
		Vector2(.096, .196), Vector2(.096, .202), Vector2(.078, .204),
		Vector2(.022, .19), Vector2(.022, 0)
	]
	if split:
		# Approximate a 21-inch lip on the two different tyre diameters.
		for i in range(8, 16):
			metal[i].y *= .229 / .202
	Profile.turn(tool, Vector3.ZERO, 48, metal, [DISC, WELL, LIP, ALLOY, LIP, ALLOY, WELL, DISC, WELL, WELL,
		DISC, ALLOY, LIP, ALLOY, WELL, WELL])
	if radial_fins:
		# Narrow cast fins meet the recessed hub and the outer bead.
		for i in 40:
			var angle := TAU * i / 40
			var a := Vector3(.085, .047, 0).rotated(Vector3.RIGHT, angle)
			var b := Vector3(.089, .19, 0).rotated(Vector3.RIGHT, angle)
			_strip(tool, a, b, .0025, .005)
	elif split:
		for i in 5:
			for side in [-1, 1]:
				_split_arm(tool, TAU * i / 5, side)
	else:
		for i in 16:
			var angle := TAU * i / 16
			_spoke(tool, angle, 1.0)
			_spoke(tool, angle, -1.0)
	return Profile.commit_surface(tool, tyre, .55, .32)


static func _split_arm(tool: SurfaceTool, angle: float, side: int) -> void:
	var a := Vector3(.089, .048, .012 * side).rotated(Vector3.RIGHT, angle)
	var b := Vector3(.091, .219, 0).rotated(Vector3.RIGHT, angle + side * .224)
	_strip(tool, a, b, .014, .009)


static func _spoke(tool: SurfaceTool, angle: float, sense: float) -> void:
	# Stagger the two faces at each crossing to avoid coplanar highlights.
	var a := Vector3(.081 + .001 * sense, .049, 0).rotated(Vector3.RIGHT, angle + sense * 1.08)
	var b := Vector3(.082 + .001 * sense, .186, 0).rotated(Vector3.RIGHT, angle)
	_strip(tool, a, b, .004, .003)


static func _strip(tool: SurfaceTool, a: Vector3, b: Vector3, inner: float, outer: float) -> void:
	var side := (b - a).cross(Vector3.RIGHT).normalized()
	var inset := Vector3.LEFT * .008
	var hub := [a - side * (inner + .003) + inset, a - side * inner, a + side * inner, a + side * (inner + .003) + inset]
	var rim := [b - side * (outer + .002) + inset, b - side * outer, b + side * outer, b + side * (outer + .002) + inset]
	for i in 3:
		tool.set_color((LIP if i == 1 else ALLOY).srgb_to_linear())
		tool.set_normal((hub[i + 1] - hub[i]).cross(rim[i] - hub[i]).normalized())
		for point in [hub[i], rim[i], hub[i + 1], hub[i + 1], rim[i], rim[i + 1]]:
			tool.add_vertex(point)
