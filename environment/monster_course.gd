extends Node3D

const CENTER := Vector3(-592,0,0)
const HALF_STRAIGHT := 35.0
const TURN_RADIUS := 28.0
const HALF_WIDTH := 9.0
const DRIVEWAY_HALF_WIDTH := 5.0
const MAP_STOP := Vector3(-514,0,0)
const START_LINE := CENTER + Vector3(-25,0,TURN_RADIUS)
const STRAIGHT := HALF_STRAIGHT * 2.0
const TURN := PI * TURN_RADIUS
const LAP := 2.0 * (STRAIGHT + TURN)
const RAMPS := [30.0, STRAIGHT + TURN + 35.0]
const RAMP_RUN := 12.0

var city: Node3D
var red_start_lights: Array[MeshInstance3D] = []
var green_start_light: MeshInstance3D
var start_tone := AudioStreamPlayer3D.new()
var last_signal := -1
var applause := AudioStreamPlayer.new()

func build(town: Node3D, street_edge_x: float) -> void:
	city = town
	name = "MonsterTruckCourse"
	position = CENTER
	city.add_child(self)
	var yard: MeshInstance3D = city._make_driving_surface("Raceground",Vector3(162,.14,90),Vector3(0,-.17,0),Color.WHITE,false,self)
	yard.material_override = city._noise_material(Color("#73614b"),Color("#997d5c"),3.6,.18)
	city.ground_finishes.append(yard.material_override)
	var driveway_from := 60.5
	var driveway_to := street_edge_x - CENTER.x
	city._make_driving_surface("Racecourse driveway", Vector3(driveway_to - driveway_from,.14,2.0 * DRIVEWAY_HALF_WIDTH),
		Vector3((driveway_from + driveway_to) * .5,-.098,0),Color("#8c7761"),false,self)
	_build_road()
	_build_rival()
	var infield: MeshInstance3D = city._make_driving_surface("Service infield",Vector3(73,.055,26),Vector3(0,-.078,0),Color.WHITE,false,self)
	infield.material_override = city.soil_finish
	_build_service_bay()
	for offset: int in [-1,1]:
		var position_on_rim: float = offset*40.5
		for x in [-24.0,-13.0,-2.0,9.0,20.0]:
			_barrier(Vector3(x,0,position_on_rim),Vector3(7.5,.72,.44))
		_build_grandstand(offset)
	for x in [-35,35]:
		for z in [-17,17]:
			_barrier(Vector3(x,0,z),Vector3(3.75,.65,.38))
	_build_corner_tyres()
	_build_corner_signs()
	_build_start_gantry()
	var label: Label3D = city._station_sign("Monster truck track",Vector3(-25.22,5.35,TURN_RADIUS),.013,Color.WHITE,-PI*.5,self)
	city._size_world_sign(label,13.8)
	_build_start_lights()
	_build_start_markings()
	for x in [-43.0,-16.0,18.0,43.0]:
		for z in [-40.0,40.0]:
			city._make_roadside_solid("Course boundary bollard",Vector3(.15,1.1,.15),Vector3(x,.49,z),Color("#bc7840"),false,self)

func _build_start_markings() -> void:
	var line := START_LINE-CENTER
	line.y = altitude(line.x+HALF_STRAIGHT,0)+.009
	var chalk := Color("#e8dfcb")
	var charcoal := Color("#453f36")
	var tile_width := HALF_WIDTH*2.0/24.0
	for shade in [chalk,charcoal]:
		var tile := PlaneMesh.new()
		tile.size = Vector2(.51,tile_width)
		tile.material = city._material(shade,.97)
		var pattern := MultiMesh.new()
		pattern.transform_format = MultiMesh.TRANSFORM_3D
		pattern.mesh = tile
		pattern.instance_count = 24
		for column in range(24):
			var row := posmod(column+int(shade == charcoal),2)
			var center := line+Vector3((row-.5)*.51,0,(column-11.5)*tile_width)
			pattern.set_instance_transform(column,Transform3D(Basis.IDENTITY,center))
		var stripe := MultiMeshInstance3D.new()
		stripe.name = "Start and finish chequers"
		stripe.multimesh = pattern
		stripe.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(stripe)
	city._make_box("Leading finish line",Vector3(.09,.008,HALF_WIDTH*2.0),
		line+Vector3(-.69,-.003,0),chalk,false,self)

func _build_start_gantry() -> void:
	var steel := Color("#26383b")
	var brace_finish := Color("#516667")
	const FOOTING_TOP := .215
	const PLATE_THICKNESS := .047
	const POST_TOP := 5.89
	var plate_top := FOOTING_TOP + PLATE_THICKNESS
	for side in [-1,1]:
		var post := Vector3(-25,0,TURN_RADIUS+side*9.65)
		city._make_roadside_solid("Starting gantry post", Vector3(.32,POST_TOP - plate_top,.32),
			post + Vector3.UP * ((POST_TOP + plate_top) * .5), steel, false, self)
		city._make_roadside_solid("Gantry concrete footing", Vector3(.68,.28,.68),
			post + Vector3.UP * (FOOTING_TOP - .14), Color("#a39b85"), false, self)
		city._make_box("Post base plate", Vector3(.49,PLATE_THICKNESS,.49),
			post + Vector3.UP * (FOOTING_TOP + PLATE_THICKNESS * .5), steel, false, self)
		for x in [-.185,.185]:
			for z in [-.185,.185]:
				city._make_box("Base plate anchor",Vector3(.061,.049,.061),
					post+Vector3(x,.27,z),brace_finish,false,self)
	city._make_box("Starting gantry sign beam",Vector3(.38,.47,19.65),
		Vector3(-25,5.34,TURN_RADIUS),steel,false,self)
	city._make_box("Gantry upper chord",Vector3(.24,.16,19.65),
		Vector3(-25,5.96,TURN_RADIUS),steel,false,self)
	for panel in range(12):
		var z := TURN_RADIUS-9.60+panel*1.60
		var rise := .40 if panel%2 == 0 else -.40
		var diagonal: MeshInstance3D = city._make_box("Gantry diagonal brace",Vector3(.12,.102,1.66),
			Vector3(-25,5.69,z+.80),brace_finish,false,self)
		diagonal.rotation.x = -atan2(rise,1.60)
		city._make_box("Gantry gusset",Vector3(.151,.178,.24),
			Vector3(-25,5.69+rise*.5,z+1.6),steel,false,self)

