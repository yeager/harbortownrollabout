extends Node3D

const SITE := Vector3(-437.5, 0, 65)
const MAP_STOP := SITE + Vector3(-11, 0, -18)
const CHASSIS := preload("res://vehicles/tipper.glb")
const CYCLE := 60.0
const PALLET_HANDOFF_TIME := 17.0
const PALLET_COUNT := 3
const DELIVERY_TRAVEL := 7.0
const LIFT_DEPLOY_START := 32.0
const UNLOAD_START := 33.0
const UNLOAD_SLOT := 5.0
const UNLOAD_END := UNLOAD_START + PALLET_COUNT * UNLOAD_SLOT
const LIFT_STOW_END := UNLOAD_END + 2.0
const LIFT_DEPLOYED_Z := 4.92
const LIFT_LOW_DECK_Y := .11
const LIFT_DECK_TOP := .05
const LIFT_RAMP_HEEL_Z := .72
const LIFT_RAMP_TIP_Z := 1.01
const LIFT_RAMP_TIP_Y := -.055
const RECEIVED_PALLET_BOUNDS := AABB(Vector3(-.56,-.15,-.415), Vector3(1.12,1.005,.83))
const UNLOAD_AREA := AABB(Vector3(-1.45,0,4.18), Vector3(7.2,2.55,2.75))
const FLOOR := 1.29
const BAY := -5.4
const TRUCK_Z := -15.0
const FORK_OFFSET := -1.93
const FORKLIFT_HOME_Z := -4.2
const PICKUP_Z := -6.3
const INSERT_Z := -9.48
const PALLET_ENTRY := INSERT_Z + FORK_OFFSET - TRUCK_Z
const FORK_TIP_Z := -2.645
const FORK_UNDERSIDE := .0425
const CARGO_FLOOR_REAR := 4.135
const FORKLIFT_AT_SILL := TRUCK_Z + CARGO_FLOOR_REAR - FORK_TIP_Z
const FORKS_CLEAR_FLOOR := FLOOR - FORK_UNDERSIDE
const TRUCK_FOOTPRINT := AABB(Vector3(-1.43,0,-4.1), Vector3(2.86,4.1,8.37))
const FORKLIFT_FOOTPRINT := AABB(Vector3(-.81,0,-2.65), Vector3(1.62,2.96,4.07))
const STEEL := Color("#39454b")
const TRIM := Color("#26343c")
const PAINT := Color("#e6a224")
const CLADDING := Color("#829ca4")
const WOOD := Color("#ae8051")

var static_box_finishes: Dictionary[Color, StandardMaterial3D] = {}
var city: Node3D
var loader: Node3D
var operator_ear: Vector3
var job_speed := 0.0
var carriage: Node3D
var lift_control: Node3D
var lift_control_arm: Node3D
var fork_steering_wheel: MeshInstance3D
var truck: Node3D
var rear_marker_material := StandardMaterial3D.new()
var rear_plate_material := StandardMaterial3D.new()
var side_marker_material := StandardMaterial3D.new()
var truck_reverse_material: StandardMaterial3D
var truck_brake_material: StandardMaterial3D
var doors: Array[Node3D] = []
var cargo_latch: AudioStreamPlayer3D
var door_bounds: Array[AABB] = []
var cargo: Node3D
var loaded_cargo: Node3D
var shipment: Array[Node3D] = []
var delivered_pallets: Array[Node3D] = []
var delivered_bounds_start: int
var tail_lift: Node3D
var job_floor_pallets: Array[Node3D] = []
var job_floor_bounds_start: int
var load_round := 0
var dispatch_in_progress := false
const FORKLIFT_WHEEL_RADIUS := .33
const FORKLIFT_CHAIN_LINK_PITCH := .047
const FORKLIFT_CHAIN_SHEAVE_RADIUS := .079
var forklift_chains: MultiMeshInstance3D
var forklift_chain_sheaves: Array[Node3D] = []
var forklift_wheels: Array[Node3D] = []
var truck_wheels: Array[Node3D] = []
var truck_bounds_index: int
var forklift_bounds_index: int
var cycle_time := 4.0
var truck_air: AudioStreamPlayer3D
var truck_reverse: AudioStreamPlayer3D
var fork_reverse: AudioStreamPlayer3D
var fork_tail_finish := StandardMaterial3D.new()
var fork_reverse_finish := StandardMaterial3D.new()
var rear_fork_work_lights: Array[SpotLight3D] = []
var fork_beacon_finish: StandardMaterial3D
var fork_beacon_phase := 0.0
var pallet_straps: MultiMesh
var cargo_lamps: Array[SpotLight3D] = []
var cargo_lamp_lens: StandardMaterial3D
var cargo_night := 0.0

