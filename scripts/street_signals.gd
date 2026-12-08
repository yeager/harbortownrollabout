extends Node3D

# The main junction clears before the north/south traffic and pedestrians get green.
var elapsed := 0.0
var heads: Array[Dictionary] = []
var breakable_masts: Array[Dictionary] = []
var breakable_furniture: Array[Dictionary] = []
var phase := -1
# Boulevard and tram share a phase. Crossing traffic and pedestrians each have
# their own green, separated by amber and all-red clearance intervals.
enum Stage { BOULEVARD, BOULEVARD_AMBER, CLEAR_BOULEVARD, SIDE_STREET, SIDE_AMBER, CLEAR_SIDE, WALK, CLEAR_WALK }
const STAGE_SECONDS := [2.6,0.8,0.4,2.6,0.8,0.4,1.8,0.4]
const MAX_EXTRA_CLEARANCE := .8
const BOULEVARD_LINE := 10.0
const SIDE_LINE := 10.5
const ZEBRA_OFFSET := 6.3
const TRAM_WARNING_APPROACH := 34.0
const TRAM_WARNING_PERIOD := .7
var tram_crossings: Array[Dictionary] = []
var warning_sign_finish: ShaderMaterial
var warning_sign_yellow: ShaderMaterial
var street_crosswalks: Array[Dictionary] = []
const JUNCTION_LOOKAHEAD := 55.0
var junction_boxes: Array[AABB] = []
var junction_approach_boxes: Array[AABB] = []
const SHOP_CROSSING := Vector3(-39,0,35)
const EAST_CROSSINGS := [Vector3(91,0,0),Vector3(91,0,-48),Vector3(143,0,-48)]
const CENTRAL_BOULEVARD_CROSSINGS := [-12.0, 12.0]
const BOULEVARD_STOP_DISTANCE := 15.0
const JUNCTION_STOP_DISTANCE := 8.0

func _ready() -> void:
	for i in 4:
		var mast := Node3D.new()
		add_child(mast)
		mast.rotation.y = i*PI/2
		mast.position = mast.basis*Vector3(5.4,0,6)
		if i % 2 == 1:
			mast.position.x = signf(mast.position.x) * 13.65
		var road_point := mast.position
		if i % 2 == 1:
			road_point.z = signf(road_point.z)*1.85
		else:
			road_point.x = signf(road_point.x)*1.85
		heads.append(_vehicle_head(mast,i%2==1, false, road_point))
	for approach in [Vector3.RIGHT,Vector3.LEFT,Vector3.BACK,Vector3.FORWARD]:
		var forward: Vector3 = approach
		var setback := BOULEVARD_STOP_DISTANCE if forward.x != 0 else JUNCTION_STOP_DISTANCE
		var center := -forward*setback + forward.cross(Vector3.UP)*1.85
		center.y = get_parent()._surface_height(center.x,center.z)+.016
		var size := Vector3(.22,.018,3.3) if forward.x != 0 else Vector3(3.3,.018,.22)
		var line: MeshInstance3D = get_parent()._make_box("Junction stop line",size,center,Color.WHITE,false,self)
		line.material_override = get_parent().marking_finish
	_build_street_crossing(SHOP_CROSSING)
	for center: Vector3 in EAST_CROSSINGS:
		_build_street_crossing(center)
	for x in CENTRAL_BOULEVARD_CROSSINGS:
		heads.append_array(_street_crosswalk(Vector3(x,0,0),false,6.31))
	for z in [-6.35,6.35]:
		heads.append_array(_street_crosswalk(Vector3(0,0,z),true,5.15))
	_build_tram_crossings()
	_build_junction_boxes()
	advance(0)

func _build_junction_boxes() -> void:
	# Include stop lines so a driver waiting on green can still obey a later red.
	var streets: AStar2D = get_parent().navigator.graph
	for id in streets.get_point_ids():
		var point := streets.get_point_position(id)
		var center := Vector3(point.x, 0, point.y)
		var half := Vector2(5.0, 5.0)
		if center == Vector3.ZERO:
			half = Vector2(BOULEVARD_STOP_DISTANCE, JUNCTION_STOP_DISTANCE)
		for crossing in tram_crossings:
			if crossing.center.is_equal_approx(center):
				var size: Vector3 = crossing.tangent.abs() * BOULEVARD_LINE + crossing.across.abs() * SIDE_LINE
				half = Vector2(size.x, size.z)
				break
		_add_junction_box(center, half)
	for center: Vector3 in [SHOP_CROSSING] + EAST_CROSSINGS:
		_add_junction_box(center, Vector2(3.0, 4.8))

func _add_junction_box(center: Vector3, half: Vector2) -> void:
	var extent := Vector3(half.x, 5, half.y)
	var zone := AABB(center - extent, 2 * extent)
	junction_boxes.append(zone)
	junction_approach_boxes.append(zone.grow(JUNCTION_LOOKAHEAD))

func vehicle_in_junction(bounds: AABB) -> bool:
	return junction_boxes.any(func(zone: AABB): return zone.intersects(bounds))

func junction_queue_gap(pos: Vector3, heading: Vector3, reach: float, length: float,
		half_width: float, obstacles: Array[AABB], route: Curve3D = null, distance := 0.0,
		require_clear := false) -> float:
	var nearest := INF
	var start := Vector3(pos.x, 0, pos.z)
	var route_length := route.get_baked_length() if route else 0.0
	var route_samples := PackedVector3Array()
	if obstacles.is_empty() or heading.is_zero_approx():
		return nearest
	for index in junction_boxes.size():
		var zone := junction_boxes[index]
		if zone.has_point(start) or not junction_approach_boxes[index].has_point(start):
			continue
		var vicinity := zone.grow(length + half_width + 1.0)
		if not _has_junction_obstacle(vicinity, obstacles):
			continue
		var approach: float = INF
		var entry_point := Vector3.ZERO
		var exit_point: Variant = null
		var exit_heading := heading
		if route_length > 0:
			var previous := start
			for step in range(1, int(JUNCTION_LOOKAHEAD) + 1):
				if route_samples.size() < step:
					var point := route.sample_baked(fposmod(distance + step, route_length))
					point.y = 0
					route_samples.append(point)
				var sample := route_samples[step - 1]
				var hit: Variant = zone.intersects_segment(previous, sample)
				if approach == INF and hit != null:
					approach = step - 1 + previous.distance_to(hit) / maxf(.001, previous.distance_to(sample))
					entry_point = hit
				if approach < INF and not zone.has_point(sample):
					if hit != null:
						exit_point = zone.intersects_segment(sample, previous)
						exit_heading = previous.direction_to(sample)
					else:
						approach = INF
					break
				previous = sample
			if exit_point == null:
				continue
		else:
			var far := start + heading * JUNCTION_LOOKAHEAD
			if zone.has_point(far):
				continue
			var hit: Variant = zone.intersects_segment(start, far)
			if hit == null:
				continue
			approach = start.distance_to(hit)
			entry_point = hit
			exit_point = zone.intersects_segment(far, start)
		# A vehicle already entering must be able to finish crossing.
		if approach < reach - .05 or approach - reach >= nearest:
			continue
		var outlet_end: Vector3 = exit_point + exit_heading * (length + 1.0)
		for obstacle in obstacles:
			if require_clear and zone.intersects(obstacle) and obstacle.grow(half_width).intersects_segment(entry_point, exit_point) != null:
				nearest = maxf(0, approach - reach)
				break
			var outlet_obstacle := obstacle.grow(half_width)
			if outlet_obstacle.has_point(exit_point) or outlet_obstacle.intersects_segment(exit_point, outlet_end) != null:
				nearest = maxf(0, approach - reach)
				break
	return nearest

func _has_junction_obstacle(vicinity: AABB, obstacles: Array[AABB]) -> bool:
	for obstacle in obstacles:
		if vicinity.intersects(obstacle):
			return true
	return false

func _build_street_crossing(center: Vector3) -> void:
	center.y = get_parent()._surface_height(center.x,center.z)
	heads.append_array(_street_crosswalk(center,false))
	for direction in [-1,1]:
		var mast := Node3D.new()
		add_child(mast)
		mast.position = center + Vector3(-3*direction,0,4.1*direction)
		mast.rotation.y = -direction*PI/2
		heads.append(_vehicle_head(mast,true, false, center+Vector3(-3*direction,0,1.85*direction)))
		var line: MeshInstance3D = get_parent()._make_box("Crossing stop line",Vector3(.21,.016,3.25),
			center+Vector3(-3*direction,.016,1.85*direction),Color.WHITE,false,self)
		line.material_override = get_parent().marking_finish

func add_practice_head(at: Vector3) -> Array:
	var mast := Node3D.new()
	add_child(mast)
	mast.position = at
	mast.rotation.y = -PI*.5
	return _vehicle_head(mast,true, false, at+Vector3.BACK*3.1).lamps

func _moulded_signal_shell(sections: Array[Vector3], corner_radius: float, cap_ends := true) -> ArrayMesh:
	# The rear is narrower than the gasket flange, as on a moulded enclosure.
	var rings: Array[PackedVector3Array] = []
	for section in sections:
		var points := PackedVector3Array()
		for corner in 4:
			var angle := corner*PI*.5
			var quadrant := Vector2.from_angle(angle+PI*.25).sign()
			var center := Vector2(section.x-corner_radius,section.y-corner_radius)*quadrant
			for sample in 5:
				var point := center+Vector2.from_angle(angle+sample*PI/8.0)*corner_radius
				points.append(Vector3(point.x,point.y,section.z))
		rings.append(points)
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for index in rings[0].size():
		var next := (index+1)%rings[0].size()
		for band in rings.size()-1:
			var rear := rings[band]
			var front := rings[band+1]
			for point: Vector3 in [rear[index],front[index],front[next],rear[index],front[next],rear[next]]:
				surface.add_vertex(point)
		if not cap_ends:
			continue
		var back := rings[0]
		var face := rings[-1]
		for point: Vector3 in [Vector3(0,0,back[0].z),back[index],back[next],
				Vector3(0,0,face[0].z),face[next],face[index]]:
			surface.add_vertex(point)
	surface.generate_normals()
	return surface.commit()