func plant_woodland() -> void:
	# Selected from ProtonScatter seed 725, spaced clear of the track and spectator areas.
	var placements := [
		Vector3(-64.47,.72,-53.74),Vector3(-59.42,.85,-52.22),
		Vector3(-73.13,.77,-57.20),Vector3(-70.37,.64,-54.08),
		Vector3(-54.04,.74,-54.56),Vector3(-58.91,.90,-61.05),
		Vector3(-21.11,.76,51.66),Vector3(-14.18,.83,62.23),
		Vector3(1.33,.68,57.34),Vector3(10.82,.81,61.38),
		Vector3(16.97,.74,55.75),Vector3(29.67,.67,51.78),
	]
	for index in placements.size():
		var entry: Vector3 = placements[index]
		var at := to_global(Vector3(entry.x,0,entry.z))
		city._make_tree(at,entry.y,city.TREE_SCENES[index%city.TREE_SCENES.size()])

func _build_service_bay() -> void:
	var bay := Node3D.new()
	bay.name = "Race service bay"
	add_child(bay)
	bay.position = Vector3(12,-.05,-6.5)
	var frame := Color("#405252")
	var roof := Color("#294b57")
	var steel := Color("#a8b7b7")
	var safety := Color("#e6b053")
	city._make_driving_surface("Service slab",Vector3(10.8,.08,8.2),Vector3(0,-.035,0),
		Color("#918c80"),false,bay)
	const FOOTING_TOP := .16
	const COLUMN_TOP := 4.645
	for x in [-4.8,4.8]:
		for z: float in [-3.35,3.35]:
			city._make_roadside_solid("Shelter column", Vector3(.19,COLUMN_TOP - FOOTING_TOP,.19),
				Vector3(x,(COLUMN_TOP + FOOTING_TOP) * .5,z), frame, false, bay)
			city._make_roadside_solid("Column footing", Vector3(.48,FOOTING_TOP,.48),
				Vector3(x,FOOTING_TOP * .5,z), steel, false, bay)
			var guard := city._make_box("Column impact guard",Vector3(.32,.68,.32),
				Vector3(x,.50,z),Color("#252927"),false,bay) as MeshInstance3D
			for band_y in [-.23,0.0,.23]:
				city._make_box("Guard front warning band",Vector3(.32,.12,.322),
					Vector3(0,band_y,0),safety,false,guard)
				city._make_box("Guard side warning band",Vector3(.324,.12,.32),
					Vector3(0,band_y,0),safety,false,guard)
		city._make_box("Longitudinal roof beam",Vector3(.16,.27,7.3),
			Vector3(x,4.51,0),frame,false,bay)
		city._make_box("Bay edge marking",Vector3(.065,.014,7.56),
			Vector3(x*.71,.016,0),safety,false,bay)
	var canopy: MeshInstance3D = city._make_box("Sloped standing seam roof",Vector3(10.65,.14,7.65),
		Vector3(0,4.78,0),roof,false,bay)
	canopy.rotation.x = deg_to_rad(2)
	for rib in range(-8,9):
		city._make_box("Standing seam",Vector3(.032,.032,7.65),
			Vector3(rib*.624,.078,0),roof.lightened(.18),false,canopy)
	_build_service_drainage(bay,steel)
	for z in [-3.32,0.0,3.32]:
		city._make_box("Cross beam",Vector3(9.6,.18,.16),Vector3(0,4.49,z),frame,false,bay)
		city._make_box("Service light housing",Vector3(2.48,.085,.16),
			Vector3(0,4.37,z),frame,false,bay)
		var lamp: SpotLight3D = city._add_entry_light(Vector3(0,4.32,z),
			Vector3(2.38,.026,.116),6.4,bay)
		lamp.name = "Service downlight %s" % z
		lamp.spot_angle = 43.0
		lamp.light_color = Color("#e0eef4")
		for x in [-1.04,1.04]:
			city._make_box("Service light latch",Vector3(.048,.045,.171),
				Vector3(x,4.343,z),steel,false,bay)
	var wrench_outline := PackedVector2Array([
		Vector2(-.33,-.105),Vector2(-.27,-.157),Vector2(.11,.008),Vector2(.22,-.027),
		Vector2(.32,.021),Vector2(.35,.099),Vector2(.24,.053),Vector2(.19,.109),
		Vector2(.29,.156),Vector2(.20,.17),Vector2(.11,.127),Vector2(.078,.069)])
	var wrench_mesh := SurfaceTool.new()
	wrench_mesh.begin(Mesh.PRIMITIVE_TRIANGLES)
	for index in Geometry2D.triangulate_polygon(wrench_outline):
		var point := wrench_outline[index]
		wrench_mesh.add_vertex(Vector3(point.x,point.y,0))
	var symbol := wrench_mesh.commit()
	var ink: StandardMaterial3D = city._material(Color("#f4efe1"),.8)
	ink.cull_mode = BaseMaterial3D.CULL_DISABLED
	ink.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var fastener_finish: StandardMaterial3D = city._material(steel,.35)
	for side in [-1, 1]:
		var sign := Node3D.new()
		sign.name = "Service sign %d" % side
		sign.position = Vector3(0,4.48,3.54*side)
		sign.rotation.y = PI if side < 0 else 0.0
		bay.add_child(sign)
		city._make_box("Service sign aluminium edge",Vector3(1.05,.48,.045),Vector3.ZERO,steel,false,sign)
		city._make_box("Service sign blue plate",Vector3(1.01,.44,.012),Vector3.BACK*.023,roof,false,sign)
		for x in [-.42,.42]:
			city._make_box("Service sign mounting plate",Vector3(.11,.35,.027),
				Vector3(x,0,-.035),frame,false,sign)
			city._make_box("Service sign mounting bracket",Vector3(.076,.20,.23),
				Vector3(x,0,-.145),frame,false,sign)
			for y in [-.139,.139]:
				var bolt := Vector3(x,y,.029)
				city._tube_between(sign,bolt,bolt+Vector3.BACK*.005,.021,fastener_finish)
				city._tube_between(sign,bolt+Vector3.BACK*.005,bolt+Vector3.BACK*.013,.014,fastener_finish)
		var wrench := MeshInstance3D.new()
		wrench.name = "Service sign wrench"
		wrench.mesh = symbol
		wrench.material_override = ink
		wrench.position = Vector3.BACK*.031
		sign.add_child(wrench)
	city._make_roadside_solid("Workbench",Vector3(2.1,1.03,.72),
		Vector3(-3.55,.515,-2.4),frame,false,bay)
	city._make_box("Workbench top",Vector3(2.18,.08,.77),
		Vector3(-3.55,1.04,-2.4),Color("#aa815e"),false,bay)
	for row in range(4):
		var y := .25+row*.19
		city._make_box("Tool drawer front",Vector3(1.82,.16,.03),
			Vector3(-3.55,y,-2.025),roof,false,bay)
		city._make_box("Drawer pull",Vector3(.49,.037,.04),
			Vector3(-3.55,y,-1.996),steel,false,bay)
	for x in [-4.47,-2.63]:
		city._make_box("Tool board upright",Vector3(.054,.77,.055),
			Vector3(x,1.425,-2.73),frame,false,bay)
	city._make_box("Tool board",Vector3(1.82,.58,.045),
		Vector3(-3.55,1.49,-2.73),roof,false,bay)
	for row in range(3):
		city._make_box("Tool hanger rail",Vector3(1.72,.026,.027),
			Vector3(-3.55,1.33+row*.16,-2.699),frame,false,bay)
	var metal: StandardMaterial3D = city._material(steel,.32)
	for tool in range(5):
		var grip := Vector3(-4.22+tool*.153,1.41+tool*.018,-2.646)
		city._tube_between(bay,grip,grip+Vector3.UP*.18,.016,metal)
		city._make_box("Hanging screwdriver handle",Vector3(.045,.108,.042),grip,
			Color("#be773e") if tool % 2 == 0 else frame,false,bay)
	var vice := Vector3(-2.87,1.08,-2.14)
	var cast_iron := Color("#315b68")
	city._make_box("Bench vise base",Vector3(.29,.047,.29),vice+Vector3.UP*.023,frame,false,bay)
	city._make_box("Bench vise casting",Vector3(.21,.116,.28),vice+Vector3.UP*.101,cast_iron,false,bay)
	for z in [-.103,.094]:
		var jaw := vice+Vector3(0,.177,z)
		city._make_box("Bench vise jaw",Vector3(.232,.105,.07),jaw,cast_iron,false,bay)
		city._make_box("Steel jaw insert",Vector3(.225,.028,.02),
			jaw+Vector3(0,.051,-signf(z)*.027),steel,false,bay)
	var screw := vice+Vector3(0,.104,.184)
	city._tube_between(bay,vice+Vector3(0,.104,.02),screw,.026,metal)
	city._tube_between(bay,screw-Vector3(.115,.029,0),screw+Vector3(.115,.029,0),.011,metal)
	var tyre := TorusMesh.new()
	tyre.inner_radius = .38
	tyre.outer_radius = .76
	tyre.rings = 24
	tyre.ring_segments = 12
	tyre.material = city._material(Color("#292927"),.9)
	var stack_center := Vector3(3.88,0,-2.15)
	var pallet_top := .14
	var pallet_finish := Color("#50656b")
	for x in [-.58,0.0,.58]:
		city._make_box("Tyre pallet runner",Vector3(.09,.105,1.58),
			stack_center+Vector3(x,.0525,0),pallet_finish,false,bay)
	for z in [-.70,-.35,0.0,.35,.70]:
		city._make_box("Tyre pallet crossmember",Vector3(1.59,.035,.15),
			stack_center+Vector3(0,.1225,z),pallet_finish,false,bay)
	for x in [-.57,.57]:
		for z in [-.57,.57]:
			city._make_box("Tyre pallet corner stop",Vector3(.095,.12,.095),
				stack_center+Vector3(x,.174,z),Color("#cd923e"),false,bay)
	city.roadside_solids.append(AABB(bay.to_global(stack_center)-Vector3(.81,2,.81),
		Vector3(1.62,3.15+pallet_top,1.62)))
	var lug := BoxMesh.new()
	lug.size = Vector3(.105,.205,.117)
	lug.material = city._material(Color("#373733"),.92)
	var tread := MultiMesh.new()
	tread.transform_format = MultiMesh.TRANSFORM_3D
	tread.mesh = lug
	tread.instance_count = 3*24*2
	var blocks := MultiMeshInstance3D.new()
	blocks.name = "Directional spare tyre tread"
	blocks.multimesh = tread
	bay.add_child(blocks)
	var instance := 0
	for level in range(3):
		var spare := MeshInstance3D.new()
		spare.name = "Monster truck spare tyre"
		spare.mesh = tyre
		bay.add_child(spare)
		spare.position = stack_center+Vector3.UP*(pallet_top+.196+level*.36)
		for step in range(24):
			for side in [-1,1]:
				var angle: float = TAU*(step+.13*side)/24.0+.11*level
				var around := Basis(Vector3.UP,angle)
				var axes := around*Basis(Vector3.BACK,side*.47)*Basis(Vector3.RIGHT,-side*.34)
				var center := spare.position+around*Vector3(0,side*.085,.735)
				tread.set_instance_transform(instance,Transform3D(axes,center))
				instance += 1