func build(town: Node3D) -> void:
	city = town
	rear_marker_material.albedo_color = Color("#e06552")
	rear_marker_material.emission = Color("#ff3020")
	rear_marker_material.emission_energy_multiplier = 0.0
	rear_marker_material.emission_enabled = true
	rear_plate_material.albedo_color = Color("#e6ebe7")
	rear_plate_material.emission = Color("#eee8d1")
	rear_plate_material.emission_energy_multiplier = 0.0
	rear_plate_material.emission_enabled = true
	side_marker_material.albedo_color = Color("#d88a26")
	side_marker_material.emission = Color("#ff9d24")
	side_marker_material.emission_energy_multiplier = 0.0
	side_marker_material.emission_enabled = true
	name = "Warehouse"
	position = SITE
	city.add_child(self)
	# Meet the south edge of the avenue without covering the carriageway.
	var apron_start := 39.8 - SITE.z
	var apron_end := 14.0
	city._make_driving_surface("Warehouse apron", Vector3(34,.16,apron_end - apron_start),
		Vector3(0,-.09,(apron_start + apron_end) * .5), Color("#657177"), false, self)
	city._register_sheltered_floor(city._make_driving_surface("Warehouse slab", Vector3(26,.12,20),
		Vector3(0,-.055,0), Color("#969c9e"), false, self))
	const SIDE_WALL_X := 13.0
	const SIDE_WALL_THICKNESS := .24
	const END_WALL_THICKNESS := .25
	const INNER_EDGE := SIDE_WALL_X - SIDE_WALL_THICKNESS * .5
	const LOADING_OPENING_EDGE := 9.10
	_wall(Vector3(INNER_EDGE * 2.0, 7.3, END_WALL_THICKNESS), Vector3(0,3.65,10))
	for side in [-1, 1]:
		_wall(Vector3(SIDE_WALL_THICKNESS, 7.3, 20.0 + END_WALL_THICKNESS),
			Vector3(side * SIDE_WALL_X, 3.65, 0))
		var roof := _box("Pitched metal roof", Vector3(13.42,.24,20.65),
			Vector3(side*6.54,7.95,0), TRIM, self)
		roof.rotation.z = -side * .106
		city.building_occluder_cores.append(roof)
		_build_roof_drainage(side)
		_box("Precast concrete plinth", Vector3(.10,.56,19.94),
			Vector3(side*13.15,.28,0), Color("#858b88"), self)
		_box("Plinth flashing", Vector3(.105,.036,19.96),
			Vector3(side*13.15,.57,0), TRIM, self)
		_build_cladding_ribs(side)
		for end in [-1,1]:
			_box("Folded corner flashing", Vector3(.102,6.68,.22),
				Vector3(side*13.145,3.9,end*9.89), TRIM, self)
		_clerestory(side, LOADING_OPENING_EDGE, INNER_EDGE, END_WALL_THICKNESS)
		for z in [-9.85,-5,0,5,9.8]:
			_box("Portal frame column", Vector3(.27,7.4,.29), Vector3(side*12.82,3.7,z), TRIM, self)
			var rafter := _box("Portal frame rafter", Vector3(13.2,.28,.28),
				Vector3(side*6.5,7.76,z), TRIM, self)
			rafter.rotation.z = -side * .106
	const CENTER_HALF_WIDTH := 2.6
	_wall(Vector3(2.0 * CENTER_HALF_WIDTH,7.3,END_WALL_THICKNESS), Vector3(0,3.65,-10))
	for z in [-10.0,10.0]:
		var gable := MeshInstance3D.new()
		# Each triangular end closes the space between the wall and the roof.
		var surface := SurfaceTool.new()
		surface.begin(Mesh.PRIMITIVE_TRIANGLES)
		for point in [Vector3(-13,7.29,z),Vector3(0,8.62,z),Vector3(13,7.29,z)]:
			surface.add_vertex(point)
		surface.generate_normals()
		gable.mesh = surface.commit()
		var finish: StandardMaterial3D = city._material(CLADDING)
		finish.cull_mode = BaseMaterial3D.CULL_DISABLED
		gable.material_override = finish
		add_child(gable)
	_box("Warehouse sign board", Vector3(8.0,.9,.11), Vector3(0,6.21,-10.19), TRIM, self)
	var sign_label: Label3D = city._station_sign("Warehouse", Vector3(0,6.22,-10.255), .011, Color.WHITE, PI, self)
	city._size_world_sign(sign_label, 7.55)
	var dock_hardware := city._material(Color("#919d9f"),.44) as StandardMaterial3D
	for x in [-5.4,5.4]:
		# Span to the outer pier without narrowing the opening under the lintel.
		_wall(Vector3(LOADING_OPENING_EDGE - CENTER_HALF_WIDTH, 2.72, END_WALL_THICKNESS),
			Vector3(signf(x) * (LOADING_OPENING_EDGE + CENTER_HALF_WIDTH) * .5, 5.94, -10))
		var number := "1" if x < 0 else "2"
		_box("Dock number backplate "+number,Vector3(.68,.65,.045),Vector3(x,5.19,-10.145),TRIM,self)
		for corner in [Vector2(-1,-1),Vector2(-1,1),Vector2(1,-1),Vector2(1,1)]:
			var screw := Vector3(x + corner.x*.282,5.19 + corner.y*.271,-10.168)
			city._tube_between(self,screw,screw+Vector3.FORWARD*.012,.016,dock_hardware)
		var sign: Label3D = city._station_sign(number,Vector3(x,5.19,-10.171),.011,
			Color("#fff4d9"),PI,self)
		sign.name = "Dock number "+number
		sign.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
		city._size_world_sign(sign,.34)
		for edge in [-1.52,1.52]:
			_box("Dock approach guide %s %.2f" % [number,edge],Vector3(.085,.006,8.5),
				Vector3(x+edge,.005,-16.25),PAINT,self)
		var lamp_x: float = x+signf(x)*.94
		_box("Dock light backplate",Vector3(.32,.23,.062),
			Vector3(lamp_x,5.25,-10.145),TRIM,self)
		_box("Dock light shielded hood",Vector3(.37,.13,.255),
			Vector3(lamp_x,5.255,-10.272),STEEL,self)
		var flood: SpotLight3D = city._add_entry_light(Vector3(lamp_x,5.178,-10.298),
			Vector3(.29,.019,.145),8.35,self)
		flood.name = "Loading dock downlight "+number
		flood.basis = Basis.looking_at(Vector3(x,0,-13.75)-flood.position)
		flood.spot_angle = 33.0
		_box("Raised roller shutter", Vector3(5.16,.45,.25), Vector3(x,4.49,-10.25), STEEL, self)
		for slat in 5:
			_box("Raised shutter slat",Vector3(5.07,.062,.032),
				Vector3(x,4.317+slat*.078,-10.378),Color("#65737a"),self)
		_box("Raised shutter bottom rail "+number,Vector3(5.16,.036,.276),
			Vector3(x,4.288,-10.25),TRIM,self)
		_box("Shutter barrel hood face "+number,Vector3(5.28,.30,.043),
			Vector3(x,4.647,-10.433),STEEL,self)
		_box("Shutter barrel hood top "+number,Vector3(5.28,.038,.337),
			Vector3(x,4.815,-10.285),STEEL,self)
		_box("Shutter hood folded lower lip "+number,Vector3(5.29,.033,.064),
			Vector3(x,4.499,-10.426),TRIM,self)
		for edge in [-2.624,2.624]:
			_box("Shutter hood end plate",Vector3(.034,.32,.326),
				Vector3(x+edge,4.658,-10.285),TRIM,self)
			for height in [4.56,4.744]:
				var screw := Vector3(x+edge-signf(edge)*.055,height,-10.455)
				city._tube_between(self,screw,screw+Vector3.FORWARD*.006,.011,dock_hardware)
		for offset in [-2.63,2.63]:
			_box("Dock frame", Vector3(.18,4.53,.33), Vector3(x+offset,2.29,-10.06), TRIM, self)
			var buffer := Vector3(x+offset,.93,-10.249)
			var buffer_id := "%s %s" % [number,"left" if offset < 0 else "right"]
			_box("Dock buffer steel mount "+buffer_id,Vector3(.158,.37,.056),buffer,STEEL,self)
			_box("Dock buffer rubber block "+buffer_id,Vector3(.136,.274,.093),
				buffer+Vector3.FORWARD*.060,Color("#242a2b"),self)
			for rib_y in [-.081,-.027,.027,.081]:
				_box("Dock buffer rubber rib",Vector3(.124,.024,.009),
					buffer+Vector3(0,rib_y,-.109),Color("#343c3d"),self)
			for bolt_y in [-.157,.157]:
				var bolt := buffer+Vector3(0,bolt_y,-.028)
				city._tube_between(self,bolt,bolt+Vector3.FORWARD*.009,.011,dock_hardware)
			var guide_x: float = x+offset-signf(offset)*.069
			_box("Shutter guide channel",Vector3(.069,4.21,.026),
				Vector3(guide_x,2.15,-10.237),STEEL,self)
			_box("Shutter guide wear strip",Vector3(.022,4.14,.017),
				Vector3(guide_x-signf(offset)*.014,2.15,-10.253),Color("#849196"),self)
			for height in [1.32,2.45,3.62]:
				var anchor := Vector3(x+offset+signf(offset)*.026,height,-10.236)
				_box("Shutter guide anchor plate %s %.2f" % [buffer_id,height],
					Vector3(.171,.094,.028),anchor,STEEL,self)
				for bolt_y in [-.025,.025]:
					var bolt := anchor+Vector3(signf(offset)*.038,bolt_y,-.014)
					city._tube_between(self,bolt,bolt+Vector3.FORWARD*.008,.009,dock_hardware)
			_box("Dock bollard", Vector3(.18,.86,.18), Vector3(x+offset,.43,-10.60), PAINT, self)
			var post := Vector3(x+offset,0,-10.60)
			var footprint := AABB(post+Vector3(-.1445,-.05,-.1375),Vector3(.289,.93,.275))
			city.building_bounds.append(global_transform*footprint)
			_box("Dock bollard base plate",Vector3(.289,.027,.275),post+Vector3.UP*.014,STEEL,self)
			_box("Dock bollard cap",Vector3(.192,.024,.192),post+Vector3.UP*.857,PAINT,self)
			for band_y in [.49,.68]:
				for face in [-1,1]:
					_box("Dock bollard warning stripe",Vector3(.18,.072,.004),
						post+Vector3(0,band_y,face*.092),TRIM,self)
					_box("Dock bollard warning stripe",Vector3(.004,.072,.18),
						post+Vector3(face*.092,band_y,0),TRIM,self)
			for edge in [-.112,.112]:
				for corner in [-.102,.102]:
					var bolt := post+Vector3(edge,.027,corner)
					city._tube_between(self,bolt,bolt+Vector3.UP*.014,.011,dock_hardware)
	for x in [-5.4,5.4]:
		for z in range(-9,9):
			for side in [-1,1]:
				_box("Loading aisle marking", Vector3(.064,.012,.65),
					Vector3(x+side*1.62,.017,z), PAINT, self)
	_mark_job_station(JOB_CONSOLE, "Warehouse loading")
	_mark_job_station(UNLOAD_CONSOLE, "Warehouse unloading")
	for x in [-10.6,10.6]:
		_build_rack(x)
	_build_conveyor()
	for x in [-5.8,5.8]:
		for z in [-5.0,3.0]:
			_box("High bay light housing", Vector3(1.22,.14,.28), Vector3(x,7.05,z), STEEL, self)
			var light := OmniLight3D.new()
			light.position = Vector3(x,6.9,z)
			light.omni_range = 12.4
			light.light_energy = 1.3
			add_child(light)
	loader = _forklift(BAY, FORKLIFT_HOME_Z, PAINT, true)
	carriage = loader.get_node("Carriage")
	for wheel_axle: Node3D in loader.find_children("Forklift wheel*", "Node3D", false, false):
		forklift_wheels.append(wheel_axle)
	var operator_group := _node("ForkliftCrew", Vector3.ZERO, loader)
	var operator: Node3D = city._add_seated_occupant(operator_group, "Forklift", Vector3.ZERO, true, false)
	operator.rotation.y = 0.0
	operator.position = Vector3(0,1.15 - .64*operator.scale.y,.40)
	operator_ear = operator.transform * operator.get_node("Face").position
	var ankle_height := (.81-operator.position.y)/operator.scale.y+.098
	city._build_driving_legs(operator, "Forklift legs", Vector3(.16,.66,-.37),
		Vector3(.15,ankle_height,-.55))
	operator.get_node("Forklift legs").show()
	fork_steering_wheel = loader.get_node("Forklift steering wheel") as MeshInstance3D
	lift_control = loader.get_node("Forklift lift control")
	city._add_gripping_hands(operator)
	for arm: Node3D in operator.get_meta("arms"):
		arm.rotation.x = 0.0
		arm.get_child(1).hide()
		if arm.position.x > 0.0:
			lift_control_arm = arm
		var grip := fork_steering_wheel.to_global(Vector3(signf(arm.position.x)*.16,0,0))
		city._fit_driver_arm(arm, grip)
	fork_tail_finish.albedo_color = Color("#a12525")
	fork_tail_finish.emission = Color("#ff2418")
	fork_tail_finish.emission_energy_multiplier = 0.0
	fork_tail_finish.emission_enabled = true
	for lens: MeshInstance3D in loader.find_children("Red rear lens", "MeshInstance3D", true, false):
		lens.material_override = fork_tail_finish
	fork_reverse_finish.albedo_color = Color("#dce4df")
	fork_reverse_finish.emission = Color("#edf6ff")
	for lens: MeshInstance3D in loader.find_children("Clear lamp centre", "MeshInstance3D", true, false):
		lens.material_override = fork_reverse_finish
	fork_reverse = city._make_reverse_warning(loader, Vector3(0,.86,1.2))
	var parked_forklift := _forklift(5.4, 4.2, Color("#d55e35"))
	parked_forklift.rotation.y = PI
	city.building_bounds.append(parked_forklift.global_transform * AABB(Vector3(-.81,0,-2.64), Vector3(1.62,2.96,4.07)))
	truck = _truck(BAY, TRUCK_Z, true)
	cargo_latch = AudioStreamPlayer3D.new()
	cargo_latch.stream = preload("res://audio/cargo_latch.wav")
	cargo_latch.bus = &"Traffic and radio"
	cargo_latch.unit_size = 4.0
	cargo_latch.max_distance = 28.0
	doors[0].get_node("Lock handle grip").add_child(cargo_latch)
	truck_air = AudioStreamPlayer3D.new()
	truck_air.stream = preload("res://audio/air_brake_release.wav")
	truck_air.bus = &"Traffic and radio"
	truck_air.unit_size = 3.0
	truck_air.max_distance = 18.0
	truck_air.position = Vector3(0, .45, 2.0)
	truck.add_child(truck_air)
	truck_reverse = city._make_reverse_warning(truck, Vector3(0,1.15,4.08))
	_truck(5.4, TRUCK_Z, false)
	truck_bounds_index = city.building_bounds.size()
	city.building_bounds.append(AABB())
	forklift_bounds_index = city.building_bounds.size()
	city.building_bounds.append(AABB())
	cargo = _pallet(self, Vector3.ZERO, true)
	for i in PALLET_COUNT:
		shipment.append(_pallet(truck, Vector3(0,FLOOR,PALLET_ENTRY), true))
	delivered_bounds_start = city.building_bounds.size()
	for i in PALLET_COUNT:
		var at := Vector3(BAY+2.4+i*1.30,0,TRUCK_Z-DELIVERY_TRAVEL+6.2)
		_mark_delivery_slot(at, i)
		var received := _pallet(self, at, true)
		delivered_pallets.append(received)
		city.building_bounds.append(AABB())
		_set_ground_pallet_visible(delivered_pallets[i], delivered_bounds_start + i, false)
	job_floor_bounds_start = city.building_bounds.size()
	for i in PALLET_COUNT:
		var stored := _pallet(self, Vector3(BAY+1.85,0,JOB_FLOOR_SLOT.z + 1.04*i), true)
		job_floor_pallets.append(stored)
		city.building_bounds.append(AABB())
		_set_ground_pallet_visible(stored, job_floor_bounds_start + i, false)
	loaded_cargo = shipment[0]
	tail_lift = _node("Retractable tail lift", Vector3.ZERO, truck)
	_box("Aluminium platform", Vector3(2.36,.10,1.44), Vector3.ZERO, Color("#a8b4b7"), tail_lift)
	_build_tail_lift_ramp()
	for side in [-1,1]:
		_box("Tail lift guide channel", Vector3(.125,2.47,.15),
			Vector3(side*1.295,1.36,4.085), STEEL, truck)
		_box("Tail lift guide strip", Vector3(.05,2.37,.026),
			Vector3(side*1.295,1.36,4.166), Color("#9aa9ad"), truck)
		_box("Tail lift sliding bracket", Vector3(.18,.23,.25),
			Vector3(side*1.23,.085,-.74), STEEL, tail_lift)
		var roller_finish: StandardMaterial3D = city._material(Color("#35434a"), .43)
		var pin_finish: StandardMaterial3D = city._material(Color("#aebbbd"), .36)
		for height in [.032,.142]:
			var axle := Vector3(side*1.23,height,-.79)
			city._tube_between(tail_lift, axle - Vector3.RIGHT*.139,
				axle + Vector3.RIGHT*.139, .040, roller_finish)
			var outer: Vector3 = axle + Vector3.RIGHT * side * .147
			city._tube_between(tail_lift, outer - Vector3.RIGHT*.008,
				outer + Vector3.RIGHT*.008, .021, pin_finish)
	for groove in range(10):
		_box("Platform grip rib", Vector3(2.28,.008,.018), Vector3(0,.051,-.62+groove*.137),
			Color("#78898e"), tail_lift)
	for stripe in range(12):
		var color := Color("#c43c29") if stripe % 2 == 0 else Color("#fff0d5")
		_box("Platform edge marking", Vector3(.18,.048,.009),
			Vector3(-1.045+stripe*.19,.002,.722), color, tail_lift)
	for side in [-1,1]:
		var flag := _node("Tail lift warning flag", Vector3(side*1.14,.033,.728), tail_lift)
		_box("Flag mounting bar", Vector3(.162,.026,.037), Vector3(0,.067,0), STEEL, flag)
		_box("Flag reflective backing", Vector3(.151,.128,.012), Vector3.ZERO,
			Color("#fff0d5"), flag)
		for stripe in [-1,0,1]:
			var band := _box("Flag diagonal red stripe", Vector3(.017,.108,.004),
				Vector3(stripe*.045,0,.008), Color("#c43c29"), flag)
			band.rotation.z = side * .49
		_box("Delivery bay line %s" % side, Vector3(.075,.012,3.8),
			Vector3(BAY+(1.65 if side < 0 else 5.71),.015,TRUCK_Z-DELIVERY_TRAVEL+5.8), PAINT, self)
	_pose_loading(cycle_time)

