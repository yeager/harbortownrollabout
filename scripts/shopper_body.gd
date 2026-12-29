extends RefCounted
## Profiles follow tools/build_shopper.py in Godot coordinates.

static var welt: ArrayMesh
static var vinyl: StandardMaterial3D
static var basket: ArrayMesh
static var shell: StandardMaterial3D
static var seal: ArrayMesh
static var arches: Dictionary[int, ArrayMesh] = {}


static func fit(model: Node3D) -> void:
	_fit_basket(model)
	_fit_seat(model)
	for part: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
		if not part.mesh or part.mesh.get_surface_count() != 1:
			continue
		if part.name == &"Continuous windscreen seal":
			if not seal:
				var bonnet := part.get_parent().find_child("Tilting wedge front", false, false) as MeshInstance3D
				seal = _seal(bonnet.mesh.get_faces())
			part.mesh = seal
			continue
		var material := part.get_active_material(0) as StandardMaterial3D
		if not material or material.resource_name != "Cherry red moulded shell":
			continue
		if not shell:
			shell = material.duplicate()
			shell.resource_name = material.resource_name
			shell.albedo_color = Color("#941c24")
			shell.roughness = .29
			shell.metallic = 0
			shell.metallic_specular = .56
			if RenderingServer.get_current_rendering_method() == "gl_compatibility":
				shell.render_priority = -1
			_grain(shell, 3.0, .13)
		if String(part.name).begins_with("Front mudguard"):
			var side := 1 if part.get_aabb().get_center().x > 0 else -1
			if not arches.has(side):
				arches[side] = _arch(side)
			part.mesh = arches[side]
		part.set_surface_override_material(0, shell)


static func _screen(u: float, t: float) -> Vector3:
	return Vector3(u*(.418-.026*t), .916+.603*t-.018*u*u, .43-.33*t-.09*u*u)


static func _seal(bonnet: PackedVector3Array) -> ArrayMesh:
	# The top and bottom bow. The sides are straight between the corners.
	var path := PackedVector3Array()
	for i in range(-20,21):
		# The glass extends inside the bonnet. Seat the rubber where it emerges.
		var u := i/20.0
		var base := _screen(u,0)
		var up := (_screen(u,1)-base).normalized()
		var height := 0.0
		for j in range(0,bonnet.size(),3):
			var hit: Variant = Geometry3D.ray_intersects_triangle(base+up*.08, -up,
				bonnet[j],bonnet[j+1],bonnet[j+2])
			if hit != null:
				height = maxf(height, up.dot(hit-base))
		var rise := .001 if absi(i) == 20 else .004
		path.append(base+up*(height+rise))
	for i in range(20,-21,-1):
		path.append(_screen(i/20.0,1))
	var rubber := StandardMaterial3D.new()
	rubber.resource_name = "Windscreen rubber"
	rubber.albedo_color = Color("#201f23")
	rubber.roughness = .59
	return _trim(path, .009, .007, rubber)


static func _trim(path: PackedVector3Array, width: float, thickness: float, material: Material) -> ArrayMesh:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in path.size():
		var a := path[i]
		var b := path[(i+1)%path.size()]
		var t := ((a-path[i-1]).normalized() + (b-a).normalized()).normalized()
		var outward := t.cross(Vector3.BACK).normalized()
		var depth := outward.cross(t)
		for j in 8:
			var angle := TAU*j/8
			surface.set_normal((outward*cos(angle)*thickness + depth*sin(angle)*width).normalized())
			surface.add_vertex(a + outward*cos(angle)*width + depth*sin(angle)*thickness)
			var next := (i+1)%path.size()
			var k := (j+1)%8
			_face(surface, i*8+j, i*8+k, next*8+k, next*8+j)
	surface.set_material(material)
	return surface.commit()


static func _arch(side: int) -> ArrayMesh:
	# A closed return under the rolled lip keeps the inner surface visible at full lock.
	const PROFILE := [Vector2(.29,.285),Vector2(.31,.290),Vector2(.47,.291),Vector2(.500,.288),
		Vector2(.524,.282),Vector2(.539,.272),Vector2(.544,.261),Vector2(.541,.252),
		Vector2(.534,.249),Vector2(.525,.251),Vector2(.526,.255),Vector2(.534,.253),
		Vector2(.540,.261),Vector2(.536,.269),Vector2(.522,.278),Vector2(.47,.287),
		Vector2(.31,.286),Vector2(.29,.281)]
	const STEPS := 40
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var count := PROFILE.size()
	var caps := Geometry2D.triangulate_polygon(PackedVector2Array(PROFILE))
	# Unroll the arch along its curved length. Split the underside UV seam and end caps.
	var stride := count + 1
	for step in range(STEPS+1):
		var angle := deg_to_rad(-12.0+204.0*step/STEPS)
		var radial := Vector3(0,sin(angle),cos(angle))
		var distance := 0.0
		for j in stride:
			var p: Vector2 = PROFILE[j%count]
			if j > 0:
				distance += p.distance_to(PROFILE[j-1])
			var tangent: Vector2 = ((p-PROFILE[j-1]).normalized() + (PROFILE[(j+1)%count]-p).normalized()).normalized()
			surface.set_uv(Vector2(distance, angle*.29))
			surface.set_normal(radial*tangent.x - Vector3.RIGHT*side*tangent.y)
			surface.add_vertex(Vector3(side*p.x,.227,.72) + radial*p.y)
			if step > 0 and j < count:
				var a := (step-1)*stride+j
				if side > 0:
					_face(surface,a,a+stride,a+stride+1,a+1)
				else:
					_face(surface,a,a+1,a+stride+1,a+stride)
	for end in 2:
		var angle := deg_to_rad(-12.0+204.0*end)
		var radial := Vector3(0,sin(angle),cos(angle))
		var offset := (STEPS+1)*stride + end*count
		for p: Vector2 in PROFILE:
			surface.set_uv(p)
			surface.set_normal(Vector3(0,cos(angle),-sin(angle)) * (2*end-1))
			surface.add_vertex(Vector3(side*p.x,.227,.72) + radial*p.y)
		for i in caps.size():
			var flip := (end == 0) == (side > 0)
			var index := i - i%3 + 2 - i%3 if flip else i
			surface.add_index(offset+caps[index])
	surface.generate_tangents()
	surface.set_material(shell)
	return surface.commit()


