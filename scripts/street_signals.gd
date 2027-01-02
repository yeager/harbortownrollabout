extends Node3D

const SurfaceGrid := preload("res://scripts/surface_grid.gd")
const StaticMeshInstances := preload("res://scripts/static_mesh_instances.gd")

# The main junction clears before the north/south traffic and pedestrians get green.
var elapsed := 0.0
var heads: Array[Dictionary] = []
var fall_sound: AudioStreamPlayer3D
var breakable_masts: Array[Dictionary] = []
var breakable_furniture: Array[Dictionary] = []
var standing_support_counts: Dictionary[AABB, int] = {}
var standing_support_sizes := Vector2i(-1, -1)
var strike_candidates: Dictionary[Rect2i, Array] = {}
var strike_index_sizes := Vector2i(-1, -1)
var strike_fixtures: Array[Dictionary] = []
var strike_supports: Array[Array] = []
var strike_grid: Dictionary[Vector2i, Array] = {}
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
const TRAM_WARNING_RECORDING: AudioStreamWAV = preload("res://audio/tram_crossing_warning.wav")
enum TramWarningDisplay { OFF, FIRST, SECOND, STEADY }
var tram_crossings: Array[Dictionary] = []
var warning_sign_finish: ShaderMaterial
var warning_sign_yellow: ShaderMaterial
var street_crosswalks: Array[Dictionary] = []
# Static X/Z limits in street_crosswalks order. Permissions stay live.
var street_walk_limits := PackedVector4Array()
const STEP_CELL := 4.0
const SHORT_STEP := .5
const FULL_WALK_SCAN := -2
var street_entry_cells: Dictionary[Vector2i, int] = {}
var walk_entry_cells: Dictionary[Vector2i, int] = {}
var indexed_tram_entries := PackedVector3Array()
const JUNCTION_LOOKAHEAD := 55.0
const VEHICLE_MARGIN := 8.0
var junction_vehicle_grid: Dictionary[Vector2i, Array] = {}
var junction_boxes: Array[AABB] = []
var junction_approach_boxes: Array[AABB] = []
var junction_approach_grid: Dictionary[Vector2i, Array] = {}
var junction_grid_size := 0.0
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
		mast.position = mast.basis*Vector3(5.4, 0, 7.8)
		if i % 2 == 1:
			mast.position.x = signf(mast.position.x) * 13.65
		heads.append(_vehicle_head(mast,i%2==1))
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
	if RenderingServer.get_current_rendering_method() == "gl_compatibility" \
			and "--no-signal-instancing" not in OS.get_cmdline_user_args():
		_prepare_static_signal_details()
	advance(0)

func _prepare_static_signal_details() -> void:
	# Repeated boxes use private, otherwise identical StandardMaterials. Share
	# only these immutable opaque finishes; emissive signal parts stay separate.
	var finishes := {}
	for part: MeshInstance3D in find_children("*", "MeshInstance3D", true, false):
		if not part.mesh is BoxMesh or not StaticMeshInstances._eligible(part):
			continue
		var finish := part.material_override as StandardMaterial3D
		if part.name == "Crossing diffuser" or finish == null or finish.resource_path != "" \
				or finish.emission_enabled or finish.albedo_texture != null:
			continue
		var key := [finish.albedo_color, finish.roughness, finish.metallic]
		if not finishes.has(key):
			finishes[key] = finish
		part.material_override = finishes[key]
	set_meta("static_signal_detail_counts", StaticMeshInstances.build(self))

func _build_junction_boxes() -> void:
	# Include stop lines so a driver waiting on green can still obey a later red.
	var streets: AStar2D = get_parent().navigator.graph
	for id in streets.get_point_ids():
		var point := streets.get_point_position(id)
		var center := Vector3(point.x, 0, point.y)
		var half := Vector2(5.0, 5.0)
		var is_junction := streets.get_point_connections(id).size() >= 3
		if center == Vector3.ZERO:
			half = Vector2(BOULEVARD_STOP_DISTANCE, JUNCTION_STOP_DISTANCE)
			is_junction = true
		for crossing in tram_crossings:
			if crossing.center.is_equal_approx(center):
				var size: Vector3 = crossing.tangent.abs() * BOULEVARD_LINE + crossing.across.abs() * SIDE_LINE
				half = Vector2(size.x, size.z)
				is_junction = true
				break
		# Navigation also has waypoints along ordinary road segments.
		if is_junction:
			_add_junction_box(center, half)
	for center: Vector3 in [SHOP_CROSSING] + EAST_CROSSINGS:
		_add_junction_box(center, Vector2(3.0, 4.8))
	junction_grid_size = get_parent().SURFACE_GRID_SIZE
	junction_approach_grid = get_parent()._build_walking_obstacle_grid(junction_approach_boxes, 0.0)
	_index_vehicle_zones()

func _index_vehicle_zones() -> void:
	junction_vehicle_grid.clear()
	for zone in junction_boxes:
		var cells := SurfaceGrid.cells(zone, VEHICLE_MARGIN)
		for x in range(cells.position.x, cells.end.x):
			for z in range(cells.position.y, cells.end.y):
				var cell := Vector2i(x, z)
				if not junction_vehicle_grid.has(cell):
					junction_vehicle_grid[cell] = []
				junction_vehicle_grid[cell].append(zone)

func _add_junction_box(center: Vector3, half: Vector2) -> void:
	var extent := Vector3(half.x, 5, half.y)
	var zone := AABB(center - extent, 2 * extent)
	junction_boxes.append(zone)
	junction_approach_boxes.append(zone.grow(JUNCTION_LOOKAHEAD))