func _build_tail_lift_ramp() -> void:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var left_heel := Vector3(-1.04,LIFT_DECK_TOP,LIFT_RAMP_HEEL_Z)
	var right_heel := Vector3(1.04,LIFT_DECK_TOP,LIFT_RAMP_HEEL_Z)
	var left_tip := Vector3(-1.04,LIFT_RAMP_TIP_Y,LIFT_RAMP_TIP_Z)
	var right_tip := Vector3(1.04,LIFT_RAMP_TIP_Y,LIFT_RAMP_TIP_Z)
	var left_base := Vector3(-1.04,LIFT_RAMP_TIP_Y,LIFT_RAMP_HEEL_Z)
	var right_base := Vector3(1.04,LIFT_RAMP_TIP_Y,LIFT_RAMP_HEEL_Z)
	for point in [left_heel,right_heel,left_tip, left_tip,right_heel,right_tip,
			left_heel,left_tip,left_base, right_heel,right_base,right_tip]:
		surface.add_vertex(point)
	surface.generate_normals()
	var ramp := MeshInstance3D.new()
	ramp.name = "Tapered platform ramp"
	ramp.mesh = surface.commit()
	ramp.material_override = city._material(Color("#a8b4b7"), .65)
	tail_lift.add_child(ramp)

func _mark_delivery_slot(center: Vector3, slot: int) -> void:
	for side in [-1,1]:
		for end in [-1,1]:
			var corner := center + Vector3(side*.61,.021,end*.59)
			_box("Pallet bay transverse marking %d %d %d" % [slot,side,end], Vector3(.26,.003,.055),
				corner - Vector3.RIGHT*side*.103, PAINT, self)
			_box("Pallet bay longitudinal marking %d %d %d" % [slot,side,end], Vector3(.055,.003,.21),
				corner - Vector3.BACK*end*.1325, PAINT, self)

func _mark_job_station(at: Vector3, title: String) -> void:
	_box("Job station floor paint", Vector3(1.68,.006,.76),
		at + Vector3(0,.012,0), Color("#365782"), self)
	for edge in [-1,1]:
		_box("Job station border", Vector3(1.68,.006,.034),
			at + Vector3(0,.016,edge*.365), Color("#f8edcc"), self)
	var label: Label3D = city._station_sign(title, at + Vector3(0,.022,0), .0045,
		Color.WHITE, 0.0, self)
	label.rotation.x = -PI*.5
	city._size_world_sign(label, 1.52)

func _build_cladding_ribs(side: int) -> void:
	var rib := BoxMesh.new()
	rib.size = Vector3(.038,6.53,.036)
	rib.material = city._material(CLADDING)
	var ribs := MultiMesh.new()
	ribs.transform_format = MultiMesh.TRANSFORM_3D
	ribs.mesh = rib
	ribs.instance_count = 39
	for panel in ribs.instance_count:
		var at := Vector3(side*13.135,3.85,(panel-19)*.5)
		ribs.set_instance_transform(panel,Transform3D(Basis.IDENTITY,at))
	var batch := MultiMeshInstance3D.new()
	batch.name = "Vertical cladding ribs"
	batch.multimesh = ribs
	add_child(batch,true)

func _build_roof_drainage(side: int) -> void:
	var finish := Color("#4b5960")
	var lip := Color("#738086")
	var eave := side * 13.32
	_box("Eave gutter bed", Vector3(.28,.055,20.72), Vector3(eave,7.17,0), finish, self)
	for edge in [-.12,.12]:
		_box("Eave gutter lip", Vector3(.035,.18,20.72), Vector3(eave+edge,7.26,0), finish, self)
	for end in [-10.34,10.34]:
		_box("Eave gutter end cap", Vector3(.28,.18,.04), Vector3(eave,7.26,end), finish, self)
	for z in [-9.55,9.55]:
		var pipe_x := side * 13.23
		_box("Gutter outlet", Vector3(.15,.16,.15), Vector3(eave,7.09,z), lip, self)
		var offset := _box("Downpipe offset", Vector3(.13,.35,.13),
			Vector3(side*13.275,6.91,z), finish, self)
		offset.rotation.z = -side * .33
		_box("Rainwater downpipe", Vector3(.13,6.39,.13), Vector3(pipe_x,3.55,z), finish, self)
		for y in [1.05,3.1,5.25]:
			_box("Downpipe wall bracket", Vector3(.23,.075,.19), Vector3(side*13.18,y,z), lip, self)
		_box("Downpipe shoe", Vector3(.22,.14,.15), Vector3(side*13.29,.34,z), finish, self)

func _clerestory(side: int, inner: float, outer: float, depth: float) -> void:
	const Lot := preload("res://environment/city_infill.gd").Lot
	const LOW := 5.255
	const HIGH := 6.045
	const LEFT := 9.475
	const RIGHT := 12.125
	# Keep the original continuous collision envelope, including the fixed glazing.
	var bounds := AABB(Vector3(inner if side > 0 else -outer, 0, -10 - depth * .5),
		Vector3(outer - inner, 7.3, depth))
	city.building_bounds.append(global_transform * bounds)
	for span in [Rect2(inner, 0, outer-inner, LOW), Rect2(inner, HIGH, outer-inner, 7.3-HIGH),
			Rect2(inner, LOW, LEFT-inner, HIGH-LOW), Rect2(RIGHT, LOW, outer-RIGHT, HIGH-LOW)]:
		var middle: Vector2 = span.get_center()
		var wall := _box("Window surround", Vector3(span.size.x, span.size.y, depth),
			Vector3(side * middle.x, middle.y, -10), CLADDING, self)
		city.building_occluder_cores.append(wall)
	var pane := _box("Clerestory glazing", Vector3(RIGHT-LEFT, HIGH-LOW, .024),
		Vector3(side * 10.8, 5.65, -10), Color("#527887"), self)
	var glass: StandardMaterial3D = city._material(Color(.47, .67, .72, .38), .16)
	glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	pane.material_override = glass
	pane.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var frame := Lot.new()
	frame.name = "Warehouse window trim"
	add_child(frame, true)
	var metal: StandardMaterial3D = city._material(TRIM, .39)
	metal.metallic = .42
	for y in [LOW, HIGH]:
		frame.box(metal, Vector3(side * 10.8, y, -10), Vector3(2.73,.08,.29), "Rail")
	for offset in [-1.325, -.64, 0, .64, 1.325]:
		frame.box(metal, Vector3(side * 10.8 + offset, 5.65, -10), Vector3(.062,.71,.26), "Mullion")
	for x in range(1, 13):
		if x < LEFT:
			frame.box(metal, Vector3(side*x,6.08,-10.15), Vector3(.038,2.43,.052), "Gable seam")
		else:
			for run in [Vector2(4.865, LOW-.04), Vector2(HIGH+.04, 7.295)]:
				frame.box(metal, Vector3(side*x,(run.x+run.y)*.5,-10.15),
					Vector3(.038,run.y-run.x,.052), "Split seam")
	frame.finish()

func _wall(size: Vector3, center: Vector3) -> void:
	var wall := _box("Insulated warehouse wall", size, center, CLADDING, self)
	city.building_occluder_cores.append(wall)
	city.building_bounds.append(wall.global_transform * wall.get_aabb())

func _box(label: String, size: Vector3, center: Vector3, color: Color, parent: Node3D) -> MeshInstance3D:
	# Only the fixed building skin shares these immutable factory finishes.
	# Forklift, truck, lift and cargo parts keep their independently editable materials.
	var finish: StandardMaterial3D
	if parent == self:
		finish = static_box_finishes.get(color)
		if finish == null:
			finish = city._material(color)
			static_box_finishes[color] = finish
	return city._make_box(label, size, center, color, false, parent, finish)

func _node(label: String, center: Vector3, parent: Node3D) -> Node3D:
	var part := Node3D.new()
	part.name = label
	parent.add_child(part)
	part.position = center
	return part

func _roller(label: String, center: Vector3, radius: float, width: float, color: Color, parent: Node3D) -> MeshInstance3D:
	var item := MeshInstance3D.new()
	item.name = label
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = width
	mesh.radial_segments = 20
	mesh.rings = 0
	item.mesh = mesh
	item.material_override = city._material(color, .55)
	item.position = center
	item.rotation.z = PI * .5
	parent.add_child(item)
	return item

func _pallet(parent: Node3D, center: Vector3, loaded: bool) -> Node3D:
	var pallet := _node("LoadingPallet", center, parent)
	for x in [-.48, 0.0, .48]:
		_box("Pallet runner", Vector3(.115,.105,.83), Vector3(x,.0525,0), WOOD.darkened(.12), pallet)
	for i in range(5):
		_box("Pallet top board", Vector3(1.12,.035,.132),
			Vector3(0,.1225,-.349+i*.1745), WOOD, pallet)
	if loaded:
		for x in [-.26,.26]:
			for y in [.32,.68]:
				_box("Carton", Vector3(.504,.35,.74), Vector3(x,y,0), Color("#bd985f"), pallet)
				_box("Carton tape", Vector3(.075,.345,.006), Vector3(x,y,.373), Color("#e1c594"), pallet)
		if pallet_straps == null:
			var band := BoxMesh.new()
			var packaging := city._material(Color.WHITE,.65) as StandardMaterial3D
			packaging.vertex_color_use_as_albedo = true
			band.material = packaging
			pallet_straps = MultiMesh.new()
			pallet_straps.transform_format = MultiMesh.TRANSFORM_3D
			pallet_straps.use_colors = true
			pallet_straps.mesh = band
			pallet_straps.instance_count = 14
			for index in 2:
				var x := -.39+index*.78
				var top := Transform3D(Basis.from_scale(Vector3(.023,.003,.746)),Vector3(x,.857,0))
				pallet_straps.set_instance_transform(index*3,top)
				for face in 2:
					var upright := Transform3D(Basis.from_scale(Vector3(.023,.719,.003)),Vector3(x,.4995,-.372+face*.744))
					pallet_straps.set_instance_transform(index*3+1+face,upright)
					var direction := float(face*2-1)
					var corner := 6+index*4+face*2
					var top_guard := Transform3D(Basis.from_scale(Vector3(.097,.002,.058)),
						Vector3(x,.856,direction*.342))
					var side_guard := Transform3D(Basis.from_scale(Vector3(.097,.059,.002)),
						Vector3(x,.8265,direction*.3705))
					pallet_straps.set_instance_transform(corner,top_guard)
					pallet_straps.set_instance_transform(corner+1,side_guard)
			for index in pallet_straps.instance_count:
				pallet_straps.set_instance_color(index,Color("#397658") if index < 6 else Color("#dccead"))
		var straps := MultiMeshInstance3D.new()
		straps.name = "Pallet packaging bands"
		straps.multimesh = pallet_straps
		pallet.add_child(straps)
	return pallet

func _build_rack(x: float) -> void:
	for z in [1.8,4.7,7.6]:
		for dx in [-.72,.72]:
			_box("Warehouse rack upright", Vector3(.095,4.75,.095),
				Vector3(x+dx,2.375,z), Color("#335b74"), self)
	for y in [.20,1.77,3.35]:
		for dx in [-.72,.72]:
			_box("Pallet rack beam", Vector3(.11,.13,5.8), Vector3(x+dx,y,4.7), PAINT, self)
		for z in [2.6,3.84,5.55,6.78]:
			_box("Rack shelf", Vector3(1.49,.055,1.19), Vector3(x,y+.08,z), STEEL, self)
			_pallet(self, Vector3(x,y+.111,z), true)
	city.building_bounds.append(AABB(to_global(Vector3(x-.8,0,1.75)), Vector3(1.6,4.75,5.9)))

