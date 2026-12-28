extends RefCounted
## Fixed rear door fittings in the road model's local coordinates.

static var assembly: ArrayMesh
static var panel_finishes: Dictionary[Material, Material] = {}


static func fit(model: Node3D) -> void:
	var pins := model.find_children("Door hinge pin*", "MeshInstance3D", true, false)
	var leaves := model.find_children("Door hinge leaf*", "MeshInstance3D", true, false)
	if pins.size() != 4 or leaves.size() != 4:
		return
	if not assembly:
		assembly = _build()
	for pin: MeshInstance3D in pins:
		var hinge := MeshInstance3D.new()
		hinge.name = "Rear strap hinge"
		hinge.mesh = assembly
		hinge.position = (pin.transform * pin.get_aabb()).get_center()
		if hinge.position.x < 0:
			hinge.rotation.z = PI
		pin.get_parent().add_child(hinge, true)
	for part in pins + leaves:
		part.free()
	if RenderingServer.get_current_rendering_method() != "gl_compatibility":
		return
	# Draw the solid skins before the kitchen equipment behind them.
	for pattern in ["Rear access door*", "Latched service shutter", "Kitchen rear"]:
		for panel: MeshInstance3D in model.find_children(pattern, "MeshInstance3D", true, false):
			var finish := panel.get_active_material(0) as StandardMaterial3D
			if not finish or finish.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED:
				continue
			if not panel_finishes.has(finish):
				var copy := finish.duplicate() as StandardMaterial3D
				copy.render_priority = -1 if pattern == "Kitchen rear" else -2
				panel_finishes[finish] = copy
			panel.set_surface_override_material(0, panel_finishes[finish])


static func _build() -> ArrayMesh:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	surface.set_smooth_group(-1)
	# The pivot is 24 mm behind the door face and 69 mm behind the body.
	surface.set_color(Color("#a9b5b9"))
	_strap(surface, -.208, -.048, .020, .034, .010, .025)
	_strap(surface, -.049, .001, .034, .022, -.006, .015)
	_strap(surface, .020, .062, .050, .050, .055, .071)
	for sign_y in [-1, 1]:
		_strap(surface, 0, .041, .010, .010, -.004, .056, sign_y*.035)
		_round(surface, Vector3(0, sign_y*.035, 0), Vector3.UP, .017, .011, 12)
	surface.set_color(Color("#57656b"))
	_round(surface, Vector3.ZERO, Vector3.UP, .009, .052, 8)
	surface.set_color(Color("#c6cdcf"))
	_round(surface, Vector3.ZERO, Vector3.UP, .017, .023, 12)
	for x in [-.185, -.108, -.060]:
		surface.set_color(Color("#48555a"))
		_round(surface, Vector3(x,0,.009), Vector3.BACK, .011, .002, 8)
		surface.set_color(Color("#d1d6d5"))
		_round(surface, Vector3(x,0,.005), Vector3.BACK, .008, .003, 6)
	var steel := StandardMaterial3D.new()
	steel.vertex_color_use_as_albedo = true
	steel.metallic = .62
	steel.roughness = .38
	surface.set_material(steel)
	surface.generate_normals()
	surface.index()
	return surface.commit()


static func _strap(surface: SurfaceTool, start: float, end: float, narrow: float, wide: float,
		front: float, back: float, y := 0.0) -> void:
	var a := Vector3(start, y-narrow, front)
	var b := Vector3(end, y-wide, front)
	var c := Vector3(end, y+wide, front)
	var d := Vector3(start, y+narrow, front)
	# Break the exposed edges of the stamped leaf and body plate.
	if start < -.1 or start > 0:
		var step := Vector3.BACK * .002
		var inset := [a+Vector3(.003,.003,0),b+Vector3(-.003,.003,0),
			c+Vector3(-.003,-.003,0),d+Vector3(.003,-.003,0)]
		_quad(surface, inset[0],inset[1],inset[2],inset[3])
		a += step
		b += step
		c += step
		d += step
		front += .002
		var edges := [a,b,c,d]
		for i in 4:
			_quad(surface, edges[i-1],edges[i],inset[i],inset[i-1])
	else:
		_quad(surface, a,b,c,d)
	var depth := Vector3.BACK * (back-front)
	_quad(surface, d+depth,c+depth,b+depth,a+depth)
	var corners := [a,b,c,d]
	for i in 4:
		var p: Vector3 = corners[i-1]
		var q: Vector3 = corners[i]
		_quad(surface, q,p,p+depth,q+depth)


static func _round(surface: SurfaceTool, center: Vector3, axis: Vector3, radius: float,
		half_length: float, sides: int) -> void:
	var top := center + axis * half_length
	var bottom := center - axis * half_length
	for i in sides:
		var a := Vector3.RIGHT.rotated(axis, TAU*i/sides) * radius
		var b := Vector3.RIGHT.rotated(axis, TAU*(i+1)/sides) * radius
		_quad(surface, bottom+a,top+a,top+b,bottom+b)
		# The inner end of each washer and bolt is buried in the mounting face.
		if axis == Vector3.UP:
			for point in [top,top+b,top+a]:
				surface.add_vertex(point)
		for point in [bottom,bottom+a,bottom+b]:
			surface.add_vertex(point)


static func _quad(surface: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3) -> void:
	for point in [a,b,c,a,c,d]:
		surface.add_vertex(point)
