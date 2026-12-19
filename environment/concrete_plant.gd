extends Node3D

const SITE := Vector3(-495,0,59)
const SPAWN := SITE + Vector3(-8,0,-13)
const YARD_HALF_WIDTH := 21.5
const ENTRY_HALF_WIDTH := 4.5
const LOAD_STOP := SITE + Vector3(-8,0,-1)
const LOAD_SECONDS := 4.0
const UNLOAD_SECONDS := 5.0
const TASKS := ["Stop the mixer under the loading chute", "Deliver the concrete to the construction site", "Concrete delivered."]
const LOADED_RECEIPT := "Concrete loaded."

const BLUE := Color("#246775")
const STEEL := Color("#65767a")
const WHITE := Color("#d4d9d2")
const ORANGE := Color("#d08135")
const CYCLE := 30.0
const GRAVEL_LANE_X := 8.5
const SCREEN_TOP := 1.2825
const SCREEN_FRONT := -6.95
const SCREEN_BACK := -11.975

var city: Node3D
var loading_signal: StandardMaterial3D
var complete_signal: StandardMaterial3D
var concrete_stream: MeshInstance3D
const BELT_SPEED := .85
var belt_audio := AudioStreamPlayer3D.new()
var conveyor_belt_finish: ShaderMaterial
var conveyor_return_finish: ShaderMaterial
var conveyor_travel := 0.0
var conveyor_loads: Array[MeshInstance3D] = []
var loaders: Array[Dictionary] = []
# Only fixed plain boxes are grouped; moving machinery and private lamp finishes stay separate.
# A/B probes may disable this; the pinned renderer's background glass tie is unrelated.
var instance_silo_hardware := true

