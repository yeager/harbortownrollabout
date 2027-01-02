extends RefCounted
## Flatten the printed faces into one draw while leaving the hands independently movable.

const POINTER := preload("res://vehicles/turbo_pointer.obj")
var orange := StandardMaterial3D.new()

func fit(panel: Node3D, faces: Array, atlas: Texture2D, label: String) -> Array[Vector4]:
	var circles: Array[Vector4] = []
	for face: MeshInstance3D in faces:
		var radius := face.get_aabb().size.x * .495
		var centre := face.position - Vector3.BACK * (face.get_aabb().size.y * .5 + .00025)
		circles.append(Vector4(centre.x, centre.y, centre.z, radius))
		face.free()
	return fit_circles(panel, circles, atlas, label)


func fit_circles(panel: Node3D, circles: Array[Vector4], atlas: Texture2D, label: String) -> Array[Vector4]:
	var pivots: Array[Vector4] = []
	var ink := StandardMaterial3D.new()
	ink.albedo_texture = atlas
	ink.roughness = .86
	ink.emission_enabled = true
	ink.emission_texture = atlas
	ink.emission_operator = BaseMaterial3D.EMISSION_OP_MULTIPLY
	ink.emission = Color.WHITE
	ink.emission_energy_multiplier = .25
	orange.albedo_color = Color("#ff5229")
	orange.emission_enabled = true
	orange.emission = Color("#ff3913")
	orange.emission_energy_multiplier = .45
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	surface.set_material(ink)
	for i in circles.size():
		var circle := circles[i]
		var radius := circle.w
		var centre := Vector3(circle.x, circle.y, circle.z)
		# The side wall reaches into the bezel. Sample the plain margin of the
		# same tile so all printed faces and rims need only one surface.
		for j in 40:
			var a := Vector2.from_angle(j * TAU / 40)
			var b := Vector2.from_angle((j + 1) * TAU / 40)
			for xy: Vector2 in [Vector2.ZERO, a, b]:
				surface.set_uv(Vector2((i + .5 - xy.x * .5) / circles.size(), .5 - xy.y * .5))
				surface.set_normal(Vector3.FORWARD)
				surface.add_vertex(centre + Vector3(xy.x, xy.y, 0) * radius)
			surface.set_uv(Vector2((i + .03) / circles.size(), .03))
			for corner in [0, 2, 1, 1, 2, 3]:
				var xy := a if corner % 2 == 0 else b
				surface.set_normal(Vector3(xy.x, xy.y, 0))
				surface.add_vertex(centre + Vector3(xy.x * radius, xy.y * radius, .017 if corner >= 2 else 0.0))
		var pin := centre + Vector3.FORWARD * .001
		pivots.append(Vector4(pin.x, pin.y, pin.z, radius))
	var print_layer := MeshInstance3D.new()
	print_layer.name = label + " dial printing"
	surface.index()
	print_layer.mesh = surface.commit()
	print_layer.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	panel.add_child(print_layer)
	return pivots

func add_pointer(panel: Node3D, label: String, pin: Vector3, length_m: float) -> MeshInstance3D:
	var pointer := MeshInstance3D.new()
	pointer.name = label + " pointer"
	pointer.mesh = POINTER
	pointer.material_override = orange
	pointer.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	pointer.position = pin
	pointer.scale = Vector3(minf(.046, length_m * 1.45), length_m, .03)
	panel.add_child(pointer)
	return pointer
