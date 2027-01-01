extends Node3D

const Articulation := preload("res://scripts/tram_articulation.gd")
const STATION_NAMES := ["Västra torget", "Lindparken", "Verkstadstorget", "Norra allén"]
const STATION_CENTRES := [Vector2(-201,35), Vector2(-365,35), Vector2(-370,-48), Vector2(-205,-48)]
const WEST := -420.0
const EAST := -150.0
const NORTH := -48.0
const SOUTH := 35.0
const RADIUS := 25.0
const LANE_OFFSET := 6.0
var stations: Array[Node3D] = []
var station_hands := MultiMesh.new()
var ground_platform_east := -INF
var ground_platform_gap := Vector2(-INF, INF)
var station_platform_bounds: Array[Rect2] = []
var road_cars: Array[Dictionary] = []
var platform_crossing_area: AABB
var platform_crossing_pairs: Array[AABB] = []
var platform_crossing_bounds: Array[AABB] = []
var platform_crossing_lanes: Array[Vector2] = []

const Mass := preload("res://vehicles/mass.gd")
const SERVICE_BRAKE := 75600.0 / Mass.TRAM_KG
const CAB_REACH := 2.98
var body_half_width := 1.25
var section_reaches: Array[Vector2] = [
	Vector2(CAB_REACH, 2.21), Vector2(2.21, 2.21), Vector2(2.21, CAB_REACH),
]
const ROLLING_SOUND := preload("res://audio/tram_rolling.wav")
const ROLLING_SOUND_RANGE := 30.0

const TRACK_OFFSET := 3.25
const PLATFORM_TRACK_SPACING := 5.6
const PLATFORM_START := -4.0
const PLATFORM_END := 19.0
const PLATFORM_INNER_X := 1.47
const PLATFORM_OUTER_X := 4.085
const PLATFORM_LENGTH := PLATFORM_END - PLATFORM_START
const PLATFORM_CROSSING_CENTER := -8.9
const PLATFORM_CROSSING_WIDTH := 1.95
const RAMP_START := PLATFORM_CROSSING_CENTER + PLATFORM_CROSSING_WIDTH * .5
const MEETING_STATIONS := [0, 2]
const STREET_MESH_STEP := .75
const LANE_HALF_WIDTH := 1.65
const CURVED_ROAD_TOP := -.023
const CURVED_WALK_TOP := .065
var street_axis := Curve3D.new()
const NO_FOOTPRINTS := []
const CURVED_STREET_CELL_SIZE := 8.0
var curved_street_east := -INF
var curved_road_footprints: Dictionary[Vector2i, Array] = {}
var curved_walk_footprints: Dictionary[Vector2i, Array] = {}
var track := Curve3D.new()
var return_track := Curve3D.new()
var return_sections: Array[Node3D] = []
var long_return_bogies: Array[Node3D] = []
var long_return_joints: Array[Node3D] = []
var long_return_door_pose: Callable
const FULL_LENGTH_HALF_SPAN := 15.4
const FULL_LENGTH_HALF_WIDTH := 1.325
const FULL_LENGTH_SECTION_HALF_LENGTHS := [5.05, 4.3, 5.05]
var return_axles: Array[Node3D] = []
var return_gangways: Array[MeshInstance3D] = []
var return_stops: Array[float] = []
var return_displays: Array[Label3D] = []
var return_distance := 0.0
var placed_return_distance := NAN
var return_velocity := 0.0
var return_stop := 0
var return_waiting := true
var return_door_opening := 0.0
var return_wait_seconds := 0.0
var sections: Array[Node3D] = []
var long_return_indicators: Array[RefCounted] = []
var short_model_stops: Array[float] = []
var main_cab_controls: Dictionary = {}
var return_cab_controls: Dictionary = {}
var long_main_bogies: Array[Node3D] = []
var long_main_joints: Array[Node3D] = []
var long_main_door_pose: Callable
var long_main_passenger_path: Callable
var section_axles: Array[Node3D] = []
var cab_indicators: Array[RefCounted] = []
var gangways: Array[MeshInstance3D] = []
var gangway_contour := _gangway_profile()
var gangway_indices := PackedInt32Array()
var gangway_floor_finish := StandardMaterial3D.new()
var bellows_finish := StandardMaterial3D.new()
const CAR_SPACING := 4.83
var boarding_steps: Array[Node3D] = []
var platform_door_leaves: Array[Node3D] = []
var return_door_leaves: Array[Node3D] = []
var return_boarding_steps: Array[Node3D] = []
var interior_displays: Array[Label3D] = []
var next_stop_display: Label3D
var rear_display: Label3D
var front_display: Label3D
var ramp_starts: Array[float] = []
var stops: Array[float] = []
var platform_riders: Array[Node3D] = []
var onboard_rider: Node3D
var exchange_finished := false
var next_stop := 1
var distance := 0.0
var velocity := 0.0
var door_chime := AudioStreamPlayer3D.new()
var return_door_chime: AudioStreamPlayer3D
var return_door_warned := false
var brake_sound: AudioStreamPlayer3D
var return_brake_sound: AudioStreamPlayer3D
var brake_armed := PackedByteArray([0, 0])
var rolling_sound: AudioStreamPlayer3D
var return_rolling_sound: AudioStreamPlayer3D
const STOP_DURATION := 6.0
const DOOR_TRAVEL_TIME := 0.85
const DOOR_WARNING_TIME := DOOR_TRAVEL_TIME + .55
const RETURN_DEPARTURE_DWELL := 2.0
const RETURN_DOOR_CLOSED_LEAD := .3
var dwell := STOP_DURATION

func beam(a: Vector3, b: Vector3, width: float, height: float, color: Color, mount: Node3D = self) -> void:
	var piece = get_parent()._make_box("Track", Vector3(width,height,a.distance_to(b)+.015), (a+b)/2, color,false,mount)
	piece.look_at(mount.to_global(b))

func _fit_stop_display_frame(world: Node3D, label: Label3D, width: float, height: float) -> void:
	var frame := Node3D.new()
	frame.name = "Stop display housing"
	label.get_parent().add_child(frame, true)
	frame.transform = label.transform
	var shell := Color("#48575d")
	var bezel := Color("#273237")
	world._make_box("Display rear housing", Vector3(width + .054, height + .052,.062),
		Vector3(0,0,-.041), shell, false, frame)
	world._make_box("Recessed display face",Vector3(width,height,.012),Vector3(0,0,-.014),
		Color("#132023"),false,frame)
	for side in [-1,1]:
		world._make_box("Display horizontal bezel",Vector3(width + .043,.020,.023),
			Vector3(0,side*(height*.5+.010),-.008),bezel,false,frame)
		world._make_box("Display end cap",Vector3(.023,height,.028),
			Vector3(side*(width*.5+.011),0,-.008),bezel,false,frame)
		for y in [-height*.30,height*.30]:
			world._make_box("Display end cap screw",Vector3(.006,.006,.003),
				Vector3(side*(width*.5+.011),y,.008),Color("#849498"),false,frame)

func sign_at(parent: Node3D, words: String, at: Vector3, angle: float, scale_factor: float) -> Label3D:
	var label := Label3D.new()
	label.text = words
	label.position = at
	label.rotation.y = angle
	label.pixel_size = scale_factor
	label.font_size = 42
	label.outline_size = 4
	parent.add_child(label)
	return label

func _door_window(side: int, direction: int, leaf: Node3D) -> void:
	# The two leaves form a split oval when the doors meet.
	var vertices := PackedVector3Array()
	var centre := Vector3(side*.048,.20,-direction*.225)
	for point in 16:
		var a := PI*point/16.0
		var b := PI*(point+1)/16.0
		vertices.append(centre)
		vertices.append(centre+Vector3(0,.55*cos(a),direction*.405*sin(a)))
		vertices.append(centre+Vector3(0,.55*cos(b),direction*.405*sin(b)))
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	var normals := PackedVector3Array()
	normals.resize(vertices.size())
	normals.fill(Vector3.RIGHT*side)
	arrays[Mesh.ARRAY_NORMAL] = normals
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	var window := MeshInstance3D.new()
	window.mesh = mesh
	var tint := StandardMaterial3D.new()
	tint.albedo_color = Color("#29404a")
	tint.roughness = .21
	tint.metallic = .24
	tint.cull_mode = BaseMaterial3D.CULL_DISABLED
	window.material_override = tint
	leaf.add_child(window)

func _build_track() -> void:
	var corners := PackedVector3Array()
	var outer_corners := PackedVector3Array()
	for corner in [
		[Vector2(WEST+RADIUS,SOUTH-RADIUS),PI/2],
		[Vector2(WEST+RADIUS,NORTH+RADIUS),PI],
		[Vector2(EAST-RADIUS,NORTH+RADIUS),PI*1.5],
		[Vector2(EAST-RADIUS,SOUTH-RADIUS),0.0]
	]:
		var centre: Vector2 = corner[0]
		for i in 25:
			var angle: float = corner[1] + PI*.5*i/24
			var radial := Vector3(cos(angle),0,sin(angle))
			var origin := Vector3(centre.x,.04,centre.y)
			corners.append(origin + radial * RADIUS)
			outer_corners.append(origin + radial * (RADIUS + TRACK_OFFSET))
	var start := Vector3(STATION_CENTRES[0].x,.04,SOUTH)
	street_axis.add_point(start)
	track.add_point(start + Vector3.BACK * TRACK_OFFSET)
	for i in corners.size():
		street_axis.add_point(corners[i])
		track.add_point(outer_corners[i])
	street_axis.add_point(start)
	track.add_point(start + Vector3.BACK * TRACK_OFFSET)
	# The inner track makes room for the island platforms without moving the road lanes.
	var length := street_axis.get_baked_length()
	var count := ceili(length/.75)
	for i in range(count+1):
		var pose := _track_pose(length*(count-i)/count,street_axis)
		var shift := 0.0
		var horizontal := Vector2(pose.origin.x, pose.origin.z)
		for stop: Vector2 in STATION_CENTRES:
			var separation := horizontal.distance_to(stop)
			var taper := smoothstep(PLATFORM_END + 1.0, PLATFORM_END + 14.0, separation)
			shift = maxf(shift, (PLATFORM_TRACK_SPACING - TRACK_OFFSET) * (1.0 - taper))
		var horizontal_corner := minf(horizontal.x-WEST, EAST-horizontal.x)
		var vertical_corner := minf(horizontal.y-NORTH, SOUTH-horizontal.y)
		var curve_shift := 2.25 * (1.0 - smoothstep(RADIUS, RADIUS + 12.0, maxf(horizontal_corner, vertical_corner)))
		shift = maxf(shift, maxf(.75, curve_shift))
		return_track.add_point(pose.origin + pose.basis.x * shift)

func _track_pose(offset: float, route: Curve3D = track) -> Transform3D:
	var length := route.get_baked_length()
	var here := route.sample_baked(fposmod(offset,length))
	var ahead := route.sample_baked(fposmod(offset+.2,length))
	return Transform3D(Basis.looking_at(here.direction_to(ahead)),here)

func crossing_centers() -> Array[Vector3]:
	return [Vector3(WEST,0,0),Vector3(EAST,0,0),Vector3(-330,0,NORTH),Vector3(-240,0,NORTH),
		Vector3(-330,0,SOUTH),Vector3(-240,0,SOUTH)]

const CROSSING_ROAD_WIDTH := 9.6
const CROSSING_SPAN := 16.8
const CROSSING_ASPHALT_TOP := .028
const CROSSING_ROAD_TOP := -.017
const CROSSING_RAMP_LENGTH := 1.15

func _cross_street(p: Vector3) -> bool:
	for center in crossing_centers():
		var road_axis := Vector3.RIGHT if is_zero_approx(center.z) else Vector3.BACK
		var offset := p - center
		if absf(offset.dot(road_axis)) < CROSSING_SPAN * .5 \
				and absf(offset.dot(road_axis.cross(Vector3.UP))) < CROSSING_ROAD_WIDTH * .5:
			return true
	return false

func _build_crossing_asphalt() -> void:
	var world := get_parent()
	for center in crossing_centers():
		var spans_x := is_zero_approx(center.z)
		var size := Vector3(CROSSING_SPAN if spans_x else CROSSING_ROAD_WIDTH, .06,
			CROSSING_ROAD_WIDTH if spans_x else CROSSING_SPAN)
		var paving: MeshInstance3D = world._make_driving_surface("Tram crossing asphalt", size,
			center + Vector3.UP * (CROSSING_ASPHALT_TOP - size.y * .5), Color.WHITE, false, self)
		var approach := CROSSING_SPAN * .5
		var flat := approach - CROSSING_RAMP_LENGTH
		var bands := [-approach, -flat, flat, approach]
		var road_axis := Vector3.RIGHT if spans_x else Vector3.BACK
		var across := road_axis.cross(Vector3.UP) * (CROSSING_ROAD_WIDTH * .5)
		var surface := SurfaceTool.new()
		surface.begin(Mesh.PRIMITIVE_TRIANGLES)
		for index in bands.size()-1:
			var start := road_axis * float(bands[index])
			var end := road_axis * float(bands[index+1])
			start.y = crossing_grade(absf(bands[index])) - paving.position.y
			end.y = crossing_grade(absf(bands[index+1])) - paving.position.y
			for corner in [start-across, end-across, start+across, start+across, end-across, end+across]:
				surface.add_vertex(corner)
		surface.generate_normals()
		paving.mesh = surface.commit()
		paving.material_override = world.road_finish
		paving.name = "Tram crossing asphalt %s %s" % [int(center.x), int(center.z)]

func crossing_grade(distance_from_center: float) -> float:
	var edge := CROSSING_SPAN * .5
	var climb := clampf((edge - distance_from_center) / CROSSING_RAMP_LENGTH, 0, 1)
	return lerpf(CROSSING_ROAD_TOP, CROSSING_ASPHALT_TOP, climb)

func crossing_surface_height(point: Vector3) -> float:
	for center in crossing_centers():
		var road_axis := Vector3.RIGHT if is_zero_approx(center.z) else Vector3.BACK
		var offset := point - center
		var along := absf(offset.dot(road_axis))
		if along <= CROSSING_SPAN * .5 and absf(offset.dot(road_axis.cross(Vector3.UP))) <= CROSSING_ROAD_WIDTH * .5:
			return crossing_grade(along)
	return CROSSING_ASPHALT_TOP

func _near_platform(point: Vector3) -> bool:
	for stop: Vector2 in STATION_CENTRES:
		if absf(point.x-stop.x) < 18.0 and absf(point.z-stop.y) < TRACK_OFFSET + 1.0:
			return true
	return false

func _rail_batch(label: String, transforms: Array[Transform3D], finish: Material) -> void:
	var box := BoxMesh.new()
	box.size = Vector3.ONE
	box.material = finish
	_track_mesh_batch(label, transforms, box)

func _track_mesh_batch(label: String, transforms: Array[Transform3D], mesh: Mesh) -> void:
	# Local batches let the compatibility renderer select lights near each stretch.
	var cells := {}
	for pose in transforms:
		var cell := Vector2i(floori(pose.origin.x/24), floori(pose.origin.z/24))
		if not cells.has(cell): cells[cell] = []
		cells[cell].append(pose)
	for poses: Array in cells.values():
		var batch := MultiMesh.new()
		batch.transform_format = MultiMesh.TRANSFORM_3D
		batch.mesh = mesh
		batch.instance_count = poses.size()
		for i in poses.size(): batch.set_instance_transform(i,poses[i])
		var model := MultiMeshInstance3D.new()
		model.name = label
		model.multimesh = batch
		add_child(model,true)