func build(town: Node3D, road_edge_z: float) -> void:
	city = town
	name = "ConcretePlant"
	position = SITE
	city.add_child(self)
	var front_edge := road_edge_z - SITE.z
	var sidewalk_back := front_edge + 2.8
	var rear_edge := 18.0
	var yard: MeshInstance3D = city._make_driving_surface("Plant yard", Vector3(YARD_HALF_WIDTH * 2.0, .12, rear_edge - sidewalk_back),
		Vector3(0, -.078, (sidewalk_back + rear_edge) * .5), Color.WHITE, true, self)
	yard.material_override = city._noise_material(Color("#74756f"),Color("#a3a094"),8,.18)
	var entry: MeshInstance3D = city._make_driving_surface("Plant entrance apron",
		Vector3(ENTRY_HALF_WIDTH * 2.0, .12, sidewalk_back - front_edge),
		Vector3(SPAWN.x - SITE.x, -.078, (front_edge + sidewalk_back) * .5), Color.WHITE, true, self)
	entry.material_override = yard.material_override
	city.ground_finishes.append(yard.material_override)
	for x in [-12.1,-3.9]:
		_wall("Portal column",Vector3(1.14,5.7,5.3),Vector3(x,2.85,-4.5),BLUE)
		for z in [-7.25,-1.75]:
			_cylinder("Loading protection bollard",Vector3(x,.53,z),.12,.12,1.06,ORANGE)
			_cylinder("Bollard anchor flange",Vector3(x,.022,z),.17,.17,.052,STEEL)
			for height in [.68,.87]:
				_cylinder("Bollard visibility band",Vector3(x,height,z),.124,.124,.082,Color("#fff0b7"))
			_cylinder("Bollard crown",Vector3(x,1.063,z),.12,.096,.035,ORANGE)
		for end in [-1, 1]:
			var face_z := -4.5 + float(end) * 2.67
			_box("Portal column warning panel",Vector3(.66,1.22,.04),
				Vector3(x,1.28,face_z),Color("#ecc25c"))
			for stripe in 4:
				_box("Portal warning band",Vector3(.64,.105,.018),
					Vector3(x,.85+stripe*.28,face_z+end*.026),Color("#343c3e"))
	_box("Mixer hall cladding",Vector3(9.38,3.12,5.40),Vector3(-8,7.20,-4.54),WHITE)
	_box("Mixer hall roof",Vector3(9.66,.22,5.72),Vector3(-8,8.84,-4.54),BLUE)
	for x in range(31):
		_box("Folded cladding seam",Vector3(.029,2.92,.06),Vector3(-12.45+x*.297,7.23,-7.25),STEEL)
	_box("Loading tower sign",Vector3(8.8,.90,.135),Vector3(-8,7.74,-7.30),BLUE)
	var sign: Label3D = city._station_sign("Concrete plant",Vector3(-8,7.74,-7.38),.014,Color.WHITE,PI,self)
	city._size_world_sign(sign,8.3)
	for x in [-10.55,-5.45]:
		_box("Control room window gasket",Vector3(1.30,1.06,.12),Vector3(x,7.04,-7.29),BLUE)
		_box("Control room glazing",Vector3(1.19,.95,.07),Vector3(x,7.04,-7.367),Color("#284650"))
	_cylinder("Mixer discharge cone",Vector3(-8,5.50,-4.54),.42,1.12,1.04,ORANGE)
	for side in [-1,1]:
		var housing := Vector3(-8+side*2.15,5.595,-5.7)
		_box("Mixer bay lamp housing",Vector3(.34,.10,.34),housing,STEEL)
		var beam: SpotLight3D = city._add_entry_light(housing-Vector3.UP*.052,
			Vector3(.272,.020,.272),8.0,self)
		beam.name = "Mixer bay work light"
		beam.basis = Basis.looking_at(Vector3(-8,0,-4.54)-beam.position)
		beam.spot_angle = 33.0
	var outlet := Vector3(-8,4.85,-4.54)
	var boot := _cylinder("Mixer rubber boot",outlet,.33,.39,.36,Color("#303939"))
	(boot.mesh as CylinderMesh).cap_bottom = false
	_cylinder("Discharge mounting flange",outlet+Vector3.UP*.172,.464,.464,.064,STEEL)
	for fastener in range(8):
		var angle := TAU*fastener/8.0
		var bolt := outlet + Vector3(cos(angle)*.433,.134,sin(angle)*.433)
		_cylinder("Discharge flange bolt",bolt,.018,.018,.025,Color("#969f9e"))
	for height in [-.118,.077]:
		var radius := lerpf(.33,.39,(height+.18)/.36)
		var band := _cylinder("Rubber outlet clamp",outlet+Vector3.UP*height,
			radius-.001,radius+.007,.026,STEEL)
		var clamp_mesh := band.mesh as CylinderMesh
		clamp_mesh.cap_top = false
		clamp_mesh.cap_bottom = false
		_box("Outlet clamp screw housing",Vector3(.067,.041,.046),
			outlet+Vector3(radius,height,-.018),STEEL)
	concrete_stream = _cylinder("Falling concrete",Vector3(-8,4.12,-4.54),.15,.20,1.12,Color("#88867e"))
	concrete_stream.hide()
	var signal_base := Vector3(-4.37,2.77,-7.39)
	_box("Mixer loading signal bracket",Vector3(.19,.084,.33),signal_base+Vector3.BACK*.072,STEEL)
	_cylinder("Mixer loading signal base",signal_base,.112,.112,.09,STEEL)
	var signal_lens := _cylinder("Mixer loading signal amber lens",
		signal_base+Vector3.UP*.135,.094,.094,.18,ORANGE)
	loading_signal = city._material(Color("#d08729"),.39,true)
	loading_signal.emission = Color("#ff9d22")
	signal_lens.material_override = loading_signal
	_cylinder("Mixer loading signal divider",signal_base+Vector3.UP*.235,.106,.106,.025,STEEL)
	var complete_lens := _cylinder("Mixer loading signal green lens",
		signal_base+Vector3.UP*.332,.094,.094,.17,Color("#4d9e69"))
	complete_signal = city._material(Color("#4d9e69"),.39,true)
	complete_signal.emission = Color("#38ff72")
	complete_lens.material_override = complete_signal
	_cylinder("Mixer loading signal cap",signal_base+Vector3.UP*.430,.106,.106,.029,STEEL)
	set_mixer_loading(false)
	for x in [-17.4,-12.5,-7.6]:
		_silo(x,8.5)
	for side in [-1,1]:
		for i in range(8):
			_box("Loading guide stripe",Vector3(.12,.015,.72),Vector3(-8+side*2.13,.012,-13+i*1.55),Color("#f2cd68"))
	for z in [-17.2,-9.6]:
		var at := Vector3(-8,.013,z)
		var paint := Color("#f2cd68")
		_box("Mixer approach arrow shaft",Vector3(.28,.008,1.10),at,paint)
		var surface := SurfaceTool.new()
		surface.begin(Mesh.PRIMITIVE_TRIANGLES)
		for point in [Vector3(-.57,0,.53),Vector3(.57,0,.53),Vector3(0,0,1.37)]:
			surface.add_vertex(point)
		surface.generate_normals()
		var head := MeshInstance3D.new()
		head.name = "Mixer approach arrowhead"
		head.position = at+Vector3.UP*.004
		head.mesh = surface.commit()
		head.material_override = city._material(paint)
		add_child(head)
	# Put the painted line just ahead of the cab when the hopper is under the chute.
	_box("Mixer loading stop line",Vector3(4.14,.015,.19),
		LOAD_STOP-SITE+Vector3(0,.012,4.24),Color("#f2cd68"))
	for index in range(2):
		var x := float([.35,GRAVEL_LANE_X][index])
		var tint := Color("#ae9370") if index == 0 else Color("#757978")
		_bin(x,13,2.1,false)
		_bin(x,-10,1.38,true)
		var sand := index == 0
		var finish: ShaderMaterial = city._noise_material(tint.darkened(.10 if sand else .31),
			tint.lightened(.085 if sand else .24),35.0 if sand else 10.0,.23 if sand else .61)
		finish.set_shader_parameter("triplanar_grain", true)
		var profile := _aggregate_profile(sand)
		var stock := _aggregate_heap("Aggregate stockpile", profile, finish, Vector3(x,-.018,13.15), Vector3(2.72,1.75,2.7))
		var received := _aggregate_heap("Received aggregate", profile, finish, Vector3(x,.42,-10.3), Vector3(2.45,.78,2.45))
		var material_name := "Sand" if index == 0 else "Gravel"
		var sign_x := x+1.65 if index == 0 else x-1.65
		for side in [-.76,.76]:
			var foot := Vector3(sign_x+side,2.1,16.31)
			_box("Stockpile sign base plate",Vector3(.22,.022,.23),foot+Vector3.UP*.011,STEEL)
			for bolt_x in [-.077,.077]:
				for bolt_z in [-.081,.081]:
					var anchor := foot+Vector3(bolt_x,.033,bolt_z)
					_cylinder("Stockpile sign anchor",anchor,.018,.018,.022,Color("#aeb6b4"))
			_box("Stockpile sign support",Vector3(.085,3.10,.085),
				Vector3(sign_x+side,3.61,16.26),STEEL)
		_box("Stockpile sign edge",Vector3(2.2,.43,.064),Vector3(sign_x,5.16,16.218),STEEL)
		_box("Stockpile sign face",Vector3(2.14,.37,.017),Vector3(sign_x,5.16,16.18),BLUE)
		var stock_label: Label3D = city._station_sign(material_name,
			Vector3(sign_x,5.16,16.166),.005,Color.WHITE,PI,self)
		stock_label.name = "Stockpile label "+material_name
		city._size_world_sign(stock_label,1.98)
		var label: Label3D = city._station_sign(material_name,
			Vector3(x,1.66,-6.51),.008,Color.WHITE,0,self)
		city._size_world_sign(label,4.7)
		_loader(x,index,stock,received,finish)
	var transfer := Vector3(2,2.4,-13)
	_conveyor(Vector3(GRAVEL_LANE_X,1.1,-12.5),transfer+Vector3.UP*.48)
	_conveyor(transfer,Vector3(-5.3,8.1,-7.45))
	_build_conveyor_transfer(transfer)

