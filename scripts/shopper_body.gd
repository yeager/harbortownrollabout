extends RefCounted
## Profiles follow tools/build_shopper.py in Godot coordinates.

static var basket: ArrayMesh
static var shell: StandardMaterial3D
static var seal: ArrayMesh
static var arches: Dictionary[int, ArrayMesh] = {}


static func fit(model: Node3D) -> void:
	_fit_basket(model)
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
			shell.albedo_color = Color("#a51e28")
			shell.roughness = .245
			shell.metallic = 0
			shell.metallic_specular = .56
			if RenderingServer.get_current_rendering_method() == "gl_compatibility":
				shell.render_priority = -1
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
			surface.set_normal((outward*cos(angle)*.007 + depth*sin(angle)*.009).normalized())
			surface.add_vertex(a + outward*cos(angle)*.009 + depth*sin(angle)*.007)
			var next := (i+1)%path.size()
			var k := (j+1)%8
			_face(surface, i*8+j, i*8+k, next*8+k, next*8+j)
	var rubber := StandardMaterial3D.new()
	rubber.resource_name = "Windscreen rubber"
	rubber.albedo_color = Color("#201f23")
	rubber.roughness = .59
	surface.set_material(rubber)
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
	for step in range(STEPS+1):
		var angle := deg_to_rad(-12.0+204.0*step/STEPS)
		var radial := Vector3(0,sin(angle),cos(angle))
		for j in count:
			var k := (j+1)%count
			var p: Vector2 = PROFILE[j]
			var tangent: Vector2 = ((p-PROFILE[j-1]).normalized() + (PROFILE[k]-p).normalized()).normalized()
			surface.set_normal(radial*tangent.x - Vector3.RIGHT*side*tangent.y)
			surface.add_vertex(Vector3(side*p.x,.227,.72) + radial*p.y)
			if step > 0:
				var a := (step-1)*count+j
				var b := (step-1)*count+k
				if side > 0:
					_face(surface,a,a+count,b+count,b)
				else:
					_face(surface,a,b,b+count,a+count)
		if step == 0 or step == STEPS:
			for i in caps.size():
				var flip := (step == 0) == (side > 0)
				var index := i - i%3 + 2 - i%3 if flip else i
				surface.add_index(step*count+caps[index])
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
