extends Node3D

const CHASSIS := preload("res://vehicles/tipper.glb")
const STEEL := Color("#7b8588")
const DARK := Color("#293337")
const CHUTE_END := 2.505
const CHUTE_UNLOCK_PHASE := .16
const CHUTE_RAM_BASE := Vector3(-.34,1.08,3.76)
const CHUTE_RAM_EYE := Vector3(-.34,-.13,.93)
const CHUTE_RAM_BARREL_LENGTH := .57
const DRUM_TRACK_RADIUS := .87
const DRUM_ROLLER_RADIUS := .128

static var rear_plate_base: StandardMaterial3D

var drum := Node3D.new()
var drum_rollers: Array[Node3D] = []
var chute := Node3D.new()
var chute_latch := Node3D.new()
var chute_ram_barrel: MeshInstance3D
var chute_ram_rod: MeshInstance3D
var stream: MeshInstance3D
var falling_concrete: MeshInstance3D
var chute_work_light: SpotLight3D
var chute_work_lens: StandardMaterial3D
var rear_control_lenses: Array[StandardMaterial3D] = []
var wheels: Array[Node3D] = []
var reversing_lenses: Array[MeshInstance3D] = []
var reverse_glow: StandardMaterial3D

func build(city: Node3D, with_occupants := true) -> void:
	name = "ConcreteMixer"
	var chassis := CHASSIS.instantiate() as Node3D
	add_child(chassis)
	# The imported tipper faces +Z. The mixer rig faces -Z.
	chassis.rotation.y = PI
	_add_registration_plate(city, "front", Vector3(0,.84,-4.105), -1.0)
	preload("res://vehicles/construction_truck_cab.gd").build(city, self, chassis)
	_build_headlights(city, chassis)
	_build_windshield_wipers(city)
	_build_side_markers(city)
	for wheel: Node3D in chassis.find_children("Wheel*", "Node3D", true, false):
		if not wheel is MeshInstance3D:
			wheels.append(wheel)
	for lens: MeshInstance3D in chassis.find_children("Reversing lens*", "MeshInstance3D", true, false):
		reversing_lenses.append(lens)
	reverse_glow = city._material(Color("#f8f5e3"), .25, true)
	for part_name in ["TipBed", "TipRam"]:
		chassis.find_child(part_name, true, false).hide()
	# The mixer shares the tipper chassis, but has its own rear drum carrier.
	for pattern in ["Chassis tipping hinge*", "Tipping hinge pin retainer*"]:
		for hinge: MeshInstance3D in chassis.find_children(pattern, "MeshInstance3D", true, false):
			hinge.hide()
	if with_occupants:
		city._add_traffic_occupants(chassis, CHASSIS.resource_path)
	var axle := Node3D.new()
	add_child(axle)
	axle.position = Vector3(0, 2.65, 1.05)
	axle.rotation.x = PI / 2.0 - .22
	axle.add_child(drum)
	drum.name = "MixingDrum"
	var rings := [Vector2(-2.45,.54), Vector2(-2.13,1.12), Vector2(-1.23,1.24),
		Vector2(.15,1.24), Vector2(.42,1.20), Vector2(1.80,.63), Vector2(2.30,.54)]
	for i in range(rings.size() - 1):
		var lower: Vector2 = rings[i]
		var upper: Vector2 = rings[i+1]
		var section := CylinderMesh.new()
		section.bottom_radius = lower.y
		section.top_radius = upper.y
		section.height = upper.x - lower.x
		section.radial_segments = 32
		section.rings = 0
		section.cap_top = i < rings.size() - 2
		var shell := MeshInstance3D.new()
		shell.mesh = section
		shell.material_override = city._material(Color("#1a846b") if i in [2, 4] else Color("#eee9dc"), .36)
		shell.position.y = (lower.x + upper.x) * .5
		drum.add_child(shell)
	_build_drum_mouth(city)
	_build_drum_support(city,axle)
	_build_drum_drive(city,axle)
	for angle in [0.0, TAU / 3.0, TAU * 2.0 / 3.0]:
		var rib: MeshInstance3D = city._make_box("Drum access detail", Vector3(.24,.64,.042),
			Vector3(sin(angle),0,cos(angle)) * 1.23, Color("#1a846b"), false, drum)
		rib.rotation.y = angle
	for side in [-1, 1]:
		city._make_box("Drum carrier", Vector3(.20,1.9,.38), Vector3(side*.70,2.04,3.42), DARK, false, self)
	for i in range(9):
		var rung_height := 1.08+i*.28
		city._make_box("Rear ladder rung %d" % i, Vector3(.40,.035,.10), Vector3(.88,rung_height,3.80), STEEL, false, self)
		for rib in range(3):
			city._make_box("Rear ladder grip %d-%d" % [i,rib], Vector3(.34,.012,.013),
				Vector3(.88,rung_height+.0175,3.772+rib*.028), DARK.lightened(.32), false, self)
	for x in [.62, 1.16]:
		city._make_box("Service platform side frame %s" % x, Vector3(.04,.10,.72), Vector3(x,3.36,3.65), DARK, false, self)
	for z in [3.31, 3.99]:
		city._make_box("Service platform end frame %s" % z, Vector3(.50,.10,.04), Vector3(.89,3.36,z), STEEL, false, self)
	for slat in range(10):
		city._make_box("Service platform tread %s" % slat, Vector3(.50,.035,.026),
			Vector3(.89,3.3925,3.37+slat*.062), STEEL, false, self)
	for x in [.76, 1.02]:
		city._make_box("Service platform underside rail %s" % x, Vector3(.033,.048,.64),
			Vector3(x,3.351,3.65), DARK, false, self)
	# The folded toe boards cover the tread ends while leaving the ladder opening clear.
	for side in [-1.0,1.0]:
		var edge: float = .89+side*.27
		city._make_box("Service platform toe board %s" % side,Vector3(.025,.073,.656),
			Vector3(edge,3.439,3.65),STEEL,false,self)
		city._make_box("Service platform toe board return %s" % side,Vector3(.045,.018,.656),
			Vector3(edge-side*.022,3.416,3.65),STEEL,false,self)
		for z in [3.39,3.65,3.91]:
			_add_cylinder(city,"Service platform toe board fastener",
				Vector3(edge+side*.016,3.427,z),.010,.010,Vector3.FORWARD,DARK)
	var rail_finish: StandardMaterial3D = city._material(STEEL, .38)
	rail_finish.metallic = .55
	for x in [.70, 1.06]:
		var rail := PackedVector3Array([
			Vector3(x,1.00,3.80), Vector3(x,3.79,3.80),
			Vector3(x,3.86,3.78), Vector3(x,3.91,3.70),
			Vector3(x,3.93,3.43), Vector3(x,3.93,3.31),
		])
		for segment in range(rail.size() - 1):
			_add_ladder_tube(rail[segment], rail[segment + 1], rail_finish)
		for point in [rail[2], rail[3], rail[4], rail[5]]:
			var cap := MeshInstance3D.new()
			var mesh := SphereMesh.new()
			mesh.radius = .026
			mesh.height = .052
			mesh.radial_segments = 12
			mesh.rings = 6
			cap.mesh = mesh
			cap.material_override = rail_finish
			cap.position = point
			add_child(cap)
		for height in [1.16, 2.92]:
			city._make_box("Ladder spacer %s %s" % [x,height], Vector3(.075,.075,.24),
				Vector3(x,height,3.69), DARK, false, self)
		city._make_box("Upper handrail stay %s" % x, Vector3(.041,.54,.043),
			Vector3(x,3.66,3.31), STEEL, false, self)
	_build_rear_controls(city)
	_build_washdown_gear(city)
	var hopper_mesh := CylinderMesh.new()
	hopper_mesh.top_radius = .51
	hopper_mesh.bottom_radius = .25
	hopper_mesh.height = .58
	hopper_mesh.radial_segments = 8
	hopper_mesh.cap_top = false
	hopper_mesh.cap_bottom = false
	var hopper := MeshInstance3D.new()
	hopper.mesh = hopper_mesh
	hopper.material_override = city._material(DARK)
	hopper.position = Vector3(0,3.24,3.54)
	hopper.name = "Charging hopper"
	add_child(hopper)
	var liner := MeshInstance3D.new()
	liner.name = "Charging hopper wear liner"
	var inner := hopper_mesh.duplicate() as CylinderMesh
	inner.top_radius = .483
	inner.bottom_radius = .225
	inner.cap_bottom = true
	liner.mesh = inner
	liner.material_override = city._material(Color("#646b69"), .76)
	liner.material_override.cull_mode = BaseMaterial3D.CULL_DISABLED
	hopper.add_child(liner)
	for edge in range(8):
		var angle := TAU * (edge + .5) / 8.0
		var radius := .498 * cos(PI / 8.0)
		var lip: MeshInstance3D = city._make_box("Hopper lip %d" % edge, Vector3(.389,.035,.041),
			Vector3(sin(angle)*radius,.285,cos(angle)*radius), STEEL, false, hopper)
		lip.rotation.y = angle
	for edge in [0,2,4,6]:
		var angle := TAU*(float(edge)+.5)/8.0
		var radial := Vector3(sin(angle),0,cos(angle))
		var low := radial*.279+Vector3.DOWN*.225
		var high := radial*.464+Vector3.UP*.226
		var gusset: MeshInstance3D = city._make_box("Charging hopper stiffener",
			Vector3(.057,low.distance_to(high),.043), (low+high)*.5, DARK.lightened(.18), false, hopper)
		gusset.basis = Basis(Vector3.UP,angle) * Basis(Vector3.RIGHT,atan2(.185,.451))
		var clamp: MeshInstance3D = city._make_box("Hopper lip clamp",
			Vector3(.104,.09,.056), radial*.466+Vector3.UP*.225, STEEL, false, hopper)
		clamp.rotation.y = angle
		for side in [-1,1]:
			var bolt: MeshInstance3D = city._make_box("Hopper clamp bolt",
				Vector3(.023,.026,.018), Vector3(side*.027,.001,.031), DARK, false, clamp)
			bolt.rotation.z = PI/6
	add_child(chute)
	chute.position = Vector3(0,2.68,3.65)
	_build_discharge_trough(city)
	city._make_box("Chute ram frame bracket", Vector3(.28,.20,.11),
		CHUTE_RAM_BASE - Vector3(0,0,.12), DARK, false, self)
	city._make_box("Chute ram moving bracket", Vector3(.26,.20,.14),
		CHUTE_RAM_EYE + Vector3(.09,.057,0), STEEL, false, chute)
	chute_ram_barrel = _add_cylinder(city, "Chute hydraulic cylinder", Vector3.ZERO,
		.069, CHUTE_RAM_BARREL_LENGTH, Vector3.ZERO, DARK)
	chute_ram_rod = _add_cylinder(city, "Chute hydraulic piston", Vector3.ZERO,
		.032, 1.0, Vector3.ZERO, Color("#c3cdd1"))
	chute_ram_rod.material_override.metallic = .58
	_build_chute_ram_pins(city)
	_pose_chute_ram()
	chute_latch.name = "Chute travel latch"
	chute_latch.position = Vector3(-.40,.84,3.97)
	add_child(chute_latch)
	city._make_box("Travel latch mounting plate", Vector3(.13,.23,.32),
		Vector3(-.40,.78,3.82), DARK, false, self)
	city._make_box("Travel latch locking arm", Vector3(.21,.055,.065),
		Vector3(.09,0,0), STEEL, false, chute_latch)
	city._make_box("Travel latch hook", Vector3(.052,.11,.069),
		Vector3(.19,.034,0), STEEL, false, chute_latch)
	city._make_box("Travel latch handle", Vector3(.13,.051,.077),
		Vector3(-.055,.023,0), Color("#e5ae46"), false, chute_latch)
	city._make_box("Underrun bar", Vector3(2.34,.13,.14), Vector3(0,.58,4.17), STEEL, false, self)
	for side in [-1,1]:
		var reflector_center := Vector3(side*.72,.58,4.244)
		city._make_box("Underrun reflector housing %s" % side, Vector3(.74,.079,.014),
			reflector_center, DARK, false, self)
		var lens: MeshInstance3D = city._make_box("Underrun red reflector %s" % side, Vector3(.68,.050,.009),
			reflector_center+Vector3.BACK*.009, Color("#b22129"), false, self)
		lens.material_override = city._material(Color("#b22129"), .32)
		for edge in [-1,1]:
			_add_cylinder(city, "Underrun reflector fastener", reflector_center+Vector3(edge*.352,0,.009),
				.008,.008,Vector3.RIGHT,STEEL)
	_add_registration_plate(city, "rear", Vector3(0,.58,4.245), 1.0)
	_build_chute_work_light(city)
	_build_stowed_extension(city)
	stream = city._make_box("Wet concrete stream", Vector3(.24,.053,2.46), Vector3(0,.0455,1.28),
		Color("#99958b"), false, chute)
	falling_concrete = city._make_box("Concrete falling into formwork", Vector3(.17,1,.19),
		Vector3.ZERO, Color("#99958b"), false, self)
	if is_inside_tree():
		_prepare_hardware_instances()
	else:
		_prepare_hardware_instances.call_deferred()

