extends RefCounted
## One bolt circle in wheel-local coordinates, mirrored by rotation for the left wheels.

static var fasteners: ArrayMesh


static func fit(model: Node3D) -> void:
	var dishes := model.find_children("Alloy wheel dish*", "MeshInstance3D", true, false)
	var old := model.find_children("Wheel bolt*", "MeshInstance3D", true, false)
	if dishes.size() != 6 or old.size() != 96:
		return
	if not fasteners:
		fasteners = _build()
	for dish: MeshInstance3D in dishes:
		var group := MeshInstance3D.new()
		group.name = "Wheel bolt circle"
		group.mesh = fasteners
		group.position = dish.position
		if dish.position.x < 0:
			group.rotation.y = PI
		dish.get_parent().add_child(group, true)
	for part in old:
		part.free()


static func append_ring(surface: SurfaceTool, center: Vector3, sides: int, profile: Array[Vector2]) -> void:
	# The inner end sits inside the dish. The profile runs out along the axle.
	for i in sides:
		var a := TAU*i/sides
		var b := TAU*(i+1)/sides
		var u := Vector3(0,cos(a),sin(a))
		var v := Vector3(0,cos(b),sin(b))
		for k in range(1,profile.size()):
			var inner := profile[k-1]
			var outer := profile[k]
			var base := center + Vector3.RIGHT*inner.x
			var tip := center + Vector3.RIGHT*outer.x
			surface.add_vertex(base + u*inner.y)
			surface.add_vertex(tip + u*outer.y)
			surface.add_vertex(base + v*inner.y)
			if outer.y > 0:
				surface.add_vertex(base + v*inner.y)
				surface.add_vertex(tip + u*outer.y)
				surface.add_vertex(tip + v*outer.y)


static func _build() -> ArrayMesh:
	var mesh := ArrayMesh.new()
	for steel in [false,true]:
		var surface := SurfaceTool.new()
		surface.begin(Mesh.PRIMITIVE_TRIANGLES)
		surface.set_smooth_group(-1)
		for index in 8:
			var angle := TAU*index/8
			var center := Vector3(0,.222*sin(angle),.222*cos(angle))
			if steel:
				append_ring(surface,center,6,[Vector2(.207,.027),Vector2(.227,.027),
						Vector2(.231,.023),Vector2(.231,0)])
			else:
				append_ring(surface,center,12,[Vector2(.165,.04),Vector2(.208,.04),Vector2(.208,0)])
				append_ring(surface,center,8,[Vector2(.230,.013),Vector2(.235,.013),Vector2(.235,0)])
		surface.generate_normals()
		surface.index()
		var finish := StandardMaterial3D.new()
		finish.albedo_color = Color("#bcc2c4") if steel else Color("#495056")
		finish.metallic = .72 if steel else .38
		finish.roughness = .31 if steel else .58
		surface.set_material(finish)
		surface.commit(mesh)
	return mesh
