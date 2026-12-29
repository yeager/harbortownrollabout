extends RefCounted
## Compact generic track tamper. Forward is local -Z.
## Tamping unit translates along Y; each tine squeezes around local X.

const YELLOW := Color("#cc8e20")
const MAX_SQUEEZE := .22
const DARK := Color("#394345")
const STEEL := Color("#849193")
const RUBBER := Color("#292d2d")
const GLASS := Color(.30,.48,.52,.35)

func build(root: Node3D, yard: Node3D) -> Dictionary:
	root.name = "Track tamping machine"
	var enamel: StandardMaterial3D = yard._cover_enamel(YELLOW, .44)
	enamel.metallic = .08
	finishes[YELLOW] = enamel
	var machine: Node3D = yard._pivot(root,"Rail chassis",Vector3.ZERO)
	# Side girders leave the central tamping unit open to the ballast.
	for side in [-1,1]:
		yard._box(machine,"Longitudinal frame",Vector3(.15,.38,8.35),Vector3(side*1.095,1.10,0),YELLOW)
		yard._box(machine,"Frame stripe",Vector3(.025,.11,7.88),Vector3(side*1.18,1.17,0),DARK)
	for z in [-3.88,-1.34,1.34,3.88]:
		yard._box(machine,"Frame cross member",Vector3(2.18,.24,.25),Vector3(0,1.08,z),DARK)
	for z in [-4.18,4.18]:
		yard._box(machine,"Buffer beam",Vector3(2.36,.34,.18),Vector3(0,1.06,z),YELLOW)
		for side in [-1,1]:
			yard._cylinder(machine,"Buffer",.17,.23,Vector3(side*.72,1.05,z+signf(z)*.13),DARK,Vector3.BACK)
		yard._box(machine,"Coupling",Vector3(.25,.20,.35),Vector3(0,1.01,z+signf(z)*.20),STEEL)
	var wheel_mesh := _wheel_mesh()
	var wheels: Array[Node3D] = []
	for z in [-3.25,3.25]:
		yard._cylinder(machine,"Axle",.11,1.72,Vector3(0,.43,z),DARK,Vector3.RIGHT)
		for side in [-1,1]:
			yard._box(machine,"Axle carrier",Vector3(.20,.60,.37),Vector3(side*1.04,.74,z),DARK)
			yard._cylinder(machine,"Bearing housing",.155,.34,Vector3(side*.99,.43,z),STEEL,Vector3.RIGHT)
			yard._cylinder(machine,"Bearing cap",.092,.04,Vector3(side*1.17,.43,z),DARK,Vector3.RIGHT)
			var wheel: Node3D = yard._pivot(machine,"Flanged wheel",Vector3(side*.7175,.43,z))
			wheel.set_meta("radius",.43)
			var rim_mesh := MeshInstance3D.new()
			rim_mesh.mesh = wheel_mesh
			if side < 0: rim_mesh.rotation.y = PI
			wheel.add_child(rim_mesh)
			wheels.append(wheel)
	# Front work cab with a Bob-generated rounded lower shell.
	var source := preload("res://vehicles/track_tamper_cab.glb").instantiate()
	var original := source.find_children("*","MeshInstance3D",true,false)[0] as MeshInstance3D
	var cab := MeshInstance3D.new()
	cab.name = "Rounded cab shell"
	cab.mesh = original.mesh
	cab.position = Vector3(0,1.58,-3.11)
	cab.material_override = yard.city._material(YELLOW,.43)
	machine.add_child(cab)
	source.free()
	var roof: MeshInstance3D = yard._box(machine,"Cab roof",Vector3(2.52,.17,1.98),Vector3(0,3.23,-3.11),YELLOW)
	yard._round_lift_panel(roof,.075)
	var glass: StandardMaterial3D = yard.city._material(GLASS,.16)
	glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glass.cull_mode = BaseMaterial3D.CULL_BACK
	for side in [-1,1]:
		for z in [-3.97,-2.25]:
			yard._shaft(machine,"Cab pillar",Vector3(side*1.13,1.87,z),Vector3(side*1.16,3.15,z),.052,DARK)
		yard._box(machine,"Door header",Vector3(.079,.078,1.68),Vector3(side*1.15,3.122,-3.11),DARK)
		yard._box(machine,"Door sill",Vector3(.089,.087,1.684),Vector3(side*1.137,1.906,-3.11),DARK)
		yard._shaft(machine,"Mirror bracket",Vector3(side*1.15,2.94,-3.97),Vector3(side*1.359,2.91,-4.063),.023,DARK)
		yard._box(machine,"Mirror housing",Vector3(.139,.364,.099),Vector3(side*1.359,2.741,-4.063),RUBBER)
		yard._box(machine,"Mirror face",Vector3(.113,.329,.016),Vector3(side*1.359,2.741,-4.009),STEEL)
		var pane: MeshInstance3D = yard._box(machine,"Door glazing",Vector3(.018,1.21,1.62),Vector3(side*1.15,2.52,-3.11),GLASS)
		pane.material_override = glass
		yard._box(machine,"Door handle",Vector3(.07,.06,.22),Vector3(side*1.186,2.01,-2.47),STEEL)
		yard._box(machine,"Cab step",Vector3(.40,.08,.71),Vector3(side*1.23,1.18,-3.04),STEEL)
		for z in [-2.77,-3.31]:
			yard._box(machine,"Step hanger",Vector3(.06,.68,.05),Vector3(side*1.25,.84,z),DARK)
		for height in [.50,.84]:
			yard._box(machine,"Boarding tread",Vector3(.22,.045,.62),Vector3(side*1.30,height,-3.04),STEEL)
		for y in [1.92,2.78]:
			yard._shaft(machine,"Grab rail foot",Vector3(side*1.14,y,-2.265),Vector3(side*1.24,y,-2.31),.026,STEEL)
		yard._shaft(machine,"Grab rail",Vector3(side*1.24,1.92,-2.31),Vector3(side*1.24,2.78,-2.31),.029,STEEL)
	for z in [-3.98,-2.24]:
		yard._box(machine,"Glass header",Vector3(2.266,.076,.083),Vector3(0,3.123,z),DARK)
		yard._box(machine,"Glass sill",Vector3(2.216,.094,.105),Vector3(0,1.906,z),DARK)
		var pane: MeshInstance3D = yard._box(machine,"Windscreen",Vector3(2.23,1.22,.018),Vector3(0,2.52,z),GLASS)
		pane.material_override = glass
	yard._shaft(machine,"Wiper arm",Vector3(-.43,1.93,-4.00),Vector3(.08,2.53,-4.00),.018,DARK)
	yard._shaft(machine,"Wiper blade",Vector3(-.23,2.53,-4.02),Vector3(.39,2.53,-4.02),.023,RUBBER)
	for x in [-.82,.82]:
		yard._box(machine,"Headlight housing",Vector3(.30,.19,.12),Vector3(x,1.65,-4.05),DARK)
		yard._box(machine,"Headlight lens",Vector3(.24,.14,.026),Vector3(x,1.65,-4.12),Color("#e9e3c5"))
	yard._box(machine,"Seat pedestal",Vector3(.32,.095,.34),Vector3(-.42,1.898,-2.92),DARK)
	yard._box(machine,"Console pedestal",Vector3(.45,.11,.21),Vector3(-.42,1.93,-3.75),DARK)
	yard._box(machine,"Seat cushion",Vector3(.53,.14,.54),Vector3(-.42,1.99,-2.92),RUBBER)
	yard._box(machine,"Seat back",Vector3(.53,.52,.13),Vector3(-.42,2.25,-2.65),RUBBER)
	var seat := Marker3D.new()
	seat.position = Vector3(-.42,2.06,-2.92)
	machine.add_child(seat)
	var boarding := Marker3D.new()
	boarding.position = Vector3(-1.64,0,-3.04)
	machine.add_child(boarding)
	yard._box(machine,"Control console",Vector3(.85,.23,.27),Vector3(-.42,2.07,-3.75),DARK)
	var steering: Node3D = yard._pivot(machine,"Control wheel",Vector3(-.42,2.30,-3.58))
	steering.rotation.x = .85
	var rim := MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius = .14
	torus.outer_radius = .18
	torus.rings = 32
	torus.ring_segments = 8
	rim.mesh = torus
	rim.rotation.x = PI/2
	rim.material_override = yard.city._material(RUBBER)
	steering.add_child(rim)
	for i in 3:
		var a := TAU*i/3
		yard._shaft(steering,"Wheel spoke",Vector3.ZERO,Vector3(cos(a)*.15,sin(a)*.15,0),.018,DARK)
	var grip_left := Marker3D.new()
	var grip_right := Marker3D.new()
	grip_left.position = Vector3(-.16,0,0)
	grip_right.position = Vector3(.16,0,0)
	steering.add_child(grip_left)
	steering.add_child(grip_right)
	# Power pack and service platform at the rear.
	yard._box(machine,"Power pack deck",Vector3(2.38,.12,2.77),Vector3(0,1.33,2.75),DARK)
	var engine_scene := preload("res://vehicles/track_tamper_engine.glb").instantiate()
	var engine_src := engine_scene.find_children("*","MeshInstance3D",true,false)[0] as MeshInstance3D
	var engine := MeshInstance3D.new()
	engine.name = "Rounded engine enclosure"
	engine.mesh = engine_src.mesh
	engine.position = Vector3(0,1.98,2.63)
	engine.material_override = yard.city._material(YELLOW,.43)
	machine.add_child(engine)
	engine_scene.free()
	for side in [-1,1]:
		for edge in [-1,1]:
			yard._box(machine,"Access panel joint",Vector3(.013,.79,.016),Vector3(side*.977,1.91,2.66+edge*.49),DARK)
		yard._box(machine,"Access latch",Vector3(.05,.13,.06),Vector3(side*.998,1.91,1.99),STEEL)
		for i in 7:
			yard._box(machine,"Engine vent",Vector3(.026,.064,.75),Vector3(side*.98,1.60+i*.115,2.66),DARK)
		yard._shaft(machine,"Service handrail",Vector3(side*1.14,1.30,1.55),Vector3(side*1.14,2.22,1.55),.035,STEEL)
		yard._shaft(machine,"Service handrail",Vector3(side*1.14,2.22,1.55),Vector3(side*1.14,2.22,3.85),.035,STEEL)
		yard._shaft(machine,"Service handrail",Vector3(side*1.14,2.22,3.85),Vector3(side*1.14,1.30,3.85),.035,STEEL)
	yard._exhaust(machine, .075, .85, Vector3(.72,2.66,3.20), DARK)
	yard._cylinder(machine,"Beacon base",.12,.07,Vector3(.88,3.34,-2.36),DARK,Vector3.UP)
	yard._cylinder(machine,"Beacon",.09,.17,Vector3(.88,3.45,-2.36),Color("#e99522"),Vector3.UP)
	var hose_scene := preload("res://vehicles/track_tamper_hoses.glb").instantiate()
	var hose_mesh := (hose_scene.find_children("*","MeshInstance3D",true,false)[0] as MeshInstance3D).mesh
	hose_scene.free()
	var rubber: StandardMaterial3D = yard.city._material(RUBBER,.78)
	# A fixed portal transfers the lift loads to the two side girders.
	for z in [-.48,.48]:
		yard._box(machine,"Portal crosshead",Vector3(2.34,.19,.22),Vector3(0,2.52,z),YELLOW)
		for side in [-1,1]:
			var foot := Vector3(side*1.095,1.26,z)
			var crown := Vector3(side*1.095,2.48,z)
			yard._beam(machine,"Portal upright",foot,crown,.15,.17,YELLOW)
			yard._beam(machine,"Raking frame brace",foot+Vector3.BACK*signf(z)*.86,crown,.14,.15,YELLOW)
			yard._box(machine,"Portal foot",Vector3(.19,.12,.32),foot,DARK)
			yard._cylinder(machine,"Crosshead bolt",.061,.05,Vector3(side*1.185,2.52,z),DARK,Vector3.RIGHT)
			var ram_x: float = side*.7175
			yard._cylinder(machine,"Lift barrel",.105,.84,Vector3(ram_x,2.06,z),YELLOW,Vector3.UP)
			yard._cylinder(machine,"Rod seal",.12,.08,Vector3(ram_x,1.65,z),DARK,Vector3.UP)
			var hoses := MeshInstance3D.new()
			hoses.mesh = hose_mesh
			hoses.position = Vector3(ram_x,0,z)
			if side < 0: hoses.rotation.y = PI
			hoses.material_override = rubber
			machine.add_child(hoses)
			yard._box(machine,"Distributor",Vector3(.09,.26,.115),Vector3(side*1.014,2.275,z),DARK)
			for height in [1.77,2.29]:
				yard._cylinder(machine,"Hose ferrule",.029,.064,Vector3(side*.846,height,z),STEEL,Vector3.RIGHT)
			yard._beam(machine,"Supply manifold",Vector3(side*1.095,2.35,z),Vector3(side*1.095,2.35,0),.09,.09,DARK)
	var tamp_unit: Node3D = yard._pivot(machine,"Tamping unit slide",Vector3(0,1.12,0))
	var bank_scene := preload("res://vehicles/track_tamper_bank.glb").instantiate()
	var bank_mesh := (bank_scene.find_children("*","MeshInstance3D",true,false)[0] as MeshInstance3D).mesh
	bank_scene.free()
	var tamp_bank: MeshInstance3D = yard._box(tamp_unit,"Tamping bank",Vector3(2.15,.28,1.40),Vector3(0,.27,0),YELLOW)
	tamp_bank.mesh = bank_mesh
	# Narrow the Bob bank to clear the inside faces of the girders.
	tamp_bank.scale.x = 1.96 / 2.15
	var chrome: StandardMaterial3D = yard.city._material(STEEL, .24).duplicate()
	chrome.metallic = .76
	for x in [-.7175,.7175]:
		yard._cylinder(tamp_unit,"Vibration drive",.17,.45,Vector3(x,.26,0),DARK,Vector3.RIGHT)
		for z in [-.48,.48]:
			var rod: MeshInstance3D = yard._cylinder(tamp_unit,"Lift rod",.056,.93,Vector3(x,.835,z),STEEL,Vector3.UP)
			rod.material_override = chrome
			yard._cylinder(tamp_unit,"Rod foot",.11,.075,Vector3(x,.42,z),DARK,Vector3.UP)
	# Four tines on each side share an axis and the same squeeze angle.
	var tines: Array[Node3D] = []
	for side_z in [-1,1]:
		var row: Node3D = yard._pivot(tamp_unit,"Tamping row",Vector3(0,.12,side_z*.51))
		row.set_meta("squeeze_sign",side_z)
		for rail_x in [-.7175,.7175]:
			for side_x in [-1,1]:
				var hinge := Vector3(rail_x+side_x*.18,0,0)
				yard._cylinder(row,"Tine hinge",.09,.17,hinge,STEEL,Vector3.RIGHT)
				yard._beam(row,"Tine shank",hinge,hinge+Vector3.DOWN*.80,.075,.09,DARK)
				yard._box(row,"Ballast paddle",Vector3(.14,.20,.10),hinge+Vector3.DOWN*.88,STEEL)
		_batch_fixed(row)
		tines.append(row)
	for part in [machine,tamp_unit,steering]:
		_batch_fixed(part)
	return {"machine":machine,"boarding":boarding,"seat":seat,"steering":steering,
		"wheels":wheels,"tamp_unit":tamp_unit,"tines":tines,"grip_left":grip_left,"grip_right":grip_right}