func _prepare_hardware_instances() -> void:
	if is_inside_tree():
		set_meta("hardware_instance_counts", preload("res://scripts/mixer_hardware_instances.gd").build(self))

func _build_discharge_trough(city: Node3D) -> void:
	# A folded return along each rim stiffens the formed steel trough.
	var half := PackedVector2Array([
		Vector2(.134,-.044), Vector2(.179,-.037),
		Vector2(.213,-.013), Vector2(.235,.035), Vector2(.256,.148),
		Vector2(.267,.152), Vector2(.269,.170), Vector2(.260,.182),
		Vector2(.232,.180), Vector2(.223,.173), Vector2(.204,.071),
		Vector2(.184,.036), Vector2(.151,.022), Vector2(.119,.019),
	])
	var profile := half.duplicate()
	for index in range(half.size() - 1, -1, -1):
		profile.append(half[index] * Vector2(-1,1))
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for z in [-.045, CHUTE_END]:
		for point in profile:
			surface.set_uv(Vector2(point.x, z))
			surface.add_vertex(Vector3(point.x, point.y, z))
	for index in profile.size():
		var next := (index + 1) % profile.size()
		var far := index + profile.size()
		var far_next := next + profile.size()
		for vertex in [index, far, next, next, far, far_next]:
			surface.add_index(vertex)
	var cap := Geometry2D.triangulate_polygon(profile)
	assert(cap.size() == (profile.size() - 2) * 3)
	for end in 2:
		var z := -.045 if end == 0 else CHUTE_END
		var first := profile.size() * (2 + end)
		surface.set_smooth_group(-1)
		for point in profile:
			surface.set_uv(point)
			surface.add_vertex(Vector3(point.x, point.y, z))
		for triangle in range(0, cap.size(), 3):
			surface.add_index(first + cap[triangle])
			surface.add_index(first + cap[triangle + (1 if end == 0 else 2)])
			surface.add_index(first + cap[triangle + (2 if end == 0 else 1)])
	surface.generate_normals()
	var trough := MeshInstance3D.new()
	trough.name = "Formed mixer discharge trough"
	trough.mesh = surface.commit()
	trough.material_override = city._material(STEEL, .53, false, "brushed")
	trough.material_override.metallic = .37
	chute.add_child(trough)
	for z in [.45, 1.53, 2.26]:
		city._make_box("Chute underside cross brace", Vector3(.30,.051,.056),
			Vector3(0,-.059,z), DARK, false, chute)