func vehicle_in_junction(bounds: AABB) -> bool:
	# A vehicle inside the margin can only overlap zones indexed at its centre.
	# Keep the full scan for oversized loads and layouts without an index.
	if not junction_vehicle_grid.is_empty() and maxf(bounds.size.x, bounds.size.z) <= 2.0 * VEHICLE_MARGIN:
		var center := bounds.get_center()
		var cell := Vector2i(floori(center.x / SurfaceGrid.CELL_SIZE), floori(center.z / SurfaceGrid.CELL_SIZE))
		var nearby: Variant = junction_vehicle_grid.get(cell)
		if nearby != null:
			for zone: AABB in nearby:
				if zone.intersects(bounds):
					return true
		return false
	for zone in junction_boxes:
		if zone.intersects(bounds):
			return true
	return false

func has_junction_approach(pos: Vector3) -> bool:
	var start := Vector3(pos.x, 0, pos.z)
	for index: int in junction_approach_grid.get(_junction_approach_cell(start), []):
		if not junction_boxes[index].has_point(start) and junction_approach_boxes[index].has_point(start):
			return true
	return false

func _junction_approach_cell(pos: Vector3) -> Vector2i:
	return Vector2i(floori(pos.x / junction_grid_size), floori(pos.z / junction_grid_size))

func junction_queue_gap(pos: Vector3, heading: Vector3, reach: float, length: float,
		half_width: float, obstacles: Array[AABB], route: Curve3D = null, distance := 0.0,
		require_clear := false, blocker: Array[AABB] = []) -> float:
	blocker.clear()
	var nearest := INF
	var start := Vector3(pos.x, 0, pos.z)
	var far := start + heading * JUNCTION_LOOKAHEAD
	var route_length := route.get_baked_length() if route else 0.0
	if obstacles.is_empty() or heading.is_zero_approx():
		return nearest
	# One wrap preserves the travel bound when the baked endpoints coincide.
	# Keep every chord for open jumps, repeated laps and unbounded inputs.
	var direct := distance >= 0.0 and distance + JUNCTION_LOOKAHEAD < route_length
	var can_skip := route_length > 0 and distance >= 0.0 and route_length < 4096.0 \
			and (direct or (distance < route_length and route_length > JUNCTION_LOOKAHEAD \
			and route.sample_baked(0.0) == route.sample_baked(route_length))) \
			and route.get_baked_points().size() <= 8192
	# Every sampled point lies at most half the lookahead from the midpoint
	# along the curve. Allow two metres for baked length rounding, then include
	# the displaced car so the convex box also covers the first chord.
	var corridor := AABB()
	if can_skip:
		var midpoint := distance + JUNCTION_LOOKAHEAD * .5
		var middle := route.sample_baked(midpoint if direct else fposmod(midpoint, route_length))
		middle.y = 0
		corridor = AABB(middle, Vector3.ZERO).grow(JUNCTION_LOOKAHEAD * .5 + 2.0).expand(start).grow(.01)
	var approach_cell := _junction_approach_cell(start)
	for index: int in junction_approach_grid.get(approach_cell, []):
		var zone := junction_boxes[index]
		if zone.has_point(start) or not junction_approach_boxes[index].has_point(start):
			continue
		if can_skip and not corridor.intersects(zone):
			continue
		var vicinity := zone.grow(length + half_width + 1.0)
		var approach: float = INF
		var entry_point := Vector3.ZERO
		var exit_point: Variant = null
		var exit_heading := heading
		if route_length > 0:
			if not _has_junction_obstacle(vicinity, obstacles):
				continue
			# Always test the first chord from the actual (possibly displaced) car.
			var previous := start
			var step := 1
			while step <= int(JUNCTION_LOOKAHEAD):
				var sample := route.sample_baked(distance + step if direct else fposmod(distance + step, route_length))
				sample.y = 0
				var hit: Variant = zone.intersects_segment(previous, sample)
				if hit != null:
					approach = step - 1 + previous.distance_to(hit) / maxf(.001, previous.distance_to(sample))
					if approach < reach - .05 or approach - reach >= nearest:
						break
					entry_point = hit
					# The entry chord can also cross the exit. Otherwise follow
					# the turn until the first sample outside the box.
					while step < int(JUNCTION_LOOKAHEAD) and zone.has_point(sample):
						previous = sample
						step += 1
						sample = route.sample_baked(distance + step if direct else fposmod(distance + step, route_length))
						sample.y = 0
					if not zone.has_point(sample):
						exit_point = zone.intersects_segment(sample, previous)
						exit_heading = previous.direction_to(sample)
					break
				previous = sample
				if can_skip:
					# A gap along either axis is a lower bound on distance to the box.
					# Below 4096 m, 8192 float32 additions lose at most 1 m total.
					# Reserve another metre for interpolation and boundary contact.
					var delta := (sample - zone.get_center()).abs() - zone.size * .5
					var skip := floori(minf(JUNCTION_LOOKAHEAD, maxf(delta.x, delta.z) - 2.0))
					if skip > 1:
						step += skip
						if step >= int(JUNCTION_LOOKAHEAD):
							break
						previous = route.sample_baked(distance + step if direct else fposmod(distance + step, route_length))
						previous.y = 0
				step += 1
			if exit_point == null:
				continue
		else:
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
		if route_length <= 0.0 and not _has_junction_obstacle(vicinity, obstacles):
			continue
		var outlet_end: Vector3 = exit_point + exit_heading * (length + 1.0)
		# Only obstacles near the crossing can touch its entry or outlet segments.
		# Opposing left turns can meet nose to nose with both exits empty.
		# At the boulevard, wait behind the line until through traffic clears.
		# Ignore vehicles stopped exactly on the opposite stop line.
		var cross_turn := route_length > 0 and zone.get_center().is_zero_approx() and heading.cross(exit_heading).y > .5
		var interior := zone.grow(-.001)
		var outlet_vicinity := vicinity.grow(.001)
		for obstacle in obstacles:
			if not outlet_vicinity.intersects(obstacle):
				continue
			var expanded := obstacle.grow(half_width)
			var blocks_entry := require_clear and zone.intersects(obstacle) and expanded.intersects_segment(entry_point, exit_point) != null
			if (cross_turn and interior.intersects(obstacle)) or blocks_entry or expanded.has_point(exit_point) or expanded.intersects_segment(exit_point, outlet_end) != null:
				nearest = maxf(0, approach - reach)
				blocker.resize(1)
				blocker[0] = obstacle
				break
	return nearest