static func _face(surface: SurfaceTool, a: int, b: int, c: int, d: int) -> void:
	for index in [a,b,c,a,c,d]:
		surface.add_index(index)


static func _fit_basket(model: Node3D) -> void:
	var rods: Array[MeshInstance3D] = []
	var rims: Array[MeshInstance3D] = []
	for part: MeshInstance3D in model.find_children("Basket *", "MeshInstance3D", true, false):
		match String(part.name).get_slice("_", 0):
			"Basket wire", "Basket rear wire", "Basket front upright", "Basket side reinforcement":
				rods.append(part)
			"Basket rim":
				rims.append(part)
	if rods.size() != 28 or rims.size() != 2:
		return
	if not basket:
		var zinc := StandardMaterial3D.new()
		zinc.resource_name = "Satin galvanized wire"
		zinc.albedo_color = Color("#bfc6ca")
		zinc.metallic = .78
		zinc.roughness = .39
		var surface := SurfaceTool.new()
		surface.begin(Mesh.PRIMITIVE_TRIANGLES)
		surface.set_material(zinc)
		# Each imported rod runs along local Y, with its ends buried in the rails.
		var tube := CylinderMesh.new()
		tube.radial_segments = 10
		tube.rings = 0
		for rod in rods:
			var size := rod.get_aabb().size
			tube.top_radius = size.x * .5
			tube.bottom_radius = size.x * .5
			tube.height = size.y
			surface.append_from(tube, 0, rod.transform)
		basket = surface.commit()
	for rail in rims:
		rail.set_surface_override_material(0, basket.surface_get_material(0))
	var frame := rods.pop_back() as MeshInstance3D
	frame.name = "Basket lattice"
	frame.transform = Transform3D.IDENTITY
	frame.mesh = basket
	for rod in rods:
		rod.free()


static func _fit_seat(model: Node3D) -> void:
	var pieces := model.find_children("Backrest welt*", "MeshInstance3D", true, false)
	var back := model.find_child("Upright seat back", true, false) as MeshInstance3D
	var cushion := model.find_child("Seat cushion", true, false) as MeshInstance3D
	if pieces.size() != 28 or not back or not cushion:
		return
	if not welt:
		# Blender numbers the segments in order around the padded edge.
		pieces.sort_custom(func(a, b): return String(a.name) < String(b.name))
		var path := PackedVector3Array()
		for piece: MeshInstance3D in pieces:
			path.append(piece.transform * (Vector3.DOWN * piece.get_aabb().size.y * .5))
		for i in pieces.size():
			var rod := pieces[i] as MeshInstance3D
			var tip := rod.transform * (Vector3.UP * rod.get_aabb().size.y * .5)
			if tip.distance_to(path[(i+1)%path.size()]) > .0001:
				return
		var piping := StandardMaterial3D.new()
		piping.albedo_color = Color("#cebfa6")
		piping.roughness = .53
		welt = _trim(path, .003, .003, piping)
		vinyl = back.get_active_material(0).duplicate()
		_grain(vinyl, 6.0, .8)
		vinyl.roughness = .52
	back.set_surface_override_material(0, vinyl)
	cushion.set_surface_override_material(0, vinyl)
	cushion.set_surface_override_material(1, welt.surface_get_material(0))
	var strip := pieces.pop_back() as MeshInstance3D
	strip.name = "Continuous seat piping"
	strip.transform = Transform3D.IDENTITY
	strip.mesh = welt
	for piece in pieces:
		piece.free()


static func _grain(material: StandardMaterial3D, repeat: float, strength: float) -> void:
	material.uv1_scale = Vector3.ONE * repeat
	material.normal_enabled = true
	material.normal_texture = preload("res://art/surfaces/fine_grain_normal.png")
	material.normal_scale = strength
	material.roughness_texture = preload("res://art/surfaces/fine_grain_rm.png")
	material.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_GREEN