func _build_stowed_extension(city: Node3D) -> void:
	var extension := Node3D.new()
	extension.name = "Stowed mixer chute extension"
	add_child(extension)
	extension.position = Vector3(-.96,1.435,2.38)
	city._make_box("Extension trough floor",Vector3(.28,.034,1.06),
		Vector3.ZERO,DARK,false,extension)
	for side in [-1,1]:
		var liner: MeshInstance3D = city._make_box("Extension trough flank",Vector3(.033,.15,1.06),
			Vector3(side*.158,.052,0),DARK,false,extension)
		liner.rotation.z = -side*.36
		city._make_box("Extension edge rail",Vector3(.043,.037,1.10),
			Vector3(side*.187,.129,0),STEEL,false,extension)
	for end: int in [-1,1]:
		city._make_box("Extension rack cradle",Vector3(.49,.049,.072),
			Vector3(.069,-.041,end*.391),STEEL,false,extension)
		city._make_box("Extension rack retainer",Vector3(.042,.19,.071),
			Vector3(-.207,.034,end*.391),DARK,false,extension)
		city._make_box("Extension rack chassis stay",Vector3(.067,.27,.078),
			Vector3(.26,-.134,end*.391),DARK,false,extension)
		city._make_box("Extension locking pin grip",Vector3(.093,.035,.038),
			Vector3(-.205,.139,end*.391),Color("#dbab4c"),false,extension)