func _build_conveyor_transfer(at: Vector3) -> void:
	add_child(belt_audio)
	belt_audio.position = at + Vector3.UP * .3
	belt_audio.bus = &"Engines"
	belt_audio.unit_size = 5.0
	belt_audio.max_distance = 24.0
	var chute_finish := Color("#769199")
	_box("Conveyor transfer hood",Vector3(1.47,.077,1.43),
		at+Vector3(.09,.96,0),chute_finish)
	for side in [-1,1]:
		var surface := SurfaceTool.new()
		surface.begin(Mesh.PRIMITIVE_TRIANGLES)
		var upper_in := Vector3(.82,.94,side*.71)
		var upper_out := Vector3(-.64,.94,side*.71)
		var lower_in := Vector3(.66,.21,side*.58)
		var lower_out := Vector3(-.47,.22,side*.58)
		var corners := [upper_in,upper_out,lower_in,lower_in,upper_out,lower_out]
		if side < 0:
			corners.reverse()
		for point in corners:
			surface.add_vertex(point)
		surface.generate_normals()
		var panel := MeshInstance3D.new()
		panel.name = "Conveyor transfer cheek"
		panel.mesh = surface.commit()
		var finish: StandardMaterial3D = city._material(chute_finish)
		finish.cull_mode = BaseMaterial3D.CULL_DISABLED
		panel.material_override = finish
		panel.position = at
		add_child(panel,true)
		_beam("Conveyor chute side rib",at+upper_in,at+lower_in,.056,STEEL)
		_beam("Conveyor chute side rib",at+upper_out,at+lower_out,.056,STEEL)

func set_mixer_loading(loading: bool, complete := false) -> void:
	concrete_stream.visible = loading
	loading_signal.emission_enabled = loading
	complete_signal.emission_enabled = complete

func _box(label: String, dimensions: Vector3, at: Vector3, color: Color) -> MeshInstance3D:
	return city._make_box(label,dimensions,at,color,false,self)

func _wall(label: String, dimensions: Vector3, at: Vector3, color: Color) -> void:
	city._make_roadside_solid(label,dimensions,at,color,false,self)

func _cylinder(label: String, at: Vector3, bottom: float, top: float, height: float, color: Color) -> MeshInstance3D:
	var shape := CylinderMesh.new()
	shape.bottom_radius = bottom
	shape.top_radius = top
	shape.height = height
	shape.radial_segments = 36
	# Straight walls need no length subdivisions; preserve tapered profiles.
	if bottom == top:shape.rings = 0
	var part := MeshInstance3D.new()
	part.name = label
	part.position = at
	part.mesh = shape
	part.material_override = city._material(color,.47)
	add_child(part,true)
	return part

func _beam(label: String, a: Vector3, b: Vector3, width: float, color: Color) -> void:
	var part := _box(label,Vector3(width,width,a.distance_to(b)),(a+b)*.5,color)
	part.basis = Basis.looking_at(a.direction_to(b))