func _has_junction_obstacle(vicinity: AABB, obstacles: Array[AABB]) -> bool:
	for obstacle in obstacles:
		if vicinity.intersects(obstacle):
			return true
	return false

func _build_street_crossing(center: Vector3) -> void:
	var world := get_parent()
	center.y = world._surface_height(center.x, center.z)
	heads.append_array(_street_crosswalk(center, false))
	for direction in [-1, 1]:
		var mast := Node3D.new()
		add_child(mast)
		mast.position = center + Vector3(-3 * direction, 0, 5.5 * direction)
		mast.position.y = world._surface_height(mast.position.x, mast.position.z)
		mast.rotation.y = -direction * PI / 2
		heads.append(_vehicle_head(mast, true))
		var at := center + Vector3(-3 * direction, 0, 1.85 * direction)
		var left: float = world._surface_height(at.x - .105, at.z)
		var right: float = world._surface_height(at.x + .105, at.z)
		var grade := Vector2(.21, right - left)
		at.y = (left + right) * .5 + .01
		var line: MeshInstance3D = world._make_box("Crossing stop line", Vector3(grade.length(), .008, 3.25),
			at, Color.WHITE, false, self)
		line.rotation.z = grade.angle()
		line.material_override = world.marking_finish


func add_practice_head(at: Vector3) -> Array:
	var mast := Node3D.new()
	add_child(mast)
	mast.position = at
	mast.rotation.y = -PI*.5
	return _vehicle_head(mast,true).lamps

func _vehicle_head(mast: Node3D, east_west: bool, rail := false) -> Dictionary:
	get_parent()._make_roadside_solid("Signal mast",Vector3(.12,3.7,.12),Vector3.UP*1.85,Color("#777e78"),false,mast)
	if visor_mesh == null:
		visor_mesh = _make_visor()
	if bezel_mesh == null:
		bezel_mesh = TorusMesh.new()
		bezel_mesh.inner_radius = .136
		bezel_mesh.outer_radius = .150
		bezel_mesh.rings = 32
		bezel_mesh.ring_segments = 8
		bezel_mesh.material = get_parent()._material(Color("#4a504f"), .49)
	if hinge_mesh == null:
		hinge_mesh = CylinderMesh.new()
		hinge_mesh.top_radius = .014
		hinge_mesh.bottom_radius = .014
		hinge_mesh.height = .044
		hinge_mesh.radial_segments = 12
		hinge_mesh.rings = 0
		hinge_mesh.material = get_parent()._material(Color("#505552"), .36)
	var clamp_color := Color("#515a56")
	for level in [3.29, 3.61]:
		get_parent()._make_box("Signal mounting plate", Vector3(.23, .087, .025),
			Vector3(0, level, -.011), clamp_color, false, mast)
		get_parent()._make_box("Signal mast clamp", Vector3(.155, .064, .146),
			Vector3(0, level, 0), clamp_color, false, mast)
		for side in [-1, 1]:
			get_parent()._make_box("Signal clamp bolt", Vector3(.027, .027, .014),
				Vector3(side * .065, level, -.079), Color("#969d96"), false, mast)
	var lamps: Array = []
	var colors := [Color("#ff2622"),Color("#ffab16"),Color("#15d279")]
	for j in 3:
		var pos := Vector3(0,3.85-.31*j,.25)
		get_parent()._make_box("Signal housing",Vector3(.316,.308,.24),pos-Vector3.BACK*.13,
			Color("#191b1b"),false,mast)
		get_parent()._make_box("Signal service cover", Vector3(.326,.296,.029),
			pos-Vector3.BACK*.017, Color("#303332"), false, mast)
		for height in [-.090, .090]:
			var hinge := MeshInstance3D.new()
			hinge.mesh = hinge_mesh
			hinge.position = pos + Vector3(.163,height,-.027)
			mast.add_child(hinge)
		get_parent()._make_box("Cover latch", Vector3(.016,.045,.029),
			pos+Vector3(-.162,0,-.018), Color("#454947"), false, mast)
		var bezel := MeshInstance3D.new()
		bezel.name = "Signal lens retaining ring"
		bezel.mesh = bezel_mesh
		bezel.position = pos
		bezel.rotation.x = PI * .5
		mast.add_child(bezel)
		var glass := lens(mast,pos,colors[j])
		glass.material_override = get_parent()._material((Color("#202426") if rail else colors[j].darkened(.79)),.33)
		var visor := MeshInstance3D.new()
		visor.mesh = visor_mesh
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
		if not lit_finishes.has(colors[j]):
			var finish := ShaderMaterial.new()
			finish.shader = preload("res://environment/signal_lens.gdshader")
			finish.set_shader_parameter("lens_color", colors[j])
			lit_finishes[colors[j]] = finish
		lit.material_override = lit_finishes[colors[j]]
		lamps.append(lit)
	var head := {"lamps": lamps, "east_west": east_west, "mast": mast, "bounds": get_parent().roadside_solids.back()}
	breakable_masts.append(head)
	return head