func _build_service_drainage(bay: Node3D, steel: Color) -> void:
	var gutter := Node3D.new()
	gutter.name = "Service roof gutter"
	bay.add_child(gutter)
	gutter.position = Vector3(0,4.59,3.87)
	gutter.rotation.z = deg_to_rad(-.32)
	city._make_box("Gutter bottom",Vector3(10.68,.027,.17),Vector3.ZERO,steel,false,gutter)
	for edge in [-.083,.083]:
		city._make_box("Gutter side",Vector3(10.68,.129,.027),Vector3(0,.061,edge),steel,false,gutter)
	for end in [-5.33,5.33]:
		city._make_box("Gutter end cap",Vector3(.026,.13,.193),Vector3(end,.061,0),steel,false,gutter)
	for bracket in range(10):
		city._make_box("Gutter hanger",Vector3(.044,.045,.30),
			Vector3(-4.8+bracket*1.065,.024,-.045),steel.darkened(.16),false,gutter)
	var pipe_x := 4.8
	var route := [
		Vector3(pipe_x,4.58,3.87),Vector3(pipe_x,4.42,3.87),
		Vector3(pipe_x,4.12,3.59),Vector3(pipe_x,.35,3.59),
		Vector3(pipe_x,.20,3.77),
	]
	var pipe_finish: StandardMaterial3D = city._material(steel,.45)
	for index in range(route.size()-1):
		var from: Vector3 = route[index]
		var to: Vector3 = route[index+1]
		var tube := CylinderMesh.new()
		tube.top_radius = .057
		tube.bottom_radius = .057
		tube.height = from.distance_to(to)+.033
		tube.radial_segments = 12
		tube.material = pipe_finish
		var segment := MeshInstance3D.new()
		segment.name = "Rainwater downpipe section"
		segment.mesh = tube
		bay.add_child(segment)
		segment.position = (from+to)*.5
		segment.basis = Basis(Quaternion(Vector3.UP,to.direction_to(from)))
	for height in [.91,2.4,3.86]:
		city._make_box("Downpipe strap",Vector3(.137,.045,.122),
			Vector3(pipe_x,height,3.59),steel.darkened(.25),false,bay)
		city._make_box("Downpipe strap spacer",Vector3(.075,.034,.093),
			Vector3(pipe_x,height,3.483),steel.darkened(.25),false,bay)