func _silo(x: float, z: float) -> void:
	var first_child := get_child_count()
	const FOUNDATION_TOP := .145
	const FOUNDATION_THICKNESS := .27
	const GROUT_THICKNESS := .026
	const PLATE_THICKNESS := .032
	const LEG_TOP := 4.295
	var origin := Vector3(x,0,z)
	_wall("Silo foundation", Vector3(4.35,FOUNDATION_THICKNESS,4.35),
		origin + Vector3.UP * (FOUNDATION_TOP - FOUNDATION_THICKNESS * .5), Color("#9a9d94"))
	_cylinder("Silo discharge cone",origin+Vector3.UP*3.06,.30,1.72,2.47,WHITE)
	var valve := origin+Vector3.UP*1.72
	_cylinder("Silo discharge valve body",valve,.307,.307,.158,BLUE)
	for height in [-.092,.092]:
		_cylinder("Silo valve flange",valve+Vector3.UP*height,.354,.354,.044,STEEL)
		for index in 6:
			var angle := TAU*index/6.0
			_cylinder("Silo valve flange fastener",
				valve+Vector3(.326*cos(angle),height+.029,.326*sin(angle)),
				.018,.018,.021,Color("#8c9a9b"))
	_box("Silo valve actuator bracket",Vector3(.23,.076,.24),
		valve+Vector3(.37,0,0),STEEL)
	_box("Silo valve actuator",Vector3(.37,.154,.174),valve+Vector3(.56,.031,0),ORANGE)
	for offset in [-.15,.15]:
		_box("Silo valve actuator end plate",Vector3(.041,.169,.192),
			valve+Vector3(.56+offset,.031,0),STEEL)
	_cylinder("Silo valve discharge sleeve",valve-Vector3.UP*.226,.228,.273,.26,STEEL)
	_cylinder("Silo valve sleeve lip",valve-Vector3.UP*.357,.252,.252,.041,STEEL)
	_cylinder("Cement silo",origin+Vector3.UP*8.04,1.72,1.72,7.5,WHITE)
	_cylinder("Silo roof cap",origin+Vector3.UP*11.90,1.75,1.18,.24,STEEL)
	_cylinder("Silo accent band",origin+Vector3.UP*10.12,1.728,1.728,.80,BLUE)
	_cylinder("Silo maker stripe",origin+Vector3.UP*10.61,1.726,1.726,.15,ORANGE)
	_cylinder("Silo filter",origin+Vector3(0,12.23,.46),.34,.34,.55,STEEL)
	_silo_fill_pipe(origin)
	for sx in [-1,1]:
		for sz in [-1,1]:
			var foot := origin + Vector3(sx * 1.22,FOUNDATION_TOP,sz * 1.22)
			var plate_base := foot + Vector3.UP * GROUT_THICKNESS
			var leg_base := plate_base + Vector3.UP * PLATE_THICKNESS
			var leg_height := LEG_TOP - leg_base.y
			_wall("Silo steel leg", Vector3(.16,leg_height,.16), leg_base + Vector3.UP * (leg_height * .5), STEEL)
			_box("Silo leg grout pad", Vector3(.41,GROUT_THICKNESS,.41),
				foot + Vector3.UP * (GROUT_THICKNESS * .5), Color("#b2b0a1"))
			_box("Silo leg anchor plate", Vector3(.385,PLATE_THICKNESS,.385),
				plate_base + Vector3.UP * (PLATE_THICKNESS * .5), STEEL)
			for offset_x in [-.129,.129]:
				for offset_z in [-.129,.129]:
					var anchor := leg_base + Vector3(offset_x,.001,offset_z)
					_cylinder("Silo anchor washer",anchor,.041,.041,.011,Color("#4c5c61"))
					var nut := _cylinder("Silo anchor nut",anchor+Vector3.UP*.019,
						.030,.030,.028,Color("#879498"))
					(nut.mesh as CylinderMesh).radial_segments = 6
					_cylinder("Silo anchor stud",anchor+Vector3.UP*.036,
						.015,.015,.020,STEEL)
			_beam("Silo diagonal brace",foot+Vector3.UP*.44,foot+Vector3(-2.44*sx,3.38,0),.075,STEEL)
	for dx in [-.22,.22]:
		_box("Silo ladder stile",Vector3(.047,11.4,.05),origin+Vector3(dx,6.2,1.89),STEEL)
		for level in [4.52,6.40,8.35,10.21,11.58]:
			_box("Silo ladder wall plate",Vector3(.17,.18,.036),
				origin+Vector3(dx,level,1.707),STEEL)
			_box("Silo ladder stand-off",Vector3(.057,.071,.19),
				origin+Vector3(dx,level,1.793),STEEL)
			for offset in [-.058,.058]:
				_box("Silo ladder plate fastener",Vector3(.035,.035,.021),
					origin+Vector3(dx+offset,level,1.730),Color("#929b9b"))
	for i in range(38):
		_box("Silo ladder rung",Vector3(.44,.043,.04),origin+Vector3(0,.68+i*.299,1.885),STEEL)
	var cage_center := origin + Vector3(0,0,1.89)
	for hoop in 7:
		var elevation := 2.64 + hoop*1.50
		for piece in 6:
			var start := PI*piece/6.0
			var end := PI*(piece+1)/6.0
			var from := cage_center + Vector3(.43*cos(start),elevation,.62*sin(start))
			var to := cage_center + Vector3(.43*cos(end),elevation,.62*sin(end))
			_beam("Silo ladder cage hoop",from,to,.035,STEEL)
		for edge in [-1,1]:
			_box("Silo ladder cage attachment",Vector3(.22,.035,.065),
				cage_center+Vector3(edge*.325,elevation,0),STEEL)
	for angle in [PI/6.0,PI/3.0,PI*.5,PI*2.0/3.0,PI*5.0/6.0]:
		_box("Silo ladder cage upright",Vector3(.029,9.0,.029),
			cage_center+Vector3(.43*cos(angle),7.14,.62*sin(angle)),STEEL)
	for edge in [-1,1]:
		_box("Silo ladder landing side frame",Vector3(.057,.058,1.02),
			origin+Vector3(edge*.578,11.971,1.47),STEEL)
		_box("Silo ladder landing cross frame",Vector3(1.20,.058,.057),
			origin+Vector3(0,11.971,1.47+edge*.482),STEEL)
	for slat in 10:
		_box("Silo landing grating",Vector3(1.16,.023,.052),
			origin+Vector3(0,12.010,1.02+slat*.10),Color("#8b9b9e"))
	for side in [-1,1]:
		_box("Silo ladder walk-through post",Vector3(.056,1.11,.056),
			origin+Vector3(side*.22,12.20,1.89),STEEL)
		_box("Silo landing rail post",Vector3(.05,.77,.05),
			origin+Vector3(side*.578,12.375,1.395),STEEL)
		for y in [12.42,12.76]:
			_beam("Silo ladder walk-through rail",origin+Vector3(side*.22,y,1.89),
				origin+Vector3(side*.578,y,1.395),.046,STEEL)
	for piece in 16:
		# Leave the sector facing the ladder open into the landing.
		if piece == 3 or piece == 4:
			continue
		var a := TAU*piece/16.0
		var b := TAU*(piece+1)/16.0
		var from := origin+Vector3(1.51*cos(a),12.76,1.51*sin(a))
		var to := origin+Vector3(1.51*cos(b),12.76,1.51*sin(b))
		_beam("Silo roof guardrail",from,to,.046,STEEL)
		if piece % 2 == 0:
			_box("Silo roof handrail post",Vector3(.05,.89,.05),from-Vector3.UP*.45,STEEL)
	if instance_silo_hardware:
		_instance_silo_boxes(first_child)

