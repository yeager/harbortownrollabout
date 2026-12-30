extends RefCounted


const CLOSED_GLASS_CHASSIS := ["res://vehicles/tipper.glb", "res://vehicles/hooklift_truck.glb", "res://vehicles/heavy_recovery.glb"]
const CHILD_SEAT_DROP := .14
const CHILD_SEAT_HIP_Y := 2.365 - CHILD_SEAT_DROP


static func build(city: Node3D, cab: Node3D, chassis: Node3D, seat_drop := 0.0) -> void:
	fit_wheel_hardware(chassis)
	fit_grille(chassis)
	if chassis.scene_file_path == "res://vehicles/tipper.glb":
		fit_tipper_corners(chassis)
		fit_tipper_lamps(chassis)
		fit_tipper_treads(chassis)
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
	if chassis.scene_file_path == "res://vehicles/hooklift_truck.glb":
		_fit_hooklift_enamel(chassis)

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
	rim.rings = 32
	rim.ring_segments = 8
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


static func _fit_hooklift_enamel(chassis: Node3D) -> void:
	# The eight blue panels are closed and share a single UV-mapped finish.
	var enamel: StandardMaterial3D
	for part: MeshInstance3D in chassis.find_children("*", "MeshInstance3D", true, false):
		for surface in part.mesh.get_surface_count():
			var source := part.get_active_material(surface) as StandardMaterial3D
			if not source or source.resource_name != "Deep marine blue cab enamel":
				continue
			if not enamel:
				enamel = source.duplicate() as StandardMaterial3D
				enamel.cull_mode = BaseMaterial3D.CULL_BACK
				enamel.metallic = 0.0
				enamel.roughness = .48
				enamel.uv1_scale = Vector3.ONE * 3.0
				enamel.normal_enabled = true
				enamel.normal_texture = preload("res://art/surfaces/fine_grain_normal.png")
				enamel.normal_scale = .33
				preload("res://art/surfaces/model_finish.gd").apply_microfinish(enamel, "paint")
			part.set_surface_override_material(surface, enamel)


static func apply_glazing(chassis: Node3D, tint := Color(.30, .41, .47, .24)) -> void:
	for pattern in ["Wide windscreen*", "Door window*"]:
		for pane: MeshInstance3D in chassis.find_children(pattern, "MeshInstance3D", true, false):
			if pane.name.begins_with("Door window") and ("pillar" in pane.name or "surround" in pane.name or "seal" in pane.name):
				continue
			var glass := pane.get_active_material(0).duplicate() as StandardMaterial3D
			glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			glass.albedo_color = tint
			# These three chassis have sealed panes with distinct interior and exterior faces.
			if chassis.scene_file_path in CLOSED_GLASS_CHASSIS:
				glass.cull_mode = BaseMaterial3D.CULL_BACK
			pane.set_surface_override_material(0, glass)


static func add_speed_readout(city: Node3D, cab: Node3D) -> Label3D:
	var display := cab.find_child("Construction truck instrument display", true, false) as MeshInstance3D
	var reading: Label3D = city._station_sign(city.tr("%d km/h") % 0,
		Vector3(0, .003, .014), .00073, Color("#edf8fc"), 0, display)
	reading.font_size = 48
	city._size_world_sign(reading, .218)
	return reading


static var grille_vanes: Mesh
static var tipper_corners: Mesh
static var tipper_lamp: Mesh
static var tipper_tread: Mesh


static func fit_tipper_treads(chassis: Node3D) -> void:
	var grips := chassis.find_children("Step grip*", "MeshInstance3D", true, false)
	var steps := chassis.find_children("Cab access step*", "MeshInstance3D", true, false)
	if grips.size() != 16 or steps.size() != 4:
		return
	if not tipper_tread:
		var source := preload("res://vehicles/tipper_tread.glb").instantiate()
		tipper_tread = source.find_child("Tread", true, false).mesh
		source.free()
	for step: MeshInstance3D in steps:
		var pad := grips.pop_back() as MeshInstance3D
		var finish := pad.get_active_material(0)
		pad.mesh = tipper_tread
		pad.material_override = finish
		# Keep the inside edge clear of the vertical carrier at 900 mm.
		pad.position = step.position + Vector3(signf(step.position.x) * .052, .041, 0)
	for grip in grips:
		grip.free()


static func fit_tipper_lamps(chassis: Node3D) -> void:
	if not tipper_lamp:
		var source := preload("res://vehicles/tipper_lamp.glb").instantiate()
		tipper_lamp = source.find_child("Housing", true, false).mesh
		source.free()
	for casing: MeshInstance3D in chassis.find_children("Tipper headlamp housing*", "MeshInstance3D", true, false):
		var finish := casing.get_active_material(0)
		casing.mesh = tipper_lamp
		casing.material_override = finish


static func fit_tipper_corners(chassis: Node3D) -> void:
	var shell := chassis.find_child("Cab pressed lower shell", true, false) as MeshInstance3D
	if not tipper_corners:
		var source := preload("res://vehicles/tipper_corner.glb").instantiate()
		tipper_corners = source.find_child("Corners", true, false).mesh
		source.free()
	var corners := MeshInstance3D.new()
	corners.name = "Tipper corner deflectors"
	corners.mesh = tipper_corners
	corners.material_override = shell.get_active_material(0)
	shell.get_parent().add_child(corners)