func _build_chute_work_light(city: Node3D) -> void:
	var at := Vector3(-.72,2.52,3.75)
	var lamp := Node3D.new()
	lamp.name = "Chute work lamp"
	add_child(lamp)
	lamp.position = at
	lamp.basis = Basis.looking_at(at-Vector3(0,.84,5.8))
	city._make_box("Chute work lamp stay",Vector3(.09,.086,.36),
		Vector3(-.72,2.48,3.58),STEEL,false,self)
	city._make_box("Chute work lamp housing",Vector3(.174,.132,.095),
		Vector3.ZERO,DARK,false,lamp)
	chute_work_lens = city._material(Color("#dbe2dd"),.36,true)
	chute_work_lens.emission = Color("#ffeac9")
	chute_work_lens.emission_energy_multiplier = 0.0
	for x in [-.034,.034]:
		var optic: MeshInstance3D = city._make_box("Chute work lamp optic",Vector3(.055,.078,.012),
			Vector3(x,0,.052),Color("#dbe2dd"),false,lamp)
		optic.material_override = chute_work_lens
	chute_work_light = SpotLight3D.new()
	chute_work_light.name = "Chute work beam"
	chute_work_light.position.z = .071
	chute_work_light.rotation.y = PI
	chute_work_light.spot_range = 5.2
	chute_work_light.spot_angle = 31.0
	chute_work_light.light_color = Color("#ffeac9")
	chute_work_light.light_energy = 1.25
	chute_work_light.hide()
	lamp.add_child(chute_work_light)

func _build_side_markers(city: Node3D) -> void:
	if city.mixer_side_marker_finish == null:
		var finish: StandardMaterial3D = city._material(Color("#a6561d"),.37,true)
		finish.emission = Color("#ff9d26")
		finish.emission_energy_multiplier = 3.0*maxf(city.last_night,0)
		city.mixer_side_marker_finish = finish
		city.traffic_running_lenses.append(finish)
	for side in [-1,1]:
		for z in [-1.22,.10]:
			var at := Vector3(side*1.193,.72,z)
			city._make_box("Mixer side marker housing",Vector3(.028,.075,.144),
				at,DARK,false,self)
			var lens: MeshInstance3D = city._make_box("Mixer side marker lens %s %s" % [side,z],
				Vector3(.011,.045,.099),at+Vector3.RIGHT*side*.018,
				Color("#c47124"),false,self)
			lens.material_override = city.mixer_side_marker_finish
			for offset in [-.061,.061]:
				_add_cylinder(city,"Mixer side marker screw",at+Vector3(side*.016,0,offset),
					.006,.007,Vector3.RIGHT,STEEL)

func _build_windshield_wipers(city: Node3D) -> void:
	var rubber: StandardMaterial3D = city._material(Color("#131b1c"), .74)
	var steel: StandardMaterial3D = city._material(DARK, .46)
	for x in [-.79,.16]:
		var spindle := Vector3(x,2.184,-3.948)
		_add_cylinder(city, "Mixer wiper spindle", spindle, .034,.028,Vector3.RIGHT,DARK)
		var pivot := Node3D.new()
		pivot.name = "Mixer wiper pivot"
		pivot.position = spindle
		add_child(pivot, true)
		var joint := Vector3(.35,.114,-.013)
		city._tube_between(pivot, Vector3.FORWARD*.017, joint, .016, steel)
		var start := joint + Vector3(-.25,-.035,.010)
		var end := joint + Vector3(.27,.048,.018)
		city._tube_between(pivot, start, end, .018, rubber)

func _build_headlights(city: Node3D, chassis: Node3D) -> void:
	for lens: MeshInstance3D in chassis.find_children("Projector headlight*", "MeshInstance3D", true, false):
		lens.hide()
	for side in [-1,1]:
		var center := Vector3(side*.97,1.19,-3.987)
		city._make_box("Mixer headlamp housing", Vector3(.308,.334,.067), center, DARK, false, self)
		city._make_box("Mixer headlamp reflector panel", Vector3(.265,.272,.024),
			center + Vector3.FORWARD*.038, Color("#6a7475"), false, self)
		var main := center + Vector3(-side*.044,.045,-.053)
		_add_cylinder(city, "Mixer headlamp reflector ring", main, .075,.018,Vector3.RIGHT,STEEL)
		var lens := _add_cylinder(city, "Mixer headlamp outer lens", main + Vector3.FORWARD*.012,
			.055,.013,Vector3.RIGHT,Color("#d1dad5"))
		lens.mesh.material = lens.material_override
		lens.material_override = null
		_add_cylinder(city, "Mixer secondary headlamp lens", center + Vector3(side*.076,.035,-.054),
			.037,.018,Vector3.RIGHT,Color("#b7c3c0"))
		city._make_box("Mixer headlamp lower light guide", Vector3(.206,.017,.013),
			center + Vector3(0,-.091,-.056), Color("#e1e6d9"), false, self)