func _fit_vehicle_head_mount(mast: Node3D, rail: bool, height_offset: float) -> void:
	var world := get_parent()
	if mount_spine_mesh == null:
		var steel: StandardMaterial3D = world._material(Color("#596460"),.64)
		steel.metallic = .28
		mount_spine_mesh = _moulded_signal_shell([
			Vector3(.051,.364,-.016),Vector3(.059,.372,-.009),
			Vector3(.059,.372,.012),Vector3(.052,.365,.020),
		],.010)
		mount_spine_mesh.surface_set_material(0,steel)
		mount_saddle_mesh = _moulded_signal_shell([
			Vector3(.101,.032,-.012),Vector3(.108,.038,-.007),
			Vector3(.108,.038,.007),Vector3(.100,.030,.013),
		],.015)
		mount_saddle_mesh.surface_set_material(0,steel)
		var zinc: StandardMaterial3D = world._material(Color("#a9afa8"),.40)
		zinc.metallic = .62
		mount_bolt_mesh = CylinderMesh.new()
		mount_bolt_mesh.top_radius = .013
		mount_bolt_mesh.bottom_radius = .013
		mount_bolt_mesh.height = .013
		mount_bolt_mesh.radial_segments = 6
		mount_bolt_mesh.material = zinc
		mount_washer_mesh = CylinderMesh.new()
		mount_washer_mesh.top_radius = .016
		mount_washer_mesh.bottom_radius = .016
		mount_washer_mesh.height = .004
		mount_washer_mesh.radial_segments = 12
		mount_washer_mesh.material = zinc
	var spine := MeshInstance3D.new()
	spine.name = "Signal mounting spine"
	spine.mesh = mount_spine_mesh
	spine.position = Vector3(0,3.55+height_offset,.011)
	if not rail:
		spine.scale.y = .82
	mast.add_child(spine)
	for level in [3.29,3.61]:
		var clamp := Node3D.new()
		clamp.name = "Signal mast clamp %.2f" % level
		clamp.position.y = level+height_offset
		mast.add_child(clamp)
		for face in [-1,1]:
			var saddle := MeshInstance3D.new()
			saddle.name = "Saddle %d" % face
			saddle.mesh = mount_saddle_mesh
			saddle.position.z = face*.063
			clamp.add_child(saddle)
		for side in [-1,1]:
			var x: float = side*.084
			world._tube_between(clamp,Vector3(x,0,-.077),Vector3(x,0,.077),.007,
				mount_bolt_mesh.material)
			for face in [-1,1]:
				var washer := MeshInstance3D.new()
				washer.mesh = mount_washer_mesh
				washer.rotation.x = PI*.5
				washer.position = Vector3(x,0,face*.077)
				clamp.add_child(washer)
				var nut := MeshInstance3D.new()
				nut.name = "Signal clamp hex fixing %d %d" % [side,face]
				nut.mesh = mount_bolt_mesh
				nut.rotation.x = PI*.5
				nut.position = Vector3(x,0,face*.085)
				clamp.add_child(nut)

const ROAD_SIGNAL_APERTURE := .200
const ROAD_SIGNAL_GREEN_LOWER_EDGE := 2.30
const ROAD_SIGNAL_SPACING := .252

func _fit_vehicle_signal_mast(mast: Node3D) -> void:
	var world := get_parent()
	var ground: float = world._surface_height(mast.global_position.x,mast.global_position.z)
	var base := ground-mast.global_position.y
	var length := 3.70-base
	# Keep the conservative sweep bounds used to detect impacts with the pole.
	var pole: MeshInstance3D = world._make_roadside_solid("Signal mast",Vector3(.12,length,.12),
		Vector3.UP*(base+length*.5),Color("#777e78"),false,mast)
	var zinc: StandardMaterial3D = world._material(Color("#919d98"),.53,false,"brushed")
	zinc.uv2_scale = Vector3.ONE*7.0
	zinc.metallic = .58
	var tube := CylinderMesh.new()
	tube.top_radius = .057
	tube.bottom_radius = .057
	tube.height = length
	tube.radial_segments = 24
	pole.mesh = tube
	pole.material_override = zinc
	var cap: MeshInstance3D = world._tube_between(mast,Vector3.UP*3.687,Vector3.UP*3.706,.059,zinc)
	cap.name = "Signal mast top cap"

	# The foundation is fixed to the verge and stays in place if the mast is struck.
	var foot := Node3D.new()
	foot.name = "Vehicle signal foundation"
	add_child(foot,true)
	foot.global_position = Vector3(mast.global_position.x,ground,mast.global_position.z)
	var concrete: StandardMaterial3D = world._material(Color("#9c9b8e"),.92,false,"mineral")
	var footing := MeshInstance3D.new()
	footing.name = "Signal concrete footing"
	footing.mesh = _moulded_signal_shell([
		Vector3(.136,.136,-.134),Vector3(.150,.150,-.122),
		Vector3(.150,.150,.100),Vector3(.134,.134,.116),
	],.018)
	footing.rotation.x = -PI*.5
	footing.position.y = -.096
	footing.material_override = concrete
	foot.add_child(footing)
	var collar: MeshInstance3D = world._tube_between(foot,Vector3.UP*.018,Vector3.UP*.053,.081,zinc)
	collar.name = "Signal foundation collar"

func _signal_polycarbonate(base: StandardMaterial3D) -> ShaderMaterial:
	var finish := ShaderMaterial.new()
	finish.shader = preload("res://environment/signal_polycarbonate.gdshader")
	finish.set_shader_parameter("polymer_color", base.albedo_color)
	finish.set_shader_parameter("polymer_roughness", base.roughness)
	return finish

func _add_moulded_hinge_lug(mast: Node3D, at: Vector3, finish: ShaderMaterial, label: String) -> void:
	if cover_hinge_lug == null:
		cover_hinge_lug = _moulded_signal_shell([
			Vector3(.018,.009,-.007), Vector3(.020,.011,-.005),
			Vector3(.020,.011,.005), Vector3(.018,.009,.007),
		],.008)
	var lug := MeshInstance3D.new()
	lug.name = label
	lug.mesh = cover_hinge_lug
	lug.material_override = finish
	lug.position = at
	lug.rotation.x = -PI*.5
	mast.add_child(lug)

func _fit_service_cover_hardware(mast: Node3D, pos: Vector3) -> void:
	var world := get_parent()
	var steel: StandardMaterial3D = world._material(Color("#a2aaa6"), .44)
	steel.metallic = .55
	for height in [-.090, .090]:
		var axis := pos + Vector3(.169,height,-.027)
		var pin: MeshInstance3D = world._tube_between(mast, axis-Vector3.UP*.024, axis+Vector3.UP*.024, .0045, steel)
		pin.name = "Signal hinge pin %.2f %.2f" % [pos.y, height]
		for side in [-1,1]:
			var lug_center: Vector3 = axis + Vector3(-.011,side*.015,-.004)
			_add_moulded_hinge_lug(mast, lug_center, housing_finish, "Signal hinge lug on housing")
		_add_moulded_hinge_lug(mast, axis+Vector3(-.011,0,.005), cover_finish, "Signal hinge lug on cover")

	var latch := pos + Vector3(-.168,0,-.027)
	if cover_latch_eye == null:
		latch_anchor_mesh = _moulded_signal_shell([
			Vector3(.006,.005,-.008), Vector3(.009,.007,-.005),
			Vector3(.009,.007,.004), Vector3(.006,.005,.007),
		],.004)
		latch_keeper_mesh = _moulded_signal_shell([
			Vector3(.006,.011,-.008), Vector3(.009,.015,-.004),
			Vector3(.009,.015,.003), Vector3(.007,.012,.007),
		],.005)
		cover_latch_eye = TorusMesh.new()
		cover_latch_eye.inner_radius = .003
		cover_latch_eye.outer_radius = .008
		cover_latch_eye.rings = 12
		cover_latch_eye.ring_segments = 6
		cover_latch_eye.material = steel
	var anchor := MeshInstance3D.new()
	anchor.name = "Signal latch anchor"
	anchor.mesh = latch_anchor_mesh
	anchor.position = latch + Vector3(.012,0,-.013)
	anchor.material_override = housing_finish
	mast.add_child(anchor)
	var keeper := MeshInstance3D.new()
	keeper.name = "Signal latch keeper"
	keeper.mesh = latch_keeper_mesh
	keeper.position = latch + Vector3(.008,0,.013)
	keeper.material_override = cover_finish
	mast.add_child(keeper)
	var eye := MeshInstance3D.new()
	eye.name = "Signal latch eye"
	eye.mesh = cover_latch_eye
	eye.position = latch + Vector3(.002,0,-.010)
	mast.add_child(eye)
	var shaft_start := eye.position
	var shaft_end := latch + Vector3(0,0,.025)
	world._tube_between(mast, shaft_start+Vector3.BACK*.005, shaft_end, .0035, steel)
	for side in [-1,1]:
		var wing: MeshInstance3D = world._make_box("Signal latch wing", Vector3(.007,.010,.008),
			shaft_end + Vector3(0,side*.008,-.004), Color.WHITE, false, mast)
		wing.rotation.x = side*.34
		wing.material_override = steel

func _fit_signal_terminal_cover(mast: Node3D, lamp_pos: Vector3) -> void:
	if terminal_cover_mesh == null:
		terminal_gasket_mesh = _moulded_signal_shell([
			Vector3(.031,.050,-.004), Vector3(.031,.050,.003),
		],.008)
		terminal_gasket_mesh.surface_set_material(0,get_parent()._material(Color("#141717"),.89))
		terminal_cover_mesh = _moulded_signal_shell([
			Vector3(.027,.047,-.010), Vector3(.030,.049,-.007),
			Vector3(.030,.049,-.003), Vector3(.028,.047,-.001),
		],.007)
	var panel := Node3D.new()
	panel.name = "Signal terminal access"
	panel.position = lamp_pos + Vector3(.094,0,-.246)
	mast.add_child(panel)
	var gasket := MeshInstance3D.new()
	gasket.mesh = terminal_gasket_mesh
	panel.add_child(gasket)
	var cover := MeshInstance3D.new()
	cover.mesh = terminal_cover_mesh
	cover.material_override = housing_finish
	panel.add_child(cover)
	for height in [-.034,.034]:
		var screw := MeshInstance3D.new()
		screw.mesh = mount_bolt_mesh
		screw.scale = Vector3(.34,.24,.34)
		screw.rotation.x = PI*.5
		screw.position = Vector3(0,height,-.011)
		panel.add_child(screw)