var lit_finishes: Dictionary = {}
var bezel_mesh: TorusMesh
var hinge_mesh: CylinderMesh
var lens_mesh: SphereMesh
var visor_mesh: ArrayMesh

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

func _street_crosswalk(center: Vector3, east_west: bool, curb_distance := 4.0) -> Array[Dictionary]:
	var signals := _add_crossing(center,east_west)
	var axis := Vector3.RIGHT if east_west else Vector3.BACK
	var half_span := axis.abs() * curb_distance + axis.cross(Vector3.UP).abs() * 1.45 + Vector3.UP * 2.0
	var zone := AABB(center + Vector3.UP - half_span, half_span * 2.0)
	_index_walk_entries(street_entry_cells, center, axis, curb_distance, street_crosswalks.size())
	walk_entry_cells.clear()
	street_walk_limits.append(Vector4(zone.position.x, zone.position.z, zone.end.x, zone.end.z))
	street_crosswalks.append({"center":center, "axis":axis, "occupancy_zone":zone,
		"walk_phase":0 if east_west else 3, "curb_distance":curb_distance, "signals":signals})
	return signals

func _add_crossing(center: Vector3, east_west: bool, pavement_offset := 5.45) -> Array[Dictionary]:
	var signals: Array[Dictionary] = []
	for side in [-1,1]:
		var mast := Node3D.new()
		add_child(mast)
		mast.position = center + Vector3(pavement_offset*side,0,-1.55*side) if east_west else center + Vector3(-1.55*side,0,pavement_offset*side)
		mast.rotation.y = (-PI/2 if side==1 else PI/2) if east_west else (PI if side==1 else 0.)
		get_parent()._make_roadside_solid("Crossing pole",Vector3(.09,2.45,.09),Vector3.UP*1.22,Color("#737d7a"),false,mast)
		var mast_bounds: AABB = get_parent().roadside_solids.back()
		var pavement_y: float = get_parent()._surface_height(mast.global_position.x, mast.global_position.z)
		var base_y := pavement_y - mast.global_position.y
		get_parent()._make_box("Crossing pole plinth", Vector3(.211, .058, .211),
			Vector3(0, base_y + .009, 0), Color("#938f83"), false, mast)
		get_parent()._make_box("Crossing pole foot plate", Vector3(.169, .021, .169),
			Vector3(0, base_y + .048, 0), Color("#525d56"), false, mast)
		for corner in [Vector2(-.061, -.061), Vector2(.061, -.061),
				Vector2(-.061, .061), Vector2(.061, .061)]:
			get_parent()._make_box("Crossing pole anchor", Vector3(.021, .014, .021),
				Vector3(corner.x, base_y + .065, corner.y), Color("#8e9793"), false, mast)
		get_parent()._make_box("Pedestrian signal",Vector3(.52,.9,.18),Vector3.UP*2.2,Color("#202927"),false,mast)
		var street_light: SpotLight3D
		if side == 1:
			street_light = _add_crossing_light(mast, center)
		var signs: Array = []
		for j in 2:
			var panel_y := 2.43 - .45 * j
			var surround := Color("#404946")
			get_parent()._make_box("Pedestrian signal panel", Vector3(.342, .361, .014),
				Vector3(0, panel_y, .095), Color("#111716"), false, mast)
			for edge in [-1, 1]:
				get_parent()._make_box("Pedestrian signal side rim", Vector3(.026, .389, .043),
					Vector3(edge * .179, panel_y, .109), surround, false, mast)
			get_parent()._make_box("Pedestrian signal upper visor", Vector3(.385, .029, .136),
				Vector3(0, panel_y + .192, .14), surround, false, mast)
			get_parent()._make_box("Pedestrian signal lower rim", Vector3(.385, .025, .043),
				Vector3(0, panel_y - .192, .109), surround, false, mast)
			var figure := Node3D.new()
			mast.add_child(figure)
			figure.position = Vector3(0, panel_y, .115)
			var color := Color.RED if j == 0 else Color.LIME_GREEN
			var finish: Material = get_parent()._material(color, .35, true)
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
		if street_light != null:
			head.street_light = street_light
		signals.append(head)
		breakable_masts.append(head)
	return signals

func _add_crossing_light(mast: Node3D, center: Vector3) -> SpotLight3D:
	var world := get_parent()
	world._make_box("Crossing mast extension",Vector3(.09,1.36,.09),Vector3.UP*3.1,Color("#737d7a"),false,mast)
	var bracket_color := Color("#505d5e")
	world._make_box("Crossing luminaire mounting collar", Vector3(.121, .145, .122),
		Vector3(0, 3.63, 0), bracket_color, false, mast)
	var bracket: MeshInstance3D = world._make_box("Crossing luminaire support arm",
		Vector3(.068, .068, .29), Vector3(0, 3.699, .131), bracket_color, false, mast)
	bracket.rotation.x = -.24
	for side in [-1, 1]:
		world._make_box("Crossing bracket bolt", Vector3(.020, .031, .031),
			Vector3(side * .063, 3.625, .02), Color("#9aa3a1"), false, mast)
	world._make_box("Crossing luminaire",Vector3(.28,.12,.56),Vector3(0,3.75,.19),Color("#424b4c"),false,mast)
	var diffuser = world._make_box("Crossing diffuser",Vector3(.22,.025,.34),Vector3(0,3.68,.26),Color.WHITE,false,mast)
	diffuser.material_override = world.lamp_glass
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
	light.set_meta("street_diffuser", diffuser)
	return light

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

