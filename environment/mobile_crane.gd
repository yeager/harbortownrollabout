extends Node3D

const OPERATOR_EYE := Vector3(-.79,1.35,.30)
const REGISTRATION := "SJO 407"
const CONSOLE := Vector3(-2.6,0,-4.4)
const RADIUS := 7.0
const PICKUP_ANGLE := -.96
const DROP_ANGLE := .96
const CRADLE_HEIGHT := 1.22
const GOLD := Color("#e6a530")
const DARK := Color("#27333a")
const STEEL := Color("#829197")
const GLASS := Color("#284b56")
const HOIST_SHEAVE_EXIT := Vector3(-.038,0,-.013)
const HOIST_DEAD_END := Vector3(.076,-.084,-.013)
const HOOK_SHEAVE_CENTER := Vector3(0,.189,0)
const HOOK_SHEAVE_RADIUS := .072
const HINT_START := "Start crane lift"
const HINT_PICKUP := "Line up the hook over the beam and lower it"
const HINT_CARRY := "Raise the beam, swing to the marked pad and lower it"
const HINT_DONE := "Beam delivered · 15 coins"
const CONTROLS := "Left/right: swing · Up/down: hoist"

var city: Node3D
var turret := Node3D.new()
var hook := Node3D.new()
var boom_tip := Marker3D.new()
var hoist_falls: Array[MeshInstance3D] = []
var beam_load: Node3D
var slings := Node3D.new()
var master_link := MeshInstance3D.new()
var winch: AudioStreamPlayer3D
var hydraulics: AudioStreamPlayer3D
var coupling: AudioStreamPlayer3D
var working := false
var cab_view := false
var attached := false
var delivered := false
var swing := PICKUP_ANGLE
var hook_height := 3.8
var front_headlamp_finish: StandardMaterial3D
var carrier_headlights: Array[SpotLight3D] = []
var boom_work_light: SpotLight3D
var boom_work_lens: StandardMaterial3D
var rear_tail_finish: StandardMaterial3D
var rear_plate_finish: StandardMaterial3D
var rear_plate_lens_finish: StandardMaterial3D

func build(town: Node3D, at: Vector3) -> void:
	city = town
	name = "MobileCrane"
	position = at
	city.add_child(self)
	# Register the full driving footprint before opening the visible wheel wells.
	var carrier: MeshInstance3D = city._make_roadside_solid("Crane carrier",Vector3(2.74,.61,8.35),
		Vector3(0,.92,0),DARK,false,self)
	carrier.mesh = _carrier_frame()
	_build_carrier_wheels()
	_build_stabilizers()
	_build_carrier_cab()
	_box("Front bumper",Vector3(2.77,.23,.22),Vector3(0,.86,-4.16),DARK)
	_build_carrier_front()
	_build_carrier_details()
	_build_carrier_lockers()

	_cylinder("Slew bearing",Vector3(0,1.28,0),.99,.23,DARK)
	add_child(turret)
	turret.position.y = 1.40
	_box("Upper machinery deck",Vector3(2.50,.24,2.91),Vector3(0,.17,-.38),DARK,turret)
	_build_machinery_housing()
	_build_counterweight()
	_build_operator_cab()
	_build_operator_walkway()
	var base := Vector3(.14,.81,-.67)
	var tip := Vector3(0,7.44,RADIUS)
	for section in range(3):
		var start := base.lerp(tip,section*.255)
		var end := base.lerp(tip,.43+section*.285)
		var direction := start.direction_to(end)
		if section == 2:
			end -= direction*.39
		var width := .67-section*.135
		_link("Telescopic boom section",start,end,width,GOLD if section == 0 else STEEL,turret)
		if section < 2:
			_build_boom_section_collar(end,direction,width)
		else:
			_link("Boom head collar",end-direction*.19,end+direction*.004,width+.11,GOLD,turret)
	_box("Boom pivot foundation",Vector3(.96,.13,.61),
		Vector3(base.x,.345,base.z),DARK,turret)
	for side in [-1,1]:
		var edge := float(side)
		var pin := base+Vector3.RIGHT*edge*.38
		_link("Boom heel support",Vector3(pin.x,.37,base.z-.16),pin,.18,GOLD,turret)
		_cylinder("Boom pivot bearing",pin,.16,.15,GOLD,true,turret)
		_cylinder("Boom pivot keeper",pin+Vector3.RIGHT*edge*.086,.092,.057,STEEL,true,turret)
	_cylinder("Boom pivot shaft",base,.078,.90,STEEL,true,turret)
	_build_luff_cylinder(base,tip)
	turret.add_child(boom_tip)
	boom_tip.position = tip
	_build_hoist_winch(base,tip)
	_build_boom_head(tip)
	_build_boom_work_light()
	update_carrier_lights(0.0)
	add_child(hook)
	_build_hook_block()
	# The link hangs across the hook bowl, perpendicular to its curved shank.
	var ring := TorusMesh.new()
	ring.inner_radius = .058
	ring.outer_radius = .082
	ring.rings = 24
	ring.ring_segments = 8
	ring.material = city._material(STEEL,.53)
	master_link.name = "Sling master link"
	master_link.mesh = ring
	master_link.rotation.z = PI*.5
	master_link.position.y = -.174
	hook.add_child(master_link)
	for label in ["Running hoist line", "Return hoist line"]:
		hoist_falls.append(_cylinder(label,Vector3.ZERO,.009,1.0,DARK))
	beam_load = Node3D.new()
	add_child(beam_load)
	_box("Precast concrete beam",Vector3(3.38,.42,.49),Vector3.ZERO,Color("#a9aaa0"),beam_load)
	var eye := TorusMesh.new()
	eye.inner_radius = .039
	eye.outer_radius = .072
	eye.rings = 24
	eye.ring_segments = 8
	eye.material = city._material(STEEL,.66)
	beam_load.add_child(slings)
	var leg_mesh := _sling_mesh()
	var pair := SurfaceTool.new()
	var distant := SurfaceTool.new()
	distant.begin(Mesh.PRIMITIVE_TRIANGLES)
	var cable := BoxMesh.new()
	cable.size = Vector3(.024,EYE_CENTER.distance_to(SLING_JOINT) - PIN_OFFSET,.024)
	pair.begin(Mesh.PRIMITIVE_TRIANGLES)
	for x in [EYE_CENTER.x,-EYE_CENTER.x]:
		var loop := MeshInstance3D.new()
		loop.name = "Cast-in lifting eye"
		loop.mesh = eye
		loop.position = Vector3(x,EYE_CENTER.y,0)
		loop.rotation.x = PI*.5
		beam_load.add_child(loop)
		_box("Cast-in anchor plate",Vector3(.171,.025,.113),Vector3(x,.212,0),DARK,beam_load)
		# The beam stays level at a fixed offset throughout the lift.
		var axis := loop.position.direction_to(SLING_JOINT)
		var pin := loop.position + axis*PIN_OFFSET
		var pose := Transform3D(Basis(axis.cross(Vector3.BACK),axis,Vector3.BACK), pin)
		pair.append_from(leg_mesh, 0, pose)
		pose.origin = (pin + SLING_JOINT)*.5
		distant.append_from(cable, 0, pose)
	var finish: Material = city._material(GOLD,.47)
	for surface: SurfaceTool in [pair,distant]:
		surface.set_material(finish)
		var rig := MeshInstance3D.new()
		rig.mesh = surface.commit()
		# Use the same distance origin to avoid a gap at the switch.
		rig.custom_aabb = AABB(Vector3(-1.22,.21,-.05),Vector3(2.44,.39,.10))
		if surface == pair:
			rig.name = "Pinned lifting slings"
			rig.visibility_range_end = 5.0
		else:
			rig.name = "Distant lifting slings"
			rig.visibility_range_begin = 5.0
		slings.add_child(rig)
	for angle in [PICKUP_ANGLE,DROP_ANGLE]:
		var station := _at_angle(angle)
		_box("Lift zone marking",Vector3(3.80,.018,1.26),station+Vector3.UP*.021,Color("#bd9a47"))
		for x in [-1.17,1.17]:
			_box("Beam support",Vector3(.19,.18,.81),station+Vector3(x,.09,0),Color("#866747"))
	_box("Crane station signboard",Vector3(1.48,.48,.10),CONSOLE+Vector3.UP*1.16,BLUE_SIGN)
	var sign: Label3D = city._station_sign("Mobile crane",CONSOLE+Vector3(0,1.16,-.061),.006,Color.WHITE,PI,self)
	city._size_world_sign(sign,1.38)
	_box("Crane station post",Vector3(.10,1.21,.10),CONSOLE+Vector3.UP*.59,DARK)
	_pose()

