extends RefCounted

var speed: Node3D
var revs: MeshInstance3D

func fit(model: Node3D, wheel: Node3D, axis: Vector3) -> bool:
	var faces := model.find_children("Taxi instrument dial face*", "MeshInstance3D", true, false)
	var rings := model.find_children("Taxi instrument dial surround*", "MeshInstance3D", true, false)
	var hood := model.find_child("Taxi instrument hood", true, false) as MeshInstance3D
	if not wheel or not hood or faces.size() != 4 or rings.size() != 4:
		return false
	var panel := hood.get_parent() as Node3D
	# Local X runs to the driver's left. Centre the two main scales on the hub.
	var by_x := func(a: Node3D, b: Node3D) -> bool: return a.position.x > b.position.x
	faces.sort_custom(by_x)
	rings.sort_custom(by_x)
	wheel.position.y += .022
	var centre := panel.to_local(wheel.global_position).x
	var offset: float = centre - (faces[1].position.x + faces[2].position.x) * .5
	var vinyl := StandardMaterial3D.new()
	vinyl.albedo_color = Color("#282b30")
	vinyl.roughness = .83
	hood.mesh = preload("res://vehicles/taxi_binnacle.obj")
	hood.position = Vector3(centre, 0, 0)
	hood.material_override = vinyl
	# The original wheel has no shaft. Extend along its tilted axis into the dash.
	var column := MeshInstance3D.new()
	var sleeve := CylinderMesh.new()
	sleeve.top_radius = .038
	sleeve.bottom_radius = .046
	sleeve.radial_segments = 24
	sleeve.height = .195
	column.name = "Taxi steering column"
	column.mesh = sleeve
	column.material_override = vinyl
	panel.add_child(column)
	var shaft := wheel.global_basis.orthonormalized() * axis
	column.global_transform = Transform3D(Basis(Quaternion(Vector3.UP, shaft)), wheel.global_position - shaft * sleeve.height * .5)
	for part: MeshInstance3D in wheel.find_children("Steering wheel thumb control pod*", "MeshInstance3D", true, false):
		part.material_override = vinyl
	for part: MeshInstance3D in faces + rings:
		part.position.x += offset
	for pattern in ["Taxi instrument graduation*", "Taxi instrument needle*"]:
		for part in panel.find_children(pattern, "GeometryInstance3D", false, false):
			part.free()

	var printing := preload("res://vehicles/printed_instruments.gd").new()
	var pivots := printing.fit(panel, faces, preload("res://art/taxi_dials.svg"), "Taxi")
	var pin := pivots[1]
	speed = Node3D.new()
	speed.name = "Taxi speed needle pivot"
	speed.position = Vector3(pin.x, pin.y, pin.z)
	panel.add_child(speed)
	var pointer := printing.add_pointer(speed, "Speed", Vector3.ZERO, pin.w * .9)
	pointer.rotation_degrees.z = -135
	pin = pivots[2]
	revs = printing.add_pointer(panel, "Tachometer", Vector3(pin.x, pin.y, pin.z), pin.w * .9)
	update(0, 0)
	return true

func update(kmh: float, throttle: float) -> void:
	kmh = absf(kmh)
	speed.rotation_degrees.z = 270.0 * clampf(kmh / 240.0, 0.0, 1.0)
	var rpm := 800.0 + 2700.0 * clampf(kmh / 120.0, 0.0, 1.0) + 1150.0 * throttle
	revs.rotation_degrees.z = -135.0 + 270.0 * rpm / 7000.0