func _wheel_mesh() -> ArrayMesh:
	# Axial offset, radius and polish. Negative polish marks the painted hub.
	var profile := [
		Vector3(-.105,.10,-1), Vector3(-.105,.17,-1),
		Vector3(-.107,.39,0), Vector3(-.107,.465,.1),
		Vector3(-.096,.48,.3), Vector3(-.070,.468,.6),
		Vector3(-.062,.438,.8), Vector3(-.05,.43,1), Vector3(.055,.43,1),
		Vector3(.085,.416,.25), Vector3(.085,.363,0),
		Vector3(-.008,.315,0), Vector3(-.014,.23,0),
		Vector3(.016,.18,0), Vector3(.084,.17,-1), Vector3(.105,.152,-1),
		Vector3(.105,.10,-1)]
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	const SEGMENTS := 28
	for i in profile.size():
		var p: Vector3 = profile[i]
		surface.set_color(Color(maxf(0,p.z), maxf(0,-p.z), 0))
		for j in SEGMENTS:
			var angle := TAU*j/SEGMENTS
			surface.add_vertex(Vector3(p.x, p.y*cos(angle), p.y*sin(angle)))
			if i == 0: continue
			var a := (i-1)*SEGMENTS+j
			var b := (i-1)*SEGMENTS+(j+1)%SEGMENTS
			for index in [a,a+SEGMENTS,b,b,a+SEGMENTS,b+SEGMENTS]:
				surface.add_index(index)
	surface.generate_normals()
	surface.index()
	var mesh := surface.commit()
	var finish := ShaderMaterial.new()
	finish.shader = preload("res://environment/tamper_wheel.gdshader")
	mesh.surface_set_material(0,finish)
	return mesh