func _vehicle_head(mast: Node3D, east_west: bool, rail: bool, road_point := Vector3.ZERO) -> Dictionary:
	var road_y: float = get_parent()._surface_height(road_point.x,road_point.z) if not rail else 0.0
	var green_center := road_y-mast.global_position.y+ROAD_SIGNAL_GREEN_LOWER_EDGE+ROAD_SIGNAL_APERTURE*.5
	var middle_center := green_center+ROAD_SIGNAL_SPACING
	_fit_vehicle_signal_mast(mast)
	if visor_mesh == null:
		visor_mesh = _make_visor()
	if road_visor_mesh == null:
		road_visor_mesh = _make_road_visor()
	if bezel_mesh == null:
		bezel_mesh = TorusMesh.new()
		bezel_mesh.inner_radius = .136
		bezel_mesh.outer_radius = .150
		bezel_mesh.rings = 32
		bezel_mesh.ring_segments = 8
		bezel_mesh.material = get_parent()._material(Color("#4a504f"), .49)
		road_bezel_mesh = bezel_mesh.duplicate() as TorusMesh
		road_bezel_mesh.inner_radius = ROAD_SIGNAL_APERTURE*.5
		road_bezel_mesh.outer_radius = .116
		road_bezel_mesh.material = get_parent()._material(Color("#353b3b"), .59)
	if housing_mesh == null:
		housing_mesh = _moulded_signal_shell([
			Vector3(.130,.131,-.246), Vector3(.149,.143,-.221),
			Vector3(.158,.151,-.110), Vector3(.158,.151,-.030),
		],.024)
		housing_mesh.surface_set_material(0,get_parent()._material(Color("#242829"),.62))
		cover_mesh = _moulded_signal_shell([
			Vector3(.157,.144,-.025), Vector3(.163,.148,-.020),
			Vector3(.163,.148,-.012), Vector3(.154,.143,-.003),
		],.021)
		cover_mesh.surface_set_material(0,get_parent()._material(Color("#343a3a"),.56))
		housing_finish = _signal_polycarbonate(housing_mesh.surface_get_material(0))
		cover_finish = _signal_polycarbonate(cover_mesh.surface_get_material(0))
		cover_seal_mesh = _moulded_signal_shell([
			Vector3(.151,.140,-.032), Vector3(.158,.146,-.032),
			Vector3(.160,.148,-.028), Vector3(.157,.145,-.024),
			Vector3(.151,.140,-.024), Vector3(.151,.140,-.032),
		],.021,false)
		cover_seal_mesh.surface_set_material(0,get_parent()._material(Color("#141717"),.89))
	_fit_vehicle_head_mount(mast, rail, 0.0 if rail else middle_center-3.54)
	var lamps: Array = []
	var colors := [Color("#ff2622"),Color("#ffab16"),Color("#15d279")]
	for j in 3:
		var pos := Vector3(0,3.85-.31*j if rail else middle_center+ROAD_SIGNAL_SPACING*(1-j),.25)
		var first_enclosure_part := mast.get_child_count()
		var housing := MeshInstance3D.new()
		housing.name = "Signal housing %d" % j
		housing.position = pos
		housing.mesh = housing_mesh
		housing.material_override = housing_finish
		mast.add_child(housing)
		var cover := MeshInstance3D.new()
		cover.name = "Signal service cover %d" % j
		cover.position = pos
		cover.mesh = cover_mesh
		cover.material_override = cover_finish
		mast.add_child(cover)
		var seal := MeshInstance3D.new()
		seal.name = "Signal cover seal %d" % j
		seal.position = pos
		seal.mesh = cover_seal_mesh
		mast.add_child(seal)
		_fit_service_cover_hardware(mast, pos)
		if not rail and j == 1:
			_fit_signal_terminal_cover(mast, pos)
		if not rail:
			# Match the 250 by 750 mm enclosure without shrinking the 200 mm optics.
			var shell_scale := Vector3(.250/.326,.246/.302,1)
			var fit := Transform3D(Basis.from_scale(shell_scale),pos-pos*shell_scale)
			for index in range(first_enclosure_part,mast.get_child_count()):
				var part := mast.get_child(index) as Node3D
				part.transform = fit * part.transform
		var bezel := MeshInstance3D.new()
		bezel.name = "Signal lens retaining ring"
		bezel.mesh = bezel_mesh if rail else road_bezel_mesh
		bezel.position = pos
		bezel.rotation.x = PI * .5
		mast.add_child(bezel)
		var glass := lens(mast,pos,colors[j])
		glass.material_override = get_parent()._material((Color("#202426") if rail else colors[j].darkened(.79)),.33)
		var visor := MeshInstance3D.new()
		visor.name = "Signal sun visor %d" % j
		visor.mesh = visor_mesh if rail else road_visor_mesh
		mast.add_child(visor)
		visor.position = pos
		if rail:
			var symbol := Label3D.new()
			symbol.name = "Tram signal symbol"
			symbol.text = ["S", "−", "│"][j]
			symbol.font_size = 52
			symbol.pixel_size = .004
			symbol.outline_size = 0
			symbol.shaded = false
			symbol.position = pos + Vector3.BACK * .043
			mast.add_child(symbol)
			lamps.append(symbol)
			continue
		var lit := lens(mast,pos+Vector3.BACK*.002,colors[j])
		lit.name = "Road signal lit optic %d" % j
		glass.name = "Road signal unlit optic %d" % j
		if road_lens_mesh == null:
			road_lens_mesh = lens_mesh.duplicate() as SphereMesh
			road_lens_mesh.rings = 15
		for optic: MeshInstance3D in [glass,lit]:
			optic.mesh = road_lens_mesh
			optic.scale = Vector3(ROAD_SIGNAL_APERTURE/.252,ROAD_SIGNAL_APERTURE/.252,.18)

		if not lit_finishes.has(colors[j]):
			var finish := ShaderMaterial.new()
			finish.shader = preload("res://environment/signal_lens.gdshader")
			finish.set_shader_parameter("lens_color", colors[j])
			lit_finishes[colors[j]] = finish
		lit.material_override = lit_finishes[colors[j]]
		lamps.append(lit)
	var head := {"lamps": lamps, "east_west": east_west, "mast": mast, "bounds": get_parent().roadside_solids.back(), "road_point": road_point}
	breakable_masts.append(head)
	return head

var lit_finishes: Dictionary = {}
var bezel_mesh: TorusMesh
var cover_latch_eye: TorusMesh
var latch_anchor_mesh: ArrayMesh
var latch_keeper_mesh: ArrayMesh
var cover_hinge_lug: ArrayMesh
var terminal_cover_mesh: ArrayMesh
var terminal_gasket_mesh: ArrayMesh
var lens_mesh: SphereMesh
var visor_mesh: ArrayMesh
var road_visor_mesh: ArrayMesh
var road_bezel_mesh: TorusMesh
var road_lens_mesh: SphereMesh
var walk_housing_mesh: ArrayMesh
var walk_bezel: TorusMesh
var walk_lens_seal: TorusMesh
var walk_optic_finishes: Dictionary[Color, ShaderMaterial]
var walk_mount_plate: ArrayMesh
var walk_mount_arm: ArrayMesh
var crossing_luminaire_shell: ArrayMesh
var crossing_luminaire_lid: ArrayMesh
var crossing_luminaire_gasket: ArrayMesh
var crossing_luminaire_latch: ArrayMesh
var crossing_luminaire_optic_plate: ArrayMesh
var housing_mesh: ArrayMesh
var mount_spine_mesh: ArrayMesh
var mount_saddle_mesh: ArrayMesh
var mount_bolt_mesh: CylinderMesh
var mount_washer_mesh: CylinderMesh
var cover_mesh: ArrayMesh
var cover_seal_mesh: ArrayMesh
var housing_finish: ShaderMaterial
var cover_finish: ShaderMaterial

func _make_visor() -> ArrayMesh:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var finish: StandardMaterial3D = get_parent()._material(Color("#17191a"),.48)
	finish.cull_mode = BaseMaterial3D.CULL_DISABLED
	surface.set_material(finish)
	# The lower half has a shallow rim, the upper half shelters the lens.
	for i in 48:
		var corners := PackedVector3Array()
		for angle in [TAU*i/48, TAU*(i+1)/48]:
			var radial := Vector3(cos(angle),sin(angle),0)
			var depth := .032+.14*smoothstep(-.25,.70,radial.y)
			corners.append(radial*.139-Vector3.BACK*.012)
			corners.append(radial*.137+Vector3.BACK*depth)
		for index in [0,2,1,1,2,3]:
			surface.set_normal(Vector3(corners[index].x,corners[index].y,0).normalized())
			surface.add_vertex(corners[index])
	return surface.commit()

func _make_road_visor() -> ArrayMesh:
	var rings: Array[PackedVector3Array] = []
	for index in 48:
		var angle := TAU*index/48
		var radial := Vector3(cos(angle),sin(angle),0)
		var projection := .015+.151*smoothstep(-.40,.72,radial.y)
		rings.append(PackedVector3Array([
			radial*.106+Vector3.BACK*.002,radial*.112+Vector3.BACK*.002,
			radial*.111+Vector3.BACK*projection,radial*.105+Vector3.BACK*projection,
		]))
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for index in rings.size():
		var from := rings[index]
		var to := rings[(index+1)%rings.size()]
		for band in from.size():
			var next := (band+1)%from.size()
			for vertex: Vector3 in [from[band],to[next],to[band],from[band],from[next],to[next]]:
				surface.add_vertex(vertex)
	surface.generate_normals()
	var finish: StandardMaterial3D = get_parent()._material(Color("#1a1e1e"),.62)
	var mesh := surface.commit()
	mesh.surface_set_material(0,finish)
	return mesh