func add_traffic_headlights(city: Node3D) -> void:
	var color := Color("#fff0d9")
	var night := maxf(city.last_night, 0)
	for lens: MeshInstance3D in find_children("Mixer headlamp outer lens*", "MeshInstance3D", false, false):
		var finish := lens.get_active_material(0).duplicate() as StandardMaterial3D
		finish.emission_enabled = true
		finish.emission = color
		finish.emission_energy_multiplier = 3.0 * night
		lens.set_surface_override_material(0, finish)
		city.traffic_running_lenses.append(finish)
		var beam := SpotLight3D.new()
		beam.name = "Mixer traffic headlight"
		beam.position = lens.position + Vector3.FORWARD * .035
		beam.rotation.x = deg_to_rad(-7.0)
		beam.spot_range = 28.0
		beam.spot_angle = 26.0
		beam.light_color = color
		beam.visible = night > .05
		beam.light_energy = 2.8 * night
		add_child(beam, true)
		city.traffic_headlights.append(beam)

func _add_registration_plate(city: Node3D, end: String, center: Vector3, direction: float) -> void:
	var outward := Vector3.BACK * direction
	var face := center + outward * .012 + Vector3.DOWN * .002
	city._make_box("Mixer %s plate holder" % end, Vector3(.535,.128,.018), center, DARK, false, self)
	var plate: MeshInstance3D = city._make_box("Mixer %s registration plate" % end,
		Vector3(.51,.105,.009), face, Color("#e6ebe7"), false, self)
	city._make_box("Mixer %s plate blue band" % end, Vector3(.045,.100,.003),
		face + outward * .006 + Vector3.LEFT * .23 * direction, Color("#164d9f"), false, self)
	var plate_text: Label3D = city._station_sign("SJO 605",
		face + outward * .007 + Vector3.RIGHT * .018 * direction,
		.00115, DARK, 0.0 if direction > 0 else PI, self)
	plate_text.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	if end != "rear":
		return
	if rear_plate_base == null:
		rear_plate_base = plate.material_override as StandardMaterial3D
	plate.mesh = plate.mesh.duplicate()
	(plate.mesh as BoxMesh).material = rear_plate_base
	for side in [-1,1]:
		var housing := center+Vector3(side*.177,.080,.014)
		city._make_box("Mixer plate lamp housing %s" % side,Vector3(.095,.045,.059),
			housing,DARK,false,self)
		city._make_box("Mixer plate lamp diffuser %s" % side,Vector3(.071,.006,.034),
			housing+Vector3(0,-.024,.009),Color("#fff1d1"),false,self)
		var beam := SpotLight3D.new()
		beam.name = "Mixer plate spotlight"
		beam.position = housing+Vector3(0,-.031,.055)
		var aim := face+Vector3(side*.12,0,.022)
		beam.basis = Basis.looking_at(aim-beam.position)
		beam.spot_range = .19
		beam.spot_angle = 52.0
		beam.light_color = Color("#fff1d1")
		beam.light_energy = .35*maxf(city.last_night,0.0)
		add_child(beam,true)
		beam.add_to_group("rear_plate_spotlights")
	city._fit_rear_plate_lamps(self,false,plate.name,false,"Mixer plate lamp diffuser*")

func _build_drum_drive(city: Node3D, axle: Node3D) -> void:
	var drive_finish: StandardMaterial3D = city._material(Color("#596969"),.48)
	var flange_finish: StandardMaterial3D = city._material(STEEL,.38)
	for part in [
		["Drum drive housing",-2.54,.34,.28,drive_finish],
		["Drum drive flange",-2.438,.448,.064,flange_finish],
	]:
		var radius: float = part[2]
		var profile := CylinderMesh.new()
		profile.top_radius = radius
		profile.bottom_radius = radius
		profile.height = part[3]
		profile.radial_segments = 24
		var housing := MeshInstance3D.new()
		housing.name = part[0]
		housing.mesh = profile
		housing.position.y = part[1]
		housing.material_override = part[4]
		axle.add_child(housing)
	for fastener in range(8):
		var angle := TAU*fastener/8.0
		var bolt := Vector3(.394*cos(angle),-2.472,.394*sin(angle))
		city._tube_between(axle,bolt,bolt-Vector3.UP*.021,.021,flange_finish)
	var drive_center := axle.transform * Vector3(0,-2.53,0)
	city._make_box("Drum drive mounting saddle",Vector3(.66,.65,.36),
		drive_center+Vector3.DOWN*.49,DARK,false,self)
	city._make_box("Drum drive mounting foot",Vector3(.79,.069,.48),
		drive_center+Vector3.DOWN*.802,STEEL,false,self)