func _instance_silo_boxes(first_child: int) -> void:
	var parts: Array[MeshInstance3D] = []
	for index in range(first_child, get_child_count()):
		var part := get_child(index) as MeshInstance3D
		if part != null and part.mesh is BoxMesh:
			parts.append(part)
	var assembly := Node3D.new()
	assembly.name = "Silo fixed hardware"
	assembly.set_meta(&"silo_fixed_hardware", true)
	add_child(assembly, true)
	var finishes := {}
	for part in parts:
		# These boxes are created above with the immutable factory-default finish.
		# Keep exact mesh dimensions, transforms and registered roadside bounds.
		part.reparent(assembly)
		var finish := part.material_override as StandardMaterial3D
		var color := finish.albedo_color
		if not finishes.has(color):
			finishes[color] = finish
		part.material_override = finishes[color]
	var counts := preload("res://scripts/static_mesh_instances.gd").build(assembly)
	assembly.set_meta(&"silo_instance_counts", counts)

func _silo_fill_pipe(origin: Vector3) -> void:
	var pipe_material: StandardMaterial3D = city._material(Color("#88979b"),.42)
	var bend_center := origin+Vector3(0,11.86,-1.65)
	var reach := .36
	var pipe_end := bend_center + Vector3.FORWARD*reach
	var inlet := origin+Vector3(0,.96,-2.01)
	city._tube_between(self,inlet,pipe_end,.064,pipe_material)
	for segment in 8:
		var start := PI*.5*segment/8.0
		var end := PI*.5*(segment+1)/8.0
		var before := bend_center+Vector3(0,sin(start)*reach,-cos(start)*reach)
		var after := bend_center+Vector3(0,sin(end)*reach,-cos(end)*reach)
		city._tube_between(self,before,after,.064,pipe_material)
	var roof_turn := bend_center + Vector3.UP*reach
	var roof_inlet := roof_turn + Vector3.BACK*.69
	city._tube_between(self,roof_turn,roof_inlet,.064,pipe_material)
	_cylinder("Silo roof fill elbow",roof_inlet-Vector3.UP*.065,.096,.096,.27,STEEL)
	_cylinder("Silo roof fill flange",roof_inlet-Vector3.UP*.19,.14,.14,.044,STEEL)
	for level in [4.57,6.65,8.73,10.80]:
		_box("Silo fill pipe bracket",Vector3(.171,.086,.36),
			origin+Vector3(0,level,-1.855),STEEL)
		_cylinder("Silo fill pipe clamp",origin+Vector3(0,level,-2.01),.086,.086,.064,STEEL)
	var coupling := _cylinder("Silo tanker coupling",inlet+Vector3(0,.006,-.065),.112,.112,.13,STEEL)
	coupling.rotation.x = PI*.5
	var dust_cap := _cylinder("Silo tanker dust cap",inlet+Vector3(0,.006,-.142),.095,.095,.038,ORANGE)
	dust_cap.rotation.x = PI*.5
	_box("Silo tanker dust cap grip",Vector3(.133,.030,.026),
		inlet+Vector3(0,.006,-.169),STEEL)

func _aggregate_profile(sand: bool) -> ArrayMesh:
	const RINGS := 12
	const SECTORS := 48
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	surface.add_vertex(Vector3(.10,1,0))
	for ring in range(1, RINGS + 1):
		var radius := float(ring) / RINGS
		for sector in SECTORS:
			var angle := TAU * sector / SECTORS
			var outline := 1.0 + .045 * sin(3.0 * angle) + .022 * cos(5.0 * angle)
			var slope := 1.0 - radius
			var height := slope * (1.0 + .36 * radius)
			var ridges := sin(angle * 7.0 + radius * 9.0) * sin(PI * radius)
			height += ridges * (.018 if sand else .043)
			var drift := .10 * slope * slope
			surface.add_vertex(Vector3(cos(angle) * radius * outline + drift, height, sin(angle) * radius * outline))
	for sector in SECTORS:
		var next := (sector + 1) % SECTORS
		for index in [0, 1 + sector, 1 + next]:
			surface.add_index(index)
		for ring in range(1, RINGS):
			var inner := 1 + (ring - 1) * SECTORS
			var outer := inner + SECTORS
			for index in [inner + sector, outer + sector, outer + next, inner + sector, outer + next, inner + next]:
				surface.add_index(index)
	surface.generate_normals()
	return surface.commit()

func _aggregate_heap(label: String, profile: ArrayMesh, finish: Material, at: Vector3, dimensions: Vector3) -> MeshInstance3D:
	var heap := MeshInstance3D.new()
	heap.name = label
	heap.mesh = profile
	heap.material_override = finish
	heap.position = at
	heap.scale = dimensions
	add_child(heap, true)
	return heap