func _street_crosswalk(center: Vector3, east_west: bool, curb_distance := 4.0) -> Array[Dictionary]:
	var signals := _add_crossing(center,east_west)
	street_crosswalks.append({"center":center, "axis":Vector3.RIGHT if east_west else Vector3.BACK,
		"walk_phase":0 if east_west else 3, "curb_distance":curb_distance, "signals":signals})
	return signals

const WALK_SIGNAL_GREEN_EDGE := 2.30
const WALK_SIGNAL_PITCH := .250

func _walk_optic_finish(color: Color, lit: bool) -> ShaderMaterial:
	if not walk_optic_finishes.has(color):
		var finish := ShaderMaterial.new()
		finish.shader = preload("res://environment/walk_signal_optic.gdshader")
		finish.set_shader_parameter("optic_color",color)
		finish.set_shader_parameter("lit",lit)
		walk_optic_finishes[color] = finish
	return walk_optic_finishes[color]

func _fit_walk_signal_module(mast: Node3D, at: Vector3) -> void:
	if walk_housing_mesh == null:
		walk_housing_mesh = _moulded_signal_shell([
			Vector3(.110,.109,-.155), Vector3(.122,.122,-.140),
			Vector3(.125,.124,-.023), Vector3(.120,.120,-.008),
		],.015)
		var polymer: StandardMaterial3D = get_parent()._material(Color("#292d2d"),.62)
		walk_housing_mesh.surface_set_material(0,_signal_polycarbonate(polymer))
		walk_bezel = TorusMesh.new()
		walk_bezel.inner_radius = ROAD_SIGNAL_APERTURE*.5
		walk_bezel.outer_radius = .113
		walk_bezel.rings = 32
		walk_bezel.ring_segments = 8
		walk_bezel.material = get_parent()._material(Color("#303637"),.68)
		walk_lens_seal = walk_bezel.duplicate() as TorusMesh
		walk_lens_seal.inner_radius = .107
		walk_lens_seal.outer_radius = .118
		walk_lens_seal.material = get_parent()._material(Color("#101414"),.92)

	var housing := MeshInstance3D.new()
	housing.name = "Walk signal enclosure"
	housing.mesh = walk_housing_mesh
	housing.position = at
	mast.add_child(housing, true)
	var backing := lens(mast, at-Vector3.BACK*.008, Color("#252e2f"))
	backing.name = "Walk signal aperture"
	backing.scale = Vector3(ROAD_SIGNAL_APERTURE/.252,ROAD_SIGNAL_APERTURE/.252,.065)
	backing.material_override = _walk_optic_finish(Color("#161c1d"),false)
	var seal := MeshInstance3D.new()
	seal.name = "Walk signal lens seal"
	seal.mesh = walk_lens_seal
	seal.rotation.x = PI*.5
	seal.position = at-Vector3.BACK*.005
	mast.add_child(seal,true)
	var rim := MeshInstance3D.new()
	rim.name = "Walk signal lens rim"
	rim.mesh = walk_bezel
	rim.rotation.x = PI*.5
	rim.position = at
	mast.add_child(rim)

func _fit_walk_signal_mount(mast: Node3D, at: Vector3) -> void:
	if walk_mount_plate == null:
		var steel: StandardMaterial3D = get_parent()._material(Color("#65716f"),.61)
		steel.metallic = .36
		walk_mount_plate = _moulded_signal_shell([
			Vector3(.060,.023,-.010), Vector3(.065,.027,-.006),
			Vector3(.065,.027,.006), Vector3(.060,.023,.010),
		],.008)
		walk_mount_plate.surface_set_material(0,steel)
		walk_mount_arm = _moulded_signal_shell([
			Vector3(.037,.011,-.014), Vector3(.043,.015,-.008),
			Vector3(.043,.015,.057), Vector3(.031,.012,.075),
		],.008)
		walk_mount_arm.surface_set_material(0,steel)
	var bracket := Node3D.new()
	bracket.name = "Walk signal pole bracket"
	bracket.position = at
	mast.add_child(bracket,true)
	var plate := MeshInstance3D.new()
	plate.name = "Walk signal bracket plate"
	plate.mesh = walk_mount_plate
	bracket.add_child(plate)
	var arm := MeshInstance3D.new()
	arm.name = "Walk signal bracket arm"
	arm.mesh = walk_mount_arm
	bracket.add_child(arm)
	for side in [-1,1]:
		var bolt := MeshInstance3D.new()
		bolt.name = "Walk signal bracket hex fixing"
		bolt.mesh = mount_bolt_mesh
		bolt.rotation.x = PI*.5
		bolt.scale = Vector3(.59,.57,.59)
		bolt.position = Vector3(side*.054,0,-.013)
		bracket.add_child(bolt,true)

func _fit_walk_signal_pole(mast: Node3D, base_y: float, with_luminaire: bool) -> AABB:
	var world := get_parent()
	const SIGNAL_POLE_HEIGHT := 2.79
	const POLE_RADIUS := .045
	var pole: MeshInstance3D = world._make_roadside_solid("Crossing pole",
		Vector3(2*POLE_RADIUS,SIGNAL_POLE_HEIGHT,2*POLE_RADIUS),
		Vector3.UP*(base_y+SIGNAL_POLE_HEIGHT*.5),Color("#737d7a"),false,mast)
	var impact_bounds: AABB = world.roadside_solids.back()
	var pole_top := 3.78 if with_luminaire else base_y+SIGNAL_POLE_HEIGHT
	var tube := CylinderMesh.new()
	tube.top_radius = POLE_RADIUS
	tube.bottom_radius = POLE_RADIUS
	tube.height = pole_top-base_y
	tube.radial_segments = 24
	pole.mesh = tube
	pole.position.y = (base_y+pole_top)*.5
	var aluminium: StandardMaterial3D = world._material(Color("#828e8d"),.49,false,"brushed")
	aluminium.metallic = .44
	pole.material_override = aluminium
	var cap_mesh := CylinderMesh.new()
	cap_mesh.top_radius = .042
	cap_mesh.bottom_radius = .047
	cap_mesh.height = .015
	cap_mesh.radial_segments = 24
	var cap := MeshInstance3D.new()
	cap.name = "Crossing pole cap"
	cap.mesh = cap_mesh
	cap.position.y = pole_top+.003
	cap.material_override = world._material(Color("#4b5553"),.67)
	mast.add_child(cap)
	return impact_bounds

func _add_crossing(center: Vector3, east_west: bool, pavement_offset := 5.45) -> Array[Dictionary]:
	var signals: Array[Dictionary] = []
	for side in [-1,1]:
		var mast := Node3D.new()
		add_child(mast)
		mast.position = center + Vector3(pavement_offset*side,0,-1.55*side) if east_west else center + Vector3(-1.55*side,0,pavement_offset*side)
		mast.rotation.y = (-PI/2 if side==1 else PI/2) if east_west else (PI if side==1 else 0.)
		var pavement_y: float = get_parent()._surface_height(mast.global_position.x, mast.global_position.z)
		var base_y := pavement_y - mast.global_position.y
		var mast_bounds := _fit_walk_signal_pole(mast, base_y, side == 1)
		get_parent()._make_box("Crossing pole plinth", Vector3(.211, .058, .211),
			Vector3(0, base_y + .009, 0), Color("#938f83"), false, mast)
		get_parent()._make_box("Crossing pole foot plate", Vector3(.169, .021, .169),
			Vector3(0, base_y + .048, 0), Color("#525d56"), false, mast)
		for corner in [Vector2(-.061, -.061), Vector2(.061, -.061),
				Vector2(-.061, .061), Vector2(.061, .061)]:
			get_parent()._make_box("Crossing pole anchor", Vector3(.021, .014, .021),
				Vector3(corner.x, base_y + .065, corner.y), Color("#8e9793"), false, mast)
		if side == 1:
			_add_crossing_light(mast, center)
		var signs: Array = []
		for j in 2:
			var panel_y := base_y+WALK_SIGNAL_GREEN_EDGE+ROAD_SIGNAL_APERTURE*.5+WALK_SIGNAL_PITCH*(1-j)
			var panel := Vector3(0,panel_y,.265)
			_fit_walk_signal_mount(mast, Vector3(0,panel_y+(.083 if j == 0 else -.083),.044))
			_fit_walk_signal_module(mast, panel)
			var figure := Node3D.new()
			mast.add_child(figure)
			figure.position = panel + Vector3(0,.006,.003)
			figure.scale = Vector3.ONE*.53
			var color := Color.RED if j == 0 else Color.LIME_GREEN
			var finish := _walk_optic_finish(color,true)
			var standing := [
				[Vector2(0, .081), Vector2(0, -.052)],
				[Vector2(-.015, .063), Vector2(-.05, -.038)],
				[Vector2(.015, .063), Vector2(.05, -.038)],
				[Vector2(-.024, -.025), Vector2(-.024, -.148)],
				[Vector2(.024, -.025), Vector2(.024, -.148)],
			]
			var walking := [
				[Vector2(.028, .078), Vector2(-.016, -.043)],
				[Vector2(.013, .058), Vector2(.09, .014)],
				[Vector2(.013, .058), Vector2(-.069, .002)],
				[Vector2(-.016, -.037), Vector2(.05, -.086)],
				[Vector2(.05, -.086), Vector2(.09, -.146)],
				[Vector2(-.016, -.037), Vector2(-.071, -.098)],
				[Vector2(-.071, -.098), Vector2(-.104, -.147)],
			]
			var head := lens(figure, Vector3(0 if j == 0 else .044, .117, 0), color)
			head.scale = Vector3(.226, .226, .12)
			head.material_override = finish
			for segment in standing if j == 0 else walking:
				var offset: Vector2 = segment[1] - segment[0]
				var midpoint: Vector2 = (segment[0] + segment[1]) * .5
				var stroke: MeshInstance3D = get_parent()._make_box("Pedestrian symbol stroke",
					Vector3(.032, offset.length() + .015, .018),
					Vector3(midpoint.x, midpoint.y, 0), color, false, figure)
				stroke.rotation.z = atan2(-offset.x, offset.y)
				stroke.material_override = finish
			signs.append(figure)
		var head := {"figures": signs, "walk_phase": 0 if east_west else 3, "mast": mast, "bounds": mast_bounds}
		signals.append(head)
		breakable_masts.append(head)
	return signals