func _build_operator_cab() -> void:
	var glass := StandardMaterial3D.new()
	glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glass.albedo_color = Color(.22,.39,.45,.17)
	glass.roughness = .27
	var skirt := Vector3(-.79,.475,.45)
	_box("Operator cab floor",Vector3(.9,.11,1.46),Vector3(-.79,.27,.45),DARK,turret)
	for x in [-1.21,-.37]:
		_box("Operator cab side skirt",Vector3(.061,.53,1.46),Vector3(x,skirt.y,skirt.z),GOLD,turret)
	for z in [-.245,1.145]:
		_box("Operator cab lower end panel",Vector3(.78,.53,.065),Vector3(-.79,skirt.y,z),GOLD,turret)
	_box("Operator seat pedestal",Vector3(.25,.425,.255),Vector3(-.79,.521,.15),DARK,turret)
	_box("Operator cab rear wall",Vector3(.9,.925,.066),Vector3(-.79,1.20,-.247),GOLD,turret)
	for x in [-1.21,-.37]:
		for z in [-.222,1.145]:
			_box("Operator cab pillar",Vector3(.061,.93,.068),Vector3(x,1.20,z),DARK,turret)
		_box("Operator cab side glazing",Vector3(.021,.906,1.32),
			Vector3(x,1.198,.46),GLASS,turret).material_override = glass
	_box("Crane windshield",Vector3(.804,.908,.023),
		Vector3(-.79,1.20,1.168),GLASS,turret).material_override = glass
	for x in [-1.23,-.35]:
		_box("Operator roof rail",Vector3(.088,.094,1.55),Vector3(x,1.696,.45),GOLD,turret)
	_box("Operator rear roof panel",Vector3(.88,.09,.66),Vector3(-.79,1.701,.015),DARK,turret)
	_box("Operator roof glazing",Vector3(.81,.021,.84),
		Vector3(-.79,1.711,.762),GLASS,turret).material_override = glass
	_box("Operator windshield header",Vector3(.90,.078,.073),Vector3(-.79,1.68,1.16),DARK,turret)
	_box("Operator door handle",Vector3(.033,.035,.15),Vector3(-1.252,.697,.845),STEEL,turret)
	for height in [.378,1.593]:
		_box("Sliding door guide rail",Vector3(.062,.035,1.286),
			Vector3(-1.241,height,.43),STEEL,turret)

	# The sill is hollow behind the front panel to leave room for the operator's legs.
	_box("Operator seat slide",Vector3(.32,.055,.34),Vector3(-.79,.768,.15),STEEL,turret)
	_box("Operator seat cushion",Vector3(.43,.11,.41),Vector3(-.79,.837,.24),DARK,turret)
	var back := _box("Operator padded seat back",Vector3(.40,.43,.115),Vector3(-.79,1.066,.045),DARK,turret)
	back.rotation.x = -.13
	_box("Operator headrest",Vector3(.25,.136,.105),Vector3(-.79,1.335,.015),DARK,turret)
	for x in [-1.092,-.488]:
		_box("Operator console pedestal",Vector3(.087,.609,.117),Vector3(x,.630,.52),DARK,turret)
		_box("Operator armrest",Vector3(.123,.078,.42),Vector3(x,.937,.307),DARK,turret)
		_box("Operator control console",Vector3(.134,.084,.226),Vector3(x,.967,.619),DARK,turret)
		_cylinder("Operator joystick boot",Vector3(x,1.023,.592),.043,.034,Color("#151a1c"),false,turret)
		_link("Operator joystick stem",Vector3(x,1.032,.592),Vector3(x,1.122,.567),.021,STEEL,turret)
		_box("Operator joystick grip",Vector3(.045,.065,.044),Vector3(x,1.126,.565),DARK,turret)
		for index in range(3):
			_box("Operator console button",Vector3(.018,.009,.021),
				Vector3(x+(index-1)*.032,1.016,.696),GOLD if index == 0 else STEEL,turret)
	_box("Operator display stalk",Vector3(.065,.20,.067),Vector3(-1.041,.846,.936),STEEL,turret)
	var monitor := _box("Operator display bezel",Vector3(.212,.146,.039),
		Vector3(-1.041,1.002,.936),DARK,turret)
	monitor.rotation.x = .18
	_box("Operator display glass",Vector3(.185,.119,.007),
		Vector3(-1.041,1.002,.913),Color("#203f47"),turret).rotation.x = .18


func _build_operator_walkway() -> void:
	_box("Operator access platform",Vector3(.44,.082,1.34),
		Vector3(-1.43,.322,.24),STEEL,turret)
	for rung in range(12):
		_box("Operator platform grip rib",Vector3(.376,.016,.027),
			Vector3(-1.43,.366,-.353+rung*.109),DARK,turret)
	for z in [-.355,.21,.835]:
		_cylinder("Operator platform rail post",Vector3(-1.624,.625,z),
			.024,.55,GOLD,false,turret)
	for height in [.62,.902]:
		_link("Operator platform rail",Vector3(-1.624,height,-.355),
			Vector3(-1.624,height,.835),.046,GOLD,turret)
	_link("Platform support brace",Vector3(-1.17,.23,.55),
		Vector3(-1.57,.286,.55),.061,DARK,turret)

func _build_luff_cylinder(base: Vector3, tip: Vector3) -> void:
	var lower := Vector3(.19,.42,.76)
	var under_boom := base.direction_to(tip).cross(Vector3.LEFT)
	var upper := base.lerp(tip,.40)+under_boom*.37
	var gland := lower.lerp(upper,.66)
	for x in [-.15,.15]:
		_box("Cylinder base clevis plate",Vector3(.065,.30,.31),
			lower+Vector3(x,-.067,0),GOLD,turret)
		_box("Boom cylinder clevis plate",Vector3(.064,.23,.27),
			upper+Vector3(x,.063,0),GOLD,turret)
	_cylinder("Cylinder lower pin",lower,.069,.40,STEEL,true,turret)
	_cylinder("Cylinder upper pin",upper,.065,.37,STEEL,true,turret)
	var axis := lower.direction_to(upper)
	var polished := StandardMaterial3D.new()
	polished.albedo_color = Color(.68,.73,.77)
	polished.metallic = .72
	polished.roughness = .19
	var painted: Material = city._material(Color(.13,.16,.18),.45)
	var machined: Material = city._material(STEEL,.33)
	var seal: Material = city._material(DARK,.63)
	for section in [
		["Base pivot eye", lower-axis*.075, lower+axis*.14, .094, .109, painted],
		["Cylinder base collar", lower+axis*.13, lower+axis*.235, .109, .132, painted],
		["Cylinder barrel", lower+axis*.225, gland, .119, .119, painted],
		["Gland shoulder", gland-axis*.091, gland+axis*.02, .129, .136, painted],
		["Gland face", gland+axis*.02, gland+axis*.057, .136, .106, machined],
		["Rod wiper seal", gland+axis*.057, gland+axis*.073, .082, .074, seal],
		["Polished piston rod", gland, upper-axis*.078, .059, .059, polished],
		["Rod end adapter", upper-axis*.124, upper-axis*.042, .064, .084, machined],
		["Upper pivot eye", upper-axis*.061, upper+axis*.067, .085, .085, painted],
	]:
		var start: Vector3 = section[1]
		var end: Vector3 = section[2]
		var barrel := CylinderMesh.new()
		barrel.bottom_radius = section[3]
		barrel.top_radius = section[4]
		barrel.height = start.distance_to(end)
		barrel.radial_segments = 24
		# Keep tapered shoulders tessellated: their normal/UV field is not affine.
		if section[3] == section[4]:barrel.rings = 0
		barrel.material = section[5]
		var part := MeshInstance3D.new()
		part.name = section[0]
		part.mesh = barrel
		part.position = (start+end)*.5
		part.basis = Basis(Quaternion(Vector3.UP,axis))
		turret.add_child(part)
	for sign_x in [-1,1]:
		_cylinder("Base pin retaining cap",lower+Vector3(sign_x*.198,0,0),.081,.026,DARK,true,turret)
		_cylinder("Upper pin retaining cap",upper+Vector3(sign_x*.183,0,0),.074,.023,DARK,true,turret)

func _build_machinery_housing() -> void:
	_box("Upper machinery housing",Vector3(.78,.68,1.77),
		Vector3(.80,.63,-.23),GOLD,turret)
	_box("Machinery housing top cover",Vector3(.80,.052,1.81),
		Vector3(.80,.976,-.23),DARK,turret)
	_box("Service panel seal",Vector3(.026,.51,1.49),
		Vector3(1.194,.64,-.23),DARK,turret)
	_box("Machinery service panel",Vector3(.026,.466,1.44),
		Vector3(1.21,.64,-.23),GOLD,turret)
	_box("Vent opening",Vector3(.022,.31,.94),
		Vector3(1.227,.65,-.38),DARK,turret)
	for row in range(5):
		var louvre := _box("Machinery ventilation louvre",Vector3(.045,.027,.91),
			Vector3(1.244,.534+row*.057,-.38),STEEL,turret)
		louvre.rotation.z = -.24
	_box("Service panel latch",Vector3(.038,.055,.16),
		Vector3(1.242,.63,.40),DARK,turret)
	for z in [-.84,.26]:
		_box("Service panel hinge",Vector3(.052,.045,.093),
			Vector3(1.231,.878,z),STEEL,turret)