func _build_curved_road_connections() -> void:
	var world := get_parent()
	var street_length := street_axis.get_baked_length()
	var steps := ceili(street_length / STREET_MESH_STEP)
	var sidewalk_edges: Array[Rect2] = []
	for mesh: MeshInstance3D in world.find_children("*", "MeshInstance3D", true, false):
		if mesh.material_override != world.sidewalk_finish:
			continue
		var bounds := mesh.global_transform * mesh.get_aabb()
		if bounds.end.y > CURVED_ROAD_TOP:
			sidewalk_edges.append(Rect2(Vector2(bounds.position.x, bounds.position.z),
				Vector2(bounds.size.x, bounds.size.z)))
	# Keep the grass median edge fixed and carry the outer shoulder to the curb.
	var shoulder: float = world.TRAM_AVENUE_HALF - LANE_OFFSET - .025
	# Chunk by position so each camera only submits nearby asphalt.
	const CHUNK_SIZE := 32.0
	var surfaces: Dictionary[Vector2i, SurfaceTool] = {}
	for travel in [-1, 1]:
		for i in steps:
			var start := _carriageway_pose(street_length * i / steps, travel)
			var finish := _carriageway_pose(street_length * (i+1) / steps, travel)
			var heading := start.basis.z
			var on_curve := absf(heading.x) > .001 and absf(heading.z) > .001
			if not on_curve and world._surface_height(start.origin.x, start.origin.z) > -.10 \
					and world._surface_height(finish.origin.x, finish.origin.z) > -.10:
				continue
			var corners := PackedVector2Array()
			for corner in [start.origin - start.basis.x * LANE_HALF_WIDTH, start.origin + start.basis.x * shoulder,
					finish.origin + finish.basis.x * shoulder, finish.origin - finish.basis.x * LANE_HALF_WIDTH]:
				corners.append(Vector2(corner.x, corner.z))
			var bounds := Rect2(corners[0], Vector2.ZERO)
			for corner in corners:
				bounds = bounds.expand(corner)
			var pieces: Array[PackedVector2Array] = [corners]
			for sidewalk in sidewalk_edges:
				if not bounds.intersects(sidewalk):
					continue
				var clip := PackedVector2Array([sidewalk.position, Vector2(sidewalk.end.x, sidewalk.position.y),
					sidewalk.end, Vector2(sidewalk.position.x, sidewalk.end.y)])
				var remaining: Array[PackedVector2Array] = []
				for piece in pieces:
					remaining.append_array(Geometry2D.clip_polygons(piece, clip))
				pieces = remaining
			var cell := Vector2i((bounds.get_center() / CHUNK_SIZE).floor())
			for piece in pieces:
				var indices := Geometry2D.triangulate_polygon(piece)
				if indices.is_empty():
					continue
				_index_curved_footprint(curved_road_footprints, piece)
				if not surfaces.has(cell):
					var batch := SurfaceTool.new()
					batch.begin(Mesh.PRIMITIVE_TRIANGLES)
					surfaces[cell] = batch
				var surface := surfaces[cell]
				for index in indices:
					var point := piece[index]
					surface.set_normal(Vector3.UP)
					surface.set_uv(point * .2)
					surface.add_vertex(Vector3(point.x, CURVED_ROAD_TOP, point.y))
	for surface in surfaces.values():
		var connector := MeshInstance3D.new()
		connector.name = "Curved avenue road connection"
		connector.mesh = surface.commit()
		connector.material_override = world.road_finish
		add_child(connector, true)


func _build_curved_lane_markings() -> void:
	var world := get_parent()
	const DASH_LENGTH := 1.0
	const DASH_WIDTH := .13
	const DASH_SPACING := 3.0
	var shoulder: float = world.TRAM_AVENUE_HALF - LANE_OFFSET
	var paint: Array[Transform3D] = []
	for index in floori(street_axis.get_baked_length() / DASH_SPACING):
		var distance := (index + .5) * DASH_SPACING
		var axis := _track_pose(distance, street_axis)
		# Straight sections already have their own markings and junction gaps.
		if absf(axis.basis.z.x) < .07 or absf(axis.basis.z.z) < .07:
			continue
		for travel in [-1, 1]:
			var lane := _carriageway_pose(distance, travel)
			for edge in [-1, 1]:
				var lateral := shoulder - .30 if edge > 0 else .30 - LANE_HALF_WIDTH
				var center := lane.origin + lane.basis.x * lateral
				var top: float = world._surface_height(center.x, center.z)
				if top < CURVED_ROAD_TOP - .001 or top >= CURVED_WALK_TOP - .001:
					continue
				var fits := true
				for along in [-.5, 0.0, .5]:
					for across in [-.5, .5]:
						var point: Vector3 = center + lane.basis.z * (along * DASH_LENGTH) + lane.basis.x * (across * DASH_WIDTH)
						if absf(world._surface_height(point.x, point.z) - top) > .004:
							fits = false
				if fits:
					center.y = top + .008
					paint.append(Transform3D(lane.basis, center))
	var dash := PlaneMesh.new()
	dash.size = Vector2(DASH_WIDTH, DASH_LENGTH)
	dash.material = world.marking_finish
	world._batch_world_mesh("Tram bend edge paint", paint, dash)


func _build_straight_median_markings() -> void:
	var world := get_parent()
	const HALF_DASH_LENGTH := .5
	const DASH_SPACING := 3.0
	const MEDIAN_EDGE := LANE_OFFSET - LANE_HALF_WIDTH + .30
	var gaps: Array[Vector2] = []
	for crossing in crossing_centers():
		gaps.append(Vector2(street_axis.get_closest_offset(crossing), CROSSING_ROAD_WIDTH * .5 + 1.0))
		var heading := -_track_pose(track.get_closest_offset(crossing)).basis.z
		var zebra: Vector3 = crossing + heading * world.street_signals.ZEBRA_OFFSET
		gaps.append(Vector2(street_axis.get_closest_offset(zebra), 1.15))
	for station in stations:
		var crossing := station.to_global(Vector3(0, 0, PLATFORM_CROSSING_CENTER))
		gaps.append(Vector2(street_axis.get_closest_offset(crossing), PLATFORM_CROSSING_WIDTH * .5 + .75))
	var paint: Array[Transform3D] = []
	var length := street_axis.get_baked_length()
	for index in floori(length / DASH_SPACING):
		var distance := (index + .5) * DASH_SPACING
		var axis := _track_pose(distance, street_axis)
		if minf(absf(axis.basis.z.x), absf(axis.basis.z.z)) > .001:
			continue
		if gaps.any(func(gap: Vector2) -> bool:
			var separation := absf(distance - gap.x)
			return minf(separation, length - separation) <= gap.y + HALF_DASH_LENGTH):
			continue
		for side in [-1, 1]:
			var center: Vector3 = axis.origin + axis.basis.x * (side * MEDIAN_EDGE)
			var top: float = world._surface_height(center.x, center.z)
			if top < -.05 or top > .01:
				continue
			var fits := true
			for along in [-HALF_DASH_LENGTH, 0.0, HALF_DASH_LENGTH]:
				for across in [-.065, .065]:
					var point: Vector3 = center + axis.basis.z * along + axis.basis.x * across
					if absf(world._surface_height(point.x, point.z) - top) > .004:
						fits = false
			if not fits:
				continue
			center.y = top + .008
			paint.append(Transform3D(axis.basis, center))
	var dash := PlaneMesh.new()
	dash.size = Vector2(.13, HALF_DASH_LENGTH * 2.0)
	dash.material = world.marking_finish
	world._batch_world_mesh("Tram median edge paint", paint, dash)


func _build_curved_inner_sidewalks() -> void:
	var world := get_parent()
	var outer: float = RADIUS - world.TRAM_AVENUE_HALF
	var inner := outer - 2.8
	for corner in [
		[Vector2(WEST + RADIUS, SOUTH - RADIUS), PI * .5],
		[Vector2(WEST + RADIUS, NORTH + RADIUS), PI],
		[Vector2(EAST - RADIUS, NORTH + RADIUS), PI * 1.5],
		[Vector2(EAST - RADIUS, SOUTH - RADIUS), 0.0],
	]:
		var centre: Vector2 = corner[0]
		var surface := SurfaceTool.new()
		surface.begin(Mesh.PRIMITIVE_TRIANGLES)
		for segment in 24:
			var start := Vector2.from_angle(corner[1] + PI * segment / 48.0)
			var finish := Vector2.from_angle(corner[1] + PI * (segment + 1) / 48.0)
			var piece := PackedVector2Array([centre + start * inner, centre + start * outer,
				centre + finish * outer, centre + finish * inner])
			_index_curved_footprint(curved_walk_footprints, piece)
			for index in Geometry2D.triangulate_polygon(piece):
				var point := piece[index]
				surface.set_normal(Vector3.UP)
				surface.set_uv(point * .2)
				surface.add_vertex(Vector3(point.x, CURVED_WALK_TOP, point.y))
			for radius: float in [inner, outer]:
				var a := centre + start * radius
				var b := centre + finish * radius
				var wall: Array[Vector3] = [Vector3(a.x, CURVED_WALK_TOP, a.y),
					Vector3(b.x, CURVED_WALK_TOP, b.y), Vector3(a.x, -.055, a.y),
					Vector3(b.x, -.055, b.y)]
				var order := [0, 2, 1, 1, 2, 3] if radius == outer else [0, 1, 2, 1, 3, 2]
				var radial := (start + finish).normalized() * (1.0 if radius == outer else -1.0)
				for index in order:
					surface.set_normal(Vector3(radial.x, 0, radial.y))
					var point := wall[index]
					surface.set_uv(Vector2(point.x + point.z, point.y) * .2)
					surface.add_vertex(point)
		var walk := MeshInstance3D.new()
		walk.name = "Curved inner sidewalk"
		walk.mesh = surface.commit()
		walk.material_override = world.sidewalk_finish
		add_child(walk, true)


func inner_corner_lamp_site(site: Vector3) -> Vector3:
	var road_half: float = get_parent().TRAM_AVENUE_HALF
	for x in [WEST + RADIUS, EAST - RADIUS]:
		for z in [NORTH + RADIUS, SOUTH - RADIUS]:
			var radial := Vector2(site.x - x, site.z - z)
			if radial.x * (x - (WEST + EAST) * .5) <= 0 or radial.y * (z - (NORTH + SOUTH) * .5) <= 0:
				continue
			if radial.length() <= RADIUS - LANE_OFFSET - 2.0 or radial.length() >= RADIUS - LANE_OFFSET + 2.0:
				continue
			var foot := Vector2(x, z) + radial.normalized() * (RADIUS - road_half - 1.8)
			return Vector3(foot.x, site.y, foot.y)
	return site


func _index_curved_footprint(grid: Dictionary[Vector2i, Array], footprint: PackedVector2Array) -> void:
	var bounds := Rect2(footprint[0], Vector2.ZERO)
	for point in footprint:
		bounds = bounds.expand(point)
	var low := Vector2i((bounds.position / CURVED_STREET_CELL_SIZE).floor())
	var high := Vector2i((bounds.end / CURVED_STREET_CELL_SIZE).floor())
	# Include the entire final cell so points rounded onto its edge still
	# reach the polygon test. Both road and pavement contribute.
	curved_street_east = maxf(curved_street_east, (high.x + 1) * CURVED_STREET_CELL_SIZE)
	for x in range(low.x, high.x + 1):
		for z in range(low.y, high.y + 1):
			var cell := Vector2i(x, z)
			if not grid.has(cell):
				grid[cell] = []
			grid[cell].append(footprint)


func on_curved_walkway(point: Vector2) -> bool:
	var cell := Vector2i((point / CURVED_STREET_CELL_SIZE).floor())
	return _inside_curved_walk(point, cell)


func _inside_curved_walk(point: Vector2, cell: Vector2i) -> bool:
	for footprint: PackedVector2Array in curved_walk_footprints.get(cell, NO_FOOTPRINTS):
		if Geometry2D.is_point_in_polygon(point, footprint):
			return true
	return false


func curved_street_height(point: Vector2, height: float) -> float:
	if not height < CURVED_WALK_TOP:
		return height
	var cell := Vector2i((point / CURVED_STREET_CELL_SIZE).floor())
	if _inside_curved_walk(point, cell):
		return CURVED_WALK_TOP
	if height < CURVED_ROAD_TOP:
		for footprint: PackedVector2Array in curved_road_footprints.get(cell, NO_FOOTPRINTS):
			if Geometry2D.is_point_in_polygon(point, footprint):
				return CURVED_ROAD_TOP
	return height


func _build_grass_reservation() -> void:
	const CHUNK_SIZE := 32
	# Share the sampling and edge with the inner boundary of both asphalt strips.
	var length := street_axis.get_baked_length()
	var segments := ceili(length / STREET_MESH_STEP)
	var half_width := LANE_OFFSET - LANE_HALF_WIDTH
	for first in range(0, segments, CHUNK_SIZE):
		var surface := SurfaceTool.new()
		surface.begin(Mesh.PRIMITIVE_TRIANGLES)
		for i in range(first, mini(first + CHUNK_SIZE, segments)):
			var start := _track_pose(length * i / segments, street_axis)
			var finish := _track_pose(length * (i + 1) / segments, street_axis)
			var a := start.origin - start.basis.x * half_width
			var b := start.origin + start.basis.x * half_width
			var c := finish.origin - finish.basis.x * half_width
			var d := finish.origin + finish.basis.x * half_width
			for corner in [a, c, b, b, c, d]:
				surface.set_normal(Vector3.UP)
				surface.set_uv(Vector2(corner.x, corner.z) * .2)
				surface.add_vertex(Vector3(corner.x, .008, corner.z))
		var grass := MeshInstance3D.new()
		grass.name = "Grass reservation"
		grass.mesh = surface.commit()
		grass.material_override = get_parent().soil_finish
		grass.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(grass, true)