func _fit_crossing_luminaire(mast: Node3D) -> void:
	var world := get_parent()
	# Match the 200 mm × 650 mm enclosure from the crossing luminaire drawing.
	var housing_width_scale := .200/.280
	var housing_length_scale := .650/.558
	if crossing_luminaire_shell == null:
		crossing_luminaire_shell = _moulded_signal_shell([
			Vector3(.107,.231,-.048), Vector3(.136,.274,-.029),
			Vector3(.140,.279,.007), Vector3(.139,.278,.011),
		],.065)
		crossing_luminaire_lid = _moulded_signal_shell([
			Vector3(.136,.274,.016), Vector3(.138,.277,.019),
			Vector3(.125,.263,.043), Vector3(.106,.239,.052),
		],.065)
		crossing_luminaire_gasket = _moulded_signal_shell([
			Vector3(.135,.273,.010), Vector3(.135,.273,.017),
		],.063)
		crossing_luminaire_latch = _moulded_signal_shell([
			Vector3(.009,.021,-.015), Vector3(.013,.025,-.011),
			Vector3(.012,.024,.021), Vector3(.008,.020,.025),
		],.006)
		var powder_coat: StandardMaterial3D = world._material(Color("#4b5455"),.64,false,"paint")
		powder_coat.uv2_scale = Vector3.ONE*24.0
		crossing_luminaire_shell.surface_set_material(0,powder_coat)
		crossing_luminaire_lid.surface_set_material(0,powder_coat)
		crossing_luminaire_gasket.surface_set_material(0,world._material(Color("#202628"),.89,false,"rubber"))
		var latch_finish: StandardMaterial3D = world._material(Color("#788384"),.43,false,"brushed")
		latch_finish.metallic = .68
		crossing_luminaire_latch.surface_set_material(0,latch_finish)
		crossing_luminaire_optic_plate = _moulded_signal_shell([
			Vector3(.094,.166,-.009), Vector3(.102,.175,-.006),
			Vector3(.102,.175,.003), Vector3(.097,.170,.006),
		],.024)
		crossing_luminaire_optic_plate.surface_set_material(0,world._material(Color("#222a2b"),.64))
	var shell := MeshInstance3D.new()
	shell.name = "Crossing luminaire"
	shell.mesh = crossing_luminaire_shell
	shell.rotation.x = -PI*.5
	shell.scale = Vector3(housing_width_scale,housing_length_scale,1.0)
	shell.position = Vector3(0,3.75,.19)
	mast.add_child(shell)
	var lid := MeshInstance3D.new()
	lid.name = "Crossing luminaire lid"
	lid.mesh = crossing_luminaire_lid
	shell.add_child(lid)
	var gasket := MeshInstance3D.new()
	gasket.name = "Crossing luminaire gasket"
	gasket.mesh = crossing_luminaire_gasket
	shell.add_child(gasket)
	for side in [-1,1]:
		var latch := MeshInstance3D.new()
		latch.name = "Crossing luminaire side latch"
		latch.mesh = crossing_luminaire_latch
		latch.position = Vector3(side*.139,.041,0)
		shell.add_child(latch)
	var plate := MeshInstance3D.new()
	plate.name = "Crossing optic plate"
	plate.mesh = crossing_luminaire_optic_plate
	plate.rotation.x = -PI*.5
	plate.scale = Vector3(housing_width_scale,housing_length_scale,1.0)
	plate.position = Vector3(0,3.700,.234)
	mast.add_child(plate)
	for x in [-.034,.034]:
		for z in [.117,.207,.297,.387]:
			var optic := lens(mast,Vector3(x,3.688,z),Color("#ffdfac"))
			optic.name = "Crossing LED optic"
			optic.rotation.x = PI*.5
			optic.scale = Vector3(.24,.25,.058)
			optic.material_override = world.lamp_glass

func _add_crossing_light(mast: Node3D, center: Vector3) -> void:
	var world := get_parent()
	var bracket_color := Color("#505d5e")
	var collar_finish: StandardMaterial3D = world._material(bracket_color,.57)
	collar_finish.metallic = .32
	var collar: MeshInstance3D = world._tube_between(mast,Vector3.UP*3.558,Vector3.UP*3.70,.060,collar_finish)
	collar.name = "Crossing luminaire mounting collar"
	var socket: MeshInstance3D = world._tube_between(mast,
		Vector3(0,3.664,.020),Vector3(0,3.749,.038),.043,collar_finish)
	socket.name = "Crossing luminaire post-top socket"
	var bolt_finish: StandardMaterial3D = world._material(Color("#919d9e"),.43)
	bolt_finish.metallic = .45
	var bolt_mesh := CylinderMesh.new()
	bolt_mesh.radial_segments = 6
	bolt_mesh.top_radius = .008
	bolt_mesh.bottom_radius = .008
	bolt_mesh.height = .008
	for side in [-1, 1]:
		var bolt := MeshInstance3D.new()
		bolt.name = "Crossing socket hex fixing"
		bolt.mesh = bolt_mesh
		bolt.material_override = bolt_finish
		bolt.rotation.z = PI*.5
		bolt.position = Vector3(side*.044,3.708,.029)
		mast.add_child(bolt)
	_fit_crossing_luminaire(mast)
	var light := SpotLight3D.new()
	mast.add_child(light)
	light.position = Vector3(0,3.64,.26)
	light.look_at(to_global(center))
	light.light_color = Color("#ffebce")
	light.spot_range = 14
	light.spot_angle = 36
	light.distance_fade_enabled = true
	light.distance_fade_begin = 34
	light.distance_fade_length = 20
	light.visible = world.last_night > .05
	light.light_energy = maxf(0,world.last_night)*3.2
	world.street_lights.append(light)

func lens(parent: Node3D, pos: Vector3, color: Color) -> MeshInstance3D:
	var lamp := MeshInstance3D.new()
	if lens_mesh == null:
		lens_mesh = SphereMesh.new()
		lens_mesh.radius = .126
		lens_mesh.height = .252
		lens_mesh.radial_segments = 32
		lens_mesh.rings = 12
	lamp.mesh = lens_mesh
	parent.add_child(lamp)
	lamp.position=pos
	lamp.scale.z=.3
	lamp.material_override=get_parent()._material(color,.32,true)
	return lamp

func strike_masts(pose: Transform3D, destination: Vector3, half_width: float, front: float, rear: float) -> bool:
	var travel := destination - pose.origin
	travel.y = 0
	if travel.is_zero_approx():
		return false
	var radius := Vector2(half_width, maxf(front, rear)).length()
	var nearby := AABB(pose.origin, Vector3.ZERO).expand(destination).grow(radius + .01)
	var world_to_car := pose.affine_inverse()
	var local_destination := world_to_car * destination
	var expansion := Vector3(half_width * 2.0, 0, front + rear)
	var expansion_origin := Vector3(half_width, 0, rear)
	var struck := false
	for head in breakable_masts + breakable_furniture:
		if head.get("broken", false):
			continue
		var supports: Array = head.get("supports", [head.bounds])
		var contact := false
		for bounds: AABB in supports:
			if not nearby.intersects(bounds):
				continue
			var local_bounds := world_to_car * bounds
			var sweep := AABB(local_bounds.position - expansion_origin, local_bounds.size + expansion)
			if sweep.intersects_segment(Vector3.ZERO, local_destination) == null:
				continue
			if sweep.has_point(Vector3.ZERO) and not get_parent()._moves_deeper_into_box(sweep, Vector3.ZERO, local_destination):
				continue
			contact = true
			break
		if not contact:
			continue
		_topple_mast(head, travel.normalized(), true)
		struck = true
	return struck

func _topple_mast(head: Dictionary, direction: Vector3, animate: bool) -> void:
	head.broken = true
	head.fall_direction = direction
	for bounds: AABB in head.get("supports", [head.bounds]):
		get_parent().roadside_solids.erase(bounds)
	var visible_lamps: Array[Node3D] = []
	for lamp: Node3D in head.get("lamps", head.get("figures", [])):
		if lamp.visible:
			visible_lamps.append(lamp)
		lamp.hide()
	head.visible_lamps = visible_lamps
	var mast: Node3D = head.mast
	head.upright_basis = mast.basis
	mast.set_meta("broken_signal", true)
	var rest := Basis(Vector3.UP.cross(direction), deg_to_rad(82.0)) * mast.basis
	if animate:
		var fall := mast.create_tween()
		fall.tween_property(mast, "basis", rest, .32).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		head.fall = fall
	else:
		mast.basis = rest

func _mast_checkpoint_key(mast: Node3D) -> Vector3i:
	# A placement key remains stable across changes in construction order.
	return Vector3i((mast.global_position * 100.0).round())

func damaged_furniture() -> Dictionary:
	var saved := {}
	for head in breakable_furniture:
		if head.get("broken", false):
			saved[_mast_checkpoint_key(head.mast)] = head.fall_direction
	return saved

func restore_furniture_damage(saved: Variant) -> void:
	if not saved is Dictionary or saved.is_empty():
		return
	for head in breakable_furniture:
		var direction: Variant = saved.get(_mast_checkpoint_key(head.mast))
		if direction is Vector3 and direction.is_finite() and is_zero_approx(direction.y) \
				and direction.is_normalized() and not head.get("broken", false):
			_topple_mast(head, direction, false)

func lamp_at_upright_position(point: Vector3) -> Light3D:
	for head in breakable_furniture:
		var mast: Node3D = head.mast
		var upright := Transform3D(head.get("upright_basis", mast.basis), mast.position)
		for lamp: Light3D in head.get("lamps", []):
			var lamp_position := (mast.get_parent() as Node3D).to_global(upright * lamp.position)
			if lamp_position.distance_to(point) < .2:
				return lamp
	return null

func restore_furniture_mast(mast: Node3D) -> void:
	if not mast.has_meta("broken_signal"):
		return
	for head in breakable_furniture:
		if head.mast == mast and head.get("broken", false):
			_restore_mast(head)
			get_parent().rendered_street_light_and_tree_night = -1.0
			return