var finishes := {}

func _batch_fixed(parent: Node3D) -> void:
	# Batch fixed opaque surfaces while preserving moving children and glazing.
	var groups := {}
	for child in parent.get_children():
		if not child is MeshInstance3D or child.get_child_count() != 0: continue
		var part := child as MeshInstance3D
		var finish := part.material_override as StandardMaterial3D
		if finish == null or finish.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED: continue
		# Keep the polished piston rods separate from the satin fittings.
		var tint := finish.albedo_color
		if finish.metallic == 0 and tint in [STEEL,YELLOW,RUBBER,DARK]:
			if not finishes.has(tint):
				var coating := finish.duplicate() as StandardMaterial3D
				coating.roughness = {STEEL:.36,YELLOW:.44,RUBBER:.78,DARK:.61}[tint]
				coating.metallic = {STEEL:.68,YELLOW:.08,RUBBER:0.0,DARK:.28}[tint]
				finishes[tint] = coating
			finish = finishes[tint]
			part.material_override = finish
		if part.mesh is CylinderMesh and part.mesh.top_radius < .10:
			var cylinder := part.mesh.duplicate() as CylinderMesh
			cylinder.radial_segments = 6 if cylinder.top_radius < .03 else 12
			part.mesh = cylinder
		if not groups.has(finish): groups[finish] = []
		groups[finish].append(part)
	for finish in groups:
		var parts: Array = groups[finish]
		if parts.size() < 2: continue
		var surface := SurfaceTool.new()
		surface.begin(Mesh.PRIMITIVE_TRIANGLES)
		for part: MeshInstance3D in parts:
			for i in part.mesh.get_surface_count():
				surface.append_from(part.mesh, i, part.transform)
		var batch := MeshInstance3D.new()
		batch.name = "Fixed finish batch"
		batch.mesh = surface.commit()
		batch.material_override = finish
		parent.add_child(batch)
		for part: MeshInstance3D in parts: part.free()