func _build_trackbed() -> void:
	var world := get_parent()
	var porcelain: StandardMaterial3D = world._material(Color("#d4ceba"), .46)
	var arms: Array[Transform3D] = []
	var footings: Array[Transform3D] = []
	var anchors: Array[Transform3D] = []
	var insulators: Array[Transform3D] = []
	var length := track.get_baked_length()
	_build_grass_reservation()
	var wires: Array[Transform3D] = []
	var count := ceili(length/1.1)
	for i in count:
		var from := track.sample_baked(length*i/count)
		var to := track.sample_baked(length*(i+1)/count)
		var heading := Basis.looking_at(from.direction_to(to))
		var mid := (from+to)*.5
		var span := from.distance_to(to)+.055
		wires.append(Transform3D(heading.scaled_local(Vector3(.027,.03,span)),mid+Vector3.UP*4.2))
		if i%19==0 and not _cross_street(mid):
			var pole := mid + heading.x * 1.62
			# Leave this signal mast and its cabinet clear of the wire supports.
			if Vector2(pole.x, pole.z).distance_squared_to(Vector2(-230.0, -49.625)) < .25:
				mid.x += 2.0
				pole.x += 2.0
			if _near_platform(pole):
				continue
			get_parent()._make_roadside_solid("Contact mast", Vector3(.11, 4.79, .11),
				pole + Vector3.UP * 2.31, Color("#698076"), false, self)
			arms.append(Transform3D(Basis.from_scale(Vector3(.24, .055, .24)), pole + Vector3.UP * .01))
			footings.append(Transform3D(Basis.from_scale(Vector3(.31, .125, .31)), pole - Vector3.UP * .08))
			for bolt_x in [-.086, .086]:
				for bolt_z in [-.086, .086]:
					anchors.append(Transform3D(Basis.from_scale(Vector3(.027, .019, .027)),
						pole + Vector3(bolt_x, .044, bolt_z)))
			var return_wire := return_track.get_closest_point(Vector3(pole.x, .04, pole.z)) + Vector3.UP * 4.24
			var arm_top := pole + Vector3.UP * 4.39
			arms.append(_contact_arm(return_wire, arm_top, .07, .06))
			arms.append(_contact_arm(arm_top, mid + Vector3.UP * 4.24, .07, .06))
			get_parent()._make_box("Contact wire hanger", Vector3(.035, .049, .035),
				mid + Vector3.UP * 4.2425, Color("#54635f"), false, self)
			beam(mid + Vector3.UP * 4.207 - heading.z * .061,
				mid + Vector3.UP * 4.207 + heading.z * .061, .048, .030, Color("#54635f"))
			arms.append(_contact_arm(pole + Vector3.UP * 4.65,
				mid - heading.x * .38 + Vector3.UP * 4.28, .035, .032))
			var insulator := mid - heading.x * .21 + Vector3.UP * 4.26
			var arm_axis := (heading.x * 1.57 - Vector3.UP * .15).normalized()
			insulators.append(Transform3D(Basis(Quaternion(Vector3.UP, arm_axis)), insulator))
	_rail_batch("Contact mast arms and plates", arms, world._material(Color("#66746f")))
	_rail_batch("Contact mast footings", footings, world._material(Color("#969288")))
	_rail_batch("Contact mast anchors", anchors, world._material(Color("#a0a7a4")))
	_track_mesh_batch("Contact porcelain insulators", insulators, _contact_insulator_mesh(porcelain))
	_build_rail_profiles(track, length, count)
	var return_length := return_track.get_baked_length()
	var return_count := ceili(return_length/1.1)
	_build_rail_profiles(return_track, return_length, return_count)
	for i in return_count:
		var from := return_track.sample_baked(return_length*i/return_count)
		var to := return_track.sample_baked(return_length*(i+1)/return_count)
		var heading := Basis.looking_at(from.direction_to(to))
		var span := from.distance_to(to)+.055
		wires.append(Transform3D(heading.scaled_local(Vector3(.027,.03,span)), (from+to)*.5+Vector3.UP*4.2))
	_rail_batch("Contact wire", wires, world._material(Color("#464e4c")))

func _contact_insulator_mesh(finish: Material) -> ArrayMesh:
	var core := CylinderMesh.new()
	core.top_radius = .048
	core.bottom_radius = .048
	core.height = .170
	core.radial_segments = 10
	core.rings = 0
	var fin := CylinderMesh.new()
	fin.top_radius = .067
	fin.bottom_radius = .067
	fin.height = .022
	fin.radial_segments = 10
	fin.rings = 0
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	surface.set_material(finish)
	surface.append_from(core, 0, Transform3D.IDENTITY)
	for offset in [-.049, 0.0, .049]:
		surface.append_from(fin, 0, Transform3D(Basis.IDENTITY, Vector3(0, offset, 0)))
	return surface.commit()

func _contact_arm(from: Vector3, to: Vector3, width: float, height: float) -> Transform3D:
	var size := Vector3(width, height, from.distance_to(to) + .015)
	return Transform3D(Basis.looking_at(from.direction_to(to)).scaled_local(size), (from + to) * .5)

func _build_rail_profiles(route: Curve3D, length: float, count: int) -> void:
	const CHUNK_SIZE := 22
	var world := get_parent()
	var profiles := [
		_rail_section(.674, .766, -.0275, .0165),
		_rail_section(.718, .764, .0155, .0275),
		_rail_section(.6765, .6935, .0155, .0245),
	]
	var finishes := [
		world._material(Color("#56646a")),
		world._material(Color("#a9b3b8"), .34),
		world._material(Color("#77848a"), .56),
	]
	var sections: Array[Transform3D] = []
	for i in count:
		var offset := length * i / count
		var before := route.sample_baked(fposmod(offset - .20, length))
		var after := route.sample_baked(fposmod(offset + .20, length))
		sections.append(Transform3D(Basis.looking_at(before.direction_to(after)), route.sample_baked(offset)))
	for start in range(0, count, CHUNK_SIZE):
		var mesh := ArrayMesh.new()
		for part in profiles.size():
			var surface := SurfaceTool.new()
			surface.begin(Mesh.PRIMITIVE_TRIANGLES)
			surface.set_material(finishes[part])
			surface.set_smooth_group(-1)
			for i in range(start, mini(start + CHUNK_SIZE, count)):
				var from := sections[i]
				var to := sections[(i + 1) % count]
				for profile: PackedVector3Array in profiles[part]:
					for edge in 3:
						var a := from * profile[edge]
						var b := from * profile[edge + 1]
						var c := to * profile[edge + 1]
						var d := to * profile[edge]
						for vertex in [a, c, b, a, d, c]:
							surface.add_vertex(vertex)
			surface.generate_normals()
			surface.commit(mesh)
		var model := MeshInstance3D.new()
		model.name = "Grooved street rails"
		model.mesh = mesh
		add_child(model, true)

func _rail_section(inner: float, outer: float, bottom: float, top: float) -> Array[PackedVector3Array]:
	return [
		PackedVector3Array([Vector3(inner, bottom, 0), Vector3(inner, top, 0),
			Vector3(outer, top, 0), Vector3(outer, bottom, 0)]),
		PackedVector3Array([Vector3(-outer, bottom, 0), Vector3(-outer, top, 0),
			Vector3(-inner, top, 0), Vector3(-inner, bottom, 0)]),
	]

# All four clocks share the same four moving hands. Each pair faces its own approach.
func set_station_clocks(hour_angle: float, minute_angle: float) -> void:
	if station_hands.instance_count == 0:
		return
	for face in 2:
		var facing := Basis(Vector3.UP, face * PI)
		for hand in 2:
			var size := Vector3(.034, .196, .005) if hand == 0 else Vector3(.023, .294, .005)
			var direction := facing * Basis(Vector3.BACK, hour_angle if hand == 0 else minute_angle)
			var centre := direction * Vector3(0, size.y * .5, .084 + .009 * hand)
			station_hands.set_instance_transform(face * 2 + hand, Transform3D(direction * Basis.from_scale(size), centre))

func _platform_box_pattern(size: Vector3, finish: Material, positions: PackedVector3Array) -> MultiMesh:
	var box := BoxMesh.new()
	box.size = size
	box.material = finish
	var pattern := MultiMesh.new()
	pattern.transform_format = MultiMesh.TRANSFORM_3D
	pattern.mesh = box
	pattern.instance_count = positions.size()
	for i in positions.size():
		pattern.set_instance_transform(i, Transform3D(Basis.IDENTITY, positions[i]))
	return pattern