func remove_breakable_supports(obstacles: Array[AABB]) -> void:
	var sizes := Vector2i(breakable_masts.size(), breakable_furniture.size())
	if sizes != standing_support_sizes:
		standing_support_counts.clear()
		for head in breakable_masts + breakable_furniture:
			if not head.get("broken", false):
				for support: AABB in head.get("supports", [head.bounds]):
					standing_support_counts[support] = standing_support_counts.get(support, 0) + 1
		standing_support_sizes = sizes
	# Only count supports that occur in this local obstacle list.
	var removed: Dictionary[AABB, int] = {}
	var next := 0
	for bounds in obstacles:
		var copies: int = standing_support_counts.get(bounds, 0)
		if copies > 0:
			var consumed: int = removed.get(bounds, 0)
			if consumed < copies:
				removed[bounds] = consumed + 1
				continue
		obstacles[next] = bounds
		next += 1
	obstacles.resize(next)


func _strike_slots(nearby: AABB) -> Array:
	var sizes := Vector2i(breakable_masts.size(), breakable_furniture.size())
	if sizes != strike_index_sizes:
		strike_fixtures = breakable_masts + breakable_furniture
		var footprints: Array[AABB] = []
		strike_supports.clear()
		for fixture in strike_fixtures:
			var footprint: AABB = fixture.bounds
			var parts: Array = fixture.get("supports", [footprint])
			strike_supports.append(parts)
			for support: AABB in parts:
				footprint = footprint.merge(support)
			footprints.append(footprint)
		strike_grid = get_parent()._build_walking_obstacle_grid(footprints, 0.0)
		strike_candidates.clear()
		strike_index_sizes = sizes
	# Only cache grid membership. Broken state and precise bounds change independently.
	if nearby.size.x <= 0 or nearby.size.z <= 0:
		return range(strike_fixtures.size())
	var cells: Rect2i = SurfaceGrid.cells(nearby, 0.0)
	if strike_candidates.has(cells):
		return strike_candidates[cells]
	if strike_candidates.size() >= 512:
		strike_candidates.clear()
	var area := Rect2(Vector2(nearby.position.x, nearby.position.z), Vector2(nearby.size.x, nearby.size.z))
	var result: Array = get_parent()._obstacle_slots_in_area(area, strike_grid, strike_fixtures.size(), strike_fixtures.size())
	strike_candidates[cells] = result
	return result


# Callers may reuse the output after consuming the previous result. Never retain it here.
func standing_supports_near(area: AABB, supports: Array[AABB] = []) -> Array[AABB]:
	supports.clear()
	for index: int in _strike_slots(area):
		for support: AABB in strike_supports[index]:
			if area.intersects(support) and not strike_fixtures[index].get("broken", false):
				supports.append(support)
	return supports

func strike_masts(pose: Transform3D, destination: Vector3, half_width: float, front: float, rear: float) -> bool:
	var travel := destination - pose.origin
	travel.y = 0
	if travel.is_zero_approx():
		return false
	var radius := Vector2(half_width, maxf(front, rear)).length()
	var nearby := AABB(pose.origin, Vector3.ZERO).expand(destination).grow(radius + .01)
	var rear_axis := Vector3(pose.basis.z.x, 0, pose.basis.z.z).normalized()
	var center := pose.origin + rear_axis * ((rear - front) * .5)
	var half_size := Vector2(half_width, (front + rear) * .5)
	var height_change := destination.y - pose.origin.y
	var world := get_parent()
	var struck := false
	for index: int in _strike_slots(nearby):
		var head := strike_fixtures[index]
		if head.get("broken", false):
			continue
		var supports: Array = strike_supports[index]
		var contact := false
		for bounds: AABB in supports:
			if not nearby.intersects(bounds):
				continue
			var first := 0.0
			var last := 1.0
			if is_zero_approx(height_change):
				if pose.origin.y < bounds.position.y or pose.origin.y > bounds.end.y:
					continue
			else:
				var entry := (bounds.position.y - pose.origin.y) / height_change
				var exit := (bounds.end.y - pose.origin.y) / height_change
				first = maxf(first, minf(entry, exit))
				last = minf(last, maxf(entry, exit))
				if first > last:
					continue
			var offset := center + travel * first - bounds.get_center()
			var support_half := Vector2(bounds.size.x, bounds.size.z) * .5
			var hit: Vector3 = world._traffic_body_contact(offset, travel * (last - first), pose.basis,
				half_size, Basis.IDENTITY, support_half)
			if not hit.is_finite():
				continue
			contact = true
			break
		if not contact:
			continue
		_topple_mast(head, travel.normalized(), true)
		struck = true
	return struck

func _play_fall(head: Dictionary) -> void:
	# Several supports can be struck in one physics step. Limit the impact to one voice.
	if not fall_sound:
		fall_sound = AudioStreamPlayer3D.new()
		fall_sound.bus = &"Traffic and radio"
		fall_sound.unit_size = 5.0
		fall_sound.max_distance = 30.0
		fall_sound.max_db = -6.0
		add_child(fall_sound)
	fall_sound.global_position = head.mast.global_position + Vector3.UP * .5
	fall_sound.stream = preload("res://audio/sign_fall.wav") if head.has("supports") else preload("res://audio/mast_fall.wav")
	fall_sound.volume_db = lerpf(-15.0, -7.0, smoothstep(1.0, 13.0, absf(get_parent().speed)))
	fall_sound.play()