func _bin(x: float, z: float, height: float, feed: bool) -> void:
	const SIDE_OFFSET := 3.21
	const SIDE_THICKNESS := .34
	const BACK_THICKNESS := .32
	const HALF_DEPTH := 3.35
	var back_direction := -1.0 if feed else 1.0
	for side in [-1,1]:
		_wall("Aggregate bin blockwork", Vector3(SIDE_THICKNESS,height,HALF_DEPTH * 2.0 + BACK_THICKNESS * .5),
			Vector3(x + side * SIDE_OFFSET,height * .5,z + back_direction * BACK_THICKNESS * .25), WHITE)
	_wall("Aggregate bin back", Vector3(SIDE_OFFSET * 2.0 - SIDE_THICKNESS,height,BACK_THICKNESS),
		Vector3(x,height * .5,z + back_direction * HALF_DEPTH), WHITE)
	if feed:
		_box("Receiving hopper lip",Vector3(6.35,.12,.27),Vector3(x,1.37,z+3.30),BLUE)
		for i in range(17):
			_box("Screen bar",Vector3(.065,.085,SCREEN_FRONT-SCREEN_BACK),
				Vector3(x-2.78+i*.348,SCREEN_TOP-.0425,(SCREEN_FRONT+SCREEN_BACK)*.5),STEEL)

func _conveyor(a: Vector3, b: Vector3) -> void:
	var direction := a.direction_to(b)
	var across := direction.cross(Vector3.UP).normalized()
	var center := (a+b)*.5
	var belt := _box("Aggregate conveyor belt",Vector3(1.21,.12,a.distance_to(b)),center,Color("#343c3b"))
	belt.basis = Basis.looking_at(direction)
	if conveyor_belt_finish == null:
		var shader := Shader.new()
		shader.code = """
shader_type spatial;

uniform vec4 rubber : source_color;
uniform float belt_offset = 0.0;
varying vec3 belt_position;

void vertex() {
	belt_position = VERTEX;
}

void fragment() {
	float seam_distance = abs(fract((belt_position.z + belt_offset + belt_position.x * 0.35) / 2.4) - 0.5);
	float seam = 1.0 - smoothstep(0.005, 0.018, seam_distance);
	ALBEDO = rubber.rgb * (1.0 + seam * 0.22);
	ROUGHNESS = 0.86;
}
"""
		conveyor_belt_finish = ShaderMaterial.new()
		conveyor_belt_finish.shader = shader
		conveyor_belt_finish.set_shader_parameter("rubber",Color("#343c3b"))
		conveyor_return_finish = ShaderMaterial.new()
		conveyor_return_finish.shader = shader
		conveyor_return_finish.set_shader_parameter("rubber",Color("#313837"))
	belt.material_override = conveyor_belt_finish
	var aggregate := city._noise_material(Color("#82796b"),Color("#ada38e"),20,.32) as Material
	for parcel in 4:
		var load_on_belt: MeshInstance3D = city.excavation_sand.mound(belt,aggregate)
		load_on_belt.name = "Conveyor aggregate"
		load_on_belt.set_meta("travel_length",a.distance_to(b))
		load_on_belt.set_meta("initial_phase",(parcel+.5)/4.0)
		conveyor_loads.append(load_on_belt)
	_pose_conveyor_loads()
	var rubber: StandardMaterial3D = city._material(Color("#303938"),.86)
	var hub_finish: StandardMaterial3D = city._material(Color("#859294"),.43)
	var normal := belt.basis.y
	var return_belt := _box("Conveyor return belt",Vector3(1.19,.018,a.distance_to(b)-.44),
		center-normal*.248,Color("#313837"))
	return_belt.basis = belt.basis
	return_belt.material_override = conveyor_return_finish
	for fraction in [.14,.34,.54,.74,.92]:
		var idler := a.lerp(b,fraction)-normal*.327
		city._tube_between(self,idler-across*.62,idler+across*.62,.070,rubber)
		city._tube_between(self,idler-across*.71,idler+across*.71,.024,hub_finish)
		for edge in [-1,1]:
			var support: Vector3 = idler+across*edge*.71-Vector3.UP*.105
			_box("Conveyor return idler bracket",Vector3(.08,.25,.10),support,STEEL)
	for endpoint in [a+direction*.22,b-direction*.22]:
		var shaft: Vector3 = endpoint-Vector3.UP*.096
		city._tube_between(self,shaft-across*.61,shaft+across*.61,.158,rubber)
		city._tube_between(self,shaft-across*.79,shaft+across*.79,.058,hub_finish)
		for side in [-1,1]:
			var bearing := _box("Conveyor drum bearing",Vector3(.158,.21,.23),
				shaft+across*side*.685,STEEL)
			bearing.basis = belt.basis
	var drive_axis := b-direction*.22-Vector3.UP*.096
	var drive := _box("Conveyor drive gearbox",Vector3(.24,.28,.31),drive_axis+across*.815,ORANGE)
	drive.basis = belt.basis
	var casing: StandardMaterial3D = city._material(BLUE,.48)
	city._tube_between(self,drive_axis+across*.92,drive_axis+across*1.28,.109,casing)
	for rib in range(5):
		var rib_at := .95+rib*.065
		city._tube_between(self,drive_axis+across*rib_at,drive_axis+across*(rib_at+.019),.117,hub_finish)
	for side in [-1,1]:
		var offset: Vector3 = across * side * .71
		_beam("Conveyor top chord",a+offset,b+offset,.106,BLUE)
		_beam("Conveyor lower chord",a+offset-Vector3.UP*.55,b+offset-Vector3.UP*.55,.106,BLUE)
		for i in range(7):
			var from := a.lerp(b,i/7.0) + offset
			var to := a.lerp(b,(i+1)/7.0) + offset - Vector3.UP*.55
			_beam("Conveyor diagonal",from,to,.061,STEEL)
	for fraction in [.18,.58]:
		var foot := a.lerp(b,fraction)
		_box("Conveyor frame post",Vector3(.18,foot.y,.18),Vector3(foot.x,foot.y*.5,foot.z),STEEL)

