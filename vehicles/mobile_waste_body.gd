extends RefCounted
## Fixed waste chamber, pump cabinets and rear unloading hardware.
const Fixed = preload("res://scripts/fixed_vehicle_assembly.gd")
const LABEL := "Mobile waste body"
const KEY := "mobile-waste-body/v3"
const WHITE := Color("#d7d9d5")
const ALLOY := Color("#a3acb0")
const SEAL := Color("#262f36")
const AMBER := Color("#f99c21")
const RED := Color("#c22a32")
const Surface = preload("res://art/surfaces/model_finish.gd")

static func build(builder, model: Node3D) -> void:
	if Fixed.restore_lod_cached(model, LABEL, KEY):
		return
	var start := model.get_child_count()
	# The extractor housing stands above the chamber, ahead of the slew ring.
	for shell in [
		["Waste chamber", Vector3(2.36, 2.18, 5.79), Vector3(0, 2.36, 1.405), .095],
		["Full height pump tower", Vector3(2.42, 2.58, .90), Vector3(0, 2.56, -1.95), .065],
		["Extractor hood", Vector3(2.26, .43, .95), Vector3(0, 3.60, -.99), .12],
		["Rear gate", Vector3(2.34, 2.12, .21), Vector3(0, 2.36, 4.415), .072],
	]:
		var panel: MeshInstance3D = builder._box(model, shell[0], shell[1], shell[2], WHITE)
		builder._form_carrier_panel(panel, shell[3])
	builder._box(model, "Gate seal", Vector3(2.31, 2.08, .03), Vector3(0, 2.36, 4.305), SEAL)
	for side in [-1, 1]:
		_flank(builder, model, side)
		# Carry the chamber from the chassis rails at 845 mm, clear of the wings.
		builder._box(model, "Longitudinal bearer", Vector3(.085, .425, 6.7),
			Vector3(side*.38, 1.0575, .99), SEAL)
		builder._box(model, "Outer sill", Vector3(.11, .174, 4.06),
			Vector3(side*1.065, 1.183, 2.44), SEAL)
		for z in [-2.27, -.84, .25, 1.8, 3.1, 4.23]:
			builder._box(model, "Crossmember", Vector3(.59, .146, .10),
				Vector3(side*.716, 1.197, z), SEAL)
		# Vertical reflectors frame the gate, clear of the stowed suction drop.
		builder._box(model, "Gate pillar", Vector3(.105, 2.04, .09), Vector3(side*1.08, 2.36, 4.55), WHITE)
		for y in [1.71, 2.38, 3.05]:
			builder._box(model, "Reflective stripe", Vector3(.055, .57, .012), Vector3(side*1.08, y, 4.6), RED)
		builder._cylinder(model, "Gate hinge", .064, .39, Vector3(side*.83, 3.38, 4.49), ALLOY, Vector3.RIGHT)
		builder._box(model, "Rear light housing", Vector3(.37, .16, .15), Vector3(side*.96, 1.34, 4.54), SEAL)
		builder._box(model, "Stop lens", Vector3(.225, .115, .022), Vector3(side*.9, 1.34, 4.622), RED)
		builder._box(model, "Indicator lens", Vector3(.075, .115, .022), Vector3(side*1.06, 1.34, 4.622), AMBER)
	builder._box(model, "Gate apron", Vector3(2.16,.22,.21), Vector3(0,1.16,4.41), WHITE)
	builder._cylinder(model, "Service outlet", .147, .34, Vector3(-.69,1.115,4.56), ALLOY, Vector3.BACK)
	builder._cylinder(model, "Outlet recess", .122, .006, Vector3(-.69,1.115,4.73), SEAL, Vector3.BACK)
	for y in [1.52, 2.45, 3.24]:
		builder._box(model, "Gate stiffener", Vector3(2.08, .085, .075), Vector3(0, y, 4.54), WHITE)
	for x in [.475, .875]:
		builder._box(model, "Ladder stile", Vector3(.045, 2.08, .05), Vector3(x, 2.41, 4.62), ALLOY)
		for y in [1.52, 3.24]:
			builder._box(model, "Ladder bracket", Vector3(.045, .05, .06), Vector3(x, y, 4.585), ALLOY)
	for i in 7:
		builder._box(model, "Ladder tread", Vector3(.395, .038, .046), Vector3(.675, 1.565+i*.295, 4.62), ALLOY)
	var parts: Array[MeshInstance3D] = []
	var vinyl := StandardMaterial3D.new()
	vinyl.albedo_texture = preload("res://vehicles/mobile_waste_wrap.svg")
	vinyl.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	vinyl.roughness = .4
	var finishes := {}
	for index in range(start, model.get_child_count()):
		var part := model.get_child(index) as MeshInstance3D
		if part.mesh is QuadMesh:
			part.material_override = vinyl
			parts.append(part)
			continue
		var tint: Color = part.material_override.albedo_color
		if not finishes.has(tint):
			var finish := StandardMaterial3D.new()
			finish.albedo_color = tint
			finish.roughness = .77 if tint == SEAL else .39 if tint == ALLOY else .51
			finish.metallic = .72 if tint == ALLOY else 0.
			finishes[tint] = finish
		part.material_override = finishes[tint]
		parts.append(part)
	Fixed.build_lod_cached(model, parts, LABEL, KEY)
	# Keep the native UVs. Triplanar colour tiles stripe the long metal sills.
	var profiles := {WHITE: "paint", ALLOY: "brushed", SEAL: "rubber"}
	for tint: Color in profiles:
		var panel: StandardMaterial3D = finishes[tint]
		Surface.apply_microfinish(panel, profiles[tint])
		panel.normal_texture = panel.detail_normal
		panel.normal_enabled = true
		panel.normal_scale = .24 if tint == WHITE else .36
		panel.uv1_scale = Vector3(9, 9, 1)