func _topple_mast(head: Dictionary, direction: Vector3, animate: bool) -> void:
	head.broken = true
	head.fall_direction = direction
	standing_support_sizes = Vector2i(-1, -1)
	# Work vehicles update their own bounds by slot, so keep the array order.
	var solids: Array[AABB] = get_parent().roadside_solids
	var support_slots := PackedInt32Array()
	for bounds: AABB in head.get("supports", [head.bounds]):
		var slot := solids.find(bounds)
		support_slots.append(slot)
		if slot >= 0:
			get_parent().replace_roadside_solid(slot, AABB())
	head.support_slots = support_slots
	var visible_lamps: Array[Node3D] = []
	for lamp: Node3D in head.get("lamps", head.get("figures", [])):
		if lamp.visible:
			visible_lamps.append(lamp)
		lamp.hide()
	head.visible_lamps = visible_lamps
	var mast: Node3D = head.mast
	head.upright_basis = mast.basis
	mast.set_meta("broken_signal", true)
	if head.has("street_light"):
		get_parent()._refresh_street_lamp_fault(head.street_light)
	var fall_axis := Vector3.UP.cross(direction)
	var rest := Basis(fall_axis, deg_to_rad(82.0)) * mast.basis
	if animate:
		_play_fall(head)
		var fall := mast.create_tween()
		fall.tween_property(mast, "basis", rest, .32).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		head.fall = fall
	else:
		mast.basis = rest


func _restore_mast(head: Dictionary) -> void:
	var fall: Tween = head.get("fall")
	if fall:
		fall.kill()
	var mast: Node3D = head.mast
	mast.basis = head.upright_basis
	mast.remove_meta("broken_signal")
	var supports: Array = head.get("supports", [head.bounds])
	var support_slots: PackedInt32Array = head.support_slots
	for i in support_slots.size():
		if support_slots[i] >= 0:
			get_parent().replace_roadside_solid(support_slots[i], supports[i])
	for lamp: Node3D in head.visible_lamps:
		if not lamp.has_meta("service_outage"):
			lamp.show()
	if head.has("street_light"):
		get_parent()._refresh_street_lamp_fault(head.street_light)
	head.erase("fall_direction")
	head.erase("broken")
	head.erase("fall")
	head.erase("upright_basis")
	head.erase("visible_lamps")
	head.erase("support_slots")
	standing_support_sizes = Vector2i(-1, -1)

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
	if fall_sound:
		fall_sound.stop()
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

func restore_masts() -> void:
	var restored := false
	for head in breakable_masts + breakable_furniture:
		if not head.get("broken", false):
			continue
		_restore_mast(head)
		restored = true
	if restored:
		standing_support_sizes = Vector2i(-1, -1)
		get_parent().rendered_street_light_and_tree_night = -1.0
		phase = -1
		for zebra in street_crosswalks:
			zebra.erase("displayed_walk")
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
	# All walk signals observe one instant. Independent pedestrian and tram
	# queries take fresh bounds because vehicles may have moved since then.
	var vehicles: Array[AABB] = []
	if phase == 0 or phase == 3:
		vehicles = _road_vehicle_bounds()
	for zebra in street_crosswalks:
		var walk := _street_walk_green(zebra, vehicles)
		if zebra.get("displayed_walk") == walk:
			continue
		zebra.displayed_walk = walk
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
		var crossing_pose := Transform3D(Basis.looking_at(tangent), center)
		crossing.track_zone = crossing_pose * AABB(Vector3(-5.3,-.6,-6.1), Vector3(10.6,4.0,12.2))
		crossing.pedestrian_warning_offset = train.track.get_closest_offset(zebra)
		crossing.return_pedestrian_warning_offset = train.return_track.get_closest_offset(zebra)
		crossing.warning_lamps = []
		crossing.warning_signs = []
		crossing.warning_time = 0.0
		crossing.warning_active = false
		crossing.warning_display = TramWarningDisplay.OFF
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
		for side in [-1, 1]:
			for stripe in range(6, 10):
				var center_offset := stripe * .91
				var inner := center_offset - .245
				var outer: float = minf(center_offset + .245, world.TRAM_AVENUE_HALF - .025)
				var paint_position: Vector3 = zebra + across * (side * (inner + outer) * .5)
				paint_position.y = world._surface_height(paint_position.x, paint_position.z) + .008
				var mark: MeshInstance3D = world._make_box("Spårövergång", Vector3(2.1, .012, outer - inner),
					paint_position, Color.WHITE, false, self)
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
				group.append(_vehicle_head(mast,absf(forward.x)>.9))
				crossing.warning_lamps.append(_tram_warning_lamp(mast, 2.82))
				if not along_tram:
					var verge := edge - forward * 4.0 + right * 8.05
					verge.y = world._surface_height(verge.x, verge.z)
					var signpost: Node3D = world._signpost(verge, mast.rotation.y, 0.0, 2.55)
					crossing.warning_signs.append(_add_tram_warning_sign(signpost))
				var paint_position := edge + right * (6.0 if along_tram else 2.3)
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
	var tone := preload("res://scripts/audio_loop.gd").create(TRAM_WARNING_RECORDING)
	return tone


func _tram_in_warning_zone(offset: float, distance: float, length: float, tail: float, approach: float) -> bool:
	var gap := fposmod(offset - distance, length)
	return gap <= approach or gap >= length - tail