func _build_counterweight() -> void:
	var white := Color("#e6dfc9")
	var red := Color("#a7402f")
	for layer in range(3):
		var height := .40+layer*.22
		_box("Cast counterweight plate",Vector3(2.46-layer*.07,.205,.65),
			Vector3(0,height,-1.62),GOLD,turret)
		for edge in [-1,1]:
			var x := float(edge)*.91
			_box("Counterweight warning panel",Vector3(.34,.138,.018),
				Vector3(x,height,-1.954),white,turret)
			for offset in [-.10,0,.10]:
				var stripe := _box("Counterweight warning stripe",Vector3(.046,.127,.013),
					Vector3(x+offset,height,-1.966),red,turret)
				stripe.rotation.z = float(edge)*.48
	for edge in [-1,1]:
		var x := float(edge)*.67
		_box("Ballast lifting lug pedestal",Vector3(.23,.04,.16),
			Vector3(x,.961,-1.67),GOLD,turret)
		var loop := TorusMesh.new()
		loop.inner_radius = .047
		loop.outer_radius = .077
		loop.rings = 20
		loop.ring_segments = 8
		loop.material = city._material(STEEL,.53)
		var lug := MeshInstance3D.new()
		lug.name = "Counterweight lifting eye"
		lug.mesh = loop
		lug.position = Vector3(x,1.022,-1.67)
		lug.rotation.x = PI*.5
		turret.add_child(lug)
	_build_ballast_mounts()

func _build_ballast_mounts() -> void:
	var mounts := Node3D.new()
	mounts.name = "Counterweight carrier mounts"
	turret.add_child(mounts)
	var steel: StandardMaterial3D = city._material(Color("#919d9f"), .43, false, "brushed")
	steel.metallic = .60
	var keeper: StandardMaterial3D = city._material(Color("#424b4d"), .62)
	_box("Ballast adapter crossmember", Vector3(1.70,.117,.49),
		Vector3(0,.255,-1.690), DARK, mounts)
	for side in [-1, 1]:
		var x: float = side * .56
		_box("Ballast locating tongue", Vector3(.151,.178,.133),
			Vector3(x,.334,-1.945), GOLD, mounts)
		for edge in [-.112, .112]:
			_box("Ballast adapter clevis ear", Vector3(.044,.144,.171),
				Vector3(x+edge,.280,-1.951), DARK, mounts)
		var pin := Vector3(x,.315,-1.989)
		city._tube_between(mounts, pin - Vector3.RIGHT*side*.155, pin + Vector3.RIGHT*side*.133, .034, steel)
		city._tube_between(mounts, pin + Vector3.RIGHT*side*.133,
			pin + Vector3.RIGHT*side*.157, .046, keeper)
		var cotter: Vector3 = pin - Vector3.RIGHT*side*.149
		city._tube_between(mounts, cotter - Vector3.UP*.021, cotter + Vector3.UP*.028, .009, steel)

func _build_hoist_winch(base: Vector3, tip: Vector3) -> void:
	var drum := Vector3(.04,1.20,-.94)
	var barrel := _cylinder("Hoist winch drum",drum,.171,.35,DARK,true,turret)
	for edge in [-1,1]:
		var x := float(edge)
		_cylinder("Winch drum flange",drum+Vector3.RIGHT*x*.191,.213,.043,STEEL,true,turret)
		_box("Winch bearing support",Vector3(.09,.43,.22),
			drum+Vector3(x*.249,-.117,0),GOLD,turret)
	_cylinder("Winch axle",drum,.067,.61,STEEL,true,turret)
	_build_winch_drive(drum)
	var above_boom := base.direction_to(tip).cross(Vector3.RIGHT)
	var guide := base.lerp(tip,.43)+above_boom*.407
	# Rotate the last turn so the outgoing line leaves the drum tangentially.
	const WINDING_RADIUS := .18
	var offset := guide - drum
	var exit_angle := asin(WINDING_RADIUS / Vector2(offset.y, offset.z).length()) - atan2(offset.y, offset.z)
	var winding := preload("res://environment/crane_winding.glb").instantiate()
	winding.name = "Wire rope winding"
	winding.position = drum
	winding.rotation.x = exit_angle
	turret.add_child(winding)
	var cable := winding.get_child(0) as MeshInstance3D
	cable.material_override = city._material(Color("#555b57"),.57)
	# At five metres the individual wraps approach two pixels at 720p.
	var distant := _cylinder("Distant wound drum", drum, .189, .338, DARK, true, turret)
	distant.material_override = cable.material_override
	cable.custom_aabb = AABB(Vector3(-.17,-.19,-.19), Vector3(.34,.38,.38))
	cable.visibility_range_end = 5.0
	barrel.visibility_range_end = 5.0
	distant.visibility_range_begin = 5.0
	var line_start: Vector3 = winding.transform * Vector3(.16,WINDING_RADIUS,0)
	var tip_guide := tip+Vector3(HOIST_SHEAVE_EXIT.x,.220,-.235)
	_link("Winch rope to boom guide",line_start,guide,.018,DARK,turret)
	_link("Boom guide to tip rope",guide,tip_guide,.018,DARK,turret)
	_box("Boom rope guide",Vector3(.15,.077,.068),guide+Vector3.DOWN*.039,STEEL,turret)

func _build_winch_drive(drum: Vector3) -> void:
	var drive := Node3D.new()
	drive.name = "Hoist winch hydraulic drive"
	drive.position = drum
	turret.add_child(drive)
	_cylinder("Planetary drive flange", Vector3.LEFT*.304, .144, .068, STEEL, true, drive)
	_cylinder("Hydraulic motor housing", Vector3.LEFT*.429, .110, .206, DARK, true, drive)
	_cylinder("Hydraulic motor end cover", Vector3.LEFT*.535, .113, .041, STEEL, true, drive)
	for bolt in 6:
		var angle := TAU*bolt/6.0
		_cylinder("Drive flange bolt", Vector3(-.346,sin(angle)*.122,cos(angle)*.122),
			.011,.020,DARK,true,drive).mesh.radial_segments = 6
	var rubber: StandardMaterial3D = city._material(Color("#252a2b"), .82)
	for side in [-1, 1]:
		var start := Vector3(-.553,.031,float(side)*.066)
		var end := Vector3(-.81,-.858,float(side)*.066)
		_cylinder("Motor hose union", start, .024,.049, STEEL, true, drive)
		_box("Winch hose deck mounting plate", Vector3(.093,.042,.092),
			end + Vector3.DOWN*.039,DARK,drive)
		_cylinder("Winch hose deck gland", end, .023,.054, STEEL, false, drive)
		var hose := MeshInstance3D.new()
		hose.name = "Winch hydraulic hose"
		hose.mesh = _stabilizer_hose_mesh(start, end, 1.0)
		hose.material_override = rubber
		drive.add_child(hose, true)


func _build_stabilizers() -> void:
	var foot_scene := preload("res://environment/crane_foot.glb").instantiate()
	var foot_mesh := (foot_scene.get_child(0) as MeshInstance3D).mesh
	foot_scene.free()
	# Group rigid fittings by finish. Pads and collision beams stay independent.
	var steel := SurfaceTool.new()
	var dark := SurfaceTool.new()
	var grips := SurfaceTool.new()
	var paint := SurfaceTool.new()
	var bolt := _fitting(.027,.041)
	var jack := _fitting(.09,.61)
	var gland := _fitting(.116,.046)
	var collar := _fitting(.102,.021)
	var pin := _fitting(.025,.288)
	var washer := _fitting(.037,.018)
	var handle := BoxMesh.new()
	handle.size = Vector3(.024,.024,.166)
	var mount := BoxMesh.new()
	mount.size = Vector3(.034,.039,.037)
	var stripe := BoxMesh.new()
	stripe.size = Vector3(.026,.095,.006)
	var crosswise := Basis(Vector3.BACK,PI*.5)
	# Only the inner beam and cassette pass between the two steering axles.
	for z in [-2.185,3.85]:
		var axle_end := "front" if z < 0 else "rear"
		_solid("Extended stabilizer "+axle_end,Vector3(7.10,.24,.20 if z < 0 else .31),Vector3(0,.54,z),STEEL)
		for side in [-1,1]:
			var x := float(side)*3.40
			var edge := float(side)
			var stabilizer_id := axle_end + (" left" if side < 0 else " right")
			_box("Stabilizer chassis cassette "+stabilizer_id,Vector3(.58,.42,.24 if z < 0 else .46),
				Vector3(edge*1.30,.64,z),DARK)
			_box("Stabilizer slide collar "+stabilizer_id,Vector3(.13,.33,.41),
				Vector3(edge*1.61,.55,z),GOLD)
			_box("Outer stabilizer sleeve",Vector3(1.11,.276,.362),
				Vector3(edge*2.08,.54,z),Color("#727b77"))
			_box("Stabilizer sleeve end guide",Vector3(.092,.305,.386),
				Vector3(edge*2.65,.54,z),DARK)
			for offset in [-.151,.151]:
				steel.append_from(bolt,0,Transform3D(crosswise,Vector3(edge*1.687,.68,z+offset)))
			var pad_world := to_global(Vector3(x,0,z))
			var ground: float = to_local(Vector3(pad_world.x,city._surface_height(pad_world.x,pad_world.z),pad_world.z)).y
			var pad_top := .065
			_box("Composite stabilizer pad "+stabilizer_id,
				Vector3(.66,pad_top-ground,.63),Vector3(x,(pad_top+ground)*.5,z),DARK)
			var foot := MeshInstance3D.new()
			foot.name = "Round stabilizer foot " + stabilizer_id
			foot.mesh = foot_mesh
			foot.position = Vector3(x,pad_top,z)
			add_child(foot)
			_cylinder("Foot swivel socket",Vector3(x,.178,z),.106,.037,DARK)
			for offset in [-.264,.264]:
				var grip := Vector3(x+offset,.092,z)
				grips.append_from(handle,0,Transform3D(Basis.looking_at(Vector3.BACK),grip))
				for end in [-.084,.084]:
					grips.append_from(mount,0,Transform3D(Basis.IDENTITY,grip+Vector3(0,-.013,end)))
			steel.append_from(jack,0,Transform3D(Basis.IDENTITY,Vector3(x,.34,z)))
			dark.append_from(gland,0,Transform3D(Basis.IDENTITY,Vector3(x,.449,z)))
			steel.append_from(collar,0,Transform3D(Basis.IDENTITY,Vector3(x,.419,z)))
			steel.append_from(pin,0,Transform3D(crosswise,Vector3(x,.178,z)))
			for pin_end in [-1,1]:
				dark.append_from(washer,0,Transform3D(crosswise,Vector3(x+pin_end*.143,.178,z)))
			_box("Stabilizer jack housing "+stabilizer_id,
				Vector3(.32,.33,.32),Vector3(x,.62,z),GOLD)
			_build_stabilizer_hydraulics(Vector3(x,0,z), edge)
			var marker_face := -1.0 if z < 0 else 1.0
			var marker := Vector3(x,.62,z+marker_face*.169)
			_box("Stabilizer warning backing",Vector3(.27,.112,.018),marker,Color("#9a402c"))
			for stripe_index in range(3):
				var at := marker+Vector3((stripe_index-1)*.075,0,marker_face*.012)
				paint.append_from(stripe,0,Transform3D(Basis(Vector3.BACK,edge*marker_face*.55),at))
	steel.set_material(city._material(STEEL,.45))
	dark.set_material(city._material(DARK,.45))
	grips.set_material(city._material(STEEL))
	paint.set_material(city._material(Color("#eee9da")))
	var hardware := MeshInstance3D.new()
	hardware.name = "Stabilizer hardware"
	var mesh := ArrayMesh.new()
	for finish: SurfaceTool in [steel,dark,grips,paint]:
		finish.commit(mesh)
	hardware.mesh = mesh
	add_child(hardware)