func _restore_mast(head: Dictionary) -> void:
	var fall: Tween = head.get("fall")
	if fall:
		fall.kill()
	var mast: Node3D = head.mast
	mast.basis = head.upright_basis
	mast.remove_meta("broken_signal")
	for bounds: AABB in head.get("supports", [head.bounds]):
		get_parent().roadside_solids.append(bounds)
	for lamp: Node3D in head.visible_lamps:
		if not lamp.has_meta("service_outage"):
			lamp.show()
	head.erase("broken")
	head.erase("fall")
	head.erase("fall_direction")
	head.erase("upright_basis")
	head.erase("visible_lamps")

func restore_masts() -> void:
	var restored := false
	for head in breakable_masts + breakable_furniture:
		if head.get("broken", false):
			_restore_mast(head)
			restored = true
	if restored:
		get_parent().rendered_street_light_and_tree_night = -1.0
		phase = -1
		advance(0.0)
		for crossing in tram_crossings:
			_show_crossing(crossing)


func advance(delta: float) -> void:
	elapsed=fmod(elapsed+delta,16)
	var current := 0 if elapsed<6 else 1 if elapsed<7 else 2 if elapsed<8 else 3 if elapsed<14 else 4 if elapsed<15 else 5
	if current != phase:
		phase = current
		for head in heads:
			if head.has("figures") or head.get("broken", false): continue
			var green := 0 if head.east_west else 3
			for j in 3:
				head.lamps[j].visible = j==(2 if phase==green else 1 if phase==green+1 else 0)
	for zebra in street_crosswalks:
		var walk := _street_walk_green(zebra)
		for head in zebra.signals:
			if head.get("broken", false): continue
			head.figures[0].visible = not walk
			head.figures[1].visible = walk

func _build_tram_crossings() -> void:
	var world := get_parent()
	var train = world.tram
	var warning_tone := _tram_warning_tone()
	for center: Vector3 in train.crossing_centers():
		var offset: float = train.track.get_closest_offset(center)
		var pose: Transform3D = train._track_pose(offset)
		var tangent := -pose.basis.z
		var across := pose.basis.x
		var zebra := center + tangent * ZEBRA_OFFSET
		var crossing := {"center":center,"tangent":tangent,"across":across,"offset":offset,"return_offset":train.return_track.get_closest_offset(center),
			"parallel_walk":center.is_equal_approx(Vector3(train.EAST,0,0)),
			"stage":Stage.BOULEVARD,"timer":fmod(offset*.1,STAGE_SECONDS[0]),"boulevard":[],"side":[],"rail":[],
			"pedestrians":_add_crossing(zebra,absf(across.x)>.9,9.15)}
		crossing.pedestrian_warning_offset = train.track.get_closest_offset(zebra)
		crossing.return_pedestrian_warning_offset = train.return_track.get_closest_offset(zebra)
		crossing.warning_lamps = []
		crossing.warning_signs = []
		crossing.warning_time = 0.0
		crossing.warning_active = false
		var bell := AudioStreamPlayer3D.new()
		bell.name = "Tram crossing bell"
		bell.stream = warning_tone
		bell.bus = &"Traffic and radio"
		bell.position = zebra + Vector3.UP * 2.4
		bell.unit_size = 6.0
		bell.max_distance = 42.0
		bell.volume_db = -12.0
		add_child(bell)
		crossing.warning_bell = bell
		for head: Dictionary in crossing.pedestrians:
			crossing.warning_lamps.append_array(_tram_pedestrian_warning_pair(head.mast))
		# Bridge the grass between the road lanes with a pedestrian-only concrete surface.
		var walkway_size := Vector3(10.2,.06,2.1) if absf(across.x) > .9 else Vector3(2.1,.06,10.2)
		var walkway: MeshInstance3D = world._make_driving_surface("Tram pedestrian crossing", walkway_size,
			zebra - Vector3.UP*.004, Color("#6a6d68"), false, self)
		crossing.walkway = walkway
		crossing.markings = []
		crossing.stop_lines = []
		for stripe in range(-9,10):
			var paint_position := zebra + across*stripe*.91
			# The procedural track bed is slightly higher than uncovered terrain.
			paint_position.y = maxf(0.0,world._surface_height(paint_position.x,paint_position.z)) + .006
			var mark: MeshInstance3D = world._make_box("Spårövergång",Vector3(2.1,.012,.49),paint_position,Color("#dfdfd4"),false,self)
			crossing.markings.append(mark)
			mark.basis = Basis.looking_at(across)
			mark.material_override = world.marking_finish
		for along_tram in [true,false]:
			for direction in [-1,1]:
				var forward: Vector3 = (tangent if along_tram else across)*direction
				# At the T-junctions there is no approach from outside the block.
				if not along_tram and ((center.z==train.NORTH and forward.z>0) or (center.z==train.SOUTH and forward.z<0)):
					continue
				var right := forward.cross(Vector3.UP)
				var setback := BOULEVARD_LINE if along_tram else SIDE_LINE
				var edge := center-forward*setback
				var mast := Node3D.new()
				add_child(mast)
				mast.position = edge+right*(8.7 if along_tram else 4.9)
				mast.basis = Basis.looking_at(forward)
				var group: Array = crossing.boulevard if along_tram else crossing.side
				var paint_position := edge + right * (6.0 if along_tram else 2.3)
				group.append(_vehicle_head(mast,absf(forward.x)>.9, false, paint_position))
				var road_y: float = world._surface_height(paint_position.x,paint_position.z)
				crossing.warning_lamps.append(_tram_warning_lamp(mast, road_y-mast.global_position.y+2.03))
				if not along_tram:
					var verge := edge - forward * 4.0 + right * 8.05
					verge.y = world._surface_height(verge.x, verge.z)
					var signpost: Node3D = world._signpost(verge, mast.rotation.y, 0.0, 2.55)
					crossing.warning_signs.append(_add_tram_warning_sign(signpost))
				paint_position.y = world._surface_height(paint_position.x,paint_position.z) + .002
				var line: MeshInstance3D = world._make_box("Haltlinje",Vector3(4.4 if along_tram else 4.1,.006,.22),paint_position,Color("#f0eadc"),false,self)
				crossing.stop_lines.append(line)
				line.basis = mast.basis
				line.material_override = world.marking_finish
		# Separate trackside head facing the tram operator.
		var rail_mast := Node3D.new()
		add_child(rail_mast)
		rail_mast.position = pose.origin-tangent*BOULEVARD_LINE+across*1.68
		rail_mast.basis = pose.basis
		crossing.rail.append(_vehicle_head(rail_mast, absf(tangent.x) > .9, true))
		var return_mast := Node3D.new()
		add_child(return_mast)
		return_mast.position = center + tangent * BOULEVARD_LINE - across * (train.TRACK_OFFSET * .5)
		return_mast.basis = Basis.looking_at(-tangent)
		crossing.rail.append(_vehicle_head(return_mast, absf(tangent.x) > .9, true))
		tram_crossings.append(crossing)
		_show_crossing(crossing)

func _add_tram_warning_sign(mast: Node3D) -> Node3D:
	var world := get_parent()
	var sign := Node3D.new()
	sign.name = "A37 tram crossing warning"
	sign.position = Vector3(0, 2.15, .12)
	mast.add_child(sign)
	var outline := PackedVector3Array([Vector3(-.39,-.24,0),Vector3(.39,-.24,0),Vector3(0,.44,0)])
	var plate := SurfaceTool.new()
	plate.begin(Mesh.PRIMITIVE_TRIANGLES)
	for triangle in [
		[outline[0],outline[2],outline[1]],
		[Vector3(-.29,-.18,.004),Vector3(0,.32,.004),Vector3(.29,-.18,.004)]
	]:
		for corner: Vector3 in triangle:
			plate.set_color(Color("#b32521") if is_zero_approx(corner.z) else Color("#ffc745"))
			plate.add_vertex(corner)
	plate.generate_normals()
	var panel := MeshInstance3D.new()
	panel.mesh = plate.commit()
	if warning_sign_finish == null:
		_build_warning_sign_finishes()
	panel.material_override = warning_sign_finish
	sign.add_child(panel)
	var backing_surface := SurfaceTool.new()
	backing_surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var depth := Vector3.FORWARD*.018
	for corner in outline:
		backing_surface.add_vertex(corner+depth)
	for edge in outline.size():
		var from := outline[edge]
		var to := outline[(edge+1)%outline.size()]
		for point in [from,to,from+depth,to,to+depth,from+depth]:
			backing_surface.add_vertex(point)
	backing_surface.generate_normals()
	var back := MeshInstance3D.new()
	back.name = "Tram warning galvanized backing"
	back.mesh = backing_surface.commit()
	var galvanized := Color("#899697")
	back.material_override = world._material(galvanized,.58)
	sign.add_child(back)
	for y in [-.142,.113]:
		world._make_box("Tram sign backing rail %s" % y,Vector3(.30,.064,.036),
			Vector3(0,y,-.030),galvanized,false,sign)
		world._make_box("Tram sign post clamp %s" % y,Vector3(.133,.046,.128),
			Vector3(0,y,-.097),Color("#657275"),false,sign)
		for side in [-1,1]:
			world._make_box("Tram sign clamp fastener",Vector3(.022,.022,.021),
				Vector3(side*.053,y,-.167),galvanized,false,sign)
	var ink := Color("#212424")
	var body_surface := SurfaceTool.new()
	body_surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var lower_left := Vector3(-.171,-.117,.009)
	var lower_right := Vector3(.171,-.117,.009)
	var upper_left := Vector3(-.149,.012,.009)
	var upper_right := Vector3(.149,.012,.009)
	for point in [lower_left,upper_left,lower_right,lower_right,upper_left,upper_right]:
		body_surface.add_vertex(point)
	body_surface.generate_normals()
	var tram := MeshInstance3D.new()
	tram.name = "Tram pictogram side profile"
	tram.mesh = body_surface.commit()
	var ink_finish: StandardMaterial3D = world._material(ink,.64)
	tram.material_override = ink_finish
	sign.add_child(tram)
	var yellow := Color("#ffc745")
	for x in [-.061,0.0,.061]:
		var window: MeshInstance3D = world._make_box("Tram pictogram window",Vector3(.038,.039,.003),
			Vector3(x,-.034,.012),yellow,false,sign)
		window.material_override = warning_sign_yellow
	for side in [-1,1]:
		var door: MeshInstance3D = world._make_box("Tram pictogram door",Vector3(.025,.073,.003),
			Vector3(side*.115,-.051,.012),yellow,false,sign)
		door.material_override = warning_sign_yellow
		for axle in [.054,.098]:
			var wheel := Vector3(side*axle,-.129,.007)
			world._tube_between(sign,wheel,wheel+Vector3.BACK*.005,.017,ink_finish)
		var outer := Vector2(side*.080,.076)
		for knee in [Vector2(0,.011),Vector2(0,.136)]:
			var middle: Vector2 = (knee+outer)*.5
			var arm: MeshInstance3D = world._make_box("Tram pictogram pantograph arm",
				Vector3(outer.distance_to(knee)+.009,.014,.003),
				Vector3(middle.x,middle.y,.010),ink,false,sign)
			arm.rotation.z = (outer-knee).angle()
	return sign