static func fit_grille(chassis: Node3D) -> void:
	var recess := chassis.find_child("Recessed grille", true, false) as MeshInstance3D
	if not recess:
		return
	var bars := recess.get_parent().find_children("Grille bar*", "MeshInstance3D", false, false)
	if bars.size() != 5:
		return
	if not grille_vanes:
		var source := preload("res://vehicles/tipper_grille.glb").instantiate()
		grille_vanes = source.find_child("Vanes", true, false).mesh
		source.free()
	# Seat the five folded lips 4 mm into the front face of the radiator.
	var first := bars[0] as MeshInstance3D
	first.mesh = grille_vanes
	first.position = recess.position + Vector3(0, -.2335, recess.get_aabb().end.z)
	for i in range(1, bars.size()):
		bars[i].free()


static var wheel_hardware: ArrayMesh
static var early_wheel_materials: Dictionary[Material, Material] = {}
static var hooklift_tyre_materials: Dictionary[StandardMaterial3D, StandardMaterial3D] = {}


static func fit_wheel_hardware(chassis: Node3D) -> void:
	var caps := chassis.find_children("Raised hub cap*", "MeshInstance3D", true, false)
	var nuts := chassis.find_children("Wheel lug nut*", "MeshInstance3D", true, false)
	var vents := chassis.find_children("Fälghål skuggficka*", "MeshInstance3D", true, false)
	if caps.size() not in [6, 8] or nuts.size() != 10 * caps.size() or vents.size() != nuts.size():
		return
	if not wheel_hardware:
		wheel_hardware = _build_wheel_hardware()
	for cap: MeshInstance3D in caps:
		_prioritize_wheel_faces(cap.get_parent())
		var trim := MeshInstance3D.new()
		trim.name = "Wheel lug nut assembly"
		trim.mesh = wheel_hardware
		trim.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		# Both cap centres sit 16 mm proud of their respective dish planes.
		trim.position.x = cap.position.x - signf(cap.position.x) * .016
		if cap.position.x < 0:
			trim.rotation.y = PI
		cap.get_parent().add_child(trim)
	if chassis.scene_file_path == "res://vehicles/hooklift_truck.glb":
		# The six outer tyre casings are closed. Preserve the active draw priority
		# and leave rubber seals and cables on the original material.
		for tyre: MeshInstance3D in chassis.find_children("Däck*", "MeshInstance3D", true, false):
			var source := tyre.get_active_material(0) as StandardMaterial3D
			if not hooklift_tyre_materials.has(source):
				var rubber := source.duplicate() as StandardMaterial3D
				rubber.cull_mode = BaseMaterial3D.CULL_BACK
				hooklift_tyre_materials[source] = rubber
			tyre.set_surface_override_material(0, hooklift_tyre_materials[source])
	for part in nuts + vents:
		part.free()


static func _build_wheel_hardware() -> ArrayMesh:
	const Rings = preload("res://scripts/refuse_wheel_trim.gd")
	var mesh := ArrayMesh.new()
	for steel in [false, true]:
		var surface := SurfaceTool.new()
		surface.begin(Mesh.PRIMITIVE_TRIANGLES)
		surface.set_smooth_group(-1)
		for index in 10:
			var angle := TAU * index / 10
			var radial := Vector3(0, sin(angle), cos(angle))
			var lug := radial * .157
			var vent := radial * .222
			if steel:
				Rings.append_ring(surface, lug, 6, [Vector2(.003,.017), Vector2(.022,.017),
					Vector2(.025,.014), Vector2(.025,0)])
				# Rolled lip slopes inward to the dark recess.
				Rings.append_ring(surface, vent, 12, [Vector2(-.001,.026), Vector2(.005,.023),
					Vector2(.001,.019)])
			else:
				Rings.append_ring(surface, vent, 12, [Vector2(.001,.019), Vector2(.001,0)])
				Rings.append_ring(surface, lug, 10, [Vector2(-.001,.021), Vector2(.004,.021), Vector2(.004,0)])
				Rings.append_ring(surface, lug, 8, [Vector2(.024,.009), Vector2(.029,.009), Vector2(.029,0)])
		surface.generate_normals()
		surface.index()
		var finish := StandardMaterial3D.new()
		finish.albedo_color = Color("#a59f94") if steel else Color("#363433")
		finish.metallic = .66 if steel else .28
		finish.roughness = .43 if steel else .68
		surface.set_material(finish)
		surface.commit(mesh)
	return mesh


static func _prioritize_wheel_faces(wheel: Node) -> void:
	# In Compatibility, draw broad opaque wheel faces before the hidden inner
	# tyres and chassis. Keep the imported materials on unrelated body parts.
	if RenderingServer.get_current_rendering_method() != "gl_compatibility":
		return
	for part in wheel.get_children():
		if not part is MeshInstance3D:
			continue
		var title := String(part.name)
		if not (title.begins_with("Däck") or title.begins_with("Road tire")
				or title.begins_with("Pressed steel wheel") or title.begins_with("Raised hub cap")):
			continue
		var original := part.get_active_material(0) as StandardMaterial3D
		if not original or original.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED or original.render_priority != 0:
			continue
		if not early_wheel_materials.has(original):
			var copy := original.duplicate() as StandardMaterial3D
			copy.render_priority = -1
			early_wheel_materials[original] = copy
		part.set_surface_override_material(0, early_wheel_materials[original])