func _fitting(radius: float, length: float) -> CylinderMesh:
	var shape := CylinderMesh.new()
	shape.top_radius = radius
	shape.bottom_radius = radius
	shape.height = length
	shape.radial_segments = 24
	shape.rings = 0 # Rigid constant-radius surface, retaining caps and UVs.
	return shape

func _build_stabilizer_hydraulics(jack: Vector3, side: float) -> void:
	var assembly := Node3D.new()
	assembly.name = "Stabilizer hydraulic lines"
	assembly.position = jack
	add_child(assembly, true)
	var rubber: StandardMaterial3D = city._material(Color("#252a2b"), .82)
	for port in [-1,1]:
		var z := float(port) * .075
		var start := Vector3(-side*.147,.752,z)
		var end := Vector3(-side*.53,.700,z)
		_cylinder("Jack inlet coupling", start, .027,.063, STEEL, true, assembly)
		_cylinder("Beam hose gland", end-Vector3.UP*.021, .028,.047, STEEL, false, assembly)
		_box("Hose feed-through block", Vector3(.10,.063,.071), end-Vector3.UP*.052,
			DARK, assembly)
		var hose := MeshInstance3D.new()
		hose.name = "Curved stabilizer hose"
		hose.mesh = _stabilizer_hose_mesh(start, end, side)
		hose.material_override = rubber
		assembly.add_child(hose)


func _stabilizer_hose_mesh(start: Vector3, end: Vector3, side: float) -> ArrayMesh:
	const STATIONS := 14
	const SIDES := 10
	var first_handle := start + Vector3(-side*.185,0,0)
	var second_handle := end + Vector3.UP*.212
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for station in range(STATIONS + 1):
		var t := float(station) / STATIONS
		var tangent := start.bezier_derivative(first_handle, second_handle, end, t).normalized()
		var radial := tangent.cross(Vector3.BACK).normalized()
		var center := start.bezier_interpolate(first_handle, second_handle, end, t)
		for index in SIDES:
			var angle := TAU * float(index) / SIDES
			var normal := radial*cos(angle) + Vector3.BACK*sin(angle)
			surface.set_normal(normal)
			surface.add_vertex(center + normal*.015)
	for station in STATIONS:
		for index in SIDES:
			var first := station*SIDES + index
			var next := station*SIDES + (index+1)%SIDES
			for vertex in [first, next, first+SIDES, next, next+SIDES, first+SIDES]:
				surface.add_index(vertex)
	return surface.commit()


func _build_boom_section_collar(end: Vector3, direction: Vector3, width: float) -> void:
	var collar := Node3D.new()
	collar.name = "Boom section collar"
	turret.add_child(collar, true)
	collar.transform = Transform3D(Basis.looking_at(direction),end)
	var frame_width := width+.104
	var opening := width-.105
	_boom_collar_ring(collar,frame_width,width-.015,.176,.088,GOLD)
	_boom_collar_ring(collar,frame_width-.025,opening,.038,-.019,DARK)
	for side in [-1.0,1.0]:
		var x: float = side*(frame_width*.5+.011)
		_box("Guide pad retainer",Vector3(.028,.202,.101),Vector3(x,0,.043),GOLD,collar)
		for y in [-.065,.065]:
			_cylinder("Guide pad retainer bolt",Vector3(x+side*.018,y,.043),
				.018,.012,STEEL,true,collar)

func _boom_collar_ring(parent: Node3D, outside: float, opening: float,
		depth: float, z: float, color: Color) -> void:
	var thickness := (outside-opening)*.5
	var offset := (outside+opening)*.25
	for side in [-1.0,1.0]:
		_box("Collar horizontal rail",Vector3(outside,thickness,depth),
			Vector3(0,side*offset,z),color,parent)
		_box("Collar vertical rail",Vector3(thickness,opening-.004,depth),
			Vector3(side*offset,0,z),color,parent)

func _build_boom_head(tip: Vector3) -> void:
	var center := tip+Vector3.FORWARD*.235
	_cylinder("Sheave groove",center,.213,.126,DARK,true,turret)
	for side in [-1,1]:
		var edge := float(side)
		_cylinder("Sheave flange",center+Vector3.RIGHT*edge*.066,.235,.034,STEEL,true,turret)
		_link("Boom head cheek",center+Vector3(edge*.171,-.19,-.30),
			center+Vector3(edge*.171,0,.065),.134,GOLD,turret)
		_cylinder("Sheave bearing cap",center+Vector3.RIGHT*edge*.183,.088,.055,STEEL,true,turret)
	_cylinder("Sheave axle",center,.047,.39,DARK,true,turret)
	_box("Upper rope keeper",Vector3(.34,.057,.086),
		center+Vector3(0,.222,.098),GOLD,turret)
	_box("Dead-end anchor bridge",Vector3(.29,.048,.095),
		tip+Vector3(.042,-.047,-.044),GOLD,turret)
	_cylinder("Dead-end rope socket",tip+HOIST_DEAD_END+Vector3.UP*.021,
		.024,.055,STEEL,false,turret)

func _build_boom_work_light() -> void:
	var mount := Vector3(.29,-.18,.025)
	_box("Boom lamp bracket",Vector3(.32,.08,.15),Vector3(.16,-.10,.025),STEEL,boom_tip)
	_box("Boom work lamp housing",Vector3(.22,.15,.19),mount,DARK,boom_tip)
	boom_work_lens = StandardMaterial3D.new()
	boom_work_lens.albedo_color = Color("#e8e9df")
	boom_work_lens.emission_enabled = true
	boom_work_lens.emission = Color("#fff1d2")
	_box("Boom work lamp lens",Vector3(.174,.019,.147),
		mount+Vector3.DOWN*.080,Color.WHITE,boom_tip).material_override = boom_work_lens
	boom_work_light = SpotLight3D.new()
	boom_work_light.name = "Boom work light"
	boom_work_light.position = mount+Vector3.DOWN*.105
	boom_work_light.rotation_degrees.x = -90.0
	boom_work_light.spot_range = 13.0
	boom_work_light.spot_angle = 33.0
	boom_work_light.light_color = Color("#fff1d2")
	boom_tip.add_child(boom_work_light)