func _ready() -> void:
	var world := get_parent()
	_build_track()
	_build_curved_road_connections()
	_build_curved_inner_sidewalks()
	_build_curved_lane_markings()
	_build_trackbed()
	_build_crossing_asphalt()
	var length := street_axis.get_baked_length()
	var roof_finish: ShaderMaterial = world._noise_material(Color("#475963"), Color("#536772"), 3.2, .13)
	roof_finish.set_shader_parameter("roof_surface", true)
	world.ground_finishes.append(roof_finish)
	var platform_finish: ShaderMaterial = world._noise_material(Color("#a8a295"), Color("#d0c8b7"), 5.5, .20)
	platform_finish.set_shader_parameter("roof_surface", true)
	platform_finish.set_shader_parameter("snow_retention", .72)
	world.ground_finishes.append(platform_finish)
	var shelter_glass := StandardMaterial3D.new()
	var drain_finish: StandardMaterial3D = world._material(Color("#40535c"), .58)
	shelter_glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	shelter_glass.albedo_color = Color(.64,.82,.84,.22)
	shelter_glass.roughness = .20
	var studs := CylinderMesh.new()
	studs.top_radius = .017
	studs.bottom_radius = .025
	studs.height = .012
	studs.radial_segments = 8
	studs.rings = 0
	# The strip covers the entire underside of each stud.
	studs.cap_bottom = false
	studs.material = world._material(Color("#ffdc52"), .59)
	var tactile_pattern := MultiMesh.new()
	tactile_pattern.transform_format = MultiMesh.TRANSFORM_3D
	tactile_pattern.mesh = studs
	const STUD_PITCH := .09
	const STUD_PAIRS := int((PLATFORM_LENGTH - .28) / STUD_PITCH)
	var first_stud := PLATFORM_START + .22
	var warning := ShaderMaterial.new()
	warning.shader = preload("res://environment/tram_warning.gdshader")
	warning.set_shader_parameter("grit", preload("res://art/surfaces/mineral.png"))
	warning.set_shader_parameter("grain_normal", preload("res://art/surfaces/fine_grain_normal.png"))
	warning.set_shader_parameter("grain_roughness", preload("res://art/surfaces/fine_grain_rm.png"))
	warning.set_shader_parameter("first_stud", first_stud - (PLATFORM_START + PLATFORM_END) * .5)
	warning.set_shader_parameter("pitch", STUD_PITCH)
	tactile_pattern.instance_count = STUD_PAIRS * 2
	for i in STUD_PAIRS:
		for row in 2:
			var at := Vector3(1.65 + row * .08, .314, first_stud + i * STUD_PITCH)
			tactile_pattern.set_instance_transform(i * 2 + row, Transform3D(Basis.IDENTITY, at))
	var seam_positions := PackedVector3Array()
	for seam in range(-4, 5):
		seam_positions.append(Vector3(3, 2.763, .52 * seam))
	var seams := _platform_box_pattern(Vector3(2.03, .022, .031), world._material(Color("#687981")), seam_positions)
	var timber := ShaderMaterial.new()
	timber.shader = preload("res://environment/tram_timber.gdshader")
	timber.set_shader_parameter("grain", preload("res://art/surfaces/wood.png"))
	var boards := PackedVector3Array()
	var fastener_positions := PackedVector3Array()
	for slat in 3:
		var centre := Vector3(3.72, .962 + .098 * slat, 0)
		boards.append(centre)
		for z in [-.9, .9]:
			fastener_positions.append(centre + Vector3(-.034, 0, z))
	var backrest := _platform_box_pattern(Vector3(.067, .083, 2.5), timber, boards)
	var fasteners := _platform_box_pattern(Vector3(.008, .018, .018), world._material(Color("#b4bcbf")), fastener_positions)
	var hand_mesh := BoxMesh.new()
	hand_mesh.material = world._material(Color("#131c20"))
	station_hands.transform_format = MultiMesh.TRANSFORM_3D
	station_hands.mesh = hand_mesh
	station_hands.instance_count = 4
	station_hands.custom_aabb = AABB(Vector3(-.31, -.31, -.10), Vector3(.62, .62, .20))
	set_station_clocks(world.school_hour_hand.rotation.z, world.school_minute_hand.rotation.z)
	var bench := preload("res://environment/tram_bench_seat.glb").instantiate()
	var seat_mesh := (bench.find_child("Slatted seat", true, false) as MeshInstance3D).mesh
	var frame_mesh := (bench.find_child("Bench frame", true, false) as MeshInstance3D).mesh
	var coating := frame_mesh.surface_get_material(0) as StandardMaterial3D
	# The closed frame has its own UV islands. Sample the coating directly.
	coating.cull_mode = BaseMaterial3D.CULL_BACK
	coating.uv1_scale = Vector3(3, 3, 1)
	coating.normal_enabled = true
	coating.normal_texture = preload("res://art/surfaces/fine_grain_normal.png")
	coating.roughness_texture = preload("res://art/surfaces/fine_grain_rm.png")
	coating.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_GREEN
	bench.free()
	for i in STATION_CENTRES.size():
		var point: Vector2 = STATION_CENTRES[i]
		var offset := track.get_closest_offset(Vector3(point.x,.04,point.y)) if i>0 else 0.0
		stops.append(offset)
		var station := Node3D.new()
		add_child(station)
		stations.append(station)
		station.position = track.sample_baked(offset)
		station.look_at(track.sample_baked(offset+.2))
		# Only a level platform can reject an X/Z point independently of its height.
		var bounds := Rect2()
		if station.global_basis.y == Vector3.UP:
			var footprint := AABB(Vector3(PLATFORM_INNER_X, 0, RAMP_START),
				Vector3(PLATFORM_OUTER_X - PLATFORM_INNER_X, 0, PLATFORM_END - RAMP_START))
			var world_bounds := station.global_transform * footprint
			bounds = Rect2(Vector2(world_bounds.position.x, world_bounds.position.z),
				Vector2(world_bounds.size.x, world_bounds.size.z)).grow(.001)
		station_platform_bounds.append(bounds)
		# Walkers query at world Y = 0. Project the four footprint corners
		# along local up, including on platforms tilted with the track.
		var up := station.global_basis.y
		if absf(up.y) < .5:
			ground_platform_east = INF
			ground_platform_gap = Vector2.ZERO
		else:
			for x in [PLATFORM_INNER_X, PLATFORM_OUTER_X]:
				for z in [RAMP_START, PLATFORM_END]:
					var corner := station.to_global(Vector3(x, 0, z))
					var ground_x := corner.x - corner.y * up.x / up.y
					ground_platform_east = maxf(ground_platform_east, ground_x + .01)
					# Keep the central strip clear of every projected footprint.
					var ground_z := corner.z - corner.y * up.z / up.y
					if station.global_position.z < 0:
						ground_platform_gap.x = maxf(ground_platform_gap.x, ground_z + .01)
					else:
						ground_platform_gap.y = minf(ground_platform_gap.y, ground_z - .01)
		# Stops lie on the straight portions with space for all three cars.
		var platform_mid := (PLATFORM_START + PLATFORM_END) * .5
		var platform := world._make_box("Island platform", Vector3(2.55, .34, PLATFORM_LENGTH),
			Vector3(2.81, .12, platform_mid), Color.WHITE, false, station) as MeshInstance3D
		platform.material_override = platform_finish
		world._make_box("Tactile strip",Vector3(.18,.019,PLATFORM_LENGTH-.2),Vector3(1.69,.299,platform_mid),Color.WHITE,false,station,warning)
		world._make_box("Opposite tactile strip",Vector3(.18,.019,PLATFORM_LENGTH-.2),Vector3(3.92,.299,platform_mid),Color.WHITE,false,station,warning)
		var opposite_studs := MultiMeshInstance3D.new()
		opposite_studs.multimesh = tactile_pattern
		opposite_studs.position.x = 2.23
		opposite_studs.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		station.add_child(opposite_studs)
		var tactile_studs := MultiMeshInstance3D.new()
		tactile_studs.name = "Raised tactile warning studs"
		tactile_studs.multimesh = tactile_pattern
		tactile_studs.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		station.add_child(tactile_studs)
		for car_index in 3:
			var door_z := CAR_SPACING * car_index + .13
			for side in [-1,1]:
				var stripe := world._make_box("Boarding chevron %d %d" % [car_index, side],Vector3(.49,.014,.085),Vector3(2.13,.31,door_z+side*.13),Color("#ffdf57"),false,station) as MeshInstance3D
				stripe.rotation.y = -side*.59
				if i in MEETING_STATIONS:
					# Reversed cars line up at the same intervals with the door offset mirrored.
					var return_stripe := world._make_box("Return door chevron %d %d" % [car_index, side], Vector3(.49,.014,.085),
						Vector3(3.49,.31,door_z-.26+side*.13), Color("#ffdf57"), false, station) as MeshInstance3D
					return_stripe.rotation.y = side*.59
		var access := station.to_global(Vector3(0, 0, PLATFORM_CROSSING_CENTER))
		var median := street_axis.get_closest_point(access)
		var plaza := station.to_local(median)
		const WALK_TOP := .026
		const JOIN_TOLERANCE := .006
		# The concrete covers the grass up to the asphalt edges and stays below the rail heads.
		world._make_driving_surface("Platform median walkway",
			Vector3(2.0 * (LANE_OFFSET - LANE_HALF_WIDTH), .06, PLATFORM_CROSSING_WIDTH + JOIN_TOLERANCE),
			Vector3(plaza.x, WALK_TOP - station.position.y - .03, PLATFORM_CROSSING_CENTER + JOIN_TOLERANCE * .5),
			Color.WHITE, false, station).material_override = platform_finish
		var toe := station.to_global(Vector3(2.81,0,RAMP_START))
		var bottom: float = world._surface_height(toe.x,toe.z) - station.position.y
		ramp_starts.append(bottom)
		var rise := .29 - bottom
		var run := PLATFORM_START - RAMP_START
		var angle := -atan2(rise,run)
		var ramp := world._make_box("Platform access ramp",Vector3(2.55,.09,Vector2(run,rise).length()),Vector3(2.81,(bottom+.29)*.5,(RAMP_START+PLATFORM_START)*.5),Color("#c4bbaa"),false,station) as MeshInstance3D
		ramp.rotation.x = angle
		ramp.position -= ramp.basis.y*.045
		ramp.material_override = platform_finish
		# The level approach to the ramp crosses the tracks and the adjacent traffic lanes.
		var crossing_positions := PackedVector3Array()
		for stripe in range(-12,15):
			var paint_at := Vector3(2.81+stripe*.68,0,PLATFORM_CROSSING_CENTER)
			var street_at := station.to_global(paint_at)
			var road_offset := absf(street_at.z - point.y)
			if road_offset - .20 < LANE_OFFSET - LANE_HALF_WIDTH or road_offset + .20 > world.TRAM_AVENUE_HALF:
				continue
			paint_at.y = world._surface_height(street_at.x,street_at.z) - station.position.y + .012
			crossing_positions.append(paint_at)
		var access_paint := MultiMeshInstance3D.new()
		access_paint.name = "Pedestrian access markings"
		access_paint.multimesh = _platform_box_pattern(Vector3(.40, .014, PLATFORM_CROSSING_WIDTH),
			world.marking_finish, crossing_positions)
		station.add_child(access_paint)
		var roof := world._make_box("Shelter roof", Vector3(2.1, .12, 5.2),
			Vector3(3, 2.7, 0), Color.WHITE, false, station) as MeshInstance3D
		roof.material_override = roof_finish
		# Seat the pedestal between standing seams at the ramp end of the canopy.
		var clock := preload("res://environment/tram_clock.glb").instantiate() as Node3D
		clock.position = Vector3(3, 2.76, -2.34)
		station.add_child(clock)
		var hands := MultiMeshInstance3D.new()
		hands.name = "Station clock hands"
		hands.multimesh = station_hands
		hands.position.y = .675
		hands.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		clock.add_child(hands)
		# Mount the platform information case below the clock at the ramp end.
		var platform_information := preload("res://environment/tram_platform_information.glb").instantiate() as Node3D
		platform_information.position = Vector3(3, 2.25, -2.35)
		station.add_child(platform_information)
		for edge_x in [1.95, 4.05]:
			world._make_box("Canopy folded edge", Vector3(.055, .18, 5.20), Vector3(edge_x, 2.71, 0), Color("#35464d"), false, station)
		for z in [-2.60, 2.60]:
			world._make_box("Canopy end cap", Vector3(2.14, .18, .054), Vector3(3, 2.71, z), Color("#35464d"), false, station)
		var canopy_seams := MultiMeshInstance3D.new()
		canopy_seams.name = "Canopy standing seams"
		canopy_seams.multimesh = seams
		station.add_child(canopy_seams)
		world._make_box("Shelter gutter bottom", Vector3(.127, .023, 5.20),
			Vector3(4.125, 2.666, 0), drain_finish.albedo_color, false, station)
		world._make_box("Shelter gutter outer lip", Vector3(.021, .094, 5.20),
			Vector3(4.183, 2.708, 0), drain_finish.albedo_color, false, station)
		for end_z in [-2.59, 2.59]:
			world._make_box("Shelter gutter end plate", Vector3(.13, .09, .023),
				Vector3(4.124, 2.708, end_z), drain_finish.albedo_color, false, station)
		world._tube_between(station, Vector3(4.11, 2.672, 2), Vector3(3.91, 2.45, 2), .034, drain_finish)
		world._tube_between(station, Vector3(3.91, 2.46, 2), Vector3(3.91, .43, 2), .034, drain_finish)
		world._tube_between(station, Vector3(3.91, .45, 2), Vector3(4.01, .35, 2), .034, drain_finish)
		for height in [.67, 1.91]:
			world._make_box("Shelter downpipe bracket", Vector3(.087, .033, .052),
				Vector3(3.88, height, 2), drain_finish.albedo_color, false, station)
		for y in [.46, 2.56]:
			world._make_box("Glazing channel", Vector3(.077, .055, 4.02), Vector3(3.8, y, 0), Color("#46565a"), false, station)
		for z in [-1.55,1.55]:
			var fixture_center := Vector3(2.85, 2.615, z)
			world._make_box("Shelter lamp housing", Vector3(.19, .054, 1.03),
				fixture_center, Color("#35464d"), false, station)
			var fixture := world._make_box("Shelter ceiling light", Vector3(.138, .012, .952),
				fixture_center + Vector3.DOWN * .029, Color.WHITE, false, station) as MeshInstance3D
			fixture.material_override = world.entrance_diffuser
			var light := SpotLight3D.new()
			light.position = fixture.position - Vector3.UP*.04
			light.rotation_degrees.x = -90
			light.spot_angle = 64
			light.spot_range = 6.5
			light.light_color = Color("#ffebce")
			light.distance_fade_enabled = true
			light.distance_fade_begin = 32
			station.add_child(light)
			world.entrance_lights.append(light)
		for z in [-2,2]:
			world._make_box("Shelter post base plate", Vector3(.22, .026, .22), Vector3(3.8, .305, z), Color("#57666b"), false, station)
			world._make_roadside_solid("Shelter post",Vector3(.1,2.4,.1),Vector3(3.8,1.5,z),Color("#697778"),false,station)
			var roof_steel := Color("#53656d")
			world._make_box("Shelter cantilever beam", Vector3(1.94, .10, .095),
				Vector3(2.96, 2.608, z), roof_steel, false, station)
			var brace := world._make_box("Shelter knee brace", Vector3(.65, .048, .068),
				Vector3(3.49, 2.44, z), roof_steel, false, station) as MeshInstance3D
			brace.rotation.z = deg_to_rad(-26.0)
			world._make_box("Shelter brace mounting plate", Vector3(.024, .19, .086),
				Vector3(3.74, 2.31, z), Color("#394950"), false, station)
			for y in [2.244, 2.374]:
				world._make_box("Shelter brace bolt", Vector3(.012, .025, .025),
					Vector3(3.723, y, z), Color("#9ca7a9"), false, station)
		# The posts and glass make one continuous barrier behind the bench.
		var screen_bounds := AABB(Vector3(3.75,.29,-2.05),Vector3(.10,2.35,4.10))
		world.building_bounds.append(station.global_transform * screen_bounds)
		world._make_box("Shelter centre mullion",Vector3(.067,2.32,.060),Vector3(3.8,1.49,0),Color("#697778"),false,station)
		for z in [-1,1]:
			var pane := world._make_roadside_solid("Shelter windscreen",Vector3(.027,2.07,1.93),Vector3(3.8,1.51,z),Color.WHITE,false,station) as MeshInstance3D
			pane.material_override = shelter_glass
			pane.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			for height in [1.30,1.39]:
				world._make_box("Glass visibility band",Vector3(.033,.024,1.93),Vector3(3.8,height,z),Color("#e3e6df"),false,station)
		# Keep a continuous driving obstacle across the drainage gap.
		var seat := world._make_roadside_solid("Bench seat", Vector3(.43, .085, 2.5),
			Vector3(3.53, .80, 0), Color.WHITE, false, station) as MeshInstance3D
		seat.mesh = seat_mesh
		seat.material_override = timber
		var slats := MultiMeshInstance3D.new()
		slats.name = "Bench back slats"
		slats.multimesh = backrest
		station.add_child(slats)
		var frame := MeshInstance3D.new()
		frame.name = "Bench frame"
		frame.mesh = frame_mesh
		frame.position = seat.position
		station.add_child(frame)
		var bench_fasteners := MultiMeshInstance3D.new()
		bench_fasteners.name = "Bench slat fasteners"
		bench_fasteners.multimesh = fasteners
		station.add_child(bench_fasteners)
		var sign_center := Vector3(2.15, 2.36, 0)
		world._make_box("Station name board", Vector3(.08, .43, 3.8),
			sign_center, Color("#16496a"), false, station)
		for mount_z in [-1.48, 1.48]:
			world._make_box("Station sign ceiling plate", Vector3(.16, .025, .19),
				Vector3(sign_center.x, 2.633, mount_z), Color("#35464d"), false, station)
			world._make_box("Station sign hanger", Vector3(.043, .077, .058),
				Vector3(sign_center.x, 2.598, mount_z), Color("#52656d"), false, station)
		for side in [-1,1]:
			var nameplate := sign_at(station, STATION_NAMES[i], sign_center + Vector3.RIGHT * side * .045, side * PI / 2, .0068)
			world._size_world_sign(nameplate, 3.6)
	for i in 3:
		var car := Node3D.new()
		add_child(car)
		sections.append(car)
		if i == 1:
			door_chime.name = "DoorChime"
			door_chime.bus = &"Traffic and radio"
			door_chime.stream = preload("res://audio/tram_doors.wav")
			door_chime.position = Vector3(1.1, 2.3, 0)
			door_chime.unit_size = 4
			door_chime.max_distance = 30
			door_chime.volume_db = -10
			car.add_child(door_chime)
		var display := sign_at(car, STATION_NAMES[next_stop], Vector3(0,2.145,-2.085), 0, .0019)
		display.modulate = Color("#ffbd58")
		display.outline_size = 0
		world._size_world_sign(display, 1.1)
		display.set_meta("next_stop_caption", true)
		interior_displays.append(display)
		_fit_stop_display_frame(world, display, 1.15, .16)
		var saloon := preload("res://vehicles/tram_saloon.glb").instantiate() as Node3D
		car.add_child(saloon)
		var bogie := saloon.find_child("TramBogie", true, false) as Node3D
		if i == 1:
			bogie.free()
			for along in [-1.07, 1.07]:
				var middle_bogie := preload("res://vehicles/tram_centre_bogie.glb").instantiate() as Node3D
				middle_bogie.name = "TramBogieMiddleFront" if along < 0 else "TramBogieMiddleRear"
				middle_bogie.set_meta("center_offset", along)
				middle_bogie.set_meta("half_wheelbase", .65)
				car.add_child(middle_bogie)
		else:
			bogie.reparent(car, false)
			bogie.set_meta("center_offset", 0.0)
			bogie.set_meta("half_wheelbase", .91)
		for axle: Node3D in car.find_children("TramWheelset*", "Node3D", true, false):
			axle.set_meta("radius", .27)
			section_axles.append(axle)
		world._fit_occupant_glazing(saloon, "Passenger window*", "Cool saloon glazing")
		_add_saloon_passengers(world, saloon)
		var step := world._make_box("Boarding threshold",Vector3(.38,.045,.99),Vector3(1.07,.30,.13),Color("#ffdf57"),false,car) as MeshInstance3D
		boarding_steps.append(step)
		world._make_box("Threshold tread insert",Vector3(.302,.014,.904),Vector3(-.013,.028,0),
			Color("#323c40"),false,step)
		for row in range(7):
			world._make_box("Threshold grip ridge",Vector3(.012,.006,.866),
				Vector3(-.144 + row*.043,.037,0),Color("#6b7779"),false,step)
		world._make_box("Threshold edge gasket",Vector3(.022,.031,.949),Vector3(.186,-.008,0),
			Color("#222a2b"),false,step)
		for s in [-1,1]:
			for opening_direction in [-1,1]:
				var leaf := Node3D.new()
				car.add_child(leaf)
				leaf.position = Vector3(s*1.21,1.49,.13+opening_direction*.26)
				world._make_box("Door panel",Vector3(.08,1.875,.50),Vector3(0,-.1475,0),Color("#147db0"),false,leaf)
				world._make_box("Interior door lining", Vector3(.008,1.865,.49), Vector3(-s*.043,-.1475,0), Color("#dbd1b4"),false,leaf)
				var seal_z: float = -opening_direction * .249
				world._make_box("Door meeting-edge seal", Vector3(.092, 1.875, .018),
					Vector3(0, -.148, seal_z), Color("#232b2c"), false, leaf)
				world._make_box("Door lower edge trim", Vector3(.022, .068, .471),
					Vector3(s * .041, -1.043, 0), Color("#31515e"), false, leaf)
				world._make_box("Lower door rubber seal",Vector3(.059,.026,.477),
					Vector3(0,-1.083,0),Color("#242a2c"),false,leaf)
				world._make_box("Interior kick plate", Vector3(.021, .24, .445),
					Vector3(-s * .049, -.91, 0), Color("#989d9b"), false, leaf)
				_door_window(s, opening_direction, leaf)
				_door_window(-s, opening_direction, leaf)
				var side_name := "PlatformDoor" if s == 1 else "OuterDoor"
				leaf.name = side_name + ("Ahead" if opening_direction < 0 else "Behind")
				if s == 1:
					platform_door_leaves.append(leaf)
		if i==1:
			_mark_stroller_bay(car)
			_fit_pantograph(world, car)
		if i in [0, 2]:
			var cab := preload("res://vehicles/tram_cab.glb").instantiate() as Node3D
			var end := -1 if i == 0 else 1
			cab.rotation.y = 0 if i == 0 else PI
			car.add_child(cab)
			world._fit_occupant_glazing(cab, "Swept cab shell", "Cab safety glass")
			_fit_driver_cab(world, cab, i == 0)
			cab_indicators.append(_fit_cab_indicators(cab, i == 0))
			if i == 2:
				_fit_tail_lenses(cab)
			world._make_box("Cab bulkhead", Vector3(2.12,2.08,.12), Vector3(0,1.41,end*2.17), Color("#374b58"),false,car)
			var end_display := sign_at(cab,STATION_NAMES[next_stop],Vector3(0,2.335,-2.558),PI,.0034)
			end_display.modulate = Color("#ffc267")
			end_display.outline_size = 0
			world._size_world_sign(end_display, 1.45)
			if i == 0:
				front_display = end_display
			else:
				rear_display = end_display
		if i==0:
			for side in [-1, 1]:
				_add_dipped_beam(world, car, Vector3(side * .86, .955, -2.97))
			next_stop_display = sign_at(car,STATION_NAMES[next_stop],Vector3(1.23,2.48,-1.32),PI/2,.0044)
			next_stop_display.modulate = Color("#ffbd58")
			next_stop_display.outline_size = 0
			world._size_world_sign(next_stop_display, 1.64)
			_fit_stop_display_frame(world, next_stop_display, 1.68, .25)

	gangway_floor_finish.albedo_color = Color("#626667")
	gangway_floor_finish.roughness = .78
	bellows_finish.albedo_color = Color("#41494b")
	bellows_finish.cull_mode = BaseMaterial3D.CULL_DISABLED
	for joint in sections.size()-1:
		var gangway := MeshInstance3D.new()
		gangway.mesh = ArrayMesh.new()
		add_child(gangway)
		gangways.append(gangway)
	place_sections()
	_build_straight_median_markings()
	_build_return_train()
	refresh_destination_displays()
	refresh_destination_displays(true)
	var sample := preload("res://scripts/audio_loop.gd").create(ROLLING_SOUND)
	rolling_sound = _rolling_source(sections[1], sample)
	return_rolling_sound = _rolling_source(return_sections[1], sample)
	brake_sound = _brake_source(rolling_sound)
	return_brake_sound = _brake_source(return_rolling_sound)
	onboard_rider = _new_rider(sections[0],Color("#925649"),Vector3(.36,.51,.13))
	for i in stations.size():
		platform_riders.append(_new_rider(stations[i],Color.from_hsv(.16+i*.16,.45,.7),Vector3(2.36,.29,-.70)))
	for i in 4:
		var travel := 1 if i%2==0 else -1
		var offset := (i+.35)*length/4
		var pose := _carriageway_pose(offset,travel)
		var scene: String = world.VEHICLE_SCENES_ALL[world.EVERYDAY[6+i]]
		var actor: Node3D = world._spawn_traffic(scene,pose.origin.x,pose.origin.z,travel,4.8,1.0)
		var road_car: Dictionary = world.traffic_data.pop_back()
		road_car.offset = offset
		road_cars.append(road_car)
		actor.transform = pose

	# Platforms and their adjacent carriageways are fixed once the route is built.
	var crossing_half_width := PLATFORM_CROSSING_WIDTH * .5 + .075
	var crossing_box := AABB(Vector3(-2.1, -.2, -crossing_half_width),
		Vector3(4.2, 2.5, 2.0 * crossing_half_width))
	for station in stations:
		var offset := street_axis.get_closest_offset(station.to_global(Vector3(0, 0, PLATFORM_CROSSING_CENTER)))
		for side in [-1, 1]:
			platform_crossing_lanes.append(Vector2(offset, side))
			platform_crossing_bounds.append(_carriageway_pose(offset, side) * crossing_box)
		# Pad the merged box against rounding at its far edges.
		platform_crossing_pairs.append(platform_crossing_bounds[-2].merge(platform_crossing_bounds[-1]).grow(.001))

	# Skip distant street users once for all stations. Only lane boxes decide occupancy.
	platform_crossing_area = platform_crossing_pairs[0]
	for pair in platform_crossing_pairs:
		platform_crossing_area = platform_crossing_area.merge(pair)
	platform_crossing_area = platform_crossing_area.grow(.001)