func _build_conveyor() -> void:
	var unit := _node("RollerConveyor", Vector3(0,0,3.2), self)
	for x in [-.53,.53]:
		_box("Conveyor side frame", Vector3(.078,.19,4.0), Vector3(x,.81,0), STEEL, unit)
		for z in [-1.65,1.65]:
			_box("Conveyor support", Vector3(.095,.83,.095), Vector3(x,.416,z), TRIM, unit)
	for i in range(19):
		_roller("Conveyor roller", Vector3(0,.87,-1.8+i*.20), .053,1.0,Color("#a2b2b6"),unit)
	_box("Conveyor drive housing", Vector3(.37,.23,.43), Vector3(.71,.77,1.43), PAINT, unit)
	city.building_bounds.append(AABB(unit.global_position + Vector3(-.58,0,-2.0), Vector3(1.47,1.01,4.0)))

func _forklift_guard(machine: Node3D) -> void:
	var start := machine.get_child_count()
	for side in [-1,1]:
		_box("Overhead guard side rail", Vector3(.10,.105,1.48),
			Vector3(side*.61,2.18,.045), TRIM, machine)
		for edge_z in [-.61,.70]:
			_box("Overhead guard corner gusset", Vector3(.108,.17,.13),
				Vector3(side*.61,2.09,edge_z), TRIM, machine)
	for edge_z in [-.66,.75]:
		_box("Overhead guard end beam", Vector3(1.24,.105,.10),
			Vector3(0,2.18,edge_z), TRIM, machine)
	for i in range(7):
		var slat_z := -.49+i*.177
		_box("Overhead guard slat %d" % i, Vector3(1.14,.058,.048),
			Vector3(0,2.19,slat_z), STEEL, machine)
		for side in [-1,1]:
			_box("Overhead guard slat saddle", Vector3(.134,.026,.097),
				Vector3(side*.554,2.153,slat_z), Color("#4c575c"), machine)
	for side in [-1,1]:
		for end in [-1,1]:
			var corner_z := -.62 if end < 0 else .704
			var tie := _box("Overhead guard diagonal brace", Vector3(.076,.060,.24),
				Vector3(side*.538,2.145,corner_z-end*.093), TRIM, machine)
			tie.rotation.y = side*end*.64
			_box("Overhead guard joint plate %s %s" % [side,end], Vector3(.19,.019,.17),
				Vector3(side*.566,2.242,corner_z), Color("#484e51"), machine)
			for offset in [-.049,.049]:
				var bolt := _roller("Overhead guard bolt", Vector3(side*.61,2.257,corner_z+offset),
					.013,.018,STEEL,machine)
				bolt.rotation.z = 0.0
	# Only the fixed roof hardware shares these finishes. Keep the lights independent.
	var parts: Array[MeshInstance3D] = []
	var finishes := {}
	for i in range(start, machine.get_child_count()):
		var part := machine.get_child(i) as MeshInstance3D
		var material := part.material_override as StandardMaterial3D
		var key := [material.albedo_color, material.roughness]
		if not finishes.has(key):
			finishes[key] = material
		part.material_override = finishes[key]
		parts.append(part)
	preload("res://scripts/fixed_vehicle_assembly.gd").build(machine, parts, "Fixed overhead guard")

func _forklift_station(machine: Node3D) -> void:
	const Panel = preload("res://vehicles/rounded_vehicle_panel.gd")
	var fixed: Array[MeshInstance3D] = []
	var vinyl: StandardMaterial3D = city._material(Color("#303a41"), .66)
	var steel: StandardMaterial3D = city._material(STEEL, .47)
	steel.metallic = .48
	var tread: StandardMaterial3D = city._material(Color("#859196"), .52)
	tread.metallic = .62
	fixed.append(_box("Seat pedestal", Vector3(.36,.20,.34), Vector3(0,.91,.37), TRIM, machine))
	# Both plinths start on the operator floor and leave the pedal well open.
	fixed.append(_box("Console plinth", Vector3(.51,.13,.15), Vector3(0,.875,-.56), STEEL, machine))
	var console := _box("Control console", Vector3(.67,.33,.20), Vector3(0,1.10,-.55), STEEL, machine)
	console.mesh = Panel.build(console.mesh.size, .035)
	fixed.append(console)
	fixed.append(_box("Lift valve pedestal", Vector3(.104,.49,.21), Vector3(.34,1.055,.035), STEEL, machine))
	var housing := _box("Forklift lift control housing", Vector3(.145,.105,.40), Vector3(.34,1.35,.035), STEEL, machine)
	housing.mesh = Panel.build(housing.mesh.size, .026)
	fixed.append(housing)
	for part in fixed:
		part.material_override = steel
	var cushion := _box("Operator cushion", Vector3(.48,.17,.47), Vector3(0,1.09,.37), TRIM, machine)
	cushion.mesh = Panel.build(cushion.mesh.size, .058)
	var back := _box("Operator backrest", Vector3(.48,.46,.12), Vector3(0,1.37,.59), TRIM, machine)
	back.mesh = Panel.build(back.mesh.size, .053)
	for part in [cushion, back]:
		part.material_override = vinyl
		fixed.append(part)
	for side in [-1,1]:
		var pedal := _box("Forklift foot pedal", Vector3(.083,.029,.105),
			Vector3(side*.108,.835,-.178), TRIM, machine)
		pedal.rotation.x = -.28
		pedal.material_override = vinyl
		fixed.append(pedal)
		for ridge in 3:
			var grip := _box("Pedal grip", Vector3(.068,.008,.013), Vector3(0,.018,-.028+ridge*.028), STEEL, pedal)
			grip.material_override = tread
			fixed.append(grip)
		for index in 5:
			var bar := _box("Step grip bar", Vector3(.17,.019,.027), Vector3(side*.705,.441,-.10+index*.077), STEEL, machine)
			bar.material_override = tread
			fixed.append(bar)
	preload("res://scripts/fixed_vehicle_assembly.gd").build(machine, fixed, "Fixed operator station", 2, true)

func _forklift(x: float, z: float, color: Color, working := false) -> Node3D:
	var machine := _node("Forklift", Vector3(x,0,z), self)
	_box("Forklift chassis", Vector3(1.37,.43,2.32), Vector3(0,.51,.11), color, machine)
	_forklift_counterweight(machine, color)
	_box("Operator floor", Vector3(1.12,.10,1.36), Vector3(0,.76,-.09), STEEL, machine)
	_forklift_station(machine)
	var wheel_center := Vector3(0,1.48,.025)
	var column_base := Vector3(0,1.22,-.48)
	var column_axis := wheel_center - column_base
	var column := _box("Forklift steering column", Vector3(.088,column_axis.length(),.09),
		(column_base+wheel_center)*.5, TRIM, machine)
	column.rotation.x = atan2(column_axis.z,column_axis.y)
	var wheel := MeshInstance3D.new()
	wheel.name = "Forklift steering wheel"
	var rim := TorusMesh.new()
	rim.inner_radius = .142
	rim.outer_radius = .177
	rim.rings = 20
	rim.ring_segments = 10
	wheel.mesh = rim
	wheel.material_override = city._material(TRIM)
	wheel.position = wheel_center
	wheel.rotation.x = .37
	machine.add_child(wheel)
	_box("Forklift steering crossbar", Vector3(.30,.026,.04), Vector3.ZERO, TRIM, wheel)
	var lever := _node("Forklift lift control", Vector3(.34,1.40,.12), machine)
	_box("Lift control shaft", Vector3(.024,.158,.024), Vector3(0,.077,0), STEEL, lever)
	var grip := _box("Lift control grip", Vector3(.081,.051,.056), Vector3(0,.164,0), TRIM, lever)
	grip.mesh = preload("res://vehicles/rounded_vehicle_panel.gd").build(grip.mesh.size, .022)
	for side in [-1,1]:
		_box("Forklift recessed step", Vector3(.26,.083,.46), Vector3(side*.664,.392,.052), TRIM, machine)
		var grab := _box("Entry grab rail", Vector3(.033,.32,.034), Vector3(side*.662,1.20,-.61), STEEL, machine)
		grab.rotation.x = -.20
		for axle in [-.69,.79]:
			_forklift_wheel_arch(machine, side, axle)
			var wheel_axle := _node("Forklift wheel %s %s" % [side, axle], Vector3(side*.645,FORKLIFT_WHEEL_RADIUS,axle), machine)
			_roller("Forklift tire", Vector3.ZERO, FORKLIFT_WHEEL_RADIUS-.013,.24,TRIM,wheel_axle)
			_forklift_tread(wheel_axle)
			_roller("Forklift rim", Vector3(side*.122,0,0), .197,.027,STEEL,wheel_axle)
			_roller("Forklift hub", Vector3(side*.137,0,0), .102,.037,color,wheel_axle)
			for bolt in range(6):
				var angle := TAU * bolt / 6.0
				_roller("Forklift lug nut", Vector3(side*.142,cos(angle)*.148,sin(angle)*.148),
					.018,.018,TRIM,wheel_axle)
		for upright in [-.61,.70]:
			_box("Overhead guard pillar", Vector3(.08,1.35,.08),
				Vector3(side*.61,1.47,upright), TRIM, machine)
		_box("Mast channel", Vector3(.15,2.73,.17), Vector3(side*.47,1.51,-1.09), TRIM, machine)
		for edge in [-.090,.090]:
			_box("Mast channel flange", Vector3(.195,2.63,.036), Vector3(side*.47,1.51,-1.09+edge), TRIM, machine)
		_box("Mast polished guide rail", Vector3(.033,2.52,.045), Vector3(side*.383,1.51,-1.175), STEEL, machine)
		_box("Mast lift cylinder", Vector3(.075,1.78,.075), Vector3(side*.28,1.25,-1.04),
			Color("#879597"), machine)
		_box("Front work lamp bracket", Vector3(.17,.043,.095),
			Vector3(side*.54,2.167,-.65), STEEL, machine)
		_box("Front work lamp housing", Vector3(.151,.108,.085),
			Vector3(side*.48,2.214,-.68), TRIM, machine)
		_box("Front work lamp lens", Vector3(.123,.078,.011),
			Vector3(side*.48,2.214,-.725), Color("#e6e3d8"), machine)
		for offset in [-.034, 0.0, .034]:
			var optic := _box("Front work lamp optic", Vector3(.021,.048,.004),
				Vector3(side*.48+offset,2.214,-.732), Color("#fff0bf"), machine)
			if working:
				optic.material_override = city._material(Color("#fff0bf"), .45, true)
		if working:
			var light := SpotLight3D.new()
			light.name = "Forklift forward work light"
			light.position = Vector3(side*.48,2.214,-.74)
			light.rotation.x = deg_to_rad(-25.0)
			light.light_color = Color("#fff0d6")
			light.light_energy = .95
			light.spot_range = 6.0
			light.spot_angle = 33.0
			machine.add_child(light, true)
	_forklift_guard(machine)
	for side in [-1,1]:
		_box("Rear work lamp bracket", Vector3(.14,.046,.09),
			Vector3(side*.49,2.151,.743), STEEL, machine)
		_box("Rear work lamp housing", Vector3(.145,.075,.065),
			Vector3(side*.49,2.123,.786), TRIM, machine)
		var lens := _box("Rear work lamp lens", Vector3(.116,.052,.009),
			Vector3(side*.49,2.123,.823), Color("#dcdcd2"), machine)
		if working:
			lens.material_override = fork_reverse_finish
			var light := SpotLight3D.new()
			light.name = "Forklift rear work light"
			light.position = Vector3(side*.49,2.123,.836)
			light.rotation = Vector3(deg_to_rad(-28.0),PI,0.0)
			light.light_color = Color("#e6f4ff")
			light.light_energy = .95
			light.spot_range = 6.0
			light.spot_angle = 33.0
			light.hide()
			machine.add_child(light, true)
			rear_fork_work_lights.append(light)
	var beacon := _node("Forklift roof beacon", Vector3(.54,2.193,.706), machine)
	beacon.rotation.z = PI * .5
	_roller("Beacon base", Vector3(.024,0,0), .079,.048,TRIM,beacon)
	var amber := Color("#d78b21")
	var lens := _roller("Amber beacon lens", Vector3(.087,0,0), .066,.085,amber,beacon)
	var shoulder := _roller("Amber beacon shoulder", Vector3(.141,0,0), .066,.024,amber,beacon)
	(shoulder.mesh as CylinderMesh).bottom_radius = .050
	_box("Beacon gasket catch", Vector3(.022,.047,.016), Vector3(.037,0,.076), TRIM, beacon)
	if working:
		fork_beacon_finish = city._material(Color("#f4a731"), .42, true).duplicate() as StandardMaterial3D
		fork_beacon_finish.emission_enabled = false
		lens.material_override = fork_beacon_finish
		shoulder.material_override = fork_beacon_finish
	for optic in range(16):
		var angle := TAU*optic/16.0
		var rib := _box("Amber beacon lens rib", Vector3(.068,.008,.008),
			Vector3(.087,cos(angle)*.066,sin(angle)*.066), amber, beacon)
		rib.rotation.x = angle
		rib.material_override = lens.material_override
	_box("Mast crosshead", Vector3(1.12,.12,.22), Vector3(0,2.89,-1.09), TRIM, machine)
	var fork := _node("Carriage", Vector3.ZERO, machine)
	for y in [.18,.65]:
		_box("Carriage crossbar", Vector3(1.13,.11,.15), Vector3(0,y,-1.22), STEEL, fork)
	_box("Load backrest top rail", Vector3(1.09,.064,.057), Vector3(0,1.18,-1.167), TRIM, fork)
	for upright_x in [-.51,-.34,-.17,0,.17,.34,.51]:
		_box("Load backrest upright", Vector3(.038,.52,.057), Vector3(upright_x,.915,-1.167), TRIM, fork)
	for side in [-1,1]:
		_box("Load backrest mounting plate", Vector3(.106,.195,.035),
			Vector3(side*.503,.682,-1.253), TRIM, fork)
		var bolt_finish: StandardMaterial3D = city._material(Color("#737f82"),.51)
		for y in [.626,.738]:
			var bolt := Vector3(side*.503,y,-1.270)
			city._tube_between(fork,bolt,bolt+Vector3.FORWARD*.012,.016,bolt_finish)
		_box("Fork shank", Vector3(.13,.58,.095), Vector3(side*.245,.34,-1.30), STEEL, fork)
		_add_fork_tine(fork,side*.245)
		_box("Lift chain carriage anchor", Vector3(.058,.096,.092), Vector3(side*.34,.65,-1.127), STEEL, fork)
	var chains := _forklift_mast_chains(machine, working)
	if working:
		forklift_chains = chains
	return machine