func _build_grandstand(side: int) -> void:
	var stand := Node3D.new()
	stand.name = "Gravel course grandstand"
	add_child(stand,true)
	stand.position = Vector3(0,-.18,side*46.0)
	stand.rotation.y = PI if side < 0 else 0.0
	var frame := Color("#455954")
	var aluminium := Color("#b0b5ac")
	var roof := Color("#314c51")
	var seating := Color("#a1825c")
	for x in [-7.3,7.3]:
		for z in [-1.72,1.66]:
			city._make_roadside_solid("Canopy steel column",Vector3(.17,4.0,.17),
				Vector3(x,1.99,z),frame,false,stand)
		city._make_box("Column concrete foot",Vector3(.43,.13,.43),Vector3(x,.065,-1.72),
			Color("#9a978b"),false,stand)
	# The walk links both ends of the stand to the central stairs.
	var path_finish := Color("#a49f91")
	for section in range(10):
		var x := (section-4.5)*1.76
		city._make_driving_surface("Grandstand approach panel",Vector3(1.76,.11,1.9),
			Vector3(x,.049,-3.285),path_finish,false,stand)
		if section > 0:
			city._make_box("Paving expansion joint",Vector3(.022,.007,1.86),
				Vector3(x-.88,.107,-3.285),frame,false,stand)
	for side_post in [-1,1]:
		for offset in [2.4,5.4,8.35]:
			var x: float = side_post*offset
			city._make_roadside_solid("Walkway bollard",Vector3(.13,.74,.13),
				Vector3(x,.47,-4.18),frame,false,stand)
			city._make_box("Bollard reflective band",Vector3(.139,.063,.139),
				Vector3(x,.739,-4.18),Color("#e6bc62"),false,stand)
	var canopy: MeshInstance3D = city._make_box("Pitched canopy",Vector3(15.7,.12,4.4),
		Vector3(0,3.98,0),roof,false,stand)
	canopy.rotation.x = deg_to_rad(3)
	for rib in range(-9,10):
		var seam: MeshInstance3D = city._make_box("Canopy standing seam",Vector3(.035,.047,4.37),
			Vector3(rib*.81,.066,0),roof.lightened(.17),false,canopy)
		seam.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for row in range(3):
		var z := -1.32+row*.91
		var height := .29+row*.34
		for block in [-1,1]:
			var x: float = block*4.18
			city._make_driving_surface("Grandstand foot deck",Vector3(6.56,.10,.91),
				Vector3(x,height-.05,z),aluminium,false,stand)
			city._make_roadside_solid("Bench plank",Vector3(6.56,.105,.32),
				Vector3(x,height+.37,z+.26),seating,false,stand)
			city._make_box("Steel bench rail",Vector3(6.48,.10,.14),
				Vector3(x,height+.255,z+.26),frame,false,stand)
			for leg in [-2.7,0,2.7]:
				city._make_box("Bleacher support",Vector3(.092,height+.34,.105),
					Vector3(x+leg,(height+.34)*.5,z+.28),frame,false,stand)
	for tread in range(7):
		var height := .145+tread*.162
		var at := Vector3(0,height*.5,-2.14+tread*.475)
		city._make_driving_surface("Central stair tread",Vector3(1.43,height,.485),at,aluminium,false,stand)
		city._make_box("Anti-slip tread edge",Vector3(1.39,.018,.052),Vector3(0,height+.004,at.z-.215),
			frame,false,stand)
	for x in [-7.39,-.76,.76,7.39]:
		for row in range(3):
			var z := -1.85+row*1.35
			var height := .98+row*.46
			city._make_roadside_solid("Aisle handrail upright",Vector3(.052,height,.052),
				Vector3(x,height*.5,z),frame,false,stand)
		var lower := Vector3(x,.96,-1.88)
		var upper := Vector3(x,1.92,.88)
		var rail: MeshInstance3D = city._make_box("Sloped aisle handrail",
			Vector3(.068,.063,lower.distance_to(upper)),(lower+upper)*.5,frame,false,stand)
		rail.basis = Basis.looking_at(lower.direction_to(upper))
	for side_rail in [-1,1]:
		for rear_post in [.82,4.07,7.36]:
			city._make_roadside_solid("Rear guardrail upright",Vector3(.059,1.05,.059),
				Vector3(side_rail*rear_post,1.46,1.09),frame,false,stand)
		city._make_roadside_solid("Rear guardrail",Vector3(6.67,.066,.059),Vector3(side_rail*4.07,1.97,1.09),
			frame,false,stand)