func _loader(x: float, index: int, stock: MeshInstance3D, receiving: MeshInstance3D, finish: Material) -> void:
	var loader := preload("res://vehicles/wheel_loader.glb").instantiate() as Node3D
	add_child(loader,true)
	city._fit_occupant_glazing(loader,"*","Wheel loader")
	var seat := loader.find_child("Operator seat cushion",true,false) as MeshInstance3D
	var driver: Node3D = city._add_seated_occupant(loader,"Aggregate wheel loader",Vector3.ZERO,true)
	driver.position = loader.to_local(seat.to_global(Vector3(0,seat.get_aabb().end.y,-.06)))
	driver.position.y -= .64 * driver.scale.y + .012
	var arm := loader.find_child("LiftArms",true,false) as Node3D
	var bucket := loader.find_child("Bucket",true,false) as Node3D
	var cargo: MeshInstance3D = city.excavation_sand.mound(bucket,finish)
	cargo.position = Vector3(0,-.075,.47)
	cargo.scale = Vector3(1.10,.39,.46)
	var falling: MeshInstance3D = _cylinder("Falling aggregate",Vector3.ZERO,.30,.45,1.0,Color.WHITE)
	var stream_shape := CylinderMesh.new()
	stream_shape.top_radius = .30
	stream_shape.bottom_radius = .45
	stream_shape.height = 1.0
	stream_shape.radial_segments = 24
	stream_shape.rings = 10
	var stream := SurfaceTool.new()
	stream.create_from(stream_shape,0)
	var arrays := stream.commit_to_arrays()
	var points: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	for vertex_index in points.size():
		var point := points[vertex_index]
		var angle := atan2(point.z,point.x)
		var taper := 1.0-.12*(1.0-point.y*point.y*4.0)
		var edge := taper-.14*absf(sin(angle*5.0+point.y*14.0))
		points[vertex_index] = Vector3(point.x*edge,point.y,point.z*edge)
	arrays[Mesh.ARRAY_VERTEX] = points
	var shaped_stream := ArrayMesh.new()
	shaped_stream.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	stream.create_from(shaped_stream,0)
	stream.generate_normals()
	falling.mesh = stream.commit()
	falling.material_override = finish
	var impact_sample := preload("res://audio/grit_spreader.wav").duplicate() as AudioStreamWAV
	impact_sample.loop_mode = AudioStreamWAV.LOOP_FORWARD
	impact_sample.loop_end = roundi(impact_sample.get_length()*impact_sample.mix_rate)
	var impact := AudioStreamPlayer3D.new()
	impact.name = "Aggregate impact"
	impact.stream = impact_sample
	impact.bus = &"Engines"
	impact.pitch_scale = 1.18 if index == 0 else .86
	impact.unit_size = 3.0
	impact.max_distance = 23.0
	add_child(impact)
	var pump := AudioStreamPlayer3D.new()
	arm.add_child(pump)
	pump.name = "Loader hydraulics"
	pump.bus = &"Engines"
	pump.unit_size = 3.0
	pump.max_distance = 23.0
	var sound: AudioStreamPlayer3D = city._make_reverse_warning(loader,Vector3(0,1.2,-2.4))
	var bounds_index: int = city.building_bounds.size()
	city.building_bounds.append(AABB())
	var item := {"loader":loader,"arm":arm,"bucket":bucket,"arm_rest":arm.rotation.x,"bucket_rest":bucket.rotation.x,
		"cargo":cargo,"fall":falling,"stock":stock,"receiving":receiving,"x":x,"time":index*8.0,
		"pump":pump,"sound":sound,"impact":impact,"wheels":city._rig_wheels(loader),"bounds":bounds_index}
	loaders.append(item)
	_pose_loader(item,item.time)

func _pose_loader(item: Dictionary, time: float) -> void:
	var loader: Node3D = item.loader
	var collecting := time < 4.0
	var lift := smoothstep(4.0,7.0,time) - smoothstep(18.0,20.0,time)
	var tip := smoothstep(15.0,16.6,time) - smoothstep(17.4,18.5,time)
	var retreat := smoothstep(7.0,10.0,time)
	var reach := smoothstep(11.0,15.0,time)
	var reverse := smoothstep(19.0,25.0,time)
	var z := 3.0 + 3.0*smoothstep(0,4,time) - 4.0*retreat - 5.5*reach + 6.5*reverse
	loader.position = Vector3(item.x,0,z)
	loader.rotation.y = PI*(smoothstep(9,11,time)-smoothstep(25,28,time))
	item.arm.rotation.x = item.arm_rest - .77*lift
	item.bucket.rotation.x = item.bucket_rest + .75*lift + .83*tip
	item.cargo.visible = not collecting and time < 16.8
	item.cargo.scale.y = .39*(1.0-.8*tip)
	item.stock.scale.y = lerpf(1.75,1.48,smoothstep(3,5,time)-smoothstep(26,30,time))
	item.receiving.scale.y = lerpf(.44,.88,smoothstep(16,17.4,time)-smoothstep(27,30,time))
	var end: Vector3 = to_local(item.bucket.to_global(Vector3(0,0,.93)))
	var drop := maxf(0.0,end.y-SCREEN_TOP)
	item.fall.position = Vector3(end.x,end.y-drop*.5,end.z)
	var flow_width := smoothstep(16.1,16.33,time) * (1.0-smoothstep(16.8,17.42,time))
	item.fall.scale = Vector3(flow_width,drop,flow_width)
	item.fall.rotation.y = (time-16.1)*.86
	item.fall.visible = flow_width > .015 and drop > .04
	city.replace_building_bound(item.bounds, loader.global_transform * AABB(Vector3(-1.51,-.17,-2.75),Vector3(3.02,3.7,6.9)))