static func _flank(builder, model: Node3D, side: int) -> void:
	builder._box(model, "Tower gasket", Vector3(.02, 2.36, .71), Vector3(side*1.212, 2.56, -1.95), SEAL)
	builder._box(model, "Pump access door", Vector3(.024, 2.27, .62), Vector3(side*1.225, 2.56, -1.95), WHITE)
	builder._box(model, "Skirt casing", Vector3(.41, .83, 2.79), Vector3(side*.99, .808, -1.005), SEAL)
	for z in [-1.7025, -.3075]:
		builder._box(model, "Skirt locker", Vector3(.04, .78, 1.37), Vector3(side*1.205, .808, z), WHITE)
		builder._box(model, "Locker latch", Vector3(.02, .113, .105), Vector3(side*1.23, .62, z+.51), SEAL)
	builder._box(model, "Aluminium sill", Vector3(.06, .105, 5.71), Vector3(side*1.18, 1.356, 1.41), ALLOY)
	for z in [-1.25, .48, 2.35, 4.095]:
		builder._box(model, "Amber side marker", Vector3(.025, .068, .135), Vector3(side*1.22, 1.356, z), AMBER)
	builder._box(model, "Panel rebate", Vector3(.024, 1.835, 2.17), Vector3(side*1.18, 2.362, -.30), SEAL)
	for y in [1.98, 2.9]:
		builder._box(model, "Filter access panel", Vector3(.03, .889, 2.14), Vector3(side*1.2, y, -.30), WHITE)
	for z in [-1.25, .64, -1.83]:
		var x := 1.238 if z < -1.5 else 1.22
		builder._box(model, "Recessed catch", Vector3(.012, .133, .107), Vector3(side*x, 1.68, z), SEAL)
		builder._box(model, "Catch lever", Vector3(.009, .032, .077), Vector3(side*(x+.007), 1.68, z), ALLOY)
	for z in [1., 3.93]:
		builder._box(model, "Work lamp bezel", Vector3(.072, .092, .15), Vector3(side*1.208, 3.26, z), SEAL)
		builder._box(model, "Work lamp diffuser", Vector3(.01, .053, .11), Vector3(side*1.245, 3.26, z), WHITE)
	# Original text-free graphic of neighbourhood buildings and collection pipes.
	builder._box(model, "Sign frame", Vector3(.035, 1.505, 2.86), Vector3(side*1.19, 2.31, 2.51), ALLOY)
	var wrap := MeshInstance3D.new()
	wrap.name = "Collection diagram"
	var sheet := QuadMesh.new()
	sheet.size = Vector2(2.795, 1.44)
	wrap.mesh = sheet
	wrap.rotation.y = side * PI * .5
	wrap.position = Vector3(side*1.211, 2.31, 2.51)
	model.add_child(wrap)