func _build_start_lights() -> void:
	var center := Vector3(-25.05,4.81,TURN_RADIUS)
	start_tone.name = "Starting signal"
	start_tone.bus = &"Traffic and radio"
	start_tone.position = center
	start_tone.unit_size = 10.0
	start_tone.max_distance = 42.0
	start_tone.volume_db = -12.0
	add_child(start_tone)
	applause.name = "Grandstand applause"
	applause.bus = &"Traffic and radio"
	add_child(applause)
	city._make_box("Start signal mounting rail",Vector3(.34,.14,2.7),center+Vector3.UP*.26,Color("#415050"),false,self)
	for offset in [-1.03,1.03]:
		city._make_box("Signal rail hanger",Vector3(.099,.20,.108),
			center+Vector3(0,.35,offset),Color("#667576"),false,self)
		city._make_box("Signal beam clamp plate",Vector3(.44,.037,.19),
			center+Vector3(.05,.423,offset),Color("#415050"),false,self)
	var gasket := TorusMesh.new()
	gasket.inner_radius = .139
	gasket.outer_radius = .170
	gasket.rings = 32
	gasket.ring_segments = 8
	gasket.material = city._material(Color("#151d20"),.75)
	for index in range(4):
		var at := center + Vector3.BACK*(index-1.5)*.59
		city._make_box("Start light enclosure",Vector3(.28,.42,.49),at,Color("#263438"),false,self)
		city._make_box("Start light visor",Vector3(.41,.084,.51),at+Vector3(-.12,.21,0),Color("#213036"),false,self)
		var bezel := MeshInstance3D.new()
		bezel.name = "Signal lens retaining ring"
		bezel.mesh = gasket
		bezel.rotation.z = PI*.5
		bezel.position = at+Vector3.LEFT*.177
		add_child(bezel)
		for y in [-.16,.16]:
			for z in [-.195,.195]:
				city._make_box("Signal face fastener",Vector3(.018,.035,.035),
					at+Vector3(-.145,y,z),Color("#87908a"),false,self)
		var mesh := CylinderMesh.new()
		mesh.top_radius = .14
		mesh.bottom_radius = .14
		mesh.height = .055
		mesh.radial_segments = 24
		var backing := MeshInstance3D.new()
		backing.name = "Recessed signal lens"
		backing.mesh = mesh
		backing.material_override = city._material(Color("#252a2b"),.23)
		backing.position = at+Vector3.LEFT*.155
		backing.rotation.z = PI*.5
		add_child(backing,true)
		var lens := MeshInstance3D.new()
		lens.name = "Green start lens" if index == 3 else "Red countdown lens"
		lens.mesh = mesh
		lens.position = backing.position+Vector3.LEFT*.019
		lens.rotation.z = PI*.5
		lens.material_override = city._material(Color("#42fa76") if index == 3 else Color("#ff3524"),.28,true)
		add_child(lens,true)
		if index == 3:
			green_start_light = lens
		else:
			red_start_lights.append(lens)
	_refresh_start_lights()

func _refresh_start_lights() -> void:
	var reds := ceili(-clock) if waiting_for_start() else 0
	for i in red_start_lights.size():
		red_start_lights[i].visible = i < reds
	green_start_light.visible = race_active and clock >= 0.0 and clock < 2.0
	var signal_index := reds if reds > 0 or green_start_light.visible else -1
	if signal_index == last_signal:
		return
	last_signal = signal_index
	if signal_index < 0:
		start_tone.stop()
		return
	start_tone.stream = preload("res://audio/race_go.wav") if reds == 0 else preload("res://audio/race_ready.wav")
	start_tone.play()

func cancel() -> void:
	applause.stop()
	race_active = false
	rival_engine.stop()
	rival_landing.stop()
	gate_marker.hide()
	_refresh_start_lights()

func _build_corner_signs() -> void:
	var yellow := Color("#e6bc50")
	var steel := Color("#67736f")
	for turn_start: float in [STRAIGHT,2.0*STRAIGHT+TURN]:
		for offset: float in [5,23,43]:
			var road := pose(turn_start+offset)
			var sign := Node3D.new()
			sign.name = "Left bend marker"
			add_child(sign,true)
			sign.transform = Transform3D(road.basis,road.origin+road.basis.x*(HALF_WIDTH+1.65))
			var ground := sign.global_position
			sign.position.y = city._surface_height(ground.x,ground.z)
			for x in [-.84,.84]:
				var post: MeshInstance3D = city._make_box("Marker galvanized post",Vector3(.095,1.66,.102),
					Vector3(x,.79,-.08),steel,false,sign)
				var bounds := post.global_transform * post.get_aabb()
				city.roadside_solids.append(bounds)
				city._make_box("Marker post cap",Vector3(.108,.032,.115),
					Vector3(x,1.63,-.08),steel.darkened(.24),false,sign)
			for height in [1.18,1.60]:
				city._make_box("Rear aluminium mounting channel",Vector3(2.22,.065,.044),
					Vector3(0,height,-.064),steel.lightened(.20),false,sign)
				for x in [-.84,.84]:
					city._make_box("Post clamp saddle",Vector3(.153,.061,.092),
						Vector3(x,height,-.115),steel.darkened(.19),false,sign)
					for side in [-1,1]:
						city._make_box("Clamp nut",Vector3(.034,.036,.027),
							Vector3(x+side*.061,height,-.169),steel.lightened(.32),false,sign)
			city._make_box("Folded sign backing",Vector3(2.40,.83,.09),Vector3(0,1.42,0),steel,false,sign)
			city._make_box("Dark direction panel",Vector3(2.32,.75,.023),Vector3(0,1.42,.057),
				Color("#263234"),false,sign)
			for x in [-.73,0,.73]:
				for side in [-1,1]:
					var stripe: MeshInstance3D = city._make_box("Reflective chevron",Vector3(.145,.39,.015),
						Vector3(x,1.42+side*.132,.078),yellow,false,sign)
					stripe.rotation.z = -side*.64
			for x in [-1.086,1.086]:
				for y in [1.13,1.71]:
					city._make_box("Panel rivet",Vector3(.035,.035,.027),Vector3(x,y,.079),steel,false,sign)