func _build_drum_support(city: Node3D, axle: Node3D) -> void:
	var steel_finish: StandardMaterial3D = city._material(STEEL,.34)
	steel_finish.metallic = .54
	var tread_finish := city._material(Color("#aeb6b7"),.29).duplicate() as StandardMaterial3D
	tread_finish.metallic = .66
	var track_mesh := CylinderMesh.new()
	track_mesh.top_radius = DRUM_TRACK_RADIUS
	track_mesh.bottom_radius = DRUM_TRACK_RADIUS
	track_mesh.height = .19
	track_mesh.radial_segments = 48
	var track := MeshInstance3D.new()
	track.name = "Mixing drum support track"
	track.mesh = track_mesh
	track.material_override = tread_finish
	track.position.y = 1.35
	drum.add_child(track)
	for offset in [-.10,.10]:
		var shoulder := _add_cylinder(city,"Drum race shoulder",Vector3(0,1.35+offset,0),
			DRUM_TRACK_RADIUS-.023,.028,Vector3.ZERO,STEEL,drum)
		shoulder.material_override = steel_finish

	for side in [-1,1]:
		var roller_center := Vector3(side*.58,1.35,.807)
		var roller := _add_cylinder(city,"Mixing drum support roller",roller_center,
			DRUM_ROLLER_RADIUS,.17,Vector3.ZERO,STEEL,axle)
		roller.material_override = tread_finish
		drum_rollers.append(roller)
		for offset in [-.073,.073]:
			var seam := _add_cylinder(city,"Roller machined edge",Vector3(0,offset,0),
				DRUM_ROLLER_RADIUS+.001,.012,Vector3.ZERO,DARK,roller)
			seam.material_override = steel_finish
		_add_cylinder(city,"Roller spindle",Vector3.ZERO,.056,.44,Vector3.ZERO,STEEL,roller)
		for end: int in [-1,1]:
			var bearing_center := roller_center + Vector3.UP*end*.151
			var bearing := _add_cylinder(city,"Drum roller bearing housing",bearing_center,
				.108,.118,Vector3.ZERO,DARK,axle)
			for angle in [PI*.25, PI*.75, PI*1.25, PI*1.75]:
				var bolt := Vector3(cos(angle)*.078, end*.061, sin(angle)*.078)
				_add_cylinder(city,"Roller bearing cover bolt",bolt,.013,.012,Vector3.ZERO,STEEL,bearing)
			city._make_box("Drum roller saddle",Vector3(.263,.093,.106),
				axle.transform * bearing_center + Vector3.DOWN*.144,DARK,false,self)
		var at := axle.transform * roller_center
		city._make_box("Drum roller pedestal",Vector3(.228,.73,.32),
			at+Vector3(0,-.50,.07),DARK,false,self)

func _build_drum_mouth(city: Node3D) -> void:
	var rim := MeshInstance3D.new()
	rim.name = "Drum discharge rim"
	var lip := TorusMesh.new()
	lip.inner_radius = .432
	lip.outer_radius = .552
	lip.rings = 32
	lip.ring_segments = 12
	rim.mesh = lip
	rim.material_override = city._material(Color("#899594"), .40)
	rim.material_override.metallic = .45
	rim.position.y = 2.30
	drum.add_child(rim)

	var lining := MeshInstance3D.new()
	lining.name = "Recessed drum throat"
	var throat := CylinderMesh.new()
	throat.top_radius = .445
	throat.bottom_radius = .355
	throat.height = .30
	throat.radial_segments = 32
	throat.rings = 0
	throat.cap_top = false
	lining.mesh = throat
	lining.material_override = city._material(Color("#313938"), .76)
	lining.material_override.cull_mode = BaseMaterial3D.CULL_DISABLED
	lining.position.y = 2.15
	drum.add_child(lining)

func _build_washdown_gear(city: Node3D) -> void:
	var tank_center := Vector3(1.01,1.63,-.82)
	_add_cylinder(city, "Wash-water tank", tank_center, .23, .84, Vector3.RIGHT, Color("#c2c9c9"))
	for offset in [-.25,.25]:
		_add_cylinder(city, "Tank retaining band", tank_center + Vector3(0,0,offset),
			.237, .047, Vector3.RIGHT, DARK)
		city._make_box("Tank cradle %s" % offset, Vector3(.38,.13,.10),
			tank_center + Vector3(-.06,-.26,offset), DARK, false, self)
		city._make_box("Tank band clamp %s" % offset, Vector3(.08,.065,.09),
			tank_center + Vector3(.174,-.17,offset), STEEL, false, self)
		for bolt_offset in [-.028,.028]:
			_add_cylinder(city, "Tank band fastener", tank_center + Vector3(.219,-.17,offset+bolt_offset),
				.014, .014, Vector3.BACK, DARK)
	var filler := tank_center + Vector3(.06,0,-.24)
	_add_cylinder(city, "Tank filler neck", filler + Vector3.UP*.23, .052, .08, Vector3.ZERO, STEEL)
	_add_cylinder(city, "Tank filler cap", filler + Vector3.UP*.281,
		.068, .034, Vector3.ZERO, DARK)
	var reel_center := Vector3(1.08,1.48,-.02)
	city._make_box("Hose reel mounting plate", Vector3(.095,.37,.43),
		reel_center - Vector3(.10,0,0), DARK, false, self)
	for offset in [.015,.17]:
		_add_cylinder(city, "Hose reel flange", reel_center + Vector3(offset,0,0),
			.183, .026, Vector3.BACK, Color("#e5ae46"))
	for turn in range(4):
		var coil := MeshInstance3D.new()
		coil.name = "Wash hose coil"
		var mesh := TorusMesh.new()
		mesh.inner_radius = .115
		mesh.outer_radius = .153
		mesh.rings = 24
		mesh.ring_segments = 8
		coil.mesh = mesh
		coil.material_override = city._material(Color("#232c30"))
		coil.position = reel_center + Vector3(.042 + turn*.032,0,0)
		coil.rotation.z = PI*.5
		add_child(coil, true)
	_add_cylinder(city, "Reel hub", reel_center + Vector3(.19,0,0),
		.048, .041, Vector3.BACK, DARK)
	city._make_box("Reel crank arm", Vector3(.028,.115,.025),
		reel_center + Vector3(.209,.056,0), DARK, false, self)
	_add_cylinder(city, "Reel crank grip", reel_center + Vector3(.234,.108,0),
		.021, .062, Vector3.BACK, DARK)

	_add_cylinder(city, "Wash-water outlet", Vector3(1.11,1.58,-.38),
		.042,.065,Vector3.RIGHT,STEEL)
	_add_cylinder(city, "Wash-water shutoff valve", Vector3(1.11,1.58,-.326),
		.033,.056,Vector3.RIGHT,Color("#b19a65"))
	city._make_box("Wash-water valve lever", Vector3(.089,.018,.028),
		Vector3(1.139,1.62,-.326), Color("#c44833"), false, self)
	var feed_path := PackedVector3Array([
		Vector3(1.11,1.58,-.31), Vector3(1.11,1.58,-.272),
		Vector3(1.088,1.548,-.232), Vector3(1.061,1.509,-.18),
		Vector3(1.061,1.48,-.02), Vector3(1.101,1.48,-.02),
	])
	for index in range(feed_path.size()-1):
		var start := feed_path[index]
		var finish := feed_path[index+1]
		var hose := _add_cylinder(city, "Wash-water feed hose %d" % index,
			(start+finish)*.5,.018,start.distance_to(finish)+.012,Vector3.ZERO,DARK)
		hose.quaternion = Quaternion(Vector3.UP,start.direction_to(finish))
	_build_stowed_wash_lance(city, reel_center)