func _add_fork_tine(parent: Node3D, x: float) -> void:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	surface.set_smooth_group(-1)
	var sections: Array[Vector3] = [
		Vector3(.043,.011,FORK_TIP_Z),
		Vector3(.0625,.045,FORK_TIP_Z+.32),
		Vector3(.0625,.045,FORK_TIP_Z+1.32),
	]
	var rings: Array[PackedVector3Array] = []
	for section in sections:
		var low := FORK_UNDERSIDE
		var high := low + section.y
		var half_width := section.x
		rings.append(PackedVector3Array([
			Vector3(-half_width,low,section.z), Vector3(half_width,low,section.z),
			Vector3(half_width,high,section.z), Vector3(-half_width,high,section.z),
		]))
	for index in rings.size()-1:
		var front := rings[index]
		var rear := rings[index+1]
		for edge in 4:
			var next := (edge+1)%4
			for vertex in [front[edge],rear[edge],front[next], front[next],rear[edge],rear[next]]:
				surface.add_vertex(vertex)
	for end in [0,2]:
		var cap := rings[end]
		var winding := [0,1,2,0,2,3] if end == 0 else [0,2,1,0,3,2]
		for corner in winding:
			surface.add_vertex(cap[corner])
	surface.generate_normals()
	var tine := MeshInstance3D.new()
	tine.name = "Fork tine"
	tine.mesh = surface.commit()
	tine.material_override = city._material(STEEL)
	tine.position.x = x
	parent.add_child(tine)

func _forklift_mast_chains(machine: Node3D, working: bool) -> MultiMeshInstance3D:
	var link := BoxMesh.new()
	link.size = Vector3(.036,.033,.024)
	var links := MultiMesh.new()
	links.transform_format = MultiMesh.TRANSFORM_3D
	links.mesh = link
	links.instance_count = 96
	for column in 2:
		var x := (column - .5) * .68
		_box("Lift chain inner links", Vector3(.026,2.24,.018), Vector3(x,1.515,-1.092), TRIM, machine)
		var axle_center := Vector3(x,2.669,-1.014)
		var sheave := _node("Lift chain upper sheave", axle_center, machine)
		_roller("Sheave groove", Vector3.ZERO, FORKLIFT_CHAIN_SHEAVE_RADIUS,.047,TRIM,sheave)
		for side in [-1, 1]:
			_roller("Sheave guide flange", Vector3(side*.025,0,0), .087,.011,STEEL,sheave)
		for hole in 5:
			var angle := TAU * hole / 5.0
			_roller("Sheave rim inset", Vector3(-signf(x)*.031,cos(angle)*.055,sin(angle)*.055),
				.011,.004,TRIM,sheave)
		_roller("Lift chain sheave pin", axle_center, .024,.078,STEEL,machine)
		if working:
			forklift_chain_sheaves.append(sheave)
		for row in 48:
			var z := -1.095 if row % 2 == 0 else -1.09
			links.set_instance_transform(column*48 + row,
				Transform3D(Basis.IDENTITY, Vector3(x,.41+row*FORKLIFT_CHAIN_LINK_PITCH,z)))
	var chain := MultiMeshInstance3D.new()
	chain.name = "Paired mast lift chains"
	chain.multimesh = links
	chain.material_override = city._material(Color("#687373"), .65)
	machine.add_child(chain)
	return chain

func _set_forklift_height(height: float) -> void:
	var carriage_position := carriage.position
	carriage_position.y = height
	_set_position_if_changed(carriage, carriage_position)
	# Two link pitches repeat the offset pattern without a visible jump in the middle of the mast.
	var chain_position := forklift_chains.position
	chain_position.y = fposmod(height, FORKLIFT_CHAIN_LINK_PITCH * 2.0)
	_set_position_if_changed(forklift_chains, chain_position)
	for sheave in forklift_chain_sheaves:
		_set_axis_rotation_if_changed(sheave, 0, height / FORKLIFT_CHAIN_SHEAVE_RADIUS)

func _set_position_if_changed(node: Node3D, position: Vector3) -> void:
	if node.position != position:
		node.position = position

func _set_axis_rotation_if_changed(node: Node3D, axis: int, angle: float) -> void:
	# Compare the final Vector3 precision, just as a component assignment stores it.
	var rotation := node.rotation
	rotation[axis] = angle
	if node.rotation != rotation:
		node.rotation = rotation

func _forklift_tread(axle: Node3D) -> void:
	var block := BoxMesh.new()
	block.size = Vector3(.105,.019,.071)
	var tread := MultiMesh.new()
	tread.transform_format = MultiMesh.TRANSFORM_3D
	tread.mesh = block
	tread.instance_count = 48
	for row in 2:
		for segment in 24:
			var angle := TAU * (segment + row * .5) / 24.0
			var rotation := Basis(Vector3.RIGHT, angle)
			var center := rotation * Vector3((row - .5)*.117,FORKLIFT_WHEEL_RADIUS-.012,0)
			tread.set_instance_transform(row*24 + segment, Transform3D(rotation, center))
	var blocks := MultiMeshInstance3D.new()
	blocks.name = "Forklift tread blocks"
	blocks.multimesh = tread
	blocks.material_override = city._material(Color("#303a40"), .88)
	axle.add_child(blocks)

func _forklift_wheel_arch(machine: Node3D, side: int, axle: float) -> void:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var section := PackedVector2Array([
		Vector2(.63,.351), Vector2(.76,.351), Vector2(.792,.362),
		Vector2(.797,.383), Vector2(.775,.396), Vector2(.63,.396),
	])
	for index in range(25):
		var angle := .12+(PI-.24)*index/24
		for point in section:
			surface.add_vertex(Vector3(side*point.x,
				FORKLIFT_WHEEL_RADIUS+point.y*sin(angle), axle+point.y*cos(angle)))
	for row in range(24):
		for edge in section.size():
			var first := row*section.size()+edge
			var second := row*section.size()+(edge+1)%section.size()
			var third := second+section.size()
			var fourth := first+section.size()
			var winding := [first,second,fourth,second,third,fourth] if side > 0 else [first,fourth,second,second,fourth,third]
			for vertex in winding:
				surface.add_index(vertex)
	surface.generate_normals()
	var arch := MeshInstance3D.new()
	arch.name = "Formed wheel arch"
	arch.mesh = surface.commit()
	arch.material_override = city._material(TRIM,.44)
	machine.add_child(arch)

func _forklift_counterweight(machine: Node3D, color: Color) -> void:
	var outline := PackedVector2Array([
		Vector2(-.675,-.29), Vector2(.675,-.29), Vector2(.675,.10),
		Vector2(.646,.18), Vector2(.575,.25), Vector2(.466,.286),
		Vector2(-.466,.286), Vector2(-.575,.25), Vector2(-.646,.18), Vector2(-.675,.10),
	])
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in outline.size():
		var a := outline[i]
		var b := outline[(i+1)%outline.size()]
		var low_a := Vector3(a.x*.95,.555,1.08+a.y*.96)
		var low_b := Vector3(b.x*.95,.555,1.08+b.y*.96)
		var high_a := Vector3(a.x,1.045,1.08+a.y)
		var high_b := Vector3(b.x,1.045,1.08+b.y)
		# Project each face in metres, including the short curved corner facets.
		var along := (b - a).normalized()
		for point in [low_a, low_b, high_b, low_a, high_b, high_a]:
			surface.set_uv(Vector2(Vector2(point.x, point.z).dot(along), -point.y))
			surface.add_vertex(point)
		for point in [Vector3(0,1.045,1.08), high_a, high_b, Vector3(0,.555,1.08), low_b, low_a]:
			surface.set_uv(Vector2(point.x, point.z))
			surface.add_vertex(point)
	surface.generate_normals()
	surface.generate_tangents()
	var weight := MeshInstance3D.new()
	weight.name = "Rounded counterweight"
	weight.mesh = surface.commit()
	const Finish := preload("res://art/surfaces/model_finish.gd")
	var paint: StandardMaterial3D = city._material(color, .46)
	Finish.apply_microfinish(paint, "paint")
	paint.normal_texture = paint.detail_normal
	paint.normal_enabled = true
	paint.normal_scale = .32
	paint.uv1_scale = Vector3(3,3,1)
	weight.material_override = paint
	machine.add_child(weight)
	_box("Rear grille inset", Vector3(.66,.219,.035), Vector3(0,.807,1.37), TRIM, machine)
	var grille := preload("res://environment/city_infill.gd").Lot.new()
	grille.name = "Counterweight grille"
	machine.add_child(grille)
	var alloy: StandardMaterial3D = city._material(Color("#414849"), .65)
	alloy.metallic = .64
	var blade := BoxMesh.new()
	blade.size = Vector3(.58,.009,.033)
	for row in 5:
		grille.add(alloy, blade, Transform3D(Basis(Vector3.RIGHT, .34),
			Vector3(0,.739+row*.034,1.399)), "Cooling vane")
	for side in [-1,1]:
		grille.box(alloy, Vector3(side*.292,.807,1.399), Vector3(.012,.19,.031), "Vane rail")
	grille.finish()
	for side in [-1,1]:
		var lamp := _node("Rear combination lamp", Vector3(side*.421,.86,1.367), machine)
		lamp.rotation.y = -PI*.5
		_roller("Rear lamp housing", Vector3.ZERO, .083,.036,TRIM,lamp)
		_roller("Red rear lens", Vector3(.021,0,0), .064,.018,Color("#a12525"),lamp)
		_roller("Clear lamp centre", Vector3(.032,0,0), .025,.014,Color("#dce4df"),lamp)