func _build_hook_block() -> void:
	for side in [-1,1]:
		var edge := float(side)
		_box("Hook block cheek plate", Vector3(.32,.23,.041),
			Vector3(0,.15,edge*.084), DARK, hook)
		_box("Hook block warning panel", Vector3(.282,.092,.008),
			Vector3(0,.102,edge*.107), Color("#e8e4d7"), hook)
		_add_hook_warning_stripes(edge)
		var cap := _cylinder("Hook sheave axle cap", Vector3(0,.189,edge*.111),
			.039,.021,STEEL,false,hook)
		cap.rotation.x = PI*.5
	var groove := _cylinder("Hook sheave groove",HOOK_SHEAVE_CENTER,
		HOOK_SHEAVE_RADIUS-.009,.052,DARK,false,hook)
	groove.rotation.x = PI*.5
	for edge in [-1,1]:
		var flange := _cylinder("Hook sheave flange",HOOK_SHEAVE_CENTER+Vector3.BACK*float(edge)*.032,
			HOOK_SHEAVE_RADIUS+.012,.014,STEEL,false,hook)
		flange.rotation.x = PI*.5
	var axle := _cylinder("Hook sheave axle",HOOK_SHEAVE_CENTER,.036,.17,DARK,false,hook)
	axle.rotation.x = PI*.5
	var wrap := SurfaceTool.new()
	wrap.begin(Mesh.PRIMITIVE_TRIANGLES)
	wrap.set_material(city._material(DARK,.45))
	for step in range(17):
		var angle := PI*float(step)/16.0
		var radial := Vector3(cos(angle),-sin(angle),0)
		for edge in range(8):
			var around := TAU*float(edge)/8.0
			var normal := radial*cos(around)+Vector3.BACK*sin(around)
			wrap.set_normal(normal)
			wrap.add_vertex(radial*HOOK_SHEAVE_RADIUS + normal*.009)
	for step in range(16):
		for edge in range(8):
			var a := step*8+edge
			var b := step*8+(edge+1)%8
			for vertex in [a,a+8,b,b,a+8,b+8]:
				wrap.add_index(vertex)
	var rope := MeshInstance3D.new()
	rope.name = "Rope around hook sheave"
	rope.mesh = wrap.commit()
	rope.position = HOOK_SHEAVE_CENTER
	hook.add_child(rope)
	_cylinder("Hook swivel pin",Vector3(-.052,.011,0),.052,.11,STEEL,false,hook)
	_link("Hook safety latch", Vector3(-.066,.022,.003), Vector3(.092,-.019,.003),
		.024, STEEL, hook)
	var steel_hook := SurfaceTool.new()
	steel_hook.begin(Mesh.PRIMITIVE_TRIANGLES)
	steel_hook.set_material(city._material(GOLD,.60))
	const STEPS := 20
	const SIDES := 10
	for step in range(STEPS+1):
		var progress := float(step)/STEPS
		var turn := lerpf(PI*.88,PI*2.15,progress)
		var radial := Vector3(cos(turn),sin(turn),0)
		var center := Vector3(.016,-.058,0)+radial*.085
		var thickness := lerpf(.040,.019,progress)
		for edge in range(SIDES):
			var angle := TAU*edge/SIDES
			var normal := radial*cos(angle)+Vector3.BACK*sin(angle)
			steel_hook.set_normal(normal)
			steel_hook.add_vertex(center+normal*thickness)
	for step in range(STEPS):
		for edge in range(SIDES):
			var first := step*SIDES+edge
			var next := step*SIDES+(edge+1)%SIDES
			for vertex in [first,next,first+SIDES,next,next+SIDES,first+SIDES]:
				steel_hook.add_index(vertex)
	var hook_mesh := MeshInstance3D.new()
	hook_mesh.name = "Curved lifting hook"
	hook_mesh.mesh = steel_hook.commit()
	hook.add_child(hook_mesh)

func _add_hook_warning_stripes(side: float) -> void:
	var stripes := SurfaceTool.new()
	stripes.begin(Mesh.PRIMITIVE_TRIANGLES)
	stripes.set_material(city._material(Color("#be4238"),.55))
	var z := side*.112
	for x: float in [-.127,-.049,.029]:
		var lower := Vector3(x,.059,z)
		var upper := Vector3(x+.052,.145,z)
		var width := Vector3.RIGHT*.041
		var corners := [lower, upper, upper+width, lower+width]
		var winding := [0,1,2,0,2,3] if side > 0 else [0,2,1,0,3,2]
		for index: int in winding:
			stripes.set_normal(Vector3.BACK*side)
			stripes.add_vertex(corners[index])
	var panel := MeshInstance3D.new()
	panel.name = "Hook warning stripes"
	panel.mesh = stripes.commit()
	hook.add_child(panel)

func _build_carrier_wheels() -> void:
	var crosswise := Basis(Vector3.BACK, PI*.5)
	var axle_poses: Array[Transform3D] = []
	var axle_center_casting_poses: Array[Transform3D] = []
	var axle_casting_flange_poses: Array[Transform3D] = []
	var suspension_lower_pin_poses: Array[Transform3D] = []
	var suspension_piston_rod_poses: Array[Transform3D] = []
	var suspension_cylinder_poses: Array[Transform3D] = []
	var suspension_cylinder_collar_poses: Array[Transform3D] = []
	var wheel_rim_poses: Array[Transform3D] = []
	var wheel_hub_poses: Array[Transform3D] = []
	var treads: Array[Transform3D] = []
	var guards: Array[Transform3D] = []
	const ARCH_RADIUS := .607
	const ARCH_STEP := PI*22.0/180.0
	var nuts: Array[Transform3D] = []
	for z in [-2.9,-1.47,1.56,2.95]:
		axle_poses.append(Transform3D(crosswise,Vector3(0,.55,z)))
		axle_center_casting_poses.append(Transform3D(crosswise,Vector3(0,.54,z)))
		for side in [-1,1]:
			axle_casting_flange_poses.append(Transform3D(crosswise,Vector3(side*.207,.54,z)))
		var cover := _box("Differential cover",Vector3(.269,.22,.077),
			Vector3(0,.509,z+.165),Color("#626d70"))
		cover.rotation.z = PI*.25
		for x in [-.125,.125]:
			_box("Differential cover bolt",Vector3(.036,.036,.022),
				Vector3(x,.534,z+.208),STEEL)
		for side in [-1,1]:
			var x := float(side)*1.13
			var suspension := Vector3(side*.74,.56,z+.152)
			_box("Axle suspension clevis",Vector3(.158,.116,.17),
				suspension+Vector3(0,-.055,-.059),Color("#576165"))
			suspension_lower_pin_poses.append(Transform3D(crosswise,suspension+Vector3.DOWN*.080))
			suspension_piston_rod_poses.append(Transform3D(Basis.IDENTITY,suspension+Vector3.DOWN*.030))
			suspension_cylinder_poses.append(Transform3D(Basis.IDENTITY,suspension+Vector3.UP*.076))
			suspension_cylinder_collar_poses.append(Transform3D(Basis.IDENTITY,suspension+Vector3.UP*.010))
			_cylinder("Road tyre",Vector3(x,.54,z),.521,.48,DARK,true)
			wheel_rim_poses.append(Transform3D(crosswise,Vector3(x+side*.25,.54,z)))
			wheel_hub_poses.append(Transform3D(crosswise,Vector3(x+side*.30,.54,z)))
			var arch_center := Vector3(side*1.397,.54,z)
			for segment in range(6):
				var start_angle := deg_to_rad(-66.0 + segment*22.0)
				var end_angle := start_angle + ARCH_STEP
				var from := arch_center + Vector3(0,cos(start_angle),sin(start_angle))*ARCH_RADIUS
				var to := arch_center + Vector3(0,cos(end_angle),sin(end_angle))*ARCH_RADIUS
				var span := to-from
				guards.append(Transform3D(Basis(Vector3.RIGHT,-atan2(span.y,span.z)),(from+to)*.5))
			for step in range(28):
				for shoulder in [-1,1]:
					var angle: float = TAU*(step+.22*shoulder)/28.0
					var radial := Basis(Vector3.RIGHT,angle)
					var axis := radial*Basis(Vector3.UP,shoulder*.26)
					var at := Vector3(x+shoulder*.119,.54,z)+radial*Vector3.UP*.521
					treads.append(Transform3D(axis,at))
			for nut in range(10):
				var angle := TAU*nut/10.0
				nuts.append(Transform3D(Basis(Vector3.BACK,PI*.5),
					Vector3(x+side*.299,.54+cos(angle)*.203,z+sin(angle)*.203)))
	_axle_instances("Axle",.095,2.12,STEEL,axle_poses)
	_axle_instances("Axle center casting",.192,.38,Color("#4f595b"),axle_center_casting_poses)
	_axle_instances("Axle casting flange",.147,.044,STEEL,axle_casting_flange_poses)
	_axle_instances("Suspension lower pin",.031,.18,STEEL,suspension_lower_pin_poses)
	_axle_instances("Suspension piston rod",.031,.115,STEEL,suspension_piston_rod_poses)
	_axle_instances("Suspension cylinder",.067,.145,Color("#475458"),suspension_cylinder_poses)
	_axle_instances("Suspension cylinder collar",.073,.028,STEEL,suspension_cylinder_collar_poses)
	_axle_instances("Wheel rim",.31,.08,GOLD,wheel_rim_poses)
	_axle_instances("Wheel hub",.13,.07,STEEL,wheel_hub_poses)
	var shaft := _cylinder("Rear driveshaft tube",Vector3(0,.52,2.25),.061,.96,Color("#667277"))
	shaft.rotation.x = PI*.5
	for z in [1.80,2.72]:
		var yoke := _cylinder("Driveshaft yoke",Vector3(0,.52,z),.096,.118,DARK)
		yoke.rotation.x = PI*.5
		_cylinder("Driveshaft joint cap",Vector3(0,.52,z),.040,.202,STEEL,true)
		var collar := _cylinder("Driveshaft flange",Vector3(0,.52,z+signf(z-2.25)*.051),
			.104,.035,STEEL)
		collar.rotation.x = PI*.5
	for side in [-1,1]:
		var x := float(side)*1.13
		_box("Rear mudflap hanger",Vector3(.56,.075,.09),Vector3(x,.695,3.575),STEEL)
		_box("Rear mudflap rubber",Vector3(.52,.51,.040),Vector3(x,.416,3.588),Color("#252927"))
		for rib in range(5):
			_box("Rear mudflap rib",Vector3(.027,.39,.010),
				Vector3(x+(rib-2)*.091,.403,3.612),Color("#333835"))
	var guard := BoxMesh.new()
	guard.size = Vector3(.228,.060,2.0*ARCH_RADIUS*sin(ARCH_STEP*.5)+.018)
	guard.material = city._material(Color("#4a5457"),.7)
	_wheel_instances("Crane wheel arch guards",guard,guards)
	var lug := BoxMesh.new()
	lug.size = Vector3(.213,.043,.083)
	lug.material = city._material(Color("#303331"),.92)
	_wheel_instances("Crane tread blocks",lug,treads)
	var nut_mesh := CylinderMesh.new()
	nut_mesh.radial_segments = 6
	nut_mesh.rings = 0
	nut_mesh.height = .037
	nut_mesh.top_radius = .023
	nut_mesh.bottom_radius = .023
	nut_mesh.material = city._material(STEEL,.5)
	_wheel_instances("Crane wheel nuts",nut_mesh,nuts)