func _build_stowed_wash_lance(city: Node3D, reel_center: Vector3) -> void:
	var assembly := Node3D.new()
	assembly.name = "Stowed wash lance"
	assembly.position = reel_center
	add_child(assembly)
	var hose := city._material(Color("#242d31"), .81) as StandardMaterial3D
	var handle := city._material(Color("#323b3e"), .68) as StandardMaterial3D
	var tube := city._material(Color("#aeb9bc"), .38) as StandardMaterial3D
	tube.metallic = .62
	var grip := Vector3(.149,.055,.269)
	city._make_box("Wash lance holder mounting arm", Vector3(.160,.038,.171),
		Vector3(.005,.041,.199), DARK, false, assembly)
	city._make_box("Wash lance holder collar", Vector3(.088,.035,.075),
		Vector3(.108,.041,.269), STEEL, false, assembly)
	city._tube_between(assembly, grip - Vector3.UP * .061, grip + Vector3.UP * .059, .024, handle)
	city._tube_between(assembly, grip + Vector3.UP * .05, grip + Vector3.UP * .247, .010, tube)
	city._tube_between(assembly, grip + Vector3.UP * .247,
		grip + Vector3(.028,.280,.012), .010, tube)
	city._tube_between(assembly, grip + Vector3(.026,.277,.011),
		grip + Vector3(.043,.301,.017), .016, handle)
	city._make_box("Wash lance trigger", Vector3(.022,.048,.011),
		grip + Vector3(.025,.002,.013), Color("#e5ae46"), false, assembly)
	city._tube_between(assembly, grip - Vector3.UP * .080, grip - Vector3.UP * .055, .019, tube)
	var path := PackedVector3Array([
		Vector3(.137,-.003,.135), Vector3(.137,-.064,.154),
		Vector3(.144,-.117,.194), Vector3(.149,-.124,.239),
		Vector3(.149,-.101,.266), grip - Vector3.UP * .077,
	])
	for index in path.size() - 1:
		city._tube_between(assembly, path[index], path[index + 1], .016, hose)

func _build_rear_controls(city: Node3D) -> void:
	var center := Vector3(-.91,1.88,3.64)
	city._make_box("Mixer control mounting bracket", Vector3(.21,.17,.13),
		center + Vector3(.10,0,-.08), STEEL, false, self)
	city._make_box("Mixer control enclosure", Vector3(.32,.33,.13), center, DARK, false, self)
	city._make_box("Mixer control gasket", Vector3(.312,.322,.016),
		center + Vector3(0,0,.066), Color("#161c1d"), false, self)
	city._make_box("Mixer control face", Vector3(.294,.304,.018),
		center + Vector3(0,0,.079), Color("#607176"), false, self)
	for x in [-.127,.127]:
		for y in [-.129,.129]:
			var screw := _add_cylinder(city, "Mixer control face screw",
				center + Vector3(x,y,.091), .008,.006,Vector3.RIGHT,STEEL)
			(screw.mesh as CylinderMesh).radial_segments = 6

	for x in [-.071,.071]:
		_add_cylinder(city,"Mixer rocker bezel",center + Vector3(x,.045,.093),
			.039,.016,Vector3.RIGHT,DARK)
		var rocker: MeshInstance3D = city._make_box("Mixer rubber rocker",
			Vector3(.043,.047,.021),center + Vector3(x,.045,.105),Color("#20282a"),false,self)
		rocker.rotation.x = .18

	var colors := [Color("#dc8e27"),Color("#55be63")]
	for index in colors.size():
		var lamp_position := center + Vector3(-.071 + index*.142,.106,.091)
		_add_cylinder(city,"Mixer status lamp bezel",lamp_position,.018,.009,Vector3.RIGHT,DARK)
		var lens := _add_cylinder(city,"Mixer status lamp",lamp_position + Vector3(0,0,.008),
			.013,.011,Vector3.RIGHT,colors[index])
		var finish := lens.material_override.duplicate() as StandardMaterial3D
		finish.emission_enabled = true
		finish.emission = colors[index]
		finish.emission_energy_multiplier = 0.0
		lens.material_override = finish
		rear_control_lenses.append(finish)

	_add_cylinder(city,"Mixer stop collar",center + Vector3(0,-.069,.095),
		.042,.016,Vector3.RIGHT,Color("#e4be4d"))
	_add_cylinder(city,"Mixer stop button",center + Vector3(0,-.069,.115),
		.031,.030,Vector3.RIGHT,Color("#ba382e"))
	for x in [-.075,.075]:
		_add_cylinder(city,"Mixer control cable gland",center + Vector3(x,-.171,-.018),
			.018,.027,Vector3.ZERO,STEEL)
		var cable_start := center + Vector3(x,-.184,-.018)
		var cable_end := center + Vector3(x + .10,-.31,-.10)
		var cable := _add_cylinder(city,"Mixer control cable",cable_start.lerp(cable_end,.5),
			.009,cable_start.distance_to(cable_end),Vector3.ZERO,DARK)
		cable.quaternion = Quaternion(Vector3.UP,cable_start.direction_to(cable_end))