func _truck(x: float, z: float, working: bool) -> Node3D:
	var body := _node("LoadingTruck" if working else "StandbyTruck", Vector3(x,0,z), self)
	var chassis := CHASSIS.instantiate() as Node3D
	body.add_child(chassis)
	chassis.rotation.y = PI
	preload("res://vehicles/construction_truck_cab.gd").build(city, body, chassis)
	city._add_traffic_occupants(chassis, CHASSIS.resource_path)
	for part in ["TipBed","TipRam"]:
		chassis.find_child(part,true,false).hide()
	var registration := "SJO 731" if working else "SJO 732"
	_box("Rear registration holder", Vector3(.535,.128,.024),
		Vector3(0,.70,4.055), TRIM, body)
	var plate_face := _box("Rear registration plate", Vector3(.51,.103,.009),
		Vector3(0,.70,4.071), rear_plate_material.albedo_color, body)
	plate_face.material_override = rear_plate_material
	_box("Registration blue field", Vector3(.041,.096,.003),
		Vector3(-.232,.70,4.077), Color("#164d9f"), body)
	var plate: Label3D = city._station_sign(registration, Vector3(.015,.70,4.079),
		.00112, TRIM, 0.0, body)
	plate.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	for side in [-1, 1]:
		_box("Registration lamp housing", Vector3(.105,.041,.045),
			Vector3(side*.174,.781,4.073), TRIM, body)
		var lens := _box("Registration lamp lens", Vector3(.073,.004,.026),
			Vector3(side*.174,.759,4.084), rear_plate_material.albedo_color, body)
		lens.material_override = rear_plate_material
	if working:
		for wheel: Node3D in chassis.find_children("Wheel*", "Node3D", true, false):
			if not wheel is MeshInstance3D:
				truck_wheels.append(wheel)
		for lens: MeshInstance3D in chassis.find_children("Reversing lens*", "MeshInstance3D", true, false):
			if truck_reverse_material == null:
				truck_reverse_material = lens.get_active_material(0).duplicate() as StandardMaterial3D
				truck_reverse_material.emission = Color("#e6f4ff")
			lens.material_override = truck_reverse_material
		for lens: MeshInstance3D in chassis.find_children("Rear brake lens*", "MeshInstance3D", true, false):
			if truck_brake_material == null:
				truck_brake_material = lens.get_active_material(0).duplicate() as StandardMaterial3D
				truck_brake_material.emission = Color("#ff1810")
				truck_brake_material.emission_enabled = false
			lens.material_override = truck_brake_material
	var skin := Color("#d5dfdf")
	_box("Cargo floor", Vector3(2.50,.16,5.85), Vector3(0,FLOOR-.08,1.21), WOOD.darkened(.43), body)
	for lane in range(-1,2):
		for panel in range(4):
			var shade := WOOD.darkened(.31+.025*((panel*3+lane+1)%4))
			_box("Cargo plywood floor panel",Vector3(.774,.008,1.419),
				Vector3(lane*.78,FLOOR-.003,-.89+panel*1.428),shade,body)
	_box("Cargo sill wear plate",Vector3(2.33,.012,.09),
		Vector3(0,FLOOR-.005,4.099),Color("#67767b"),body)
	_box("Box roof", Vector3(2.55,.12,5.89), Vector3(0,4.02,1.22), skin, body)
	for lamp_z in [-.13,2.77]:
		_box("Cargo ceiling lamp housing",Vector3(.34,.028,.12),Vector3(0,3.951,lamp_z),TRIM,body)
		var lens := _box("Cargo ceiling lamp lens",Vector3(.29,.012,.087),
			Vector3(0,3.931,lamp_z),Color("#cfd8d7"),body)
		if working:
			if cargo_lamp_lens == null:
				cargo_lamp_lens = city._material(Color("#cfd8d7"),.5,true)
			lens.material_override = cargo_lamp_lens
			var lamp := SpotLight3D.new()
			lamp.name = "Cargo downlight %s" % lamp_z
			lamp.position = Vector3(0,3.906,lamp_z)
			lamp.rotation.x = -PI*.5
			lamp.light_color = Color("#e7f2ff")
			lamp.spot_range = 3.75
			lamp.spot_angle = 49
			lamp.hide()
			body.add_child(lamp)
			cargo_lamps.append(lamp)
	_box("Cargo front bulkhead", Vector3(2.53,2.74,.12), Vector3(0,2.65,-1.68), skin, body)
	var tape := Color("#d8b63d")
	_add_cargo_rail_slots(body)
	for side in [-1,1]:
		for marker_z in [-1.25, .10]:
			_box("Side guard marker housing", Vector3(.045,.077,.148),
				Vector3(side*1.181,.774,marker_z), TRIM, body)
			var marker := _box("Side guard amber lens", Vector3(.012,.049,.112),
				Vector3(side*1.205,.774,marker_z), side_marker_material.albedo_color, body)
			marker.material_override = side_marker_material
		_box("Cargo side panel", Vector3(.09,2.69,5.82), Vector3(side*1.225,2.65,1.22), skin, body)
		var outside: float = side * 1.272
		var aluminium := Color("#a3afb0")
		_box("Cargo roof edge extrusion", Vector3(.048,.067,5.51),
			Vector3(side*1.262,4.025,1.22), aluminium, body)
		for end in [-1,1]:
			var corner_z: float = 1.22+end*2.83
			_box("Cargo roof corner cap", Vector3(.19,.109,.21),
				Vector3(side*1.196,4.008,corner_z), aluminium, body)
			_box("Cargo roof corner return", Vector3(.024,.121,.22),
				Vector3(side*1.281,4.003,corner_z), aluminium, body)
		for segment in 8:
			_box("Cargo side reflective tape", Vector3(.004,.045,.58),
				Vector3(outside,1.46,-1.07 + segment*.64), tape, body)
		for end in [-1.40,3.83]:
			var inward := -1.0 if end > 0 else 1.0
			_box("Cargo upper corner upright tape", Vector3(.004,.19,.045),
				Vector3(outside,3.81,end), tape, body)
			_box("Cargo upper corner horizontal tape", Vector3(.004,.045,.17),
				Vector3(outside,3.8825,end + inward*.1075), tape, body)
		_box("Rear door frame upright", Vector3(.14,2.75,.12), Vector3(side*1.195,2.65,4.15), STEEL, body)
		_box("Upper rear marker housing", Vector3(.125,.075,.035),
			Vector3(side*1.199,3.951,4.22), TRIM, body)
		_box("Upper rear marker lens", Vector3(.096,.048,.009),
			Vector3(side*1.199,3.951,4.239), Color("#b92b29"), body)
		for offset in [-.028,0.0,.028]:
			var optic := _box("Upper rear marker optic", Vector3(.016,.022,.003),
				Vector3(side*1.199+offset,3.951,4.244), rear_marker_material.albedo_color, body)
			optic.material_override = rear_marker_material
		for i in range(5):
			_box("Interior cargo rail", Vector3(.035,.048,5.49), Vector3(side*1.16,1.58+i*.44,1.24), Color("#69797d"), body)
		var hinge := _node("CargoDoor", Vector3(side*1.19,FLOOR,4.18), body)
		_box("Cargo door panel", Vector3(1.18,2.67,.085), Vector3(-side*.59,1.345,0), skin, hinge)
		var seal := Color("#343d41")
		for edge in [.018,1.162]:
			_box("Cargo door vertical seal", Vector3(.018,2.65,.008),
				Vector3(-side*edge,1.345,.044), seal, hinge)
		for height in [.027,2.663]:
			_box("Cargo door horizontal seal", Vector3(1.128,.014,.008),
				Vector3(-side*.59,height,.044), seal, hinge)
		var rear_tape := Color("#ba392f")
		_box("Rear vertical reflective tape", Vector3(.048,2.45,.003),
			Vector3(-side*.235,1.345,.044), rear_tape, hinge)
		for height in [.096,2.594]:
			_box("Rear horizontal reflective tape", Vector3(.89,.048,.003),
				Vector3(-side*.656,height,.044), rear_tape, hinge)
		var hardware: StandardMaterial3D = city._material(Color("#8d9ba0"), .36)
		for height in [.31,1.34,2.37]:
			var axis := Vector3(0,height,0)
			city._tube_between(hinge, axis + Vector3.DOWN*.077, axis + Vector3.UP*.077,
				.036, hardware)
			_box("Rear door hinge strap", Vector3(.21,.081,.033),
				Vector3(-side*.102,height,.046), Color("#66777c"), hinge)
			_box("Rear door hinge frame leaf", Vector3(.105,.114,.045),
				Vector3(side*1.235,FLOOR+height,4.157), STEEL, body)
			for offset in [.085,.16]:
				var bolt := Vector3(-side*offset,height,.062)
				city._tube_between(hinge, bolt, bolt + Vector3.BACK*.013, .013, hardware)
		var bar_x: float = -side * .97
		city._tube_between(hinge, Vector3(bar_x,.155,.073), Vector3(bar_x,2.525,.073),
			.021, hardware)
		for height in [.22,1.72,2.45]:
			_box("Locking bar guide", Vector3(.092,.066,.059), Vector3(bar_x,height,.063), STEEL, hinge)
		var grip_x: float = bar_x + side * .14
		_box("Lock handle retainer", Vector3(.074,.115,.041), Vector3(grip_x + side*.095,.97,.061), STEEL, hinge)
		_box("Lock handle lever", Vector3(.27,.044,.035), Vector3(grip_x,.97,.109),
			Color("#9ca9ad"), hinge)
		_box("Lock handle grip", Vector3(.11,.055,.048), Vector3(grip_x + side*.075,.97,.111),
			Color("#26343b"), hinge)
		if working:
			doors.append(hinge)
			door_bounds.append(city._model_bounds(hinge, hinge))
	if not working:
		city.building_bounds.append(body.global_transform * TRUCK_FOOTPRINT)
	return body

func _add_cargo_rail_slots(body: Node3D) -> void:
	var slot := BoxMesh.new()
	slot.size = Vector3(.003,.029,.026)
	slot.material = city._material(Color("#303a3d"),.75)
	var slots := MultiMesh.new()
	slots.transform_format = MultiMesh.TRANSFORM_3D
	slots.mesh = slot
	slots.instance_count = 360
	for wall in 2:
		var x := 1.142*(wall*2-1)
		for row in 5:
			for opening in 36:
				var at := Vector3(x,1.58+row*.44,1.24+(opening-17.5)*.148)
				slots.set_instance_transform((wall*5+row)*36+opening,Transform3D(Basis.IDENTITY,at))
	var insert := MultiMeshInstance3D.new()
	insert.name = "Slotted cargo restraint rails"
	insert.multimesh = slots
	body.add_child(insert)

func update_vehicle_lights(night: float) -> void:
	fork_tail_finish.emission_energy_multiplier = .6 * night
	rear_marker_material.emission_energy_multiplier = .85 * night
	rear_plate_material.emission_energy_multiplier = .38 * night
	side_marker_material.emission_energy_multiplier = .65 * night
	cargo_night = night
	_sync_cargo_lamps()

func _sync_cargo_lamps() -> void:
	if doors.is_empty() or cargo_lamp_lens == null:
		return
	var glow := cargo_night*smoothstep(.15,.55,absf(doors[0].rotation.y))
	cargo_lamp_lens.emission_energy_multiplier = .82*glow
	for lamp in cargo_lamps:
		lamp.visible = glow > .001
		lamp.light_energy = .95*glow