var _collector_meshes := {}

func _fit_pantograph(world: Node3D, car: Node3D, full_length := false) -> void:
	var rise := 0.0
	if full_length:
		var roof := car.find_child("Rounded roof*", false, false) as MeshInstance3D
		if roof != null:
			rise = (roof.transform * roof.get_aabb()).end.y - 2.70
	var key := Vector2(float(full_length), rise)
	if not _collector_meshes.has(key):
		_collector_meshes[key] = _collector_mesh(world, full_length, rise)
	var collector := MeshInstance3D.new()
	collector.name = "Roof pantograph"
	collector.mesh = _collector_meshes[key]
	car.add_child(collector)


func _collector_box(surface: SurfaceTool, size: Vector3, center: Vector3, axes := Basis.IDENTITY) -> void:
	var box := BoxMesh.new()
	box.size = size
	surface.append_from(box, 0, Transform3D(axes, center))


func _collector_arm(surface: SurfaceTool, a: Vector3, b: Vector3, width: float, height: float) -> void:
	_collector_box(surface, Vector3(width, height, a.distance_to(b) + .015),
			(a + b) * .5, Basis.looking_at(a.direction_to(b)))


func _collector_mesh(world: Node3D, full_length: bool, rise: float) -> ArrayMesh:
	# The shoe stays at wire height on both roof profiles.
	var tray_z := 1.66 if full_length else .25
	var heel_z := tray_z + .42
	var elbow_z := .60 if full_length else -.54
	var shoe_z := 2.45 if full_length else 0.0
	var elbow_y := 3.53 + rise * .5
	var steel: StandardMaterial3D = world._material(Color("#465358"), .38)
	steel.metallic = .58
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	surface.set_material(steel)
	_collector_box(surface, Vector3(1.05, .075, 1.26), Vector3(0, 2.735 + rise, tray_z))
	_collector_box(surface, Vector3(.94, .07, 1.05), Vector3(0, 2.88 + rise, tray_z))
	_collector_box(surface, Vector3(1.22, .047, .17), Vector3(0, 4.145, shoe_z))
	var pin := CylinderMesh.new()
	pin.radial_segments = 12
	pin.rings = 0
	pin.top_radius = .062
	pin.bottom_radius = .062
	pin.height = .80
	var axle := Basis(Vector3.BACK, PI / 2)
	surface.append_from(pin, 0, Transform3D(axle, Vector3(0, elbow_y, elbow_z)))
	surface.append_from(pin, 0, Transform3D(axle, Vector3(0, 2.90 + rise, heel_z)))
	for side in [-1, 1]:
		var heel := Vector3(side * .33, 2.90 + rise, heel_z)
		var elbow := Vector3(side * .28, elbow_y, elbow_z)
		var crown := Vector3(side * .39, 4.13, shoe_z)
		_collector_arm(surface, heel, elbow, .065, .083)
		_collector_arm(surface, elbow, crown, .048, .065)
		_collector_arm(surface, Vector3(side * .59, 4.157, shoe_z),
				Vector3(side * .75, 4.08, shoe_z), .037, .051)
	var mesh := surface.commit()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	surface.set_material(world._material(Color("#262a2a"), .78))
	for z in [-.049, .049]:
		_collector_box(surface, Vector3(1.18, .024, .045), Vector3(0, 4.178, shoe_z + z))
	surface.commit(mesh)
	var ceramic: StandardMaterial3D = world._material(Color("#c2bba7"), .26)
	var foot := _contact_insulator_mesh(ceramic)
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	surface.set_material(ceramic)
	for x in [-.37, .37]:
		for z in [tray_z - .40, tray_z + .40]:
			var center := Vector3(x, 2.809 + rise, z)
			surface.append_from(foot, 0, Transform3D(Basis.IDENTITY.scaled(Vector3(1.4, .52, 1.4)), center))
	return surface.commit(mesh)


func _fit_cab_indicators(cab: Node3D, leading: bool) -> RefCounted:
	var indicators := preload("res://scripts/turn_indicators.gd").new()
	for lens: MeshInstance3D in cab.find_children("Tram amber lens*", "MeshInstance3D", true, false):
		var center := lens.transform * lens.get_aabb().get_center()
		# Rear cab local left faces the right side of the train.
		indicators.use_existing_lens(lens, -1 if (center.x < 0.0) == leading else 1, true)
	return indicators


func _fit_tail_lenses(cab: Node3D) -> void:
	var tail_lens := StandardMaterial3D.new()
	tail_lens.albedo_color = Color("#cb2435")
	tail_lens.emission_enabled = true
	tail_lens.emission = Color("#f52029")
	tail_lens.emission_energy_multiplier = 1.5
	var unlit := StandardMaterial3D.new()
	unlit.albedo_color = Color("#505b60")
	unlit.roughness = .22
	for lens in cab.find_children("Marker light*", "MeshInstance3D", true, false):
		lens.material_override = tail_lens
	for lens in cab.find_children("Dipped LED lens*", "MeshInstance3D", true, false):
		lens.material_override = unlit


func _add_dipped_beam(world: Node3D, mount: Node3D, at: Vector3) -> void:
	var headlight := SpotLight3D.new()
	headlight.name = "Tram dipped beam"
	headlight.position = at
	headlight.rotation_degrees.x = -8
	headlight.spot_range = 24
	headlight.spot_angle = 24
	headlight.light_color = Color("#fff1dc")
	headlight.distance_fade_enabled = true
	headlight.distance_fade_begin = 38
	headlight.visible = world.last_night > .05
	headlight.light_energy = 2.8 * maxf(world.last_night,0.0)
	mount.add_child(headlight, true)
	world.traffic_headlights.append(headlight)


func _rolling_source(car: Node3D, sample: AudioStreamWAV) -> AudioStreamPlayer3D:
	var source := AudioStreamPlayer3D.new()
	source.name = "Recorded tram rolling sound"
	source.stream = sample
	source.bus = &"Traffic and radio"
	source.unit_size = 8.0
	source.max_distance = ROLLING_SOUND_RANGE
	source.position.y = .3
	car.add_child(source)
	return source

func _brake_source(rolling: AudioStreamPlayer3D) -> AudioStreamPlayer3D:
	var brake := AudioStreamPlayer3D.new()
	brake.stream = preload("res://audio/tram_brake.wav")
	brake.unit_size = rolling.unit_size
	brake.max_distance = rolling.max_distance
	rolling.add_child(brake)
	return brake

func _tram_loss_db(inside: bool) -> float:
	return 5.0 if inside else get_parent().vehicle_audio.street_loss_db

func _final_braking(index: int, rolling: AudioStreamPlayer3D, brake: AudioStreamPlayer3D, speed: float) -> void:
	if not rolling.playing:
		brake_armed[index] = 0
		return
	var inside := rolling.bus == &"Tram cabin"
	if brake.bus != rolling.bus:
		brake.bus = rolling.bus
	if speed >= 2.0:
		brake_armed[index] = 1
	elif brake_armed[index] and speed <= 1.3:
		brake_armed[index] = 0
		brake.volume_db = -18.0 - _tram_loss_db(inside)
		brake.pitch_scale = 1.0 if index == 0 else .94
		brake.play()

var door_street_loss := -1.0
var door_aboard := false

func _mix_doors(chime: AudioStreamPlayer3D, inside: bool, loss: float) -> void:
	var bus: StringName = &"Tram cabin" if inside else &"Traffic and radio"
	chime.bus = bus
	chime.volume_db = -10.0 - loss
	var motor := chime.get_parent().get_node_or_null("DoorMotor") as AudioStreamPlayer3D
	if motor:
		motor.bus = bus
		motor.volume_db = -11.0 - loss

func update_rolling_sounds(listener_position: Vector3, aboard := false) -> void:
	var street_loss := _tram_loss_db(false)
	if door_aboard != aboard or door_street_loss != street_loss:
		door_street_loss = street_loss
		door_aboard = aboard
		_mix_doors(door_chime, aboard, _tram_loss_db(aboard))
		_mix_doors(return_door_chime, false, street_loss)
	_update_rolling_source(rolling_sound, sections, velocity if dwell <= 0.0 else 0.0, listener_position, aboard)
	_update_rolling_source(return_rolling_sound, return_sections, return_velocity if not return_waiting else 0.0, listener_position)

	_final_braking(0, rolling_sound, brake_sound, velocity)
	_final_braking(1, return_rolling_sound, return_brake_sound, return_velocity)

func stop_rolling_sounds() -> void:
	if is_instance_valid(rolling_sound):
		rolling_sound.stop()
		return_rolling_sound.stop()
		brake_sound.stop()
		return_brake_sound.stop()
		brake_armed.fill(0)
		# Door events are one-shots. Do not replay a queued warning on resume.
		for chime: AudioStreamPlayer3D in [door_chime, return_door_chime]:
			if not is_instance_valid(chime):
				continue
			chime.stop()
			var motor := chime.get_parent().get_node_or_null("DoorMotor") as AudioStreamPlayer3D
			if motor:
				motor.stop()

func _update_rolling_source(source: AudioStreamPlayer3D, cars: Array[Node3D], speed: float, listener_position: Vector3, inside := false) -> void:
	if speed <= .12:
		if source.playing:
			source.stop()
		return
	var closest := source.global_position
	var distance_squared := INF
	for index in cars.size():
		var pose := cars[index].global_transform
		var center := pose * Vector3(0, .3, 0)
		var front := CAB_REACH if index == 0 else CAR_SPACING * .5
		var back := CAB_REACH if index == cars.size() - 1 else CAR_SPACING * .5
		if not long_main_bogies.is_empty():
			front = FULL_LENGTH_SECTION_HALF_LENGTHS[index]
			back = front
		var point := Geometry3D.get_closest_point_to_segment(listener_position,
			center - pose.basis.z * front, center + pose.basis.z * back)
		var candidate_distance := point.distance_squared_to(listener_position)
		if candidate_distance < distance_squared:
			closest = point
			distance_squared = candidate_distance
	if distance_squared >= ROLLING_SOUND_RANGE * ROLLING_SOUND_RANGE:
		if source.playing:
			source.stop()
		return
	source.global_position = closest
	var pace := clampf(speed / 7.0, 0.0, 1.0)
	var target_bus: StringName = &"Tram cabin" if inside else &"Traffic and radio"
	var target_volume := lerpf(-32.0, -9.0, smoothstep(0.0, 1.0, pace)) - _tram_loss_db(inside)
	var target_pitch := lerpf(.76, 1.0, pace)
	if source.bus != target_bus:
		source.bus = target_bus
	if not is_equal_approx(source.volume_db, target_volume):
		source.volume_db = target_volume
	if not is_equal_approx(source.pitch_scale, target_pitch):
		source.pitch_scale = target_pitch
	if not source.playing:
		source.play()

func _build_return_train() -> void:
	var world := get_parent()
	for index in MEETING_STATIONS:
		# Line up the middle carriages while the cabs face opposite directions.
		var station := track.sample_baked(stops[index])
		var tangent := -_track_pose(stops[index]).basis.z
		return_stops.append(return_track.get_closest_offset(station - tangent * 2.0 * CAR_SPACING))
	for section in sections:
		var car := section.duplicate(0) as Node3D
		add_child(car)
		return_sections.append(car)
		if section == sections[1]:
			return_door_chime = car.get_node("DoorChime") as AudioStreamPlayer3D
		for axle: Node3D in car.find_children("TramWheelset*","Node3D",true,false):
			return_axles.append(axle)
		return_door_leaves.append(car.get_node("PlatformDoorAhead"))
		return_door_leaves.append(car.get_node("PlatformDoorBehind"))
		return_boarding_steps.append(car.get_node("Boarding threshold"))
		for display: Label3D in car.find_children("*", "Label3D", true, false):
			if display.text in STATION_NAMES:
				return_displays.append(display)
				display.add_to_group("fitted_world_signs")
		for light in car.find_children("*", "SpotLight3D", true, false):
			world.traffic_headlights.append(light)
	for joint in return_sections.size()-1:
		var gangway := MeshInstance3D.new()
		gangway.mesh = ArrayMesh.new()
		add_child(gangway)
		return_gangways.append(gangway)
	return_distance = return_stops[0]
	_place_train(return_track, return_distance, return_sections, return_gangways)

