extends RefCounted
## Fit the front trim once in the imported van's local coordinates (+Z forward).

const LAMP := [Vector2(.59,.954), Vector2(.61,.932), Vector2(.75,.932),
	Vector2(.82,.948), Vector2(.865,.992), Vector2(.90,1.10), Vector2(.91,1.166),
	Vector2(.887,1.19), Vector2(.833,1.185), Vector2(.748,1.148), Vector2(.663,1.082)]
const CENTRE := Vector2(.758,1.04)
const GRILLE := [Vector2(-.565,1.054), Vector2(-.51,.91), Vector2(-.467,.879),
	Vector2(-.38,.865), Vector2(.38,.865), Vector2(.467,.879), Vector2(.51,.91),
	Vector2(.565,1.054), Vector2(.556,1.078), Vector2(.50,1.088),
	Vector2(0,1.098), Vector2(-.50,1.088), Vector2(-.556,1.078)]

static var parts: Dictionary[String, ArrayMesh] = {}
var triangles := PackedVector3Array()
var depths: Dictionary[Vector2, float] = {}


static func fit(model: Node3D) -> void:
	var bonnet := model.find_child("Pressed steel bonnet*", true, false)
	if not bonnet:
		return
	model = bonnet.get_parent()
	var old: Array[Node] = []
	for pattern in ["Grille *", "Recessed radiator core*", "Radiator cooling fin*",
			"Headlight *", "Front amber indicator*", "Front indicator bezel*"]:
		old.append_array(model.find_children(pattern, "MeshInstance3D", false, false))
	if old.size() != 41:
		return
	if parts.is_empty():
		var builder = new()
		builder.build(bonnet)
	for part in old:
		part.free()
	for title in parts:
		var node := MeshInstance3D.new()
		node.name = title
		node.mesh = parts[title]
		model.add_child(node)


func build(cab: MeshInstance3D) -> void:
	var faces := cab.mesh.get_faces()
	for i in range(0, faces.size(), 3):
		var a := cab.transform * faces[i]
		var b := cab.transform * faces[i+1]
		var c := cab.transform * faces[i+2]
		if maxf(a.z, maxf(b.z,c.z)) > 2.7:
			triangles.append_array(PackedVector3Array([a,b,c]))
	var surround := _surface()
	var silver := _surface()
	var core := _surface()
	_band(surround, GRILLE, Vector2(0,.98), 1.0, -.006, .98, .032)
	_band(surround, GRILLE, Vector2(0,.98), .98, .032, .91, .017)
	_band(core, GRILLE, Vector2(0,.98), .91, .017, 0, .009)
	for i in range(-10,11):
		var x := i * .041
		_quad(surround, Vector3(x-.002,.887,2.997), Vector3(x+.002,.887,2.997),
			Vector3(x+.002,1.067,2.997), Vector3(x-.002,1.067,2.997))
		for edge in [-1,1]:
			var foot: float = x + edge*.004
			var tip: float = x + edge*.002
			var a := Vector3(foot,.887,2.985)
			var b := Vector3(tip,.887,2.997)
			var c := Vector3(tip,1.067,2.997)
			var d := Vector3(foot,1.067,2.985)
			if edge < 0:
				_quad(surround,a,b,c,d)
			else:
				_quad(surround,b,a,d,c)
	for y in [.94,1.017]:
		var w := .493 if y < 1 else .518
		var last := Vector2(y-.014,2.992)
		for next in [Vector2(y-.008,3.006),Vector2(y+.005,3.01),Vector2(y+.012,2.993)]:
			_quad(surround, Vector3(-w,last.x,last.y),Vector3(w,last.x,last.y),
				Vector3(w,next.x,next.y),Vector3(-w,next.x,next.y))
			last = next
	for side in [-1,1]:
		var outline := []
		for p: Vector2 in LAMP:
			outline.append(Vector2(p.x*side,p.y))
		if side < 0:
			outline.reverse()
		var centre := CENTRE * Vector2(side,1)
		_band(surround, outline, centre, 1, -.014, .94, .022)
		_band(surround, outline, centre, .94, .022, .87, .024)
		# Transition from the swept outer reflector to a round dipped beam.
		var circle := []
		for i in outline.size():
			var spoke: Vector2 = outline[i] - centre
			var previous: Vector2 = outline[i-1] - centre
			var a := centre + previous.normalized() * .057
			var b := centre + spoke.normalized() * .057
			circle.append(b)
			_quad(silver, _point(centre+previous*.87,.024), _point(centre+spoke*.87,.024),
				_point(b,.036), _point(a,.036))
		_band(surround, circle, centre, 1, .036, .81, .033)
		_band(silver, circle, centre, .81, .033, .70, .037)
		var lens := _surface()
		_band(lens, circle, centre, .70, .037, .49, .043)
		_band(lens, circle, centre, .49, .043, 0, .046)
		_save("Headlight lens " + str(side), lens, Color("#b4dbf7"),.28,.13)
		var amber := _surface()
		var indicator := [Vector2(.61,.875), Vector2(.793,.875), Vector2(.812,.911), Vector2(.624,.911)]
		if side < 0:
			for i in indicator.size():
				indicator[i].x *= -1
			indicator.reverse()
		var mid := Vector2(.71*side,.893)
		_band(surround, indicator, mid, 1, -.005, .89, .012)
		_band(amber, indicator, mid, .89, .012, 0, .017)
		_save("Front amber indicator " + str(side), amber, Color("#ff941c"),.12,.24)
	_save("Freezer graphite surround", surround, Color("#32383f"),.19,.46)
	_save("Recessed radiator core", core, Color("#111519"),.08,.76)
	_save("Headlight reflector rims", silver, Color("#afb9bf"),.72,.23)


func _point(p: Vector2, height: float) -> Vector3:
	if not depths.has(p):
		var depth := 0.0
		for i in range(0, triangles.size(), 3):
			var hit: Variant = Geometry3D.ray_intersects_triangle(Vector3(p.x,p.y,4), Vector3.FORWARD,
				triangles[i],triangles[i+1],triangles[i+2])
			if hit != null:
				depth = maxf(depth, hit.z)
		depths[p] = depth
	return Vector3(p.x,p.y,depths[p]+height)


func _band(surface: SurfaceTool, outline: Array, centre: Vector2, outer: float, z0: float, inner: float, z1: float) -> void:
	for i in outline.size():
		var a: Vector2 = outline[i-1] - centre
		var b: Vector2 = outline[i] - centre
		_quad(surface, _point(centre+a*outer,z0), _point(centre+b*outer,z0),
			_point(centre+b*inner,z1), _point(centre+a*inner,z1))


func _quad(surface: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3) -> void:
	for point in [a,c,b]:
		surface.add_vertex(point)
	if c != d:
		for point in [a,d,c]:
			surface.add_vertex(point)


func _surface() -> SurfaceTool:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	surface.set_smooth_group(-1)
	return surface


func _save(title: String, surface: SurfaceTool, color: Color, metal: float, rough: float) -> void:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = rough
	material.metallic = metal
	if RenderingServer.get_current_rendering_method() == "gl_compatibility":
		# Let the foreground trim reject covered bonnet pixels.
		material.render_priority = -1 if title == "Recessed radiator core" else -2
	surface.set_material(material)
	surface.generate_normals()
	surface.index()
	parts[title] = surface.commit()
