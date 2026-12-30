extends RefCounted
## Shared cab for the tanker, tree spade and mobile wood chipper.

const AMBER := Color("#e99522")
const FRAME := Color("#3d4948")
const STEEL := Color("#83918e")
const RUBBER := Color("#272c2a")
const GLASS := Color(.32,.49,.53,.36)

static func build(truck: Node3D, yard: Node3D, paint: Color) -> Dictionary:
	# Cab-over cab with a glazed passenger compartment.
	yard._box(truck, "Cab floor", Vector3(2.14,.18,1.66), Vector3(0,1.20,-2.56), paint)
	yard._box(truck, "Rear cab panel", Vector3(2.08,.64,.085), Vector3(0,1.56,-1.76), paint)
	yard._box(truck, "Front apron", Vector3(2.17,.72,.24), Vector3(0,1.58,-3.34), paint)
	var bumper_scene := preload("res://vehicles/road_rail_bumper.glb").instantiate()
	var bumper_mesh := (bumper_scene.find_children("*","MeshInstance3D",true,false)[0] as MeshInstance3D).mesh
	bumper_scene.free()
	var front_bumper: MeshInstance3D = yard._box(truck, "Front bumper", Vector3(2.27,.23,.22), Vector3(0,.96,-3.48), FRAME)
	front_bumper.mesh = bumper_mesh
	yard._box(truck, "Radiator grille", Vector3(1.23,.43,.065), Vector3(0,1.58,-3.47), FRAME)
	for i in 4:
		yard._box(truck, "Grille slat", Vector3(1.14,.026,.055), Vector3(0,1.42+i*.10,-3.51), STEEL)
	for side in [-1,1]:
		# Mount the tread behind the steering envelope, between the tyre and side tank.
		yard._box(truck, "Cab step", Vector3(.43,.11,.48), Vector3(side*1.03,.72,-1.65), STEEL)
		for z in [-1.83,-1.47]:
			yard._box(truck, "Step outrigger", Vector3(.42,.075,.065), Vector3(side*.73,.89,z), FRAME)
			yard._box(truck, "Step support", Vector3(.065,.16,.065), Vector3(side*.91,.84,z), FRAME)
		for rib in 6:
			yard._box(truck, "Step grip", Vector3(.23,.015,.025),
				Vector3(side*1.09,.782,-1.85+rib*.08), RUBBER)
		yard._box(truck, "Headlight bezel", Vector3(.393,.266,.084), Vector3(side*.857,1.48,-3.483), FRAME)
		yard._box(truck, "Headlight", Vector3(.275,.17,.028), Vector3(side*.821,1.48,-3.532), Color("#e7e4c7"))
		yard._box(truck, "Indicator", Vector3(.052,.17,.026), Vector3(side*1.004,1.48,-3.532), AMBER)
		yard._box(truck, "Lower door", Vector3(.11,.59,1.54), Vector3(side*1.05,1.555,-2.55), paint)
		for y in [1.866,2.89]:
			yard._box(truck, "Door seal", Vector3(.065,.078,1.52), Vector3(side*1.055,y,-2.55), RUBBER)
		for z in [-3.28,-1.82]:
			yard._box(truck, "Vertical door seal", Vector3(.056,.96,.035), Vector3(side*1.055,2.37,z), RUBBER)
		yard._box(truck, "Door handle", Vector3(.09,.06,.22), Vector3(side*1.12,1.85,-2.05), FRAME)
		for z in [-3.34,-1.75]:
			yard._box(truck, "Cab pillar", Vector3(.095,1.24,.095), Vector3(side*1.04,2.38,z), paint)
		yard._shaft(truck, "Mirror arm", Vector3(side*1.05,2.68,-3.30), Vector3(side*1.37,2.681,-3.404), .029, FRAME)
		# Aim the split faces inward, with more toe-in on the passenger side.
		var mount := Vector3(side*1.37,2.45,-3.38)
		var yaw := .29 if side < 0 else -.47
		var shell: MeshInstance3D = yard._box(truck, "Mirror", Vector3(.224,.462,.114), mount, FRAME)
		shell.mesh = preload("res://vehicles/rounded_vehicle_panel.gd").build((shell.mesh as BoxMesh).size, .031, 2)
		shell.rotation.y = yaw
		for lower in [false, true]:
			var height := .124 if lower else .248
			var offset := Vector3(0, -.132 if lower else .07, .055)
			var face: MeshInstance3D = yard._box(truck, "Mirror glass", Vector3(.166,height,.008),
					mount + shell.basis * offset, STEEL)
			face.rotation.y = yaw
	# A continuous header joins both window tops to the rounded roof.
	yard._box(truck, "Cab header", Vector3(2.17,.085,1.66), Vector3(0,2.913,-2.55), paint)
	for z in [-3.34,-1.75]:
		yard._box(truck, "Upper screen seal", Vector3(2.02,.04,.055), Vector3(0,2.866,z), RUBBER)
	yard._box(truck, "Rear screen sill", Vector3(2.02,.045,.089), Vector3(0,1.88,-1.76), RUBBER)
	var roof_scene := preload("res://vehicles/tree_spade_cab.glb").instantiate()
	var roof_source := roof_scene.find_children("*","MeshInstance3D",true,false)[0] as MeshInstance3D
	var roof := MeshInstance3D.new()
	roof.name = "Rounded cab roof"
	roof.mesh = roof_source.mesh
	roof.position = Vector3(0,3.04,-2.55)
	roof.material_override = yard._cover_enamel(paint, .43)
	var enamel: StandardMaterial3D = yard.city._material(paint,.43)
	enamel.albedo_texture = preload("res://art/surfaces/paint.png")
	enamel.normal_enabled = true
	enamel.normal_texture = preload("res://art/surfaces/fine_grain_normal.png")
	enamel.normal_scale = .18
	enamel.roughness_texture = preload("res://art/surfaces/fine_grain_rm.png")
	enamel.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_GREEN
	enamel.uv1_scale = Vector3.ONE * 2.0
	truck.add_child(roof)
	roof_scene.free()
	var glass: StandardMaterial3D = yard.city._material(GLASS,.16)
	glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glass.cull_mode = BaseMaterial3D.CULL_BACK
	for side in [-1,1]:
		var pane: MeshInstance3D = yard._box(truck, "Door glazing", Vector3(.018,.97,1.48), Vector3(side*1.055,2.37,-2.55), GLASS)
		pane.material_override = glass
	for z in [-3.34,-1.75]:
		var pane: MeshInstance3D = yard._box(truck, "Cab glazing", Vector3(2.00,1.00,.018), Vector3(0,2.38,z), GLASS)
		pane.material_override = glass
	yard._box(truck, "Dashboard", Vector3(1.72,.23,.25), Vector3(0,1.91,-3.17), FRAME)
	yard._box(truck, "Seat pedestal", Vector3(.34,.412,.36), Vector3(-.46,1.459,-2.27), FRAME)
	var panel := preload("res://vehicles/rounded_vehicle_panel.gd")
	var cushion: MeshInstance3D = yard._box(truck, "Seat cushion", Vector3(.52,.14,.53), Vector3(-.46,1.72,-2.27), RUBBER)
	cushion.mesh = panel.build((cushion.mesh as BoxMesh).size, .055, 2)
	var back: MeshInstance3D = yard._box(truck, "Seat back", Vector3(.48,.78,.14), Vector3(-.46,2.13,-2.098), RUBBER)
	back.mesh = panel.build((back.mesh as BoxMesh).size, .067, 2)
	back.rotation_degrees.x = 2.5
	# Windshield wipers, roof beacon and hand rails remain fixed to the cab.
	for side in [-1,1]:
		yard._shaft(truck, "Wiper arm", Vector3(side*.53,1.94,-3.365), Vector3(side*.31,2.38,-3.365), .016, FRAME)
		yard._shaft(truck, "Wiper blade", Vector3(side*.31-.24,2.38,-3.38), Vector3(side*.31+.24,2.38,-3.38), .019, RUBBER)
		yard._shaft(truck, "Cab grab rail", Vector3(side*1.16,1.63,-1.76), Vector3(side*1.16,2.42,-1.76), .028, STEEL)
		for y in [1.65,2.40]:
			yard._shaft(truck, "Grab rail mount", Vector3(side*1.04,y,-1.76),
				Vector3(side*1.16,y,-1.76), .022, STEEL)
	yard._cylinder(truck, "Beacon base", .12,.086,Vector3(.74,3.192,-2.01),FRAME,Vector3.UP)
	var beacon: MeshInstance3D = yard._cylinder(truck, "Amber beacon", .095,.18,Vector3(.74,3.31,-2.01),AMBER,Vector3.UP)
	beacon.material_override = yard.box_finishes[AMBER]
	var seat := Marker3D.new()
	seat.position = Vector3(-.46,1.76,-2.27)
	truck.add_child(seat)
	var boarding := Marker3D.new()
	boarding.position = Vector3(-1.48,0,-2.45)
	truck.add_child(boarding)
	var wheel: Node3D = yard._pivot(truck, "Steering wheel", Vector3(-.46,2.08,-2.94))
	var column_base := Vector3(-.46,1.90,-3.15)
	# Local +Z is the steering axis used by all three job controllers.
	wheel.basis = Basis.looking_at(column_base - wheel.position, Vector3.UP)
	var rim := MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius = .14
	torus.outer_radius = .18
	torus.rings = 24
	torus.ring_segments = 8
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	surface.append_from(torus, 0, Transform3D(Basis(Vector3.RIGHT, PI/2), Vector3.ZERO))
	rim.name = "Steering wheel and spokes"
	rim.material_override = yard.city._material(RUBBER)
	# The spoke ends sit inside the hub and grip, so both caps are hidden.
	var spoke := CylinderMesh.new()
	spoke.radial_segments = 8
	spoke.rings = 0
	spoke.bottom_radius = .023
	spoke.top_radius = .012
	spoke.height = .128
	spoke.cap_top = false
	spoke.cap_bottom = false
	for i in 3:
		var turn := Basis(Vector3.BACK, PI + TAU*i/3)
		surface.append_from(spoke, 0, Transform3D(turn, turn.y * .094))
	var hub := CylinderMesh.new()
	hub.radial_segments = 16
	hub.rings = 0
	hub.bottom_radius = .055
	hub.top_radius = .046
	hub.height = .054
	var upright := Basis(Vector3.RIGHT, PI/2)
	surface.append_from(hub, 0, Transform3D(upright, Vector3.ZERO))
	var horn := CylinderMesh.new()
	horn.radial_segments = 16
	horn.rings = 0
	horn.height = .009
	horn.bottom_radius = .037
	horn.top_radius = .034
	horn.cap_bottom = false
	surface.append_from(horn, 0, Transform3D(upright, Vector3.BACK * .031))
	rim.mesh = surface.commit()
	wheel.add_child(rim)
	yard._shaft(truck, "Steering column", column_base, wheel.position, .033, FRAME)
	return {"seat": seat, "boarding": boarding, "wheel": wheel, "enamel": enamel}