func _fit_driver_cab(world: Node3D, cab: Node3D, occupied: bool) -> void:
	var floor_top := .68
	var cushion_top := 1.15
	var seat_z := -2.35
	var shell := Color("#343d43")
	var upholstery := Color("#28313b")
	world._make_box("Tram cab footboard", Vector3(.84,.08,.54),
		Vector3(0,floor_top-.04,-2.61), shell, false, cab)
	world._make_box("Tram driver seat pedestal", Vector3(.33,.39,.31),
		Vector3(0,.875,seat_z+.025), shell, false, cab)
	world._make_box("Tram driver seat cushion", Vector3(.46,.081,.38),
		Vector3(0,cushion_top-.0405,seat_z), upholstery, false, cab)
	var back: Node3D = world._make_box("Tram driver seat back", Vector3(.45,.46,.085),
		Vector3(0,1.35,seat_z+.174), upholstery, false, cab)
	back.rotation.x = .10
	var console: MeshInstance3D = world._make_box("Driver console", Vector3(.84,.105,.23),
		Vector3(0,1.323,-2.729), shell, false, cab)
	console.rotation.x = -.06
	var control_deck := Color("#48555c")
	var key_trim := Color("#1b272d")
	world._make_box("Instrument binnacle", Vector3(.255,.10,.08),
		Vector3(.005,1.40,-2.775), key_trim, false, cab)
	var display: MeshInstance3D = world._make_box("Tram console display", Vector3(.20,.059,.009),
		Vector3(.005,1.407,-2.731), Color("#477681"), false, cab)
	display.rotation.x = -.12
	world._make_box("Traction lever socket", Vector3(.11,.017,.087),
		Vector3(-.227,1.378,-2.695), key_trim, false, cab)
	var lever: MeshInstance3D = world._make_box("Traction lever", Vector3(.024,.068,.025),
		Vector3(-.227,1.414,-2.695), Color("#25292e"), false, cab)
	lever.rotation.x = .18
	world._make_box("Traction lever grip", Vector3(.071,.024,.031),
		Vector3(-.227,1.449,-2.690), key_trim, false, cab)
	for side in [-1, 1]:
		var wing: MeshInstance3D = world._make_box("Angled console wing", Vector3(.245,.082,.28),
			Vector3(side*.488,1.324,-2.638), control_deck, false, cab)
		wing.rotation.y = side*.24
	for row in [0, 1]:
		for column in [0, 1, 2]:
			world._make_box("Tram console key", Vector3(.031,.012,.029),
				Vector3(.17+column*.047,1.386,-2.687-row*.049),
				Color("#729288") if row == 0 else key_trim, false, cab)
	if not occupied:
		return
	var driver_mount := Node3D.new()
	driver_mount.name = "TramDriver"
	driver_mount.rotation.y = PI
	cab.add_child(driver_mount)
	var driver: Node3D = world._add_seated_occupant(driver_mount, "Tram", Vector3.ZERO, true, false)
	driver.position = Vector3(0,cushion_top-.64*driver.scale.y-.012,-seat_z)
	var shoe_bottom := preload("res://characters/Trainer.obj").get_aabb().position.y
	var ankle_y := (floor_top-driver.position.y)/driver.scale.y + .045 - shoe_bottom
	world._build_driving_legs(driver, "Tram driver legs", Vector3(.16,.71,-.30), Vector3(.15,ankle_y,-.33))
	driver.get_node("Tram driver legs").show()
	var uniform: Material = world._material(Color("#24374a"), .83, false, "avatar_jacket_twill")
	driver.get_node("Jacket").material_override = uniform
	for arm: Node3D in driver.get_meta("arms"):
		arm.rotation.x = .98
		arm.get_child(0).material_override = uniform

func _add_saloon_passengers(world: Node3D, saloon: Node3D) -> void:
	var passengers := Node3D.new()
	passengers.name = "SeatedPassengers"
	saloon.add_child(passengers)
	# The aisle and wheel covers share a baked mesh, so its bounds cannot distinguish their heights.
	const AISLE_TOP := .509
	const WHEEL_COVER_TOP := .586
	# These seat centres and the .99 m cushion top match the saloon model.
	for bay in [-1.425, 1.295]:
		for seat_x in [-.86, .462, .88]:
			for row in [-.36, .36]:
				if world.traffic_occupant_random.randf() >= .38:
					continue
				var window_seat: bool = absf(seat_x) > .70
				var floor_y := WHEEL_COVER_TOP if window_seat else AISLE_TOP
				_seat_passenger(world, passengers, Vector3(seat_x, .99, -bay - row),
					0.0 if bay > 0.0 else PI, floor_y, .15 if window_seat else .09)


func _rest_hands_on_lap(rider: Node3D) -> void:
	for shoulder: Node3D in rider.get_meta("arms"):
		var side := signf(shoulder.position.x)
		shoulder.rotation = Vector3.ZERO
		var sleeve := shoulder.get_child(0) as MeshInstance3D
		sleeve.mesh = preload("res://characters/TramSleeve.obj")
		sleeve.position = -shoulder.position
		sleeve.scale.x = side
		var hand := shoulder.get_child(1) as MeshInstance3D
		var palm := Basis(Vector3(0, .92, -.392), Vector3(0, .392, .92), Vector3.RIGHT)
		hand.basis = Basis.from_scale(Vector3(side, 1, 1)) * Basis(Vector3.UP, .24) * palm.orthonormalized()
		hand.position = Vector3(side * .147, .816, -.303) - shoulder.position

func _seat_passenger(world: Node3D, passengers: Node3D, cushion: Vector3,
		yaw: float, floor_y: float, ankle_x: float) -> Node3D:
	var rider: Node3D = world._add_seated_occupant(passengers, "Tram", Vector3.ZERO, false, false)
	_rest_hands_on_lap(rider)
	# Sleeves share this rider’s jacket material. Retain the fine knit normal under the pattern.
	var jacket: StandardMaterial3D = rider.get_node("Jacket").material_override
	if rider.get_index() % 3 != 2:
		jacket.albedo_color = jacket.albedo_color.darkened(.21)
	match rider.get_index() % 3:
		0:
			jacket.detail_albedo = preload("res://art/surfaces/jacket_windowpane.png")
		1:
			jacket.detail_albedo = preload("res://art/surfaces/jacket_ripstop.png")
			jacket.roughness = .73
	rider.rotation.y = yaw
	rider.position = cushion - Vector3.UP * (.64 * rider.scale.y + .012)
	var shoe_bottom := preload("res://characters/PassengerTrainer.obj").get_aabb().position.y
	var ankle_y := (floor_y - rider.position.y) / rider.scale.y + .045 - shoe_bottom
	world._build_driving_legs(rider, "Tram passenger legs", Vector3(.16, .71, -.32),
		Vector3(ankle_x, ankle_y, -.32))
	var legs := rider.get_node("Tram passenger legs") as Node3D
	for boot_name in ["Left boot", "Right boot"]:
		var boot := legs.get_node(boot_name) as MeshInstance3D
		# Drop the copied walking shoe overrides before changing the surface count.
		for surface in boot.get_surface_override_material_count():
			boot.set_surface_override_material(surface, null)
		boot.mesh = preload("res://characters/PassengerTrainer.obj")
		boot.material_override = preload("res://characters/passenger_trainer.tres")
	# Permanent seated riders only need the walking legs as input to the bent pose.
	var walking_legs: Array = rider.get_meta("legs")
	for pivot: Node3D in walking_legs:
		pivot.free()
	walking_legs.clear()
	legs.show()
	return rider

func _pose_platform_doors(leaves: Array[Node3D], steps: Array[Node3D], opening: float) -> void:
	for threshold in steps:
		threshold.position.x = lerpf(1.07, 1.40, opening)
	for i in leaves.size():
		var direction := -1 if i % 2 == 0 else 1
		leaves[i].position.z = .13 + direction * (.26 + .51 * opening)

func automatic_motion(initial_speed: float, stopping_gap: float, delta: float) -> Vector2:
	var half_change := SERVICE_BRAKE * delta * .5
	var approach := sqrt(maxf(0, half_change * half_change + SERVICE_BRAKE * (2 * stopping_gap - initial_speed * delta))) - half_change
	var speed := move_toward(initial_speed, clampf(approach, 0, 7), delta * SERVICE_BRAKE)
	var step := minf((initial_speed + speed) * .5 * delta, stopping_gap)
	return Vector2(0.0 if step >= stopping_gap else speed, step)

func _warn_doors(chime: AudioStreamPlayer3D, station: Node3D) -> void:
	var platform := station.get_node_or_null("Island platform") as Node3D
	if platform:
		var car := chime.get_parent_node_3d()
		chime.position.x = signf(car.to_local(platform.global_position).x) * 1.1
	chime.play()

func _advance_return_train(delta: float, users: Array[AABB], manual: bool) -> void:
	if not long_return_indicators.is_empty():
		var world := get_parent()
		var turn: float = world._traffic_turn_intent(return_track, return_distance, 1.0, return_sections[0].basis.x, 14.0)
		for indicators in long_return_indicators:
			indicators.advance(turn, delta, world.calm_mode or world.steady_player_lights)
	var meeting: int = MEETING_STATIONS[return_stop]
	if return_waiting:
		return_wait_seconds += delta
		var paired_departure := dwell > 0.0 and dwell <= RETURN_DEPARTURE_DWELL and next_stop == (meeting+1) % stops.size()
		# A player driving the other tram may choose to wait anywhere.
		var opening := 0.0
		var until_closed := dwell - RETURN_DEPARTURE_DWELL - RETURN_DOOR_CLOSED_LEAD
		if manual:
			until_closed = minf(until_closed, STOP_DURATION * 2.0 - return_wait_seconds - RETURN_DOOR_CLOSED_LEAD)
		if next_stop == (meeting+1) % stops.size() and dwell > RETURN_DEPARTURE_DWELL:
			var opening_time := minf(STOP_DURATION - dwell, return_wait_seconds)
			opening = smoothstep(0, DOOR_TRAVEL_TIME, minf(opening_time, until_closed))
		if not return_door_warned and maxf(opening, return_door_opening) > 0.0 and until_closed <= DOOR_WARNING_TIME:
			return_door_warned = true
			_warn_doors(return_door_chime, stations[meeting])
		return_door_opening = opening
		if long_return_door_pose.is_valid():
			long_return_door_pose.call(stations[meeting], return_velocity, opening)
		else:
			_pose_platform_doors(return_door_leaves, return_boarding_steps, opening)
		if not paired_departure and not (manual and return_wait_seconds >= STOP_DURATION * 2.0):
			return
		return_waiting = false
		return_door_warned = false
		return_wait_seconds = 0.0
		return_stop = (return_stop+1) % return_stops.size()
		refresh_destination_displays(true)
	var length := return_track.get_baked_length()
	var remaining := fposmod(return_stops[return_stop]-return_distance,length)
	var signal_gap: float = get_parent().street_signals.tram_clearance(return_distance,length,true)
	var stopping_gap := minf(remaining,signal_gap)
	var motion := automatic_motion(return_velocity, stopping_gap, delta)
	return_velocity = motion.x
	var requested_step := motion.y
	var step := _safe_tram_step(requested_step, users, return_track, return_distance) if long_return_bogies.is_empty() \
		else _safe_long_step(requested_step, users, return_track, return_distance)
	if step < requested_step or step >= stopping_gap:
		return_velocity = 0.0
	if step >= remaining-.0001:
		return_distance = return_stops[return_stop]
		return_velocity = 0.0
		return_waiting = true
	else:
		return_distance = fposmod(return_distance+step,length)
	if return_distance != placed_return_distance:
		if long_return_bogies.is_empty():
			_place_train(return_track, return_distance, return_sections, return_gangways)
		else:
			Articulation.place(return_track, return_distance, length, return_sections, long_return_joints, long_return_bogies)
		placed_return_distance = return_distance
	var wheel_travel := minf(step, remaining)
	if wheel_travel > 0.0:
		get_parent()._roll_wheels(return_axles, -wheel_travel)

func _new_rider(parent: Node3D, shirt: Color, at: Vector3) -> Node3D:
	var world := get_parent()
	world._make_walker("Tram passenger",0,0,1,shirt,Color("#34414b"))
	var rider: Node3D = world.walker_data.pop_back().actor
	rider.reparent(parent,false)
	rider.position = at
	return rider

func _move_rider(rider: Node3D, target: Vector3, delta: float) -> void:
	var step := target-rider.position
	if step.length_squared() > .000001:
		rider.rotation.y = atan2(-step.x,-step.z)
	rider.position = target
	get_parent()._animate_steps(rider,step.length(),delta)

func _exchange_riders(delta: float) -> void:
	var index := open_station()
	if exchange_finished or index < 0:
		return
	var car := sections[0]
	var station := stations[index]
	var elapsed := STOP_DURATION-dwell-DOOR_TRAVEL_TIME
	var waiting := platform_riders[index]
	if long_main_passenger_path.is_valid():
		var path: PackedVector3Array = long_main_passenger_path.call(station)
		if path.size() == 4:
			_exchange_long_riders(path, station, car, index, elapsed, delta)
		return
	var inside := Vector3(.36,.51,.13)
	var outside := Vector3(2.36,.29,.13)
	var queue_side := float(station.get_meta("queue_side",-1.0))
	var aside := outside-Vector3.BACK*queue_side*.83
	var exit_progress := clampf(elapsed/1.45,0,1)
	var exit_at := inside.lerp(outside,exit_progress)
	exit_at = exit_at.lerp(aside,clampf((elapsed-1.45)/.70,0,1))
	_move_rider(onboard_rider,exit_at,delta)
	if elapsed < 2.15: return
	var queue := outside+Vector3.BACK*queue_side*.83
	var entry := queue.lerp(outside,clampf((elapsed-2.15)/.65,0,1))
	entry = entry.lerp(inside,clampf((elapsed-2.80)/1.35,0,1))
	_move_rider(waiting,station.to_local(car.to_global(entry)),delta)
	if elapsed >= 4.15:
		_finish_rider_exchange(station, car, index, queue_side)

func _exchange_long_riders(path: PackedVector3Array, station: Node3D, car: Node3D,
		index: int, elapsed: float, delta: float) -> void:
	var queue_side := float(station.get_meta("queue_side", -1.0))
	var queue_along := station.global_basis.z * queue_side * .83
	var waiting := platform_riders[index]
	if onboard_rider.get_parent() != car:
		onboard_rider.reparent(car, false)
		onboard_rider.position = car.to_local(path[3])
	var exit_at := _rider_path_point(path, 1.0 - clampf(elapsed / 1.45, 0.0, 1.0))
	exit_at -= queue_along * clampf((elapsed - 1.45) / .70, 0.0, 1.0)
	_move_rider(onboard_rider, car.to_local(exit_at), delta)
	if elapsed < 2.15:
		waiting.position = station.to_local(path[0] + queue_along)
		return
	var entry := _rider_path_point(path, clampf((elapsed - 2.80) / 1.35, 0.0, 1.0))
	entry += queue_along * (1.0 - clampf((elapsed - 2.15) / .65, 0.0, 1.0))
	_move_rider(waiting, station.to_local(entry), delta)
	if elapsed >= 4.15:
		_finish_rider_exchange(station, car, index, queue_side)

func _rider_path_point(path: PackedVector3Array, progress: float) -> Vector3:
	var across := progress * (path.size() - 1)
	var segment := mini(floori(across), path.size() - 2)
	return path[segment].lerp(path[segment + 1], across - segment)

