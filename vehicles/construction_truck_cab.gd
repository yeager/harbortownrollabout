extends RefCounted


const CHILD_SEAT_DROP := .14
const CHILD_SEAT_HIP_Y := 2.365 - CHILD_SEAT_DROP


static func build(city: Node3D, cab: Node3D, chassis: Node3D, seat_drop := 0.0) -> void:
	var rubber := Color("#343639")
	var vinyl := Color("#333b41")
	for side in [-1, 1]:
		var x: float = .56 * side
		var suffix := " passenger" if side > 0 else ""
		city._make_box("Construction truck footwell mat" + suffix, Vector3(.65, .025, .48),
			Vector3(x, 2.0775, -3.13), rubber, false, cab)
		city._make_box("Construction truck seat pedestal" + suffix, Vector3(.32, .195 - seat_drop, .36),
			Vector3(x, 2.1625 - seat_drop * .5, -2.758), rubber, false, cab)
		city._make_box("Construction truck seat cushion" + suffix, Vector3(.49, .113, .50),
			Vector3(x, 2.3165 - seat_drop, -2.758), vinyl, false, cab)
		city._make_box("Construction truck head restraint" + suffix, Vector3(.29, .20, .105),
			Vector3(x, 2.755 - seat_drop, -2.58), vinyl, false, cab)

	for backrest: MeshInstance3D in chassis.find_children("Cab seat back*", "MeshInstance3D", true, false):
		backrest.position.z += .11
		backrest.position.y -= seat_drop

	apply_glazing(chassis)

	city._make_box("Construction truck instrument hood", Vector3(.38, .26, .21),
		Vector3(-.56, 2.28, -3.53), rubber, false, cab)
	city._make_box("Construction truck instrument display", Vector3(.303, .093, .020),
		Vector3(-.56, 2.375, -3.414), Color("#15292e"), false, cab)

	var wheel := Node3D.new()
	wheel.name = "Construction truck steering wheel"
	cab.add_child(wheel)
	wheel.position = Vector3(-.56, 2.48, -3.08)
	wheel.rotation.x = .55
	var rim := TorusMesh.new()
	rim.inner_radius = .150
	rim.outer_radius = .181
	var ring := MeshInstance3D.new()
	ring.mesh = rim
	ring.material_override = city._material(rubber, .73)
	wheel.add_child(ring)
	city._make_box("Construction truck steering spoke", Vector3(.30, .033, .045),
		Vector3.ZERO, vinyl, false, wheel)
	city._make_box("Construction truck horn pad", Vector3(.125, .045, .12),
		Vector3(0, .011, .015), rubber, false, wheel)
	city._tube_between(cab, Vector3(-.56, 2.13, -3.44), wheel.position, .033, city._material(rubber, .73))


static func apply_glazing(chassis: Node3D) -> void:
	for pattern in ["Wide windscreen*", "Door window*"]:
		for pane: MeshInstance3D in chassis.find_children(pattern, "MeshInstance3D", true, false):
			if pane.name.begins_with("Door window") and ("pillar" in pane.name or "surround" in pane.name or "seal" in pane.name):
				continue
			var glass := pane.get_active_material(0).duplicate() as StandardMaterial3D
			glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			glass.albedo_color = Color(.30, .41, .47, .24)
			pane.set_surface_override_material(0, glass)


static func add_speed_readout(city: Node3D, cab: Node3D) -> Label3D:
	var display := cab.find_child("Construction truck instrument display", true, false) as MeshInstance3D
	var reading: Label3D = city._station_sign(city.tr("%d km/h") % 0,
		Vector3(0, .003, .014), .00073, Color("#edf8fc"), 0, display)
	reading.font_size = 48
	city._size_world_sign(reading, .218)
	return reading