func _axle_instances(label: String, radius: float, length: float, color: Color, poses: Array[Transform3D]) -> void:
	var shape := _fitting(radius,length)
	shape.material = city._material(color,.45)
	_wheel_instances(label,shape,poses)

func _wheel_instances(label: String, mesh: Mesh, transforms: Array[Transform3D]) -> void:
	var pattern := MultiMesh.new()
	pattern.transform_format = MultiMesh.TRANSFORM_3D
	pattern.mesh = mesh
	pattern.instance_count = transforms.size()
	for index in transforms.size():
		pattern.set_instance_transform(index,transforms[index])
	var batch := MultiMeshInstance3D.new()
	batch.name = label
	batch.multimesh = pattern
	add_child(batch)

func _carrier_pane(shell: Node3D, label: String, size: Vector2, at: Vector3, yaw: float, glass: StandardMaterial3D) -> void:
	# Two-sided sheets share the same upper sun strip without overlapping transparent boxes.
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for row in [Vector2(0, .22), Vector2(.78, .22), Vector2(1, .40)]:
		for side in [-.5, .5]:
			surface.set_color(Color(1, 1, 1, row.y / .4))
			surface.set_normal(Vector3.FORWARD)
			surface.add_vertex(Vector3(side * size.x, (row.x - .5) * size.y, 0))
	for index in [0,1,2, 1,3,2, 2,3,4, 3,5,4]:
		surface.add_index(index)
	var pane := MeshInstance3D.new()
	pane.name = label
	pane.mesh = surface.commit()
	pane.material_override = glass
	pane.position = at
	pane.rotation.y = yaw
	shell.add_child(pane)

func _carrier_controls(shell: Node3D) -> void:
	# The road carrier stays parked while the separate upper station operates the crane.
	var centre := Vector3(-.71,1.68,-3.56)
	var tilt := Basis(Vector3.RIGHT, deg_to_rad(36))
	var wheel := TorusMesh.new()
	wheel.inner_radius = .174
	wheel.outer_radius = .208
	wheel.rings = 28
	wheel.ring_segments = 8
	var rim := MeshInstance3D.new()
	rim.mesh = wheel
	rim.transform = Transform3D(tilt, centre)
	rim.material_override = city._material(DARK, .72)
	shell.add_child(rim)
	_link("Steering column", centre - tilt.y * .28, centre, .064, DARK, shell)
	var hub := _cylinder("Steering hub", centre, .052, .063, DARK, false, shell)
	hub.basis = tilt
	for direction in [Vector3.LEFT, Vector3.RIGHT, Vector3.BACK]:
		_link("Steering spoke", centre, centre + tilt * direction * .19, .023, STEEL, shell)
	var cluster := _box("Instrument hood", Vector3(.43,.11,.21), Vector3(-.71,1.63,-3.89), DARK, shell)
	cluster.mesh = preload("res://vehicles/rounded_vehicle_panel.gd").build(cluster.mesh.size, .04)

func _carrier_frame() -> ArrayMesh:
	# Local to the original carrier centre at y = .92. The tread shoulders
	# reach x = ±.89 on the inside and y = 1.09 at the crown.
	var frame := SurfaceTool.new()
	frame.begin(Mesh.PRIMITIVE_TRIANGLES)
	var box := BoxMesh.new()
	box.size = Vector3(1.70,.49,8.35)
	frame.append_from(box,0,Transform3D(Basis.IDENTITY,Vector3(0,-.06,0)))
	box.size = Vector3(2.74,.12,8.35)
	frame.append_from(box,0,Transform3D(Basis.IDENTITY,Vector3(0,.245,0)))
	for side: float in [-1.0,1.0]:
		for span: Vector2 in [Vector2(-4.175,-3.53),Vector2(-.84,.92),Vector2(3.65,4.175)]:
			box.size = Vector3(.52,.49,span.y-span.x)
			frame.append_from(box,0,Transform3D(Basis.IDENTITY,Vector3(side*1.11,-.06,(span.x+span.y)*.5)))
	return frame.commit()

func _build_carrier_lockers() -> void:
	# The fixed deck sits below the slewing platform. Stop the end doors
	# short of the inner wheel guards, including the angled guard ends.
	var cases := SurfaceTool.new()
	var doors := SurfaceTool.new()
	var hardware := SurfaceTool.new()
	for batch: SurfaceTool in [cases, doors, hardware]:
		batch.begin(Mesh.PRIMITIVE_TRIANGLES)
	var box := BoxMesh.new()
	var hinge := CylinderMesh.new()
	hinge.top_radius = .016
	hinge.bottom_radius = .016
	hinge.height = .093
	hinge.radial_segments = 8
	hinge.rings = 0
	for side: float in [-1.0,1.0]:
		var edge := side*1.33
		box.size = Vector3(.11,.11,5.7)
		hardware.append_from(box,0,Transform3D(Basis.IDENTITY,Vector3(edge,1.26,.94)))
		box.size = Vector3(.34,.042,1.78)
		hardware.append_from(box,0,Transform3D(Basis.IDENTITY,Vector3(edge,1.303,.04)))
		# Raised grip bars on the service step.
		box.size = Vector3(.284,.012,.034)
		for index in 15:
			hardware.append_from(box,0,Transform3D(Basis.IDENTITY,Vector3(edge,1.33,.04+(index-7)*.118)))
		for z: float in [-.55,.04,.63]:
			box.size = Vector3(.066,.426,.584)
			cases.append_from(box,0,Transform3D(Basis.IDENTITY,Vector3(side*1.395,.976,z)))
			box.size = Vector3(.024,.372,.54)
			doors.append_from(box,0,Transform3D(Basis.IDENTITY,Vector3(side*1.439,.976,z)))
			box.size = Vector3(.009,.089,.147)
			cases.append_from(box,0,Transform3D(Basis.IDENTITY,Vector3(side*1.455,1.063,z)))
			box.size = Vector3(.022,.024,.098)
			hardware.append_from(box,0,Transform3D(Basis.IDENTITY,Vector3(side*1.47,1.069,z)))
			box.size = Vector3(.022,.037,.023)
			hardware.append_from(box,0,Transform3D(Basis.IDENTITY,Vector3(side*1.47,1.04,z)))
			for offset in [-.177,.177]:
				var pin := Transform3D(Basis(Vector3.RIGHT,PI*.5),Vector3(side*1.451,.793,z+offset))
				hardware.append_from(hinge,0,pin)
	var metal: StandardMaterial3D = city._material(Color("#a9b5b9"),.36)
	metal.metallic = .72
	cases.set_material(city._material(DARK,.81))
	doors.set_material(city._material(Color("#58676e"),.48))
	hardware.set_material(metal)
	var lockers := MeshInstance3D.new()
	lockers.name = "Carrier service deck"
	var mesh := cases.commit()
	doors.commit(mesh)
	hardware.commit(mesh)
	lockers.mesh = mesh
	add_child(lockers)