func _finish_rider_exchange(station: Node3D, car: Node3D, index: int, queue_side: float) -> void:
	var waiting := platform_riders[index]
	onboard_rider.reparent(station, true)
	waiting.reparent(car, true)
	station.set_meta("queue_side", -queue_side)
	platform_riders[index] = onboard_rider
	onboard_rider = waiting
	exchange_finished = true

func _carriageway_pose(offset: float, travel: int) -> Transform3D:
	var pose := _track_pose(offset,street_axis)
	pose.origin += pose.basis.x * LANE_OFFSET * travel
	pose.origin.y = -.015
	if travel < 0: pose.basis = pose.basis.rotated(Vector3.UP,PI)
	return pose

# Use the same sampled centreline and lane offset as the visible carriageways.
func carriageway_circuit(travel: int) -> Curve3D:
	var route := Curve3D.new()
	var length := street_axis.get_baked_length()
	var samples := ceili(length / .75)
	for index in samples + 1:
		var pose := _carriageway_pose(travel * length * index / samples, travel)
		route.add_point(pose.origin)
	route.set_meta("tram_carriageway", true)
	route.set_meta("tram_direction", travel)
	return route

func _street_users(parked_bounds: Array[AABB]) -> Array[AABB]:
	var world := get_parent()
	var users: Array[AABB] = []
	if world.tram_mode==0 and world.walker.visible:
		users.append(AABB(world.walker.position-Vector3(.35,.2,.35),Vector3(.7,2,.7)))
	if world.ambulance.visible:
		var ext: Vector2 = world._player_extent()
		users.append(AABB(world.ambulance.position-Vector3(ext.x,.2,ext.y),Vector3(ext.x*2,3,ext.y*2)))
	users.append_array(parked_bounds)
	for actor: Node3D in world._mission_pedestrians():
		_append_pedestrian(users, actor)
	for person in world.walker_data:
		_append_pedestrian(users, person.actor)
	return users

func _append_pedestrian(users: Array[AABB], actor: Node3D) -> void:
	if actor.is_visible_in_tree():
		users.append(AABB(actor.global_position - Vector3(.32, .2, .32), Vector3(.64, 2, .64)))

func _occupied_platform_crossings(users: Array[AABB]) -> Array[Vector2]:
	var occupied: Array[Vector2] = []
	var nearby: Array[AABB] = []
	for body in users:
		if platform_crossing_area.intersects(body):
			nearby.append(body)
	if nearby.is_empty():
		return occupied
	for station in platform_crossing_pairs.size():
		var pair := platform_crossing_pairs[station]
		var first := station * 2
		var left := false
		var right := false
		for body in nearby:
			if not pair.intersects(body):
				continue
			left = left or platform_crossing_bounds[first].intersects(body)
			right = right or platform_crossing_bounds[first + 1].intersects(body)
			if left and right:
				break
		# Keep the original lane order even when the second lane was occupied first.
		if left:
			occupied.append(platform_crossing_lanes[first])
		if right:
			occupied.append(platform_crossing_lanes[first + 1])
	return occupied

func _advance_road_cars(delta: float, users: Array[AABB], parked_bounds: Array[AABB],
		users_include_player_and_parking := false) -> Array[AABB]:
	var world := get_parent()
	var responding: Array[Node3D] = world._responding_road_vehicles()
	var player_bounds: Array[AABB] = []
	if world.ambulance.visible:
		var reach: Vector2 = world._player_extent()
		player_bounds.append(AABB(world.ambulance.position - Vector3(reach.x, .2, reach.y),
			Vector3(reach.x * 2, 3, reach.y * 2)))
	var traffic_bounds: Array[AABB] = []
	for traffic in world.traffic_data:
		if traffic.actor.is_visible_in_tree():
			traffic_bounds.append(world._traffic_bounds(traffic))
	# Distance culling hides only the model. An inactive actor must also
	# leave junction queues, car-following calculations and collision tests.
	var active_cars: Array[Dictionary] = []
	for car in road_cars:
		if car.actor.is_visible_in_tree():
			active_cars.append(car)
	var sweep_obstacles := users.duplicate()
	if not users_include_player_and_parking:
		sweep_obstacles.append_array(player_bounds)
	sweep_obstacles.append_array(traffic_bounds)
	if not users_include_player_and_parking:
		sweep_obstacles.append_array(parked_bounds)
	var junction_vehicles: Array[AABB] = []
	var occupied_crossings := _occupied_platform_crossings(users)
	var street_length := street_axis.get_baked_length()
	for car in active_cars:
		var actor: Node3D = car.actor
		var travel := int(car.direction)
		var turn: float = world._traffic_turn_intent(street_axis, car.offset, travel, actor.basis.x, 11.0)
		car.turn_signals.advance(turn, delta, world.calm_mode or world.steady_player_lights)
		var clearance: float = world.street_signals.red_clearance(actor.position,-actor.basis.z,car.length)
		if responding.is_empty():
			car.yield_target = 0.0
		else:
			var in_junction: bool = world.street_signals.vehicle_in_junction(world._traffic_bounds(car))
			clearance = minf(clearance, world._emergency_yield(car, responding, in_junction))
		world._move_traffic_yield(car, delta, parked_bounds)
		var yield_offset := float(car.get("yield_offset", 0.0))
		# Do not stop halfway round a bend: a long responding vehicle still needs
		# room to straighten before it can pass the pulled-over car.
		# A kerb or post can prevent the full pull-over. Keep following the
		# swept lane until there is room for the emergency vehicle to pass.
		if yield_offset > .001 and yield_offset >= float(car.yield_target) - .03:
			var approach_pose := _carriageway_pose(float(car.offset) - travel * (float(car.length) + 9.0), travel)
			if actor.basis.z.dot(approach_pose.basis.z) >= .995:
				clearance = minf(clearance, 0.0)
		if world.street_signals.has_junction_approach(actor.position):
			if junction_vehicles.is_empty():
				junction_vehicles.append_array(player_bounds)
				junction_vehicles.append_array(traffic_bounds)
				junction_vehicles.append_array(parked_bounds)
			var exits := junction_vehicles.duplicate()
			for other in active_cars:
				if other.actor != actor:
					exits.append(other.actor.transform * AABB(Vector3(-float(other.width), -.3, -float(other.length)),
						Vector3(2.0 * float(other.width), 2.4, 2.0 * float(other.length))))
			clearance = minf(clearance, world.street_signals.junction_queue_gap(
				actor.position, -actor.basis.z, car.length, 2.0 * float(car.length), float(car.width), exits))
		for crossing in occupied_crossings:
			if int(crossing.y) != travel:
				continue
			var gap := fposmod((crossing.x-float(car.offset))*travel,street_length) - float(car.length) - .8
			clearance = minf(clearance,maxf(0,gap))
		for other in active_cars:
			if other.actor == actor or other.direction != car.direction:
				continue
			var spacing := fposmod((float(other.offset)-float(car.offset))*travel,street_length)
			var free_space := spacing - float(other.length) - float(car.length) - 1.0
			clearance = minf(clearance,maxf(0,free_space))
		var previous_speed := float(car.speed)
		var pace := move_toward(previous_speed,float(car.cruise),2.0*Mass.road_response(car.mass_kg)*delta)
		var permitted := sqrt(8.0*maxf(0,clearance-.05))
		car.speed = minf(pace,permitted)
		var step := minf(float(car.speed)*delta,maxf(0,clearance-.03))
		var next_offset := float(car.offset) + travel * step
		var next := _carriageway_pose(next_offset,travel)
		next.origin += next.basis.x * yield_offset
		var half_length := float(car.length)
		var half_width := float(car.width)
		var body_box := AABB(Vector3(-half_width - .04, -.3, -half_length - .5),
			Vector3(2.0 * half_width + .08, 3.1, 2.0 * half_length + .5))
		var blocked := false
		# Follow the lane through a long frame. Keep the last clear sample
		# so a slow machine can still approach an obstacle.
		var samples := 0 if step == 0 and actor.transform == next else maxi(1, ceili(step / .5))
		var safe_offset := float(car.offset)
		var safe_pose: Transform3D = actor.transform
		for i in range(1, samples + 1):
			var at := next_offset if i == samples else float(car.offset) + travel * step * i / samples
			var pose := next
			if i != samples:
				pose = _carriageway_pose(at, travel)
				pose.origin += pose.basis.x * yield_offset
			var sweep := pose * body_box
			for body in sweep_obstacles:
				if not sweep.intersects(body):
					continue
				# The world axes alone overestimate the corners of a turning car.
				# Check the two car axes as well, keeping the forward margin.
				if body_box.intersects(pose.affine_inverse() * body):
					blocked = true
					break
			if blocked:
				break
			safe_offset = at
			safe_pose = pose
		if car.brake_lens:
			var braking := blocked or permitted < .01 or float(car.speed) < previous_speed - .0001
			world._set_rear_lights(car.brake_lens,braking)
		if blocked:
			car.speed = 0
			if safe_offset == float(car.offset):
				continue
			next_offset = safe_offset
			next = safe_pose
		var roll_distance := actor.position.distance_to(next.origin)
		var old_heading := actor.rotation.y
		world._roll_traffic_wheels(car, roll_distance, -actor.global_basis.z)
		if actor.transform != next:
			actor.transform = next
		world._steer_traffic_car(car,old_heading,roll_distance)
		car.offset = fposmod(next_offset,street_length)
	return traffic_bounds

func signal_extents(return_direction := false) -> Vector2:
	if not (long_return_bogies if return_direction else long_main_bogies).is_empty():
		return Vector2.ONE * FULL_LENGTH_HALF_SPAN
	var cars := return_sections if return_direction else sections
	return Vector2(CAB_REACH, (cars.size() - 1) * CAR_SPACING + CAB_REACH)

# Reject distant bodies with one shared query box. The extra centimetre
# includes touching faces and rounding at city coordinates. Keep the exact
# original point test for candidates before computing any bogie poses.
static func _nearby_tram_users(users: Array[AABB], origin: Vector3, reach: float) -> Array[AABB]:
	var query := AABB(origin, Vector3.ZERO).grow(reach + .01)
	var nearby: Array[AABB] = []
	for body in users:
		if query.intersects(body) and body.grow(reach).has_point(origin):
			nearby.append(body)
	return nearby

func _safe_long_step(step: float, users: Array[AABB], route: Curve3D, at: float) -> float:
	if step <= 0.0:
		return step
	var cars := return_sections if route == return_track else sections
	var front := cars.front() as Node3D
	var nearby := _nearby_tram_users(users, front.position, 9.0 + step)
	if nearby.is_empty():
		return step
	var length := route.get_baked_length()
	var samples := maxi(1, ceili(step / .25))
	for i in range(1, samples + 1):
		var pose := Articulation.front_pose(route, at + step * i / samples, length)
		var nose := Articulation.body_bounds(pose, FULL_LENGTH_HALF_WIDTH, 5.17, 0)
		for body in nearby:
			if nose.intersects(body):
				return step * (i - 1) / samples
	return step

func _safe_tram_step(step: float, users: Array[AABB], route: Curve3D, offset: float) -> float:
	if step <= 0.0:
		return step
	var safety_length := CAB_REACH + .9 + step
	var lead := _track_pose(offset,route)
	var nearby := _nearby_tram_users(users, lead.origin, safety_length + 2)
	if nearby.is_empty(): return step
	var samples := maxi(1,ceili(step/.25))
	for i in range(1,samples+1):
		var pose := _track_pose(offset+step*i/samples,route)
		var nose := pose*AABB(Vector3(-1.28,-.3,-CAB_REACH-.12),Vector3(2.56,3.5,CAB_REACH+.12))
		for body in nearby:
			if nose.intersects(body): return step*(i-1)/samples
	return step

func platform_height(p: Vector3) -> float:
	if p.y == 0.0 and (p.x > ground_platform_east or (p.z > ground_platform_gap.x and p.z < ground_platform_gap.y)):
		return NAN
	var point := Vector2(p.x, p.z)
	for i in stations.size():
		var bounds := station_platform_bounds[i]
		if bounds.has_area() and not bounds.has_point(point):
			continue
		var station := stations[i]
		var local := station.to_local(p)
		if local.x >= PLATFORM_INNER_X and local.x <= PLATFORM_OUTER_X and local.z >= RAMP_START and local.z <= PLATFORM_END:
			return station.position.y+lerpf(ramp_starts[i],.29,clampf(inverse_lerp(RAMP_START, PLATFORM_START, local.z), 0, 1))
	return NAN

func _mark_stroller_bay(car: Node3D, at := Vector3(-.55, .514, .13)) -> MeshInstance3D:
	var world := get_parent()
	var mat := world._make_box("Stroller bay",Vector3(1.16,.006,.85),at,Color("#235c76"),false,car) as MeshInstance3D
	for side in [-1,1]:
		world._make_box("Bay edge",Vector3(1.12,.003,.018),Vector3(0,.005,side*.40),Color.WHITE,false,mat)
		world._make_box("Bay end",Vector3(.018,.003,.80),Vector3(side*.55,.005,0),Color.WHITE,false,mat)
	var icon := Node3D.new()
	icon.name = "Stroller floor pictogram"
	mat.add_child(icon)
	icon.position = Vector3(.10, .008, 0)
	var canopy := PackedVector3Array([
		Vector3(-.14, 0, -.14), Vector3(-.22, 0, -.09), Vector3(-.25, 0, 0),
		Vector3(-.23, 0, .10), Vector3(-.15, 0, .15), Vector3(-.15, 0, -.14)])
	for segment in canopy.size() - 1:
		beam(canopy[segment], canopy[segment + 1], .024, .004, Color.WHITE, icon)
	for segment in [
		[Vector3(-.15, 0, -.19), Vector3(-.15, 0, .20)],
		[Vector3(-.15, 0, -.17), Vector3(-.025, 0, -.105)],
		[Vector3(-.025, 0, -.105), Vector3(-.025, 0, .105)],
		[Vector3(-.025, 0, .105), Vector3(-.15, 0, .18)],
		[Vector3(-.15, 0, .18), Vector3(-.20, 0, .24)],
	]:
		beam(segment[0], segment[1], .024, .004, Color.WHITE, icon)
	var wheel_mesh := CylinderMesh.new()
	wheel_mesh.top_radius = .033
	wheel_mesh.bottom_radius = .033
	wheel_mesh.height = .005
	wheel_mesh.radial_segments = 16
	wheel_mesh.material = world._material(Color.WHITE)
	for z in [-.11, .11]:
		var wheel := MeshInstance3D.new()
		wheel.name = "Stroller pictogram wheel"
		wheel.mesh = wheel_mesh
		wheel.position = Vector3(.03, 0, z)
		icon.add_child(wheel)
	var label := sign_at(mat,"Stroller space",Vector3(.37,.008,0),0,.003)
	label.rotation = Vector3(-PI/2,0,PI/2)
	world._size_world_sign(label,.75)
	return mat

func platform_at(p: Vector3) -> int:
	for i in stations.size():
		var local := stations[i].to_local(p)
		if local.x >= 1.48 and local.x <= 4.2 and local.z >= PLATFORM_START + .5 and local.z <= PLATFORM_END - .2: return i
	return -1

func crosses_boarding_edge(start: Vector3, finish: Vector3) -> bool:
	var stop := open_station()
	if stop < 0 or platform_at(start) != stop: return false
	for i in sections.size():
		var car := sections[i]
		var before := car.to_local(start)
		var after := car.to_local(finish)
		if after.x < before.x and before.x >= 1.48 and after.x <= 1.70 and absf(after.z - main_door_z(i)) <= .5:
			return true
	return false