func _build_warning_sign_finishes() -> void:
	var shader := preload("res://environment/retroreflective_sheet.gdshader")
	warning_sign_finish = ShaderMaterial.new()
	warning_sign_finish.shader = shader
	warning_sign_yellow = ShaderMaterial.new()
	warning_sign_yellow.shader = shader
	warning_sign_yellow.set_shader_parameter("tint",Color("#ffc745"))
	warning_sign_yellow.set_shader_parameter("vertex_tint",false)

func _tram_pedestrian_warning_pair(mast: Node3D) -> Array[MeshInstance3D]:
	var world := get_parent()
	var steel := Color("#737d7a")
	var housing := Color("#202827")
	var y := 2.97
	world._make_box("Signal mast extension", Vector3(.085,.51,.085), Vector3(0,2.65,0), steel,false,mast)
	world._make_box("Twin signal crossarm", Vector3(.68,.075,.09), Vector3(0,y-.20,0), steel,false,mast)
	var sign := _add_tram_warning_sign(mast)
	sign.position.y = 1.21
	var pair: Array[MeshInstance3D] = []
	for side in [-1,1]:
		var head := Node3D.new()
		head.name = "Tram warning round head %s" % side
		head.position = Vector3(side*.19,y,0)
		mast.add_child(head)
		world._make_box("Head support",Vector3(.082,.14,.12),Vector3(0,-.14,.015),housing,false,head)
		world._make_box("Round head backbox",Vector3(.34,.32,.16),Vector3(0,0,.085),housing,false,head)
		var shell := lens(head,Vector3(0,0,.16),housing)
		shell.scale = Vector3(1.22,1.22,.55)
		shell.material_override = world._material(housing)
		var visor := SurfaceTool.new()
		visor.begin(Mesh.PRIMITIVE_TRIANGLES)
		for segment in range(12):
			var a := PI * segment / 12.0
			var b := PI * (segment+1) / 12.0
			var edge_a := Vector3(cos(a),sin(a),0)*.141+Vector3.BACK*.179
			var edge_b := Vector3(cos(b),sin(b),0)*.141+Vector3.BACK*.179
			visor.add_triangle_fan(PackedVector3Array([edge_a,edge_b,edge_b+Vector3.BACK*.13,edge_a+Vector3.BACK*.13]))
		visor.generate_normals()
		var shade := MeshInstance3D.new()
		shade.name = "Rounded signal visor"
		shade.mesh = visor.commit()
		var dark: StandardMaterial3D = world._material(housing)
		dark.cull_mode = BaseMaterial3D.CULL_DISABLED
		shade.material_override = dark
		head.add_child(shade)
		var backing := lens(head,Vector3(0,0,.203),Color("#70411c"))
		backing.name = "Tram warning unlit lens"
		backing.scale = Vector3(.88,.88,.17)
		backing.material_override = world._material(Color("#70411c"),.43)
		var lamp := lens(head,Vector3(0,0,.221),Color("#f44808"))
		lamp.name = "Tram warning amber lens"
		lamp.set_meta(&"alternate_phase", side > 0)
		lamp.material_override.emission_energy_multiplier = .65
		lamp.scale = Vector3(.86,.86,.13)
		for row in range(-2,3):
			var prism: MeshInstance3D = world._make_box("Tram warning lens prism",Vector3(.212-absf(row)*.012,.011,.01),
				Vector3(0,row*.035,.12),Color("#b7360a"),false,lamp)
			prism.name = "Tram warning lens prism %d" % (row+2)
			prism.material_override = world._material(Color("#b7360a"),.37,true)
		lamp.hide()
		pair.append(lamp)
	return pair

func _tram_warning_lamp(mast: Node3D, height: float) -> MeshInstance3D:
	var world := get_parent()
	world._make_box("Tram warning housing", Vector3(.35,.25,.19),
		Vector3(0,height,.12), Color("#202827"), false, mast)
	var housing := Color("#202827")
	world._make_box("Tram warning visor",Vector3(.32,.048,.21),
		Vector3(0,height+.104,.265),housing,false,mast)
	for side in [-1,1]:
		world._make_box("Tram warning visor side",Vector3(.023,.122,.105),
			Vector3(side*.147,height+.048,.262),housing,false,mast)
	world._make_box("Tram warning unlit lens",Vector3(.273,.172,.028),
		Vector3(0,height,.222),Color("#70411c"),false,mast)
	var lens: MeshInstance3D = world._make_box("Tram warning amber lens",Vector3(.254,.153,.008),
		Vector3(0,height,.24),Color("#ff8b16"),false,mast)
	lens.material_override = world._material(Color("#ff8b16"),.28,true)
	var rib_finish: StandardMaterial3D = world._material(Color("#d86a11"),.37,true)
	for row in [-2,-1,0,1,2]:
		var rib: MeshInstance3D = world._make_box("Tram warning lens prism",Vector3(.226,.009,.005),
			Vector3(0,row*.024,.006),Color("#d86a11"),false,lens)
		rib.name = "Tram warning lens prism %d" % (row + 2)
		rib.material_override = rib_finish
	lens.hide()
	return lens

func _tram_warning_tone() -> AudioStreamWAV:
	const RATE := 16000
	var pcm := PackedByteArray()
	const STRIKE := 3840
	const SECOND_STRIKE := 4320
	pcm.resize((STRIKE + SECOND_STRIKE) * 2)
	for i in STRIKE:
		var t := float(i) / RATE
		var envelope := minf(1.0, t * 280.0) * exp(-t * 21.0) * (1.0 - smoothstep(.19,.24,t))
		var sample := sin(TAU * 1120.0 * t) + .28 * sin(TAU * 1840.0 * t)
		pcm.encode_s16(i * 2, roundi(16400.0 * envelope * sample))
		pcm.encode_s16((i + SECOND_STRIKE) * 2, roundi(14300.0 * envelope * sample))
	var tone := AudioStreamWAV.new()
	tone.format = AudioStreamWAV.FORMAT_16_BITS
	tone.mix_rate = RATE
	tone.data = pcm
	return tone

func _tram_in_warning_zone(offset: float, distance: float, length: float, tail: float) -> bool:
	var gap := fposmod(offset - distance, length)
	return gap <= TRAM_WARNING_APPROACH or gap >= length - tail

func stop_tram_bells() -> void:
	for crossing: Dictionary in tram_crossings:
		crossing.warning_bell.stop()

func clear_tram_warnings() -> void:
	for crossing: Dictionary in tram_crossings:
		_update_tram_warning(crossing, 0.0, false)

func _update_tram_warning(crossing: Dictionary, delta: float, approach: bool) -> void:
	var bell: AudioStreamPlayer3D = crossing.warning_bell
	if not approach:
		if not crossing.warning_active:
			return
		bell.stop()
		crossing.warning_time = 0.0
	elif not crossing.warning_active or float(crossing.warning_time) + delta >= TRAM_WARNING_PERIOD:
		bell.play()
		crossing.warning_time = fposmod(float(crossing.warning_time) + delta, TRAM_WARNING_PERIOD) if crossing.warning_active else 0.0
	else:
		crossing.warning_time += delta
	crossing.warning_active = approach
	var second_phase: bool = crossing.warning_time >= TRAM_WARNING_PERIOD * .5
	for lamp: MeshInstance3D in crossing.warning_lamps:
		var alternate: bool = lamp.get_meta(&"alternate_phase", false)
		lamp.visible = approach and (get_parent().calm_mode or alternate == second_phase)

func _show_crossing(crossing: Dictionary) -> void:
	var stage := int(crossing.stage)
	for group in ["boulevard","side"]:
		var green := Stage.BOULEVARD if group=="boulevard" else Stage.SIDE_STREET
		var color := 2 if stage==green else 1 if stage==green+1 else 0
		for head in crossing[group]:
			if head.get("broken", false): continue
			for i in 3: head.lamps[i].visible = i==color
	var rail_stage := stage if not crossing.get("blocked_entry", false) else Stage.SIDE_STREET
	for head in crossing.rail:
		if head.get("broken", false): continue
		head.lamps[0].visible = rail_stage not in [Stage.BOULEVARD, Stage.BOULEVARD_AMBER]
		head.lamps[1].visible = rail_stage in [Stage.BOULEVARD_AMBER, Stage.CLEAR_WALK]
		head.lamps[2].visible = rail_stage == Stage.BOULEVARD
	for head in crossing.pedestrians:
		if head.get("broken", false): continue
		head.figures[0].visible = not _walk_green(crossing)
		head.figures[1].visible = _walk_green(crossing)

func _walk_green(crossing: Dictionary) -> bool:
	# The east zebra lies beside the side street and runs parallel to its lanes.
	return not crossing.get("blocked_entry", false) and crossing.stage == (Stage.SIDE_STREET if crossing.parallel_walk else Stage.WALK)