func _truck_z(t: float) -> float:
	var depart := smoothstep(24.0,31.0,t) * (1.0 - smoothstep(52.0,60.0,t))
	return TRUCK_Z - DELIVERY_TRAVEL * depart

func _forklift_z(t: float) -> float:
	var pickup := lerpf(FORKLIFT_HOME_Z, PICKUP_Z, smoothstep(2.0,6.0,t))
	return pickup + (INSERT_Z - PICKUP_Z) * smoothstep(9.0,14.0,t) \
		+ (FORKLIFT_HOME_Z - INSERT_Z) * smoothstep(17.0,22.0,t)

func _lift_height(t: float) -> float:
	var height := (FLOOR + .095) * smoothstep(6.0,9.0,t)
	height = lerpf(height, FORKS_CLEAR_FLOOR, smoothstep(15.0,PALLET_HANDOFF_TIME,t))
	return height * (1.0 - smoothstep(20.0,23.0,t))

func _process(delta: float) -> void:
	if city.paused or city.mode != "playing":
		if cargo_latch.playing:
			cargo_latch.stop()
		if truck_air.playing:
			truck_air.stop()
	if forklift_job:
		_update_fork_beacon(not city.paused and job_pallet_count < PALLET_COUNT,delta)
		_set_truck_reversing(false)
		truck_brake_material.emission_enabled = false
		if city.paused:
			_pose_lift_control(0.0,1.0)
			_set_fork_reversing(false)
		return
	var loading_more := load_round < PALLET_COUNT - 1
	var duration := 23.0 if loading_more else CYCLE
	var next := fposmod(cycle_time + delta, duration)
	var wrapped := next < cycle_time
	# Keep the doors open between pallets and reset only after a successful step.
	if wrapped and loading_more:
		next = 2.0
	var truck_step := _truck_z(next) - truck.position.z
	var fork_step := _forklift_z(next) - loader.position.z
	var lift_moving := not is_equal_approx(_lift_height(next), carriage.position.y)
	var advancing: bool = city.mode == "playing" and not city.paused
	if advancing:
		advancing = not _blocks_loading(truck_bounds_index, truck_step) \
			and not _blocks_loading(forklift_bounds_index, fork_step, lift_moving) \
			and not _blocks_doors(next, truck_step) \
			and not _blocks_unloading(next)
	_set_truck_reversing(advancing and not wrapped and truck_step > .0001)
	# Smoothstep decelerates after the midpoint of each travel leg.
	var slowing := (next > 27.5 and next < 31.0) or (next > 56.0 and next < 60.0)
	truck_brake_material.emission_enabled = advancing and slowing and absf(truck_step) > .0001
	_set_fork_reversing(advancing and fork_step > .0001)
	_update_fork_beacon(advancing and (absf(fork_step) > .0001 or lift_moving),delta)
	var lift_direction := signf(_lift_height(next)-carriage.position.y) if advancing and lift_moving else 0.0
	_pose_lift_control(lift_direction,delta)
	if advancing:
		if wrapped:
			load_round = load_round + 1 if loading_more else 0
			if not loading_more:
				dispatch_in_progress = false
		if not loading_more and cycle_time < 31.0 and next >= 31.0:
			for i in PALLET_COUNT:
				_set_ground_pallet_visible(delivered_pallets[i], delivered_bounds_start + i, false)
		var pickup := cycle_time < 6.0 and next >= 6.0
		var placed := cycle_time < PALLET_HANDOFF_TIME and next >= PALLET_HANDOFF_TIME
		var docked := not loading_more and (wrapped or (cycle_time < 31.0 and next >= 31.0))
		var was_closed := is_zero_approx(doors[0].rotation.y)
		cycle_time = next
		_pose_loading(cycle_time)
		if docked and city.vehicle_audio.in_earshot(city, truck_air):
			truck_air.volume_db = -15.0 - city.vehicle_audio.street_loss_db
			truck_air.play()
		var closed := is_zero_approx(doors[0].rotation.y)
		if closed != was_closed and city.vehicle_audio.in_earshot(city, cargo_latch):
			cargo_latch.pitch_scale = .86 if closed else 1.12
			cargo_latch.volume_db = -12.0 - city.vehicle_audio.street_loss_db
			cargo_latch.play()
		if (pickup or placed) and city.listener.global_position.distance_squared_to(loader.global_position) < 30.0 * 30.0:
			city.vehicle_audio.play_pallet_contact(self, pickup)

func _pose_lift_control(direction: float, delta: float) -> void:
	var angle := move_toward(lift_control.rotation.x,direction*.32,delta*3.2)
	if is_equal_approx(angle,lift_control.rotation.x):
		return
	lift_control.rotation.x = angle
	var wheel_grip := fork_steering_wheel.to_global(Vector3(.16,0,0))
	var lever_grip := lift_control.to_global(Vector3(0,.164,0))
	city._fit_driver_arm(lift_control_arm,wheel_grip.lerp(lever_grip,absf(angle)/.32))

func _update_fork_beacon(active: bool, delta: float) -> void:
	fork_beacon_finish.emission_enabled = active
	if not active:
		fork_beacon_phase = 0.0
		fork_beacon_finish.emission_energy_multiplier = 0.0
		return
	var flashing := fork_beacon_phase < .13 or (fork_beacon_phase >= .25 and fork_beacon_phase < .38)
	fork_beacon_finish.emission_energy_multiplier = 1.65 if flashing else 0.0
	fork_beacon_phase = fposmod(fork_beacon_phase+delta, .9)

func _set_fork_reversing(reversing: bool) -> void:
	city.vehicle_audio.site_warning(city, fork_reverse, reversing)
	fork_reverse_finish.emission_enabled = reversing
	for beam: SpotLight3D in rear_fork_work_lights:
		beam.visible = reversing

func _set_truck_reversing(reversing: bool) -> void:
	city.vehicle_audio.site_warning(city, truck_reverse, reversing)
	if truck_reverse_material != null:
		truck_reverse_material.emission_enabled = reversing

func _blocks_loading(bounds_index: int, step: float, lift_moving := false) -> bool:
	if is_zero_approx(step) and not lift_moving:
		return false
	var current: AABB = city.building_bounds[bounds_index]
	var moved := AABB(current.position + global_basis.z * step, current.size)
	var sweep := current.merge(moved).grow(.28)
	return city._warehouse_sweep_blocked(sweep)

func _door_angle(t: float) -> float:
	var opening := smoothstep(0.0,2.0,t)
	if load_round == PALLET_COUNT - 1:
		opening *= 1.0 - smoothstep(22.0,24.0,t)
		opening += smoothstep(31.0,33.0,t) * (1.0 - smoothstep(50.0,52.0,t))
	return deg_to_rad(169.0) * opening

func _blocks_doors(next: float, truck_step: float) -> bool:
	var angle := _door_angle(next)
	for i in doors.size():
		var hinge := doors[i]
		var target_angle := -angle if i == 0 else angle
		if is_equal_approx(hinge.rotation.y, target_angle):
			continue
		var target := truck.global_transform * Transform3D(Basis(Vector3.UP, target_angle), hinge.position)
		target.origin += global_basis.z * truck_step
		var before := hinge.global_transform * door_bounds[i]
		var after := target * door_bounds[i]
		if city._warehouse_sweep_blocked(before.merge(after).grow(.40)):
			return true
	return false

func _blocks_unloading(next: float) -> bool:
	if next < LIFT_DEPLOY_START or cycle_time >= LIFT_STOW_END or load_round != PALLET_COUNT - 1:
		return false
	return city._warehouse_sweep_blocked(truck.global_transform * UNLOAD_AREA)

func _pose_loading(t: float) -> void:
	var angle := _door_angle(t)
	for i in doors.size():
		_set_axis_rotation_if_changed(doors[i], 1, -angle if i == 0 else angle)
	_sync_cargo_lamps()
	var truck_position := truck.position
	truck_position.z = _truck_z(t)
	_set_position_if_changed(truck, truck_position)
	for wheel in truck_wheels:
		_set_axis_rotation_if_changed(wheel, 0, (TRUCK_Z - truck.position.z) / .51)
	var loader_position := loader.position
	loader_position.z = _forklift_z(t)
	_set_position_if_changed(loader, loader_position)
	_sync_forklift_wheels()
	_set_forklift_height(_lift_height(t))
	cargo.visible = t < PALLET_HANDOFF_TIME or t >= 31.0
	if t < 6.0 or t >= 31.0:
		_set_position_if_changed(cargo, Vector3(BAY,0,PICKUP_Z + FORK_OFFSET))
	elif t < PALLET_HANDOFF_TIME:
		var cargo_height := maxf(0.0, carriage.position.y - .0175)
		if t >= 15.0:
			cargo_height = maxf(FLOOR, cargo_height)
		_set_position_if_changed(cargo, Vector3(BAY,cargo_height,loader.position.z + FORK_OFFSET))
	_pose_shipment(t)
	city.replace_building_bound(truck_bounds_index, truck.global_transform * TRUCK_FOOTPRINT)
	city.replace_building_bound(forklift_bounds_index, loader.global_transform * FORKLIFT_FOOTPRINT)

func _set_ground_pallet_visible(pallet: Node3D, bounds_index: int, visible_now: bool) -> void:
	pallet.visible = visible_now
	var bounds := pallet.global_transform * RECEIVED_PALLET_BOUNDS
	if not visible_now:
		# Keep the indexed slot away from the playable surface while the bay is empty.
		bounds.position.y -= 10.0
	city.replace_building_bound(bounds_index, bounds)

func _stored_pallet_z(index: int) -> float:
	return PALLET_ENTRY - (PALLET_COUNT - index - 1) * 1.32

func _pose_shipment(t: float) -> void:
	var unloading := t >= UNLOAD_START and t < UNLOAD_END
	var lift_y := FLOOR
	if unloading:
		var slot := fposmod(t - UNLOAD_START, UNLOAD_SLOT)
		lift_y = lerpf(FLOOR,LIFT_LOW_DECK_Y,smoothstep(1.35,2.65,slot) * (1.0 - smoothstep(3.85,UNLOAD_SLOT,slot)))
	var deployed := smoothstep(LIFT_DEPLOY_START, UNLOAD_START, t) \
		* (1.0 - smoothstep(UNLOAD_END, LIFT_STOW_END, t))
	tail_lift.visible = deployed > 0.0
	var platform_z := lerpf(3.38,LIFT_DEPLOYED_Z,deployed)
	var platform_top := lerpf(.94, lift_y, deployed)
	_set_position_if_changed(tail_lift, Vector3(0, platform_top-LIFT_DECK_TOP, platform_z))
	for i in PALLET_COUNT:
		var pallet := shipment[i]
		pallet.visible = i < load_round or (i == load_round and t >= PALLET_HANDOFF_TIME)
		var stored_z := _stored_pallet_z(i)
		var stored_position := Vector3(0,FLOOR,lerpf(PALLET_ENTRY,stored_z,1.0 if i < load_round else smoothstep(18.0,22.0,t)))
		if load_round != PALLET_COUNT - 1:
			_set_position_if_changed(pallet, stored_position)
			continue
		var unload_time := t - (UNLOAD_START + (PALLET_COUNT - i - 1) * UNLOAD_SLOT)
		if unload_time < 0.0:
			_set_position_if_changed(pallet, stored_position)
			continue
		var on_platform := smoothstep(0.0,1.35,unload_time)
		var pos := Vector3(0,lift_y,lerpf(stored_z,LIFT_DEPLOYED_Z,on_platform))
		if unload_time >= 2.65:
			var off_platform := smoothstep(2.65,3.36,unload_time)
			var to_bay := smoothstep(3.36,3.85,unload_time)
			# The pallet clears the ramp before moving sideways to its marked bay.
			var half_pallet := RECEIVED_PALLET_BOUNDS.size.z * .5
			var clear_z := LIFT_DEPLOYED_Z + LIFT_RAMP_TIP_Z + half_pallet
			var off_z := lerpf(LIFT_DEPLOYED_Z,clear_z,off_platform)
			var runner_end := off_z - LIFT_DEPLOYED_Z - half_pallet
			var descent := clampf(inverse_lerp(LIFT_RAMP_HEEL_Z,LIFT_RAMP_TIP_Z,runner_end),0.0,1.0)
			var ramp_y := LIFT_LOW_DECK_Y + lerpf(0.0,LIFT_RAMP_TIP_Y-LIFT_DECK_TOP,descent)
			pos = Vector3((2.4+i*1.30)*to_bay,lerpf(ramp_y,0.0,to_bay),
				lerpf(off_z,6.2,to_bay))
		if unload_time >= 3.85:
			if not delivered_pallets[i].visible:
				_set_ground_pallet_visible(delivered_pallets[i], delivered_bounds_start + i, true)
			pallet.hide()
		_set_position_if_changed(pallet, pos + Vector3(0,0,TRUCK_Z - DELIVERY_TRAVEL - truck.position.z))