func _pose_conveyor_loads() -> void:
	for parcel in conveyor_loads:
		var length: float = parcel.get_meta("travel_length")
		var phase: float = parcel.get_meta("initial_phase")
		var distance := fposmod(phase*length+conveyor_travel,length)
		var taper := smoothstep(0.0,.62,minf(distance,length-distance))
		parcel.position = Vector3(0,.064,length*.5-distance)
		parcel.scale = Vector3(.43,.145,.64)*maxf(.001,taper)

func _process(delta: float) -> void:
	if city.mode == "playing" and not city.paused:
		conveyor_travel += delta * BELT_SPEED
		var seam_offset := fposmod(conveyor_travel,2.4)
		conveyor_belt_finish.set_shader_parameter("belt_offset",seam_offset)
		conveyor_return_finish.set_shader_parameter("belt_offset",-seam_offset)
		_pose_conveyor_loads()
		if city.listener.global_position.distance_squared_to(belt_audio.global_position) < belt_audio.max_distance ** 2:
			belt_audio.volume_db = -20.0 - city.vehicle_audio.street_loss_db
			if not belt_audio.playing:
				belt_audio.stream = city.vehicle_audio.loop("res://audio/conveyor.wav")
				belt_audio.play(seam_offset / BELT_SPEED)
		elif belt_audio.playing:
			belt_audio.stop()
	elif belt_audio.playing:
		belt_audio.stop()
	for item in loaders:
		if city.mode != "playing" or city.paused:
			city.vehicle_audio.site_motor(city, item.loader, city.vehicle_audio.loader_profile, 0.0, delta)
			city._set_reverse_warning(item.sound,false)
			item.pump.stop()
			item.impact.stop()
			continue
		var old_arm: float = item.arm.rotation.x
		var old_bucket: float = item.bucket.rotation.x
		var old: Vector3 = item.loader.position
		var old_bounds: AABB = city.building_bounds[item.bounds]
		var next := fposmod(float(item.time)+delta,CYCLE)
		_pose_loader(item,next)
		var now: AABB = city.building_bounds[item.bounds]
		if _player_blocks(old_bounds.merge(now)):
			_pose_loader(item,item.time)
			city.vehicle_audio.site_motor(city, item.loader, city.vehicle_audio.loader_profile, 0.0, delta)
			city._set_reverse_warning(item.sound,false)
			item.pump.stop()
			item.impact.stop()
			continue
		item.time = next
		var travel: float = (item.loader.position-old).dot(item.loader.basis.z)
		city._roll_wheels(item.wheels,travel,item.loader.global_basis.z)
		city.vehicle_audio.site_motor(city, item.loader, city.vehicle_audio.loader_profile, travel, delta)
		city._set_reverse_warning(item.sound,travel < -.001)
		var angular_step := maxf(absf(item.arm.rotation.x - old_arm), absf(item.bucket.rotation.x - old_bucket))
		_update_pump(item.pump, angular_step / delta if delta > 0 else 0.0)
		var impact: AudioStreamPlayer3D = item.impact
		var flow: MeshInstance3D = item.fall
		if flow.visible:
			impact.position = Vector3(flow.position.x,SCREEN_TOP,flow.position.z)
			impact.volume_db = linear_to_db(flow.scale.x) - (18.0 if impact.pitch_scale > 1.0 else 13.0) - city.vehicle_audio.street_loss_db
			if not impact.playing:
				impact.play()
		elif impact.playing:
			impact.stop()

func _update_pump(pump: AudioStreamPlayer3D, angular_speed: float) -> void:
	if angular_speed < .01 or pump.global_position.distance_squared_to(city.listener.global_position) >= pump.max_distance ** 2:
		if pump.playing:
			pump.stop()
		return
	var load_factor := minf(angular_speed, 1.0)
	pump.pitch_scale = .76 + .38 * load_factor
	pump.volume_db = -22.0 + 7.0 * load_factor - city.vehicle_audio.street_loss_db
	if not pump.playing:
		pump.stream = city.vehicle_audio.loop("res://audio/excavator_hydraulics.wav")
		pump.play()

func _player_blocks(zone: AABB) -> bool:
	if city.walker.visible:
		return zone.grow(.22).has_point(city.walker.global_position+Vector3.UP)
	if city.ambulance.visible:
		var extent: Vector2 = city._player_extent()
		var at: Vector3 = city.ambulance.global_position
		return zone.intersects(AABB(at-Vector3(extent.x,0,extent.y),Vector3(extent.x*2,3,extent.y*2)))
	return false