func _junction_occupied(crossing: Dictionary) -> bool:
	var world := get_parent()
	var basis := Basis.looking_at(crossing.tangent)
	var zone := Transform3D(basis,crossing.center)*AABB(Vector3(-8.45,-.6,-7.65),Vector3(16.9,4,15.3))
	for body in world.tram.car_bounds():
		if zone.intersects(body): return true
	if _road_vehicle_in(zone): return true
	if world.walker.visible and zone.has_point(world.walker.position): return true
	for item in world.walker_data:
		if item.actor.is_visible_in_tree() and zone.has_point(item.actor.position): return true
	return false

func _road_vehicle_in(zone: AABB) -> bool:
	var world := get_parent()
	for item in world.traffic_data:
		var actor: Node3D = item.actor
		var half_size := Vector3(item.width, 1.2, item.length)
		var footprint := actor.transform * AABB(Vector3(-half_size.x, -.2, -half_size.z), half_size * 2)
		if zone.intersects(footprint): return true
	for i in world.parked_cars.size():
		if world.parked_cars[i].visible and zone.intersects(world._parked_bounds(i)):
			return true
	if is_instance_valid(world.ambulance) and world.ambulance.visible:
		var half_width: float = world.player_half_size.x
		var local_body := AABB(Vector3(-half_width, -.2, -world.front_reach),
			Vector3(2 * half_width, 3, world.front_reach + world.rear_reach))
		var player_car: AABB = world.ambulance.transform * local_body
		if zone.intersects(player_car): return true
	return false

func _street_walk_green(zebra: Dictionary) -> bool:
	if phase != zebra.walk_phase: return false
	var across: Vector3 = zebra.axis
	var half_span := across.abs() * float(zebra.curb_distance)
	half_span += across.cross(Vector3.UP).abs() * 1.45 + Vector3.UP * 2.0
	var center: Vector3 = zebra.center + Vector3.UP
	return not _road_vehicle_in(AABB(center - half_span, half_span * 2.0))

func _pedestrian_near_crosswalk(crossing: Dictionary) -> bool:
	var world := get_parent()
	var zebra: Vector3 = crossing.center + crossing.tangent * ZEBRA_OFFSET
	var basis := Basis.looking_at(crossing.tangent)
	# Include both waiting pavements and the full zebra crossing.
	var approach := Transform3D(basis,zebra) * AABB(Vector3(-13,-1,-2.4),Vector3(26,4,4.8))
	if world.walker.visible and approach.has_point(world.walker.position): return true
	for item in world.walker_data:
		if item.actor.is_visible_in_tree() and approach.has_point(item.actor.position): return true
	return false

func advance_tram_crossings(delta: float) -> void:
	var train = get_parent().tram
	var track_length: float = train.track.get_baked_length()
	var return_length: float = train.return_track.get_baked_length()
	var forward_envelope: Vector2 = train.main_track_envelope()
	var forward_tail := forward_envelope.y - forward_envelope.x if train.full_main != null else -forward_envelope.x
	var forward_distance: float = train.distance + (forward_envelope.y if train.full_main != null else 0.0)
	var return_envelope: Vector2 = train.return_track_envelope()
	var return_tail := return_envelope.y - return_envelope.x if train.full_return != null else -return_envelope.x
	var return_distance: float = train.return_distance + (return_envelope.y if train.full_return != null else 0.0)
	var road_half_width: float = train.CROSSING_ROAD_WIDTH * .5
	for crossing in tram_crossings:
		if delta > 0.0:
			_update_tram_warning(crossing, delta,
				_tram_in_warning_zone(crossing.offset, forward_distance, track_length, forward_tail + road_half_width)
				or _tram_in_warning_zone(crossing.return_offset, return_distance, return_length, return_tail + road_half_width)
				or _tram_in_warning_zone(crossing.pedestrian_warning_offset, forward_distance, track_length, forward_tail + 1.2)
				or _tram_in_warning_zone(crossing.return_pedestrian_warning_offset, return_distance, return_length, return_tail + 1.2))
		if crossing.get("blocked_entry", false) and not _junction_occupied(crossing):
			crossing.blocked_entry = false
			_show_crossing(crossing)
		crossing.timer += delta
		var duration: float = STAGE_SECONDS[crossing.stage]
		if crossing.parallel_walk and crossing.stage == Stage.BOULEVARD:
			duration = 2.0
		if crossing.timer < duration: continue
		if crossing.stage in [Stage.CLEAR_BOULEVARD, Stage.CLEAR_SIDE, Stage.CLEAR_WALK] and _junction_occupied(crossing):
			crossing.clearance_wait = float(crossing.get("clearance_wait", 0.0)) + delta
			if crossing.clearance_wait < MAX_EXTRA_CLEARANCE:
				crossing.timer = duration
				continue
			# Resume the signal cycle but keep approaching traffic at its line
			# until the vehicle or pedestrian already inside has cleared it.
			crossing.blocked_entry = true
		crossing.clearance_wait = 0.0
		crossing.timer = minf(crossing.timer - duration, delta)
		crossing.stage = (int(crossing.stage)+1)%STAGE_SECONDS.size()
		if crossing.stage == Stage.WALK and (crossing.parallel_walk or not _pedestrian_near_crosswalk(crossing)):
			crossing.stage = Stage.BOULEVARD
		_show_crossing(crossing)

func tram_clearance(distance: float, length: float, return_direction := false, front_extent := -1.0,
		stop_centres := PackedFloat64Array()) -> float:
	if front_extent < 0.0:
		front_extent = get_parent().tram.CAB_REACH
	var nearest := INF
	for i in tram_crossings.size():
		var crossing: Dictionary = tram_crossings[i]
		if crossing.stage == Stage.BOULEVARD and not crossing.get("blocked_entry", false):
			continue
		var gap: float
		if i < stop_centres.size():
			gap = wrapf(stop_centres[i] - distance, -.001, length - .001)
		else:
			# Once the cab passes its line, let the whole articulated train clear it.
			var center: float = crossing.return_offset if return_direction else crossing.offset
			gap = fposmod(center - distance, length) - BOULEVARD_LINE - front_extent
		if gap >= -.001:
			nearest = minf(nearest, maxf(0, gap))
	return nearest

func _enters_crosswalk(from: Vector3, to: Vector3, center: Vector3, axis: Vector3, curb_distance: float) -> bool:
	var start := (from-center).dot(axis)
	if absf(start) < curb_distance: return false
	var inward := (from-to).dot(axis) * signf(start)
	var to_curb := absf(start) - curb_distance
	if inward <= to_curb: return false
	var intersection := from.lerp(to,to_curb/inward)
	return absf((intersection-center).dot(axis.cross(Vector3.UP))) <= 1.45

func pedestrian_may_enter(from: Vector3, to: Vector3) -> bool:
	for zebra in street_crosswalks:
		if _enters_crosswalk(from,to,zebra.center,zebra.axis,zebra.curb_distance) and not _street_walk_green(zebra):
			return false
	for c in tram_crossings:
		if _walk_green(c): continue
		var center: Vector3 = c.center + c.tangent * ZEBRA_OFFSET
		if _enters_crosswalk(from,to,center,c.across,8.7): return false
	return true

func red_clearance(pos: Vector3, heading: Vector3, half_length: float, red_only := false, signals_only := false, ignore_signal := false) -> float:
	var nearest := INF if ignore_signal else _central_clearance(pos,heading,half_length,red_only)
	for crossing in tram_crossings:
		var tangent: Vector3 = crossing.tangent
		var across: Vector3 = crossing.across
		var along := absf(heading.dot(tangent)) >= absf(heading.dot(across))
		var green := Stage.BOULEVARD if along else Stage.SIDE_STREET
		var occupied: bool = crossing.get("blocked_entry", false)
		if ignore_signal:
			if not occupied: continue
		else:
			if crossing.stage==green and (signals_only or red_only or not occupied): continue
			if red_only and crossing.stage==green+1: continue
		var axis := tangent if along else across
		var gap := _line_clearance(pos,heading,half_length,crossing.center,axis,
			BOULEVARD_LINE if along else SIDE_LINE,8.45 if along else 4.85)
		nearest = minf(nearest,gap)
	return nearest

func road_rail_clearance(pos: Vector3, heading: Vector3, reach: float, rail_bodies: Array[AABB]) -> float:
	var nearest := INF
	for crossing in tram_crossings:
		var across: Vector3 = crossing.across
		var tangent: Vector3 = crossing.tangent
		if absf(heading.dot(across)) <= absf(heading.dot(tangent)):
			continue
		var gap := _line_clearance(pos, heading, reach, crossing.center, across, SIDE_LINE, 4.85)
		if gap >= nearest:
			continue
		var crossing_pose := Transform3D(Basis.looking_at(tangent), crossing.center)
		var track_zone := crossing_pose * AABB(Vector3(-5.3,-.6,-6.1), Vector3(10.6,4.0,12.2))
		if rail_bodies.any(func(body: AABB) -> bool: return track_zone.intersects(body)):
			nearest = gap
	return nearest

func _line_clearance(pos: Vector3, heading: Vector3, reach: float, center: Vector3, axis: Vector3, setback: float, width: float) -> float:
	var approach := heading.dot(axis)
	if absf(approach) < .001: return INF
	var distance := ((center-pos).dot(axis)-signf(approach)*setback)/approach
	var gap := distance-reach
	if gap < -.001: return INF
	var intersection := pos+heading*distance
	if absf((intersection-center).dot(axis.cross(Vector3.UP))) > width: return INF
	return maxf(0,gap)

func _central_clearance(pos: Vector3, heading: Vector3, half_length: float, red_only := false) -> float:
	var east_west := absf(heading.x)>=absf(heading.z)
	var green := 0 if east_west else 3
	if phase==green or (red_only and phase==green+1): return INF
	var setback := BOULEVARD_STOP_DISTANCE if east_west else JUNCTION_STOP_DISTANCE
	var axis := Vector3.RIGHT if east_west else Vector3.BACK
	var nearest := _line_clearance(pos,heading,half_length,Vector3.ZERO,axis,setback,4.85)
	if east_west:
		nearest = minf(nearest,_line_clearance(pos,heading,half_length,SHOP_CROSSING,axis,3,3.7))
		for center: Vector3 in EAST_CROSSINGS:
			nearest = minf(nearest,_line_clearance(pos,heading,half_length,center,axis,3,4.85))
	return nearest