const JOB_CONSOLE := Vector3(-2.65,0,-5.2)
const UNLOAD_CONSOLE := Vector3(-2.65,0,-7.6)
const JOB_TRUCK_SLOT := Vector3(BAY,FLOOR,INSERT_Z + FORK_OFFSET)
const JOB_FLOOR_SLOT := Vector3(BAY,0,PICKUP_Z + FORK_OFFSET)
var forklift_job := false
var job_unloading := false
var job_has_pallet := false
var job_pallet_count := 0
var walking_render_layers: Dictionary[VisualInstance3D, int] = {}

func at_job_console() -> bool:
	return city.walker.visible and not city.scooter.visible \
		and (city.walker.global_position.distance_to(to_global(JOB_CONSOLE)) < 1.14 or _at_unload_console())

func truck_available_for_job() -> bool:
	return not dispatch_in_progress and is_equal_approx(truck.position.z, TRUCK_Z)

func _at_unload_console() -> bool:
	return city.walker.global_position.distance_to(to_global(UNLOAD_CONSOLE)) < 1.14

func _job_slot() -> Vector3:
	return JOB_TRUCK_SLOT if job_unloading != job_has_pallet else JOB_FLOOR_SLOT

const JOB_REACH_TOLERANCE := .30
const JOB_HEIGHT_TOLERANCE := .16

func _forks_aligned(slot: Vector3) -> bool:
	return absf(loader.position.z + FORK_OFFSET - slot.z) <= JOB_REACH_TOLERANCE \
		and absf(carriage.position.y - slot.y) <= JOB_HEIGHT_TOLERANCE \
		and (slot.y != FLOOR or carriage.position.y >= FORKS_CLEAR_FLOOR)

func job_hint(controller := false, tablet := false) -> String:
	if forklift_job:
		if job_pallet_count == PALLET_COUNT:
			if tablet:
				return tr("Forklift job complete · 15 coins")
			return tr("Forklift job complete · 15 coins · %s Leave") % ("X" if controller else "F")
		var controls := tr("Stick: up/down drive, left/right lift · A Transfer pallet · X Leave") if controller \
			else tr("↑/↓ Drive · ←/→ Lift or lower · Space Transfer pallet · F Leave")
		if tablet:
			controls = tr("↑/↓ Drive · ← Lower · → Raise · ✓ Transfer pallet")
		var slot := _job_slot()
		var steps := PackedStringArray()
		var distance := slot.z - (loader.position.z + FORK_OFFSET)
		var height := slot.y - carriage.position.y
		if absf(distance) > JOB_REACH_TOLERANCE:
			steps.append(tr("Drive forward") if distance < 0.0 else tr("Reverse"))
		if absf(height) > JOB_HEIGHT_TOLERANCE or (slot.y == FLOOR and carriage.position.y < FORKS_CLEAR_FLOOR):
			steps.append(tr("Raise the forks") if height > 0.0 else tr("Lower the forks"))
		if steps.is_empty():
			steps.append(tr("Ready to set down the pallet") if job_has_pallet else tr("Ready to pick up the pallet"))
		var target := " · ".join(steps)
		return controls + "\n" + target + " · " \
			+ (tr("Unload truck: %d/3") if job_unloading else tr("Load truck: %d/3")) % job_pallet_count
	if not truck_available_for_job():
		return tr("Delivery in progress. Wait for the truck to return.")
	var action := tr("%s: Unload truck with forklift") if _at_unload_console() else tr("%s: Load truck with forklift")
	return action % ("✓" if tablet else ("A" if controller else tr("Space")))

func job_checkpoint() -> Dictionary:
	return {
		"unloading": job_unloading, "carrying": job_has_pallet, "placed": job_pallet_count,
		"loader_z": loader.position.z, "fork_height": carriage.position.y,
	}

func restore_job_checkpoint(saved: Variant) -> void:
	if not city.walker.visible or city.scooter.visible or not saved is Dictionary \
			or not saved.get("unloading") is bool or not saved.get("carrying") is bool \
			or not saved.get("placed") is int or not saved.get("loader_z") is float \
			or not saved.get("fork_height") is float:
		return
	if saved.placed < 0 or saved.placed > PALLET_COUNT or (saved.placed == PALLET_COUNT and saved.carrying) \
			or not is_finite(saved.loader_z) or not is_finite(saved.fork_height) \
			or saved.loader_z < INSERT_Z - .001 or saved.loader_z > FORKLIFT_HOME_Z + .001 \
			or saved.fork_height < 0.0 or saved.fork_height > FLOOR + .001 \
			or (saved.loader_z < FORKLIFT_AT_SILL - .001 and saved.fork_height < FORKS_CLEAR_FLOOR - .001):
		return
	_begin_job(saved.unloading)
	job_has_pallet = saved.carrying
	job_pallet_count = saved.placed
	loader.position.z = saved.loader_z
	_set_forklift_height(saved.fork_height)
	_sync_forklift_wheels()
	_pose_job_cargo()

func hide_walker_meshes() -> void:
	# Keep the walking node active for checkpoints and controls while the
	# forklift's seated operator is the only rendered figure for the player.
	for part: VisualInstance3D in city.walker.find_children("*", "VisualInstance3D", true, false):
		walking_render_layers[part] = part.layers
		part.layers = 0

func restore_walker_meshes() -> void:
	for part: VisualInstance3D in walking_render_layers:
		if is_instance_valid(part):
			part.layers = walking_render_layers[part]
	walking_render_layers.clear()

func _begin_job(unloading: bool) -> void:
	forklift_job = true
	job_speed = 0.0
	hide_walker_meshes()
	job_unloading = unloading
	job_has_pallet = false
	job_pallet_count = 0
	loader.position.z = FORKLIFT_HOME_Z
	_sync_forklift_wheels()
	_set_forklift_height(0.0)
	for i in doors.size():
		doors[i].rotation.y = (-1.0 if i == 0 else 1.0) * deg_to_rad(169.0)
	_sync_cargo_lamps()
	truck.position.z = TRUCK_Z
	tail_lift.hide()

func job_action() -> bool:
	if not forklift_job:
		if not at_job_console():
			return false
		if not truck_available_for_job():
			return true
		_begin_job(_at_unload_console())
		_pose_job_cargo()
		city._save_checkpoint()
		return true

	if job_pallet_count == PALLET_COUNT:
		return true
	var slot := _job_slot()
	if not _forks_aligned(slot):
		return true
	loader.position.z = slot.z - FORK_OFFSET
	_set_forklift_height(slot.y)
	_sync_forklift_wheels()
	if job_has_pallet:
		job_pallet_count += 1
	job_has_pallet = not job_has_pallet
	city.vehicle_audio.play_pallet_contact(self, job_has_pallet)
	if job_pallet_count == PALLET_COUNT:
		city._reward_delivery(15)
		var receipt: String = city.phone.WAREHOUSE_UNLOAD_RECEIPT if job_unloading else city.phone.WAREHOUSE_LOAD_RECEIPT
		city.phone.record_delivery(receipt, "")
		city.phone.receive(receipt)
		_pose_lift_control(0.0,1.0)
		_update_fork_beacon(false,0.0)
	_pose_job_cargo()
	city._save_checkpoint()
	return true

func _sync_forklift_wheels() -> void:
	for wheel in forklift_wheels:
		_set_axis_rotation_if_changed(wheel, 0, (loader.position.z - FORKLIFT_HOME_Z) / FORKLIFT_WHEEL_RADIUS)

func move_job_forklift(keys: Vector2, delta: float) -> void:
	job_speed = 0.0
	if job_pallet_count == PALLET_COUNT:
		_set_fork_reversing(false)
		return
	var old_z := loader.position.z
	var next_z := clampf(old_z + clampf(keys.y,-1,1) * delta * 1.75, INSERT_Z, FORKLIFT_HOME_Z)
	var next_height := clampf(carriage.position.y + clampf(keys.x,-1,1) * delta * .75, 0,FLOOR)
	if old_z >= FORKLIFT_AT_SILL and next_height < FORKS_CLEAR_FLOOR:
		next_z = maxf(next_z, FORKLIFT_AT_SILL)
	if next_z < FORKLIFT_AT_SILL:
		next_height = maxf(next_height, FORKS_CLEAR_FLOOR)
	loader.position.z = next_z
	if delta > 0.0:
		job_speed = (next_z - old_z) / delta
	_pose_lift_control(signf(next_height-carriage.position.y),delta)
	_set_forklift_height(next_height)
	_sync_forklift_wheels()
	_set_fork_reversing(loader.position.z > old_z + .0001)
	_pose_job_cargo()

func _pose_job_cargo() -> void:
	city.replace_building_bound(truck_bounds_index, truck.global_transform * TRUCK_FOOTPRINT)
	city.replace_building_bound(forklift_bounds_index, loader.global_transform * FORKLIFT_FOOTPRINT)
	var stored := PALLET_COUNT - job_pallet_count - 1 if job_unloading else job_pallet_count
	for i in PALLET_COUNT:
		shipment[i].visible = i < stored
		var stored_z := PALLET_ENTRY - (i + 1) * 1.22 if job_unloading else _stored_pallet_z(i)
		shipment[i].position = Vector3(0,FLOOR,stored_z)
	if job_unloading:
		for i in PALLET_COUNT:
			var pallet := job_floor_pallets[i]
			var placed := i < job_pallet_count
			if pallet.visible != placed:
				_set_ground_pallet_visible(pallet, job_floor_bounds_start + i, placed)
	cargo.visible = job_pallet_count < PALLET_COUNT
	cargo.position = JOB_FLOOR_SLOT
	if job_has_pallet:
		cargo.position = Vector3(BAY,carriage.position.y,loader.position.z+FORK_OFFSET)
	elif job_unloading:
		cargo.position = JOB_TRUCK_SLOT

func leave_forklift_job(dispatch_completed_load := false) -> void:
	if dispatch_completed_load and not job_unloading and job_pallet_count == PALLET_COUNT:
		# Resume with the last pallet on the floor and the forks still in the cargo bay.
		dispatch_in_progress = true
		load_round = PALLET_COUNT - 1
		cycle_time = PALLET_HANDOFF_TIME
	forklift_job = false
	restore_walker_meshes()
	_pose_lift_control(0.0,1.0)
	_update_fork_beacon(false,0.0)
	if job_unloading and job_pallet_count < PALLET_COUNT:
		for i in PALLET_COUNT:
			_set_ground_pallet_visible(job_floor_pallets[i], job_floor_bounds_start + i, false)
	_set_fork_reversing(false)
	_pose_loading(cycle_time)