func _build_carrier_cab() -> void:
	var shell := Node3D.new()
	shell.name = "Carrier cab"
	add_child(shell)
	_box("Lower shell",Vector3(2.65,.46,1.43),Vector3(0,1.24,-3.39),GOLD,shell)
	_box("Roof",Vector3(2.65,.065,1.43),Vector3(0,2.1175,-3.39),GOLD,shell)
	_box("Rear bulkhead",Vector3(2.65,.615,.245),Vector3(0,1.7775,-2.7975),GOLD,shell)
	_box("Dashboard",Vector3(2.45,.115,.31),Vector3(0,1.522,-3.93),DARK,shell)
	var glass := StandardMaterial3D.new()
	glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glass.albedo_color = Color(.25,.48,.56,.40)
	glass.vertex_color_use_as_albedo = true
	glass.cull_mode = BaseMaterial3D.CULL_DISABLED
	glass.roughness = .16
	for side in [-1,1]:
		_box("Corner pillar",Vector3(.14,.615,.183),Vector3(side*1.255,1.7775,-4.0135),GOLD,shell)
		var back := _box("Seat back",Vector3(.50,.40,.115),Vector3(side*.71,1.67,-3.08),DARK,shell)
		back.mesh = preload("res://vehicles/rounded_vehicle_panel.gd").build(back.mesh.size, .046)
		var head := _box("Head restraint",Vector3(.30,.135,.11),Vector3(side*.71,1.93,-3.08),DARK,shell)
		head.mesh = preload("res://vehicles/rounded_vehicle_panel.gd").build(head.mesh.size, .046)
		for edge in [-1,1]:
			_box("Side seal",Vector3(.028,.045,1.08),Vector3(side*1.333,1.77+edge*.3225,-3.44),DARK,shell)
			_box("Vertical seal",Vector3(.028,.60,.05),Vector3(side*1.333,1.77,-3.44+edge*.515),DARK,shell)
		_carrier_pane(shell, "Cab side glazing", Vector2(.98,.60), Vector3(side*1.34,1.77,-3.44), -side*PI/2, glass)
		_box("Front seal",Vector3(2.46,.035,.059),Vector3(0,1.81+side*.3275,-4.119),DARK,shell)
		_box("Front pillar seal",Vector3(.035,.62,.059),Vector3(side*1.2125,1.81,-4.119),DARK,shell)
	_carrier_pane(shell, "Carrier windscreen", Vector2(2.39,.62), Vector3(0,1.81,-4.145), 0, glass)
	_carrier_controls(shell)
	_build_carrier_windscreen(shell)
	# Keep transparent panes separate for sorting.
	var batches := {}
	for part: MeshInstance3D in shell.get_children():
		if part.material_override == glass:
			part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			continue
		var finish := (part.get_active_material(0) as StandardMaterial3D).albedo_color
		if not batches.has(finish):
			var surface := SurfaceTool.new()
			surface.begin(Mesh.PRIMITIVE_TRIANGLES)
			batches[finish] = surface
		batches[finish].append_from(part.mesh,0,part.transform)
		part.free()
	for finish in batches:
		var batch := MeshInstance3D.new()
		batch.mesh = batches[finish].commit()
		var material: StandardMaterial3D = city._material(finish, .38 if finish == GOLD else .72)
		if finish == STEEL:
			material.metallic = .68
			material.roughness = .39
		batch.material_override = material
		shell.add_child(batch)

func _build_carrier_windscreen(shell: Node3D) -> void:
	for x in [-.84,-.10,.64]:
		var pivot := Vector3(x,1.523,-4.180)
		var spindle := _box("Wiper spindle cap",Vector3(.080,.072,.068),pivot,STEEL,shell)
		spindle.rotation.z = PI*.25
		var blade_joint := pivot+Vector3(.258,.128,-.023)
		_link("Windscreen wiper arm",pivot,blade_joint,.027,DARK,shell)
		_link("Windscreen wiper blade",blade_joint+Vector3(-.171,-.030,0),
			blade_joint+Vector3(.198,.035,0),.035,DARK,shell)
		# Bridge the blade frame to the outside of the glass.
		var lip := _box("Rubber blade edge", Vector3(.375,.012,.042),
			blade_joint+Vector3(.0135,.0025,.037),DARK,shell)
		lip.rotation.z = atan2(.065,.369)
	for x in [-.53,.21,.95]:
		var washer := Vector3(x,1.455,-4.180)
		_box("Washer jet mounting gasket",Vector3(.074,.035,.057),
			washer+Vector3.BACK*.050,DARK,shell)
		var housing := _box("Windscreen washer jet",Vector3(.080,.044,.058),washer,DARK,shell)
		housing.rotation.x = deg_to_rad(-22.0)
		for side in [-1,1]:
			_box("Washer nozzle outlet",Vector3(.010,.012,.007),
				washer+Vector3(side*.016,.010,-.031),STEEL,shell)

func _build_carrier_front() -> void:
	front_headlamp_finish = city._material(Color("#e6e5d7"),.35,true)
	_box("Front intake surround",Vector3(1.43,.31,.095),Vector3(0,1.224,-4.143),STEEL)
	_box("Front intake recess",Vector3(1.34,.244,.034),Vector3(0,1.224,-4.198),DARK)
	for row in range(4):
		_box("Grille louvre",Vector3(1.27,.022,.038),
			Vector3(0,1.144+row*.052,-4.218),Color("#65716d"))
	for side in [-1,1]:
		var edge := float(side)
		var center := Vector3(edge*1.03,1.225,-4.15)
		_box("Front lamp housing",Vector3(.51,.25,.108),center,DARK)
		_box("Headlamp reflector",Vector3(.298,.173,.035),
			center+Vector3(-edge*.052,0,-.071),STEEL)
		_box("Headlamp lens",Vector3(.263,.126,.023),
			center+Vector3(-edge*.055,0,-.093),Color("#e6e5d7")).material_override = front_headlamp_finish
		var beam := SpotLight3D.new()
		beam.name = "Crane front headlight"
		beam.position = center+Vector3(-edge*.055,0,-.121)
		beam.rotation.x = deg_to_rad(-12.0)
		beam.spot_range = 9.0
		beam.spot_angle = 24.0
		beam.light_color = Color("#fff1d2")
		add_child(beam)
		carrier_headlights.append(beam)
		_box("Front indicator lens",Vector3(.091,.126,.029),
			center+Vector3(edge*.167,0,-.075),Color("#c98232"))
		_box("Bumper towing eye mount",Vector3(.21,.105,.038),
			Vector3(edge*.81,.86,-4.284),STEEL)
		_box("Bumper towing eye opening",Vector3(.124,.051,.023),
			Vector3(edge*.81,.86,-4.306),DARK)
	_box("Crane front plate holder",Vector3(.55,.146,.020),Vector3(0,.86,-4.279),STEEL)
	_box("Crane front registration plate",Vector3(.516,.111,.008),
		Vector3(0,.859,-4.293),Color("#eceae0"))
	_box("Crane front plate blue band",Vector3(.045,.107,.005),
		Vector3(.233,.859,-4.299),BLUE_SIGN)
	var plate: Label3D = city._station_sign(REGISTRATION,Vector3(-.018,.858,-4.304),.00118,DARK,PI,self)
	plate.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED

func _build_carrier_details() -> void:
	rear_tail_finish = city._material(Color("#a62d2b"),.38,true)
	rear_tail_finish.emission = Color("#d52c25")
	for side in [-1,1]:
		var edge := float(side)
		_box("Cab window divider",Vector3(.043,.61,.039),Vector3(edge*1.365,1.77,-3.67),DARK)
		_box("Cab door handle recess",Vector3(.028,.10,.24),Vector3(edge*1.335,1.32,-3.06),DARK)
		_box("Cab door pull",Vector3(.043,.038,.16),Vector3(edge*1.356,1.32,-3.06),STEEL)
		for anchor in [-3.96,-3.56]:
			_link("Cab step stringer",Vector3(edge*1.41,.46,anchor),
				Vector3(edge*1.30,1.045,anchor),.065,DARK,self)
		for step in range(2):
			var height := .49+step*.245
			var width_pos := edge*(1.46-step*.07)
			_box("Cab access tread",Vector3(.34,.069,.45),Vector3(width_pos,height,-3.76),STEEL)
			for rib in range(4):
				_box("Cab step anti-slip rib",Vector3(.29,.012,.021),
					Vector3(width_pos,height+.033,-3.904+rib*.096),DARK)
		for height in [1.19,1.55]:
			_box("Cab grab rail standoff",Vector3(.123,.038,.057),
				Vector3(edge*1.37,height,-3.958),DARK)
		_cylinder("Cab grab rail",Vector3(edge*1.427,1.37,-3.958),.022,.40,STEEL)
		for height in [1.59,1.99]:
			_link("Mirror support arm",Vector3(edge*1.28,height,-3.95),
				Vector3(edge*1.57,height,-4.04),.048,DARK,self)
		_box("Carrier mirror housing",Vector3(.19,.42,.13),Vector3(edge*1.57,1.79,-4.04),DARK)
		_box("Carrier main mirror glass",Vector3(.153,.232,.021),Vector3(edge*1.57,1.852,-3.968),Color("#8da2a8"))
		var lower := _box("Carrier lower wide-angle mirror",Vector3(.153,.108,.022),
			Vector3(edge*1.57,1.669,-3.970),Color("#a1b7bb"))
		lower.rotation.x = deg_to_rad(13.0)
		var rear := Vector3(edge*1.03,.96,4.23)
		_box("Rear combination lamp housing",Vector3(.53,.19,.12),rear,DARK)
		_box("Rear red lens",Vector3(.26,.122,.025),rear+Vector3(edge*.091,0,.068),Color("#a62d2b")).material_override = rear_tail_finish
		_box("Rear amber lens",Vector3(.092,.122,.025),rear+Vector3(-edge*.096,0,.068),Color("#d7832b"))
		_box("Rear clear lens",Vector3(.069,.122,.025),rear+Vector3(-edge*.184,0,.068),Color("#d1cfb9"))
	_box("Rear carrier bumper",Vector3(2.74,.22,.21),Vector3(0,.64,4.17),DARK)
	for side in [-1,1]:
		var reflector := Vector3(side*.97,.64,4.282)
		_box("Rear bumper reflector backing",Vector3(.34,.094,.020),reflector,DARK)
		_box("Rear bumper reflector",Vector3(.302,.062,.010),
			reflector+Vector3.BACK*.012,Color("#bf302c"))
	_box("Crane rear plate holder",Vector3(.55,.146,.020),Vector3(0,.64,4.284),STEEL)
	rear_plate_finish = city._material(Color("#eceae0"),.56,true)
	rear_plate_lens_finish = city._material(Color("#dbd3bc"),.35,true)
	_box("Crane rear registration plate",Vector3(.516,.111,.008),
		Vector3(0,.639,4.298),Color("#eceae0")).material_override = rear_plate_finish
	for x in [-.185,.185]:
		_box("Crane plate lamp housing",Vector3(.105,.030,.046),
			Vector3(x,.709,4.307),DARK)
		_box("Crane plate lamp lens",Vector3(.071,.006,.029),
			Vector3(x,.692,4.313),Color("#dbd3bc")).material_override = rear_plate_lens_finish
	_box("Crane rear plate blue band",Vector3(.045,.107,.005),
		Vector3(-.233,.639,4.304),BLUE_SIGN)
	var plate: Label3D = city._station_sign(REGISTRATION,Vector3(.018,.638,4.309),.00118,DARK,0.0,self)
	plate.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED


func update_carrier_lights(night: float) -> void:
	front_headlamp_finish.emission_energy_multiplier = 1.1 * night
	for beam in carrier_headlights:
		beam.visible = night > .05
		beam.light_energy = 1.3 * night
	boom_work_light.visible = night > .05
	boom_work_light.light_energy = 4.0 * night
	boom_work_lens.emission_energy_multiplier = 2.4 * night
	rear_tail_finish.emission_energy_multiplier = .68 * night
	rear_plate_finish.emission_energy_multiplier = .38 * night
	rear_plate_lens_finish.emission_energy_multiplier = 1.15 * night


const BLUE_SIGN := Color("#286773")

func _solid(label: String, size: Vector3, at: Vector3, color: Color) -> void:
	city._make_roadside_solid(label,size,at,color,false,self)

func _box(label: String, size: Vector3, at: Vector3, color: Color, parent: Node3D = self) -> MeshInstance3D:
	return city._make_box(label,size,at,color,false,parent)

func _cylinder(label: String, at: Vector3, radius: float, length: float, color: Color, crosswise := false, parent: Node3D = self) -> MeshInstance3D:
	var shape := _fitting(radius,length)
	var part := MeshInstance3D.new()
	part.name = label
	part.mesh = shape
	part.material_override = city._material(color,.45)
	part.position = at
	part.rotation.z = PI*.5 if crosswise else 0.0
	parent.add_child(part,true)
	return part

func _link(label: String, a: Vector3, b: Vector3, width: float, color: Color, parent: Node3D) -> void:
	var part := _box(label,Vector3(width,width,a.distance_to(b)),(a+b)*.5,color,parent)
	part.basis = Basis.looking_at(a.direction_to(b))

# The pin bears against the inside of the eye in the direction of tension.
const SLING_JOINT := Vector3(0,.576,0)
const EYE_CENTER := Vector3(-1.21,.245,0)
const PIN_OFFSET := .026

func _sling_mesh() -> ArrayMesh:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var length := EYE_CENTER.distance_to(SLING_JOINT) - PIN_OFFSET
	var crosswise := Basis(Vector3.RIGHT, PI*.5)
	var part := CylinderMesh.new()
	part.rings = 0
	part.radial_segments = 12
	part.height = .092
	part.top_radius = .013
	part.bottom_radius = .013
	surface.append_from(part, 0, Transform3D(crosswise, Vector3.ZERO))
	# Rounded cheeks straddle the 33 mm eye stock and meet a tapered socket.
	for side in [-1,1]:
		var offset: Vector3 = Vector3.BACK * (.029 * side)
		part.height = .018
		part.top_radius = .021
		part.bottom_radius = .021
		surface.append_from(part, 0, Transform3D(crosswise, offset))
		var cheek := BoxMesh.new()
		cheek.size = Vector3(.042,.077,.018)
		surface.append_from(cheek, 0, Transform3D(Basis.IDENTITY, offset + Vector3.UP*.0385))
	part.height = .091
	part.bottom_radius = .039
	part.top_radius = .014
	surface.append_from(part, 0, Transform3D(Basis.IDENTITY, Vector3.UP*.1165))
	part.height = length - .162
	part.bottom_radius = .011
	part.top_radius = .011
	surface.append_from(part, 0, Transform3D(Basis.IDENTITY, Vector3.UP*(.162 + part.height*.5)))
	return surface.commit()

func _at_angle(angle: float) -> Vector3:
	return Vector3(sin(angle)*RADIUS,0,cos(angle)*RADIUS)

func at_console() -> bool:
	return city.walker.visible and not city.scooter.visible and not delivered \
		and city.walker.global_position.distance_to(to_global(CONSOLE)) < 1.6

func action() -> void:
	if not working:
		if at_console():
			working = true
			city.walking_velocity = Vector3.ZERO
			city._update_entry_button()
		return
	if delivered or absf(hook_height-CRADLE_HEIGHT) > .20:
		return
	if not attached and absf(swing-PICKUP_ANGLE) < .053:
		attached = true
		_contact(1.05)
	elif attached and absf(swing-DROP_ANGLE) < .053:
		attached = false
		delivered = true
		_contact(.75)
		city._reward_delivery(15)
		city.phone.record_delivery(HINT_DONE,"Mobile crane")
		city.phone.receive(HINT_DONE)
		city._save_checkpoint()
	_pose()

func move(control: Vector2, delta: float) -> void:
	if delivered:
		return
	var previous_height := hook_height
	var previous_angle := swing
	var angle := clampf(swing+clampf(control.x,-1,1)*delta*.52,-1.13,1.13)
	if not attached or hook_height >= 2.5:
		swing = angle
	var over_pad := minf(absf(swing-PICKUP_ANGLE),absf(swing-DROP_ANGLE)) < .055
	var lower_limit := 2.5 if attached and not over_pad else CRADLE_HEIGHT
	hook_height = clampf(hook_height-clampf(control.y,-1,1)*delta*1.65,lower_limit,6.6)
	_pose()
	if not is_equal_approx(previous_height, hook_height):
		if not winch:
			winch = _sound(turret, "Hoist", city.vehicle_audio.loop("res://audio/recovery_winch.wav"))
		winch.pitch_scale = (.86 if attached else 1.05) * (.9 if hook_height < previous_height else 1.0)
		winch.volume_db = -14.0 if attached else -18.0
		if not winch.playing:
			winch.play()
	elif winch and winch.playing:
		winch.stop()
	if not is_equal_approx(previous_angle, swing):
		if not hydraulics:
			hydraulics = _sound(turret, "Slew", city.vehicle_audio.loop("res://audio/excavator_hydraulics.wav"))
		hydraulics.pitch_scale = .82 if attached else .96
		if not hydraulics.playing:
			hydraulics.play()
	elif hydraulics and hydraulics.playing:
		hydraulics.stop()

func _sound(parent: Node3D, label: String, sample: AudioStream) -> AudioStreamPlayer3D:
	var source := AudioStreamPlayer3D.new()
	source.name = label
	source.bus = &"Engines"
	source.stream = sample
	source.volume_db = -17.0
	source.unit_size = 6.0
	source.max_distance = 32.0
	parent.add_child(source)
	return source

func _contact(pitch: float) -> void:
	if not coupling:
		coupling = _sound(hook, "Coupling", preload("res://audio/hook_contact.wav"))
	stop_sounds()
	coupling.pitch_scale = pitch
	coupling.play()

func stop_sounds() -> void:
	if winch:
		winch.stop()
	if hydraulics:
		hydraulics.stop()
	if coupling:
		coupling.stop()

func _pose() -> void:
	turret.rotation.y = swing
	hook.position = _at_angle(swing)+Vector3.UP*hook_height
	hook.rotation.y = swing
	for i in hoist_falls.size():
		var upper := HOIST_SHEAVE_EXIT if i == 0 else HOIST_DEAD_END
		var lower := HOOK_SHEAVE_CENTER + Vector3.RIGHT * HOOK_SHEAVE_RADIUS * (-1.0 if i == 0 else 1.0)
		var a := to_local(boom_tip.to_global(upper))
		var b := to_local(hook.to_global(lower))
		var fall := hoist_falls[i]
		var direction := a.direction_to(b)
		var across := direction.cross(Vector3.FORWARD).normalized()
		fall.position = (a+b)*.5
		fall.basis = Basis(across,direction,across.cross(direction)).scaled_local(Vector3(1,a.distance_to(b),1))
	beam_load.position = hook.position-Vector3.UP*.82 if attached else \
		_at_angle(DROP_ANGLE if delivered else PICKUP_ANGLE)+Vector3.UP*.40
	if master_link.visible != attached:
		master_link.visible = attached
		slings.visible = attached

func leave() -> void:
	stop_sounds()
	working = false
	cab_view = false
	if attached:
		attached = false
		swing = PICKUP_ANGLE
		hook_height = 3.8
		_pose()
	city._update_entry_button()

func restore(complete: bool) -> void:
	stop_sounds()
	working = false
	cab_view = false
	attached = false
	delivered = complete
	swing = DROP_ANGLE if complete else PICKUP_ANGLE
	hook_height = 3.8
	_pose()

func hint(controller: bool, tablet: bool) -> String:
	if not working:
		return tr(HINT_START) + (" · ✓" if tablet else " · A" if controller else " · " + tr("Space"))
	if delivered:
		return tr(HINT_DONE)
	var keys := "✓" if tablet else "A" if controller else tr("Space")
	return "%s\n%s · %s" % [tr(HINT_CARRY if attached else HINT_PICKUP),tr(CONTROLS),keys]