func tram_crossing_warning(crossing: Dictionary, distance: float, length: float,
		train_extents: Vector2, return_direction := false) -> bool:
	var train = get_parent().tram
	var road: float = crossing.return_offset if return_direction else crossing.offset
	var pedestrian: float = crossing.return_pedestrian_warning_offset if return_direction else crossing.pedestrian_warning_offset
	var approach: float = TRAM_WARNING_APPROACH + train_extents.x - train.CAB_REACH
	return _tram_in_warning_zone(road, distance, length, train_extents.y + train.CROSSING_ROAD_WIDTH * .5, approach) \
		or _tram_in_warning_zone(pedestrian, distance, length, train_extents.y + 1.2, approach)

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
	else:
		bell.volume_db = -12.0 - get_parent().vehicle_audio.street_loss_db
		# The field recording carries its own cadence. Lamp phases must not restart it.
		if not bell.playing:
			bell.play()
		crossing.warning_time = fposmod(float(crossing.warning_time) + delta, TRAM_WARNING_PERIOD) if crossing.warning_active else 0.0
	crossing.warning_active = approach
	var display := TramWarningDisplay.OFF
	if approach:
		if get_parent().calm_mode:
			display = TramWarningDisplay.STEADY
		else:
			display = TramWarningDisplay.SECOND if crossing.warning_time >= TRAM_WARNING_PERIOD * .5 else TramWarningDisplay.FIRST
	if crossing.warning_display == display:
		return
	crossing.warning_display = display
	for lamp: MeshInstance3D in crossing.warning_lamps:
		var alternate: bool = lamp.get_meta(&"alternate_phase", false)
		var blink_phase := TramWarningDisplay.SECOND if alternate else TramWarningDisplay.FIRST
		lamp.visible = display == TramWarningDisplay.STEADY or display == blink_phase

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

func _junction_occupied(crossing: Dictionary, tram_bounds: Array[AABB] = []) -> bool:
	var world := get_parent()
	var basis := Basis.looking_at(crossing.tangent)
	var zone := Transform3D(basis,crossing.center)*AABB(Vector3(-8.45,-.6,-7.65),Vector3(16.9,4,15.3))
	for body in (world.tram.car_bounds() if tram_bounds.is_empty() else tram_bounds):
		if zone.intersects(body): return true
	if _road_vehicle_in(zone): return true
	if world.walker.visible and zone.has_point(world.walker.position): return true
	for item in world.walker_data:
		if item.actor.is_visible_in_tree() and zone.has_point(item.actor.position): return true
	return false

func _crossing_footprint(item: Dictionary, actor: Node3D) -> AABB:
	var half_size := Vector3(item.width, 1.2, item.length)
	return actor.transform * AABB(Vector3(-half_size.x, -.2, -half_size.z), half_size * 2)


func _road_vehicle_bounds() -> Array[AABB]:
	var world := get_parent()
	var vehicles: Array[AABB] = world._visible_parked_bounds(false)
	for item in world.traffic_data:
		var actor: Node3D = item.actor
		if actor.is_visible_in_tree():
			vehicles.append(_crossing_footprint(item, actor))
	return vehicles


func _road_vehicle_in(zone: AABB, vehicles: Array[AABB] = []) -> bool:
	var world := get_parent()
	if is_instance_valid(world.ambulance) and world.ambulance.visible:
		var half_width: float = world.player_half_size.x
		var local_body := AABB(Vector3(-half_width, -.2, -world.front_reach),
			Vector3(2 * half_width, 3, world.front_reach + world.rear_reach))
		var player_car: AABB = world.ambulance.transform * local_body
		if zone.intersects(player_car): return true
	if not vehicles.is_empty():
		for bounds: AABB in vehicles:
			if zone.intersects(bounds):
				return true
		return false
	for item in world.traffic_data:
		var actor: Node3D = item.actor
		if actor.is_visible_in_tree() and zone.intersects(_crossing_footprint(item, actor)):
			return true
	return world._parked_vehicle_in(zone)

func _street_walk_green(zebra: Dictionary, vehicles: Array[AABB] = []) -> bool:
	return phase == zebra.walk_phase and not _road_vehicle_in(zebra.occupancy_zone, vehicles)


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
	var forward_extents: Vector2 = train.signal_extents()
	var return_extents: Vector2 = train.signal_extents(true)
	var tram_bounds: Array[AABB] = []
	for crossing in tram_crossings:
		if delta > 0.0:
			_update_tram_warning(crossing, delta,
				tram_crossing_warning(crossing, train.distance, track_length, forward_extents)
				or tram_crossing_warning(crossing, train.return_distance, return_length, return_extents, true))
		var duration: float = STAGE_SECONDS[crossing.stage]
		if crossing.parallel_walk and crossing.stage == Stage.BOULEVARD:
			duration = 2.0
		var stage_ends: bool = crossing.timer + delta >= duration
		var needs_clearance: bool = stage_ends and crossing.stage in [Stage.CLEAR_BOULEVARD, Stage.CLEAR_SIDE, Stage.CLEAR_WALK]
		var blocked: bool = crossing.get("blocked_entry", false)
		var occupied := false
		if blocked or needs_clearance:
			if tram_bounds.is_empty():
				tram_bounds = train.car_bounds()
			occupied = _junction_occupied(crossing, tram_bounds)
		if blocked and not occupied:
			crossing.blocked_entry = false
			_show_crossing(crossing)
		crossing.timer += delta
		if not stage_ends: continue
		if needs_clearance and occupied:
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