func _build_corner_tyres() -> void:
	var tyre := TorusMesh.new()
	tyre.inner_radius = .31
	tyre.outer_radius = .56
	tyre.rings = 24
	tyre.ring_segments = 12
	var rubber: StandardMaterial3D = city._material(Color.WHITE,.90)
	rubber.vertex_color_use_as_albedo = true
	tyre.material = rubber
	var transforms: Array[Transform3D] = []
	var finishes: Array[Color] = []
	for turn_start: float in [STRAIGHT,2.0*STRAIGHT+TURN]:
		for step in range(2,19):
			var frame := pose(turn_start+TURN*step/20.0)
			var at := frame.origin-frame.basis.x*(HALF_WIDTH+1.30)
			var world := to_global(at)
			at.y = city._surface_height(world.x,world.z)+.09
			for layer in range(3):
				var center := at+Vector3(layer*.028,layer*.171,-layer*.018)
				var axes := Basis(Vector3.FORWARD,deg_to_rad(3.0*layer)).scaled_local(Vector3(1,.74,1))
				transforms.append(Transform3D(axes,center))
				var worn := Color("#d0cfc1") if step%5 != 0 else Color("#dc8e3b")
				finishes.append(worn.darkened(.07*(2-layer)))
			city.roadside_solids.append(AABB(to_global(at)-Vector3(.58,.42,.58),Vector3(1.16,.90,1.16)))
	var stacks := MultiMeshInstance3D.new()
	stacks.name = "Painted corner tyre stacks"
	stacks.multimesh = MultiMesh.new()
	stacks.multimesh.transform_format = MultiMesh.TRANSFORM_3D
	stacks.multimesh.use_colors = true
	stacks.multimesh.mesh = tyre
	stacks.multimesh.instance_count = transforms.size()
	add_child(stacks,true)
	for i in transforms.size():
		stacks.multimesh.set_instance_transform(i,transforms[i])
		stacks.multimesh.set_instance_color(i,finishes[i])

func _barrier(at: Vector3, size: Vector3) -> void:
	var center := at+Vector3.UP*.28
	city.roadside_solids.append(AABB(to_global(center)-size*.5-Vector3.UP*2.0,size+Vector3.UP*2.0))
	var section := PackedVector2Array([
		Vector2(-.5,-.5),Vector2(.5,-.5),Vector2(.5,-.30),
		Vector2(.29,-.06),Vector2(.21,.5),Vector2(-.21,.5),
		Vector2(-.29,-.06),Vector2(-.5,-.30),
	])
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	surface.set_material(city._material(Color("#929288"),.9))
	for index in section.size():
		var a := section[index]*Vector2(size.z,size.y)
		var b := section[(index+1)%section.size()]*Vector2(size.z,size.y)
		var left_a := Vector3(-size.x*.5,a.y,a.x)
		var left_b := Vector3(-size.x*.5,b.y,b.x)
		var right_a := Vector3(size.x*.5,a.y,a.x)
		var right_b := Vector3(size.x*.5,b.y,b.x)
		for point in [left_a,right_b,right_a,left_a,left_b,right_b,
			Vector3(-size.x*.5,0,0),left_b,left_a,Vector3(size.x*.5,0,0),right_a,right_b]:
			surface.set_smooth_group(-1)
			surface.add_vertex(point)
	surface.generate_normals()
	var block := MeshInstance3D.new()
	block.name = "Profiled concrete safety block"
	block.mesh = surface.commit()
	block.position = center
	add_child(block)
	for i in [-1,0,1]:
		var reflector_x: float = i*1.07
		for side in [-1,1]:
			city._make_box("Safety block reflector",Vector3(.17,.115,.025),
				center+Vector3(reflector_x,size.y*.27,side*size.z*.26),
				Color("#c87b35"),false,self)

func pose(distance: float) -> Transform3D:
	var along := fposmod(distance,LAP)
	var direction: Vector3
	var point: Vector3
	if along < STRAIGHT:
		direction = Vector3.RIGHT
		point = Vector3(along-HALF_STRAIGHT,0,TURN_RADIUS)
	elif along < STRAIGHT+TURN:
		var angle := (along-STRAIGHT)/TURN_RADIUS
		direction = Vector3(cos(angle),0,-sin(angle))
		point = Vector3(HALF_STRAIGHT+TURN_RADIUS*sin(angle),0,TURN_RADIUS*cos(angle))
	elif along < 2.0*STRAIGHT+TURN:
		direction = Vector3.LEFT
		point = Vector3(HALF_STRAIGHT-(along-STRAIGHT-TURN),0,-TURN_RADIUS)
	else:
		var angle := (along-2.0*STRAIGHT-TURN)/TURN_RADIUS
		direction = Vector3(-cos(angle),0,sin(angle))
		point = Vector3(-HALF_STRAIGHT-TURN_RADIUS*sin(angle),0,-TURN_RADIUS*cos(angle))
	return Transform3D(Basis.looking_at(direction),point)

func _ramp_height(distance: float) -> float:
	var height := 0.0
	for start in RAMPS:
		var offset: float = distance-start
		if offset >= 0.0 and offset <= RAMP_RUN:
			height = maxf(height,1.78*(smoothstep(0.0,6.0,offset)-smoothstep(6.6,RAMP_RUN,offset)))
	return height

func altitude(distance: float, across: float) -> float:
	var along := fposmod(distance,LAP)
	var turning := smoothstep(0,8,along-STRAIGHT)-smoothstep(TURN-8,TURN,along-STRAIGHT)
	turning += smoothstep(0,8,along-2.0*STRAIGHT-TURN)-smoothstep(TURN-8,TURN,along-2.0*STRAIGHT-TURN)
	return .025 + _ramp_height(along) + turning*.82*pow(clampf(across/HALF_WIDTH,0,1),2)

func heights_at(x: float, z: float) -> float:
	var px := x-CENTER.x
	var pz := z-CENTER.z
	var radial_x := maxf(absf(px)-HALF_STRAIGHT,0)
	var radius := Vector2(radial_x,pz).length()
	var cross := radius-TURN_RADIUS
	if absf(cross) > HALF_WIDTH:
		return -INF
	var distance: float
	if radial_x <= 0.0:
		distance = px+HALF_STRAIGHT if pz >= 0.0 else STRAIGHT+TURN+HALF_STRAIGHT-px
	else:
		var angle := atan2(radial_x,pz if px > 0 else -pz)
		distance = (STRAIGHT if px>0 else 2.0*STRAIGHT+TURN)+angle*TURN_RADIUS
	return altitude(distance,cross)