func _add_cylinder(city: Node3D, label: String, at: Vector3, radius: float,
		length: float, rotation_axis: Vector3, color: Color, parent: Node3D = null) -> MeshInstance3D:
	var cylinder := MeshInstance3D.new()
	cylinder.name = label
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = length
	# Small fasteners have a maximum radius of 14 mm. Keep larger fittings round.
	match label:
		"Service platform toe board fastener", "Underrun reflector fastener", "Mixer side marker screw", "Roller bearing cover bolt", "Tank band fastener":
			mesh.radial_segments = 8
		_:
			mesh.radial_segments = 24
	mesh.rings = 0
	cylinder.mesh = mesh
	cylinder.material_override = city._material(color, .46)
	cylinder.position = at
	cylinder.rotation = rotation_axis * PI*.5
	(parent if is_instance_valid(parent) else self).add_child(cylinder, true)
	return cylinder

func _build_chute_ram_pins(city: Node3D) -> void:
	for end in [0, 1]:
		var parent := self if end == 0 else chute
		var joint := Node3D.new()
		joint.name = "Chute ram lower pivot" if end == 0 else "Chute ram upper pivot"
		joint.position = CHUTE_RAM_BASE if end == 0 else CHUTE_RAM_EYE
		parent.add_child(joint)
		# The cylinder and both clevises share the transverse pin axis.
		var eye_radius := .073 if end == 0 else .049
		_add_cylinder(city, "Ram pin bushing", Vector3.ZERO, eye_radius, .112, Vector3.BACK, DARK, joint)
		_add_cylinder(city, "Ram hinge pin", Vector3.ZERO, .028, .220, Vector3.BACK, STEEL, joint)
		for side in [-1, 1]:
			var x := float(side)*.078
			var mount := Vector3(x,0,-.045) if end == 0 else Vector3(x,.033,0)
			var dimensions := Vector3(.038,.145,.190) if end == 0 else Vector3(.038,.142,.118)
			city._make_box("Clevis ear", dimensions, mount, DARK.lightened(.13), false, joint)
			_add_cylinder(city, "Ram pin thrust washer", Vector3(side*.099,0,0),
				.038, .012, Vector3.BACK, STEEL, joint)
			_add_cylinder(city, "Ram pin locking cap", Vector3(side*.113,0,0),
				.032, .017, Vector3.BACK, DARK, joint)

func _pose_chute_ram() -> void:
	var eye := chute.transform * CHUTE_RAM_EYE
	var axis := CHUTE_RAM_BASE.direction_to(eye)
	var rotation_to_eye := Quaternion(Vector3.UP, axis)
	var collar := CHUTE_RAM_BASE + axis * CHUTE_RAM_BARREL_LENGTH
	chute_ram_barrel.quaternion = rotation_to_eye
	chute_ram_barrel.position = CHUTE_RAM_BASE.lerp(collar, .5)
	chute_ram_rod.quaternion = rotation_to_eye
	chute_ram_rod.scale.y = collar.distance_to(eye)
	chute_ram_rod.position = collar.lerp(eye, .5)

func _add_ladder_tube(start: Vector3, end: Vector3, finish: StandardMaterial3D) -> void:
	var tube := MeshInstance3D.new()
	tube.name = "Round ladder handrail"
	var mesh := CylinderMesh.new()
	mesh.top_radius = .026
	mesh.bottom_radius = .026
	mesh.height = start.distance_to(end)
	mesh.radial_segments = 12
	mesh.rings = 0
	tube.mesh = mesh
	tube.material_override = finish
	tube.position = start.lerp(end, .5)
	tube.quaternion = Quaternion(Vector3.UP, start.direction_to(end))
	add_child(tube, true)

func update_mixer(delta: float, opening: float, discharging: bool, travel: float, concrete_surface_y: float, open_pitch := .49) -> void:
	for wheel in wheels:
		wheel.rotate_x(-travel / .51)
	var reversing := travel > 0.0001
	for lens in reversing_lenses:
		lens.material_override = reverse_glow if reversing else null
	var drum_turn := delta * (-1.85 if discharging else .65)
	drum.rotate_y(drum_turn)
	for roller in drum_rollers:
		roller.rotate_y(-drum_turn*DRUM_TRACK_RADIUS/DRUM_ROLLER_RADIUS)
	chute_latch.rotation.y = deg_to_rad(105.0) * smoothstep(0.0, CHUTE_UNLOCK_PHASE, opening)
	var swing := clampf(inverse_lerp(CHUTE_UNLOCK_PHASE, 1.0, opening), 0.0, 1.0)
	chute_work_light.visible = swing >= .35
	rear_control_lenses[0].emission_energy_multiplier = .9 if swing >= .35 else 0.0
	rear_control_lenses[1].emission_energy_multiplier = .9 if discharging else 0.0
	chute_work_lens.emission_energy_multiplier = 1.8 if chute_work_light.visible else 0.0
	chute.rotation.x = lerpf(PI*.48, open_pitch, swing)
	_pose_chute_ram()
	stream.visible = discharging
	falling_concrete.visible = discharging
	if discharging:
		var outlet := chute.transform * Vector3(0,.065,CHUTE_END)
		var drop := maxf(.01, outlet.y - concrete_surface_y)
		falling_concrete.position = Vector3(outlet.x, outlet.y - drop * .5, outlet.z)
		falling_concrete.scale.y = drop