func tram_clearance(distance: float, length: float, return_direction := false, nose_reach := -1.0) -> float:
	if nose_reach < 0.0:
		nose_reach = get_parent().tram.signal_extents(return_direction).x
	var nearest := INF
	for crossing in tram_crossings:
		if crossing.stage==Stage.BOULEVARD and not crossing.get("blocked_entry", false): continue
		# Once the cab passes its line, let the whole articulated train clear it.
		var gap: float = fposmod(float(crossing.return_offset if return_direction else crossing.offset)-distance,length)-BOULEVARD_LINE-nose_reach
		if gap >= -.001: nearest = minf(nearest,maxf(0,gap))
	return nearest

func _enters_crosswalk(from: Vector3, to: Vector3, center: Vector3, axis: Vector3, curb_distance: float) -> bool:
	var start := (from-center).dot(axis)
	if absf(start) < curb_distance: return false
	var inward := (from-to).dot(axis) * signf(start)
	var to_curb := absf(start) - curb_distance
	if inward <= to_curb: return false
	var intersection := from.lerp(to,to_curb/inward)
	return absf((intersection-center).dot(axis.cross(Vector3.UP))) <= 1.45

# Store center and crossing direction as adjacent entries. Tram phases and
# blocked entries stay fixed during a single pedestrian update.
func closed_tram_crosswalks() -> PackedVector3Array:
	var closed := PackedVector3Array()
	for c in tram_crossings:
		if not _walk_green(c):
			closed.append(c.center + c.tangent * ZEBRA_OFFSET)
			closed.append(c.across)
	return closed

# Only the two curb lines can stop a walker. Index every possible entry,
# regardless of signal phase, with room for a short step and rounding.
func _index_walk_entries(cells: Dictionary[Vector2i, int], center: Vector3, axis: Vector3, curb: float, index: int) -> void:
	var extent := axis.cross(Vector3.UP).abs() * 1.45 + Vector3.ONE * (SHORT_STEP + .001)
	for side: float in [-1, 1]:
		var entry := center + axis * (side * curb)
		for x in range(floori((entry.x-extent.x)/STEP_CELL), floori((entry.x+extent.x)/STEP_CELL)+1):
			for z in range(floori((entry.z-extent.z)/STEP_CELL), floori((entry.z+extent.z)/STEP_CELL)+1):
				var cell := Vector2i(x,z)
				cells[cell] = FULL_WALK_SCAN if cells.has(cell) else index

func pedestrian_may_enter(from: Vector3, to: Vector3) -> bool:
	return pedestrian_step_clear(from, to, closed_tram_crosswalks())

func pedestrian_step_clear(from: Vector3, to: Vector3, closed: PackedVector3Array) -> bool:
	# A short step can only enter a curb indexed at its starting point.
	# Tram cells and shared cells still use the full phase snapshot below.
	if absf(to.x-from.x) <= SHORT_STEP and absf(to.z-from.z) <= SHORT_STEP:
		# A tram entry can close, move or change direction between snapshots.
		if closed != indexed_tram_entries or walk_entry_cells.is_empty():
			walk_entry_cells = street_entry_cells.duplicate()
			for i in range(0, closed.size(), 2):
				_index_walk_entries(walk_entry_cells, closed[i], closed[i+1], 8.7, FULL_WALK_SCAN)
			indexed_tram_entries = closed.duplicate()
		var cell := Vector2i(floori(from.x/STEP_CELL), floori(from.z/STEP_CELL))
		var index: int = walk_entry_cells.get(cell, -1)
		if index == -1:
			return true
		if index >= 0:
			var street := street_crosswalks[index]
			return not _enters_crosswalk(from,to,street.center,street.axis,street.curb_distance) or _street_walk_green(street)
	# Street crossing zones include both curb boundaries and the full width
	# accepted by _enters_crosswalk. Ignore height, as that test does.
	var low_x := minf(from.x, to.x)
	var high_x := maxf(from.x, to.x)
	var low_z := minf(from.z, to.z)
	var high_z := maxf(from.z, to.z)
	for i in street_walk_limits.size():
		var limits := street_walk_limits[i]
		if high_x < limits.x - .001 or low_x > limits.z + .001 \
				or high_z < limits.y - .001 or low_z > limits.w + .001:
			continue
		var zebra := street_crosswalks[i]
		if _enters_crosswalk(from,to,zebra.center,zebra.axis,zebra.curb_distance) and not _street_walk_green(zebra):
			return false
	for i in range(0, closed.size(), 2):
		if _enters_crosswalk(from, to, closed[i], closed[i + 1], 8.7):
			return false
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
	return occupied_rail_clearance(pos, heading, reach, occupied_rail_crossings(rail_bodies))

func occupied_rail_crossings(rail_bodies: Array[AABB]) -> Array[Dictionary]:
	var occupied: Array[Dictionary] = []
	if rail_bodies.is_empty():
		return occupied
	for crossing in tram_crossings:
		var track_zone: AABB = crossing.track_zone
		for body in rail_bodies:
			if track_zone.intersects(body):
				occupied.append(crossing)
				break
	return occupied

func occupied_rail_clearance(pos: Vector3, heading: Vector3, reach: float, occupied: Array[Dictionary]) -> float:
	var nearest := INF
	for crossing in occupied:
		var across: Vector3 = crossing.across
		var tangent: Vector3 = crossing.tangent
		if absf(heading.dot(across)) <= absf(heading.dot(tangent)):
			continue
		nearest = minf(nearest, _line_clearance(pos, heading, reach, crossing.center, across, SIDE_LINE, 4.85))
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