func launch_speed(previous: Vector3, current: Vector3, delta: float) -> float:
	var travel := (current.x-previous.x)/maxf(delta,.00001)
	if absf(travel) < 5.0:
		return 0.0
	for start in RAMPS:
		var crest := pose(start+6.05)
		var heading := -crest.basis.z
		var point := to_global(crest.origin)
		if absf(current.z-point.z) < HALF_WIDTH-.38 and travel*heading.x > 0.0 \
			and (previous-point).dot(heading) < 0 and (current-point).dot(heading) >= 0:
			return minf(3.1,absf(travel)*.33)
	return 0.0

func _build_road() -> void:
	var finish: ShaderMaterial = city._noise_material(Color("#967449"),Color("#b8925e"),6.0,.38)
	finish.set_shader_parameter("use_instance_tint",true)
	city.ground_finishes.append(finish)
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	surface.set_material(finish)
	const SAMPLES := 520
	var edges := PackedFloat32Array([-HALF_WIDTH,-8.60,-7.7])
	for wheel_line in [-4.47,-2.13,2.13,4.47]:
		for offset in [-1.25,-.66,-.28,0.0,.29,.68,1.26]:
			edges.append(wheel_line+offset)
	edges.append_array(PackedFloat32Array([7.7,8.60,HALF_WIDTH]))
	edges.sort()
	for i in range(SAMPLES):
		var a := LAP*i/SAMPLES
		var b := LAP*(i+1)/SAMPLES
		for strip in range(edges.size()-1):
			var left := edges[strip]
			var right := edges[strip+1]
			var p := Vector2(a,left)
			var q := Vector2(a,right)
			var r := Vector2(b,right)
			var t := Vector2(b,left)
			for sample in [p,r,q,p,t,r]:
				surface.set_color(_gravel_tint(sample.x,sample.y))
				surface.add_vertex(_vertex(sample.x,sample.y))
	surface.generate_normals()
	surface.index()
	var mesh := MeshInstance3D.new()
	mesh.name = "Shaped dirt course"
	mesh.mesh = surface.commit()
	add_child(mesh,true)

func _gravel_tint(distance: float, across: float) -> Color:
	var phase := TAU*distance/LAP
	var track_wander := .12*sin(phase*17) + .09*cos(phase*31)
	var spread := absf(across+track_wander)
	var groove := minf(absf(spread-2.13),absf(spread-4.47))
	var compacted := (1.0-smoothstep(.15,.80,groove))*(.12+.05*sin(phase*29+across))
	var shoulder := smoothstep(7.5,HALF_WIDTH,absf(across))
	var warm_gravel := Color(.99,.97,.94).lerp(Color(.75,.70,.65),shoulder)
	return warm_gravel.darkened(compacted)

func _vertex(distance: float, across: float) -> Vector3:
	var road := pose(distance)
	return road.origin + road.basis.x*across + Vector3.UP*altitude(distance,across)

const STAGING := START_LINE + Vector3(-3,0,-3.3)
const COUNTDOWN := 3.0
const PRIZE := 35
const GATE_COUNT := 12
var rival: Node3D
var rival_wheels: Array[Node3D] = []
var rival_engine: AudioStreamPlayer3D
var rival_landing := AudioStreamPlayer3D.new()
var rival_distance := 0.0
var rival_bounds := -1
var race_active := false
var clock := 0.0
var next_gate := 0
var gate_marker: MeshInstance3D
var result := ""

func _build_rival() -> void:
	rival = preload("res://vehicles/monster_truck.glb").instantiate()
	add_child(rival)
	rival_wheels = city._rig_wheels(rival)
	var driver: Node3D = city._add_seated_occupant(rival,"Monster Truck",Vector3.ZERO,true,false)
	driver.scale = Vector3.ONE * city.MONSTER_DRIVER_SCALE
	var cushion := rival.find_child("Seat cushion", true, false) as MeshInstance3D
	var seat_top := cushion.position + Vector3.UP*cushion.get_aabb().end.y
	driver.position = seat_top - Vector3.UP*(.64*driver.scale.y+.012)
	var floor_top: float = city.MONSTER_FOOTBOARD_Y
	var shoe_bottom := preload("res://characters/Trainer.obj").get_aabb().position.y
	var ankle_y := (floor_top-driver.position.y)/driver.scale.y + .045 - shoe_bottom
	city._build_driving_legs(driver,"Rival driver legs",Vector3(.16,.71,-.32),Vector3(.15,ankle_y,-.32))
	driver.get_node("Rival driver legs").show()
	var steering_wheel := rival.find_child("Steering wheel",true,false) as Node3D
	city._add_gripping_hands(driver)
	for arm: Node3D in driver.get_meta("arms"):
		arm.rotation.x = 0.0
		arm.get_child(1).hide()
		city._fit_driver_arm(arm,steering_wheel.to_global(Vector3.RIGHT * signf(arm.position.x) * -.149))
	var engine_profile: Dictionary = city.vehicle_audio.profile("monster_truck")
	var exhaust: AudioStreamWAV = city.vehicle_audio.loop(engine_profile.engine)
	rival_engine = AudioStreamPlayer3D.new()
	rival_engine.name = "Rival V8 exhaust"
	rival_engine.stream = exhaust
	rival_engine.bus = &"Engines"
	rival_engine.position = Vector3(0,1.3,-1.7)
	rival_engine.unit_size = 8.0
	rival_engine.max_distance = 55.0
	rival_engine.doppler_tracking = AudioStreamPlayer3D.DOPPLER_TRACKING_IDLE_STEP
	rival.add_child(rival_engine)
	rival_landing.name = "Rival suspension"
	rival_landing.stream = preload("res://audio/suspension_landing.wav")
	rival_landing.bus = rival_engine.bus
	rival_landing.unit_size = rival_engine.unit_size
	rival_landing.max_distance = rival_engine.max_distance
	rival_landing.position.y = .6
	rival_landing.volume_db = -13.0
	rival_landing.pitch_scale = .83
	rival.add_child(rival_landing)
	var color: Material = city._material(Color("#237aa1"),.36)
	for body: MeshInstance3D in rival.find_children("*","MeshInstance3D",true,false):
		for index in body.mesh.get_surface_count():
			var finish: Material = body.mesh.surface_get_material(index)
			if finish and finish.resource_name.begins_with("Candy apple red"):
				body.set_surface_override_material(index,color)
	rival_bounds = city.building_bounds.size()
	city.building_bounds.append(AABB())
	_pose_rival(0)
	gate_marker = city._make_box("Next race gate",Vector3(16.0,.048,.32),Vector3.ZERO,Color("#8ce8bf"),false,self)
	gate_marker.hide()