func main_door_z(index: int) -> float:
	return .13 if long_main_bogies.is_empty() else float(sections[index].get_meta("door_center", .13))

func alighting_points(stop: int) -> Array[Vector3]:
	var station := stations[stop]
	if long_main_bogies.is_empty():
		return [station.to_global(Vector3(2.75, .29, .15))]
	var points: Array[Vector3] = []
	for index in [1, 0, 2]:
		var threshold := sections[index].to_global(Vector3(2.08, .29, main_door_z(index)))
		var at := station.to_local(threshold)
		at.y = .29
		if platform_at(station.to_global(at)) == stop:
			points.append(station.to_global(at))
	return points

func passenger_weather_cover(index: int, ear: Vector3) -> float:
	if dwell <= 0.0 or not is_zero_approx(velocity) or not long_main_door_pose.is_valid():
		return 1.0
	var station := stations[posmod(next_stop - 1, stops.size())]
	var platform := station.get_node_or_null("Island platform") as MeshInstance3D
	if not platform:
		return 1.0
	var car := sections[index]
	var side := signf(car.to_local(platform.global_position).x)
	var doorway := main_door_z(index)
	const FullLength = preload("res://scripts/tram_full_length.gd")
	if not FullLength.platform_allows_door(car, platform, side, doorway):
		return 1.0
	var opening := smoothstep(0, DOOR_TRAVEL_TIME, minf(STOP_DURATION - dwell, dwell))
	var gap := smoothstep(.25, 1.0, opening)
	var distance := Vector2(ear.x - side * FullLength.BODY_HALF_WIDTH, ear.z - doorway).length()
	return 1.0 - gap * (1.0 - smoothstep(.4, 4.0, distance))

func open_station() -> int:
	if not is_zero_approx(velocity) or dwell < DOOR_TRAVEL_TIME or dwell > STOP_DURATION - DOOR_TRAVEL_TIME:
		return -1
	var index := posmod(next_stop - 1, stops.size())
	return index if is_equal_approx(distance, stops[index]) else -1

func rail_bounds() -> Array[AABB]:
	var bodies: Array[AABB] = []
	for train: Array[Node3D] in [sections, return_sections]:
		for i in train.size():
			var reach := section_reaches[i]
			var width := body_half_width
			var bogies := long_return_bogies if train == return_sections else long_main_bogies
			if not bogies.is_empty():
				reach = Vector2.ONE * FULL_LENGTH_SECTION_HALF_LENGTHS[i]
				width = FULL_LENGTH_HALF_WIDTH
			bodies.append(Articulation.body_bounds(train[i].transform, width, reach.x, reach.y))
	return bodies

func car_bounds(exclude: Node3D = null, rail_bodies: Array[AABB] = []) -> Array[AABB]:
	var bodies := rail_bounds() if rail_bodies.is_empty() else rail_bodies.duplicate()
	for item in road_cars:
		var car: Node3D = item.actor
		if car == exclude or not car.is_visible_in_tree():
			continue
		var half_length := float(item.length)
		var half_width := float(item.width)
		bodies.append(car.transform * AABB(Vector3(-half_width, -.3, -half_length),
			Vector3(2.0 * half_width, 3.1, 2.0 * half_length)))
	return bodies

func distance_to_next_stop() -> float:
	return fposmod(stops[next_stop]-distance,track.get_baked_length())

func advance(delta: float, manual: bool, gas: float, brake: float) -> void:
	var previous_speed := velocity
	var previous_return_speed := return_velocity
	_advance_service(delta, manual, gas, brake)
	var main_effort := clampf((velocity - previous_speed) / maxf(.001, delta * SERVICE_BRAKE), -1.0, 1.0)
	if manual and dwell <= 0.0:
		main_effort = -brake if brake > 0.0 else gas
	var return_effort := clampf((return_velocity - previous_return_speed) / maxf(.001, delta * SERVICE_BRAKE), -1.0, 1.0)
	_update_cab_controls(main_cab_controls, velocity, main_effort, delta)
	_update_cab_controls(return_cab_controls, return_velocity, return_effort, delta)


func _update_cab_controls(controls: Dictionary, speed: float, effort: float, delta: float) -> void:
	if controls.is_empty():
		return
	var display := controls.readout as Label3D
	var reading := str(roundi(absf(speed) * 3.6))
	if display.text != reading:
		display.text = reading
	var angle: float = move_toward(controls.angle, effort * .45, delta * 2.8)
	if is_equal_approx(angle, controls.angle):
		return
	controls.angle = angle
	var pivot: Vector3 = controls.pivot
	var rotation := Basis(Vector3.RIGHT, angle)
	for part: Node3D in controls.neutral:
		var rest: Transform3D = controls.neutral[part]
		part.transform = Transform3D(rotation * rest.basis, pivot + rotation * (rest.origin - pivot))


func _advance_service(delta: float, manual: bool, gas: float, brake: float) -> void:
	var world := get_parent()
	var turn: float = world._traffic_turn_intent(track, distance, 1.0, sections[0].basis.x, 14.0)
	for indicators in cab_indicators:
		indicators.advance(turn, delta, world.calm_mode or world.steady_player_lights)
	world.street_signals.advance_tram_crossings(delta)
	var parked_bounds: Array[AABB] = world._visible_parked_bounds()
	var users := _street_users(parked_bounds)
	users.append_array(_advance_road_cars(delta, users, parked_bounds, true))
	if delta > 0.0:
		_advance_return_train(delta, users, manual)
	if dwell>0:
		var previous_dwell := dwell
		dwell=maxf(0,dwell-delta)
		if not long_main_door_pose.is_valid():
			_exchange_riders(delta)
		if previous_dwell > DOOR_WARNING_TIME and dwell <= DOOR_WARNING_TIME:
			_warn_doors(door_chime, stations[posmod(next_stop - 1, stops.size())])
		var opening := smoothstep(0,DOOR_TRAVEL_TIME,minf(STOP_DURATION-dwell,dwell))
		if long_main_door_pose.is_valid():
			long_main_door_pose.call(stations[posmod(next_stop - 1, stops.size())], velocity, opening)
			if long_main_passenger_path.is_valid():
				_exchange_riders(delta)
		else:
			_pose_platform_doors(platform_door_leaves, boarding_steps, opening)
		return
	var length := track.get_baked_length()
	var remaining := distance_to_next_stop()
	var signal_gap: float = get_parent().street_signals.tram_clearance(distance,length)
	var stopping_gap := minf(remaining,signal_gap)
	var target := 7.0
	if manual:
		target = 0.0 if brake > 0.0 else (7.0 if gas > 0.0 else velocity)
	# Reserve the distance travelled this frame as well as the braking distance afterwards.
	var initial := velocity
	var half_change := SERVICE_BRAKE * delta * .5
	var approach_speed := sqrt(maxf(0,half_change*half_change + SERVICE_BRAKE*(2*stopping_gap-initial*delta))) - half_change
	var rate := SERVICE_BRAKE
	if brake > 0.0:
		rate = 126000.0 / Mass.TRAM_KG * brake
	elif manual and gas > 0.0 and approach_speed >= initial:
		rate *= gas
	# A light brake input must still respect the automatic approach curve.
	if approach_speed < initial:
		rate = maxf(rate, SERVICE_BRAKE)
	velocity = move_toward(initial, clampf(approach_speed, 0, target), delta * rate)
	var step := minf((initial + velocity) * .5 * delta, signal_gap)
	if step >= signal_gap: velocity = 0.0
	var safe_step := _safe_tram_step(step, users, track, distance) if long_main_bogies.is_empty() \
		else _safe_long_step(step, users, track, distance)
	if safe_step < step:
		step = safe_step
		velocity = 0
	if step <= 0.0 and remaining > .0001:
		return
	if remaining <= step + .0001:
		stop_at_station(next_stop)
		get_parent()._roll_wheels(section_axles, -remaining)
		return
	else:
		distance=fposmod(distance+step,length)
	place_sections()
	get_parent()._roll_wheels(section_axles, -step)

func restore_trip_distance(saved_distance: float, next_station: int, version: int) -> float:
	if version == 0:
		return migrate_trip_distance(saved_distance, next_station)
	if version != 1 or short_model_stops.is_empty():
		return saved_distance
	var length := track.get_baked_length()
	var previous := posmod(next_station - 1, stops.size())
	var next := next_station % stops.size()
	var old_leg := fposmod(short_model_stops[next] - short_model_stops[previous], length)
	var progress := clampf(fposmod(saved_distance - short_model_stops[previous], length) / old_leg, 0.0, 1.0)
	var leg := fposmod(stops[next] - stops[previous], length)
	return fposmod(stops[previous] + progress * leg, length)


func migrate_trip_distance(old_distance: float, next_station: int) -> float:
	# Baked stop offsets on the original twelve-metre curves.
	const OLD_STOPS := [0.0, 187.0, 361.890, 544.890, 705.780]
	var from_station := posmod(next_station - 1, stops.size())
	var to_station := from_station + 1
	var old_start: float = OLD_STOPS[from_station]
	var old_end: float = OLD_STOPS[to_station]
	var new_end := stops[to_station] if to_station < stops.size() else track.get_baked_length() + stops[0]
	var part := clampf(inverse_lerp(old_start, old_end, old_distance), 0.0, 1.0)
	return fposmod(lerpf(stops[from_station], new_end, part), track.get_baked_length())

func refresh_destination_displays(returning := false) -> void:
	var destination: String = STATION_NAMES[MEETING_STATIONS[return_stop] if returning else next_stop]
	var displays: Array = return_displays if returning else [next_stop_display, front_display, rear_display] + interior_displays
	for display: Label3D in displays:
		if not is_instance_valid(display):
			continue
		if display.get_meta("next_stop_caption", false):
			display.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
			display.text = tr("Next stop: %s") % tr(destination)
		else:
			display.text = destination
		get_parent()._fit_world_sign(display)

func stop_at_station(index: int) -> void:
	distance = stops[index]
	next_stop = (index + 1) % stops.size()
	refresh_destination_displays()
	velocity = 0
	dwell = STOP_DURATION
	exchange_finished = false
	place_sections()
	# A station jump starts a new dwell, with every door still closed.
	if long_main_door_pose.is_valid():
		long_main_door_pose.call(stations[index], velocity, 0.0)
	else:
		_pose_platform_doors(platform_door_leaves, boarding_steps, 0.0)


func place_sections() -> void:
	if long_main_bogies.is_empty():
		_place_train(track, distance, sections, gangways)
	else:
		Articulation.place(track, distance, track.get_baked_length(), sections, long_main_joints, long_main_bogies)

func _place_train(route: Curve3D, offset: float, cars: Array[Node3D], joints: Array[MeshInstance3D]) -> void:
	var length := route.get_baked_length()
	for i in cars.size():
		var car := cars[i]
		var car_offset := offset - CAR_SPACING * i
		car.transform = _track_pose(car_offset, route)
		for bogie: Node3D in car.find_children("TramBogie*", "Node3D", false, false):
			var center := car_offset - float(bogie.get_meta("center_offset"))
			var half_wheelbase := float(bogie.get_meta("half_wheelbase"))
			var bogie_pose := Articulation.bogie_pose(route, center, length, half_wheelbase)
			bogie.transform = car.transform.affine_inverse() * bogie_pose
	for i in joints.size():
		_shape_gangway(joints[i].mesh,cars[i].transform,cars[i+1].transform)

func _gangway_profile() -> PackedVector2Array:
	# A rounded rectangular diaphragm matches the rolled roof and lower skirts.
	# Intermediate points prevent a faceted shoulder as cars swing around a bend.
	var contour := PackedVector2Array()
	var radius := .19
	for corner in [Vector3(1.15-radius,2.61-radius,0),Vector3(-1.15+radius,2.61-radius,90),
			Vector3(-1.15+radius,.39+radius,180),Vector3(1.15-radius,.39+radius,270)]:
		for i in 6:
			var angle := deg_to_rad(corner.z+18*i)
			contour.append(Vector2(corner.x+radius*cos(angle),corner.y+radius*sin(angle)))
	return contour

func _shape_gangway(mesh: ArrayMesh, leading: Transform3D, trailing: Transform3D) -> void:
	# The bellows use flat normals per fold panel. Submit packed geometry in
	# two surfaces instead of issuing a rendering-server call per vertex.
	var count := gangway_contour.size()
	var profile := PackedFloat32Array([1.0, .989, .932, .989])
	var rings := 4 * profile.size()
	if gangway_indices.is_empty():
		gangway_indices.resize(rings * count * 6)
		for i in rings * count:
			var v := i * 4
			var j := i * 6
			gangway_indices[j] = v
			gangway_indices[j+1] = v+1
			gangway_indices[j+2] = v+2
			gangway_indices[j+3] = v+2
			gangway_indices[j+4] = v+1
			gangway_indices[j+5] = v+3
	# The fold profile repeats every four rings. Transform each profile's
	# endpoints once, then interpolate them for every ring.
	var starts := PackedVector3Array()
	var ends := PackedVector3Array()
	starts.resize(profile.size() * count)
	ends.resize(profile.size() * count)
	for band in profile.size():
		var inset := profile[band]
		for k in count:
			var point := gangway_contour[k]
			var x := point.x * inset
			var y := 1.5 + (point.y - 1.5) * inset
			var index := band * count + k
			starts[index] = leading * Vector3(x, y, 2.19)
			ends[index] = trailing * Vector3(x, y, -2.19)
	var points := PackedVector3Array()
	points.resize((rings+1)*count)
	for ridge in rings+1:
		var t := float(ridge) / rings
		var band_start := (ridge % profile.size()) * count
		for k in count:
			points[ridge*count+k] = starts[band_start+k].lerp(ends[band_start+k], t)
	var vertices := PackedVector3Array()
	var normals := PackedVector3Array()
	vertices.resize(rings*count*4)
	normals.resize(rings*count*4)
	for ridge in rings:
		for k in count:
			var j := (k+1)%count
			var a := points[ridge*count+k]
			var b := points[ridge*count+j]
			var c := points[(ridge+1)*count+k]
			var d := points[(ridge+1)*count+j]
			var normal := (b-a).cross(c-a).normalized()
			var v := (ridge*count+k)*4
			vertices[v] = a
			vertices[v+1] = c
			vertices[v+2] = b
			vertices[v+3] = d
			normals[v] = normal
			normals[v+1] = normal
			normals[v+2] = normal
			normals[v+3] = normal
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_INDEX] = gangway_indices
	mesh.clear_surfaces()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	mesh.surface_set_material(0,bellows_finish)
	# The floor follows both thresholds as the cars swing apart.
	var ll := leading * Vector3(-.83,.505,2.19)
	var lr := leading * Vector3(.83,.505,2.19)
	var tl := trailing * Vector3(-.83,.505,-2.19)
	var tr := trailing * Vector3(.83,.505,-2.19)
	var up := (leading.basis.y+trailing.basis.y).normalized()
	var floor_arrays := []
	floor_arrays.resize(Mesh.ARRAY_MAX)
	floor_arrays[Mesh.ARRAY_VERTEX] = PackedVector3Array([ll,lr,tl,lr,tr,tl])
	floor_arrays[Mesh.ARRAY_NORMAL] = PackedVector3Array([up,up,up,up,up,up])
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, floor_arrays)
	mesh.surface_set_material(1,gangway_floor_finish)