func can_start() -> bool:
	return city.vehicle_index in city.COURSE_VEHICLES and city.ambulance.visible and not city.walker.visible \
		and not race_active and absf(city.speed) < .20 and city.ambulance.position.distance_to(STAGING) < 5.2

func start() -> void:
	if not can_start():
		return
	applause.stop()
	race_active = true
	result = ""
	clock = -COUNTDOWN
	rival_engine.pitch_scale = .65
	rival_engine.volume_db = -13.0
	rival_engine.play()
	next_gate = 0
	rival_distance = 0.0
	city.ambulance.position = STAGING
	city.ambulance.position.y = city._surface_height(STAGING.x, STAGING.z)
	city.ambulance.rotation.y = -PI*.5
	city._fit_monster_suspension(city.vehicle_model, city.player_wheels, 0.0)
	city.road_driver_mount.basis = city.vehicle_model.basis * Basis(Vector3.UP, PI)
	city.speed = 0.0
	_pose_rival(0)
	_show_gate()
	_refresh_start_lights()

func _pose_rival(distance: float) -> void:
	var previous_heading := rival.global_basis.z
	var previous_wheel_positions: Array[Vector3] = []
	if distance > 0.0:
		for wheel in rival_wheels:
			previous_wheel_positions.append(wheel.global_position)
	var progress := 7.0+rival_distance
	var frame := pose(progress)
	rival.position = frame.origin + frame.basis.x*3.3 + Vector3.UP*altitude(progress,3.3)
	rival.set_meta("monster_level",frame.basis.rotated(Vector3.UP,PI))
	var clearance := 0.0
	for ramp in RAMPS:
		var launch := float(ramp) + 6.05
		var span := 5.5
		var flight := clampf((fposmod(progress,LAP) - launch) / span, 0, 1)
		# Detect the crossing even if a long frame skips the last part of the arc.
		if race_active and distance > 0.0 and fposmod(progress - launch - span, LAP) < distance:
			rival_landing.play()
		clearance += 3.2*flight*(1.0-flight)
	rival.position.y += clearance
	city._fit_monster_suspension(rival,rival_wheels,clearance)
	if distance > 0.0:
		# Ignore vertical movement from the suspension and jumps when measuring ground travel.
		var heading := previous_heading + rival.global_basis.z
		heading.y = 0.0
		heading = heading.normalized()
		for i in rival_wheels.size():
			var wheel := rival_wheels[i]
			var travel := (wheel.global_position - previous_wheel_positions[i]).dot(heading)
			wheel.rotate_x(-travel / float(wheel.get_meta("radius")))
	city.replace_building_bound(rival_bounds, rival.global_transform * AABB(Vector3(-1.43,-.29,-2.55),Vector3(2.86,3.8,5.1)))

func _show_gate() -> void:
	var distance := 10.0+LAP*(next_gate+1)/GATE_COUNT
	var frame := pose(distance)
	gate_marker.transform = frame
	# Local X spans the width of the gate.
	gate_marker.position.y = altitude(distance,0)+.07
	gate_marker.visible = race_active

func sync_rival_audio(suspended: bool) -> void:
	if suspended and applause.playing:
		applause.stop()
	if not race_active:
		return
	if suspended:
		start_tone.stop()
		rival_engine.stop()
		rival_landing.stop()
	elif not rival_engine.playing:
		rival_engine.play()

func advance(delta: float, previous: Vector3) -> void:
	if not race_active:
		return
	if city.walker.visible or city.vehicle_index not in city.COURSE_VEHICLES \
		or absf(city.ambulance.position.x-CENTER.x) > 85.0 or absf(city.ambulance.position.z) > 48:
		cancel()
		return
	clock += delta
	_refresh_start_lights()
	if clock < 0:
		return
	rival_engine.pitch_scale = move_toward(rival_engine.pitch_scale,1.57,delta * 1.4)
	rival_engine.volume_db = move_toward(rival_engine.volume_db,-5.5,delta * 14.0)
	var before := rival_distance
	# Only the part of this update after the start signal contributes to travel.
	rival_distance += minf(clock, delta) * 7.0
	_pose_rival(rival_distance-before)
	var target := pose(10.0+LAP*(next_gate+1)/GATE_COUNT)
	var point := to_local(city.ambulance.position)
	var front := -target.basis.z
	var past := (point-target.origin).dot(front)
	var previous_point := to_local(previous)
	var was := (previous_point-target.origin).dot(front)
	var rival_finish := LAP + 3.0
	if was <= 0.0 and past >= 0.0 and past > was:
		var crossing_fraction := -was / (past - was)
		var crossing_point := previous_point.lerp(point, crossing_fraction)
		if absf((crossing_point - target.origin).dot(target.basis.x)) < HALF_WIDTH:
			next_gate += 1
			if next_gate == GATE_COUNT:
				finish(lerpf(before, rival_distance, crossing_fraction) < rival_finish)
				return
			_show_gate()
	if rival_distance >= rival_finish:
		finish(false)


func finish(won: bool) -> void:
	if not race_active:
		return
	cancel()
	applause.stream = preload("res://audio/race_victory.wav") if won else preload("res://audio/race_finish.wav")
	applause.volume_db = -13.0 if won else -17.0
	applause.play()
	result = "Race won · 35 coins" if won else "The other truck won"
	if won:
		city._reward_delivery(PRIZE)
		city.phone.record_delivery(result,city.VEHICLE_NAMES_ALL[city.vehicle_index])
		city.phone.receive(result)
		city._save_checkpoint()
	city.message = tr(result)
	city.message_timer = 5.0

func waiting_for_start() -> bool:
	return race_active and clock < 0.0

func hint() -> String:
	if waiting_for_start():
		return str(ceili(-clock))
	if race_active:
		return tr("Checkpoint %d / %d") % [next_gate+1,GATE_COUNT]
	if can_start():
		return city._movement_hint(tr("Press {help} to start the race"))
	return ""
