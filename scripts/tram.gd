extends Node3D

const STATION_NAMES := ["Västra torget", "Lindparken", "Verkstadstorget", "Norra allén"]
const STATION_CENTRES := [Vector2(-193,35), Vector2(-370,35), Vector2(-378,-48), Vector2(-195,-48)]
const WEST := -420.0
const EAST := -150.0
const NORTH := -48.0
const SOUTH := 35.0
const RADIUS := 12.0
const LANE_OFFSET := 6.0
var stations: Array[Node3D] = []
var road_cars: Array[Dictionary] = []

const Mass := preload("res://vehicles/mass.gd")
const SERVICE_BRAKE := 75600.0 / Mass.TRAM_KG
const CAB_REACH := 2.98
const FullTramGeometry := preload("res://scripts/full_tram_geometry.gd")
const FullTramModel := preload("res://scripts/full_tram_model.gd")
const ROLLING_SOUND := preload("res://audio/tram_rolling.wav")
const ROLLING_SOUND_RANGE := 30.0
const SPEED_OF_SOUND := 343.0

const TRACK_OFFSET := 3.25
const PLATFORM_TRACK_SPACING := 5.6
const PLATFORM_START := -4.0
const PLATFORM_END := 20.25
const PLATFORM_LENGTH := PLATFORM_END - PLATFORM_START
const PLATFORM_CENTER := (PLATFORM_END + PLATFORM_START) * .5
const MEETING_STATIONS := [0, 2]
var street_axis := Curve3D.new()
var track := Curve3D.new()
var return_track := Curve3D.new()
var return_sections: Array[Node3D] = []
var full_return: FullTramModel
var full_main: FullTramModel
var _saloon_lights: Array[SpotLight3D] = []
var _saloon_fill: Dictionary[Material, StandardMaterial3D] = {}
var _saloon_fabric := ShaderMaterial.new()
var _return_opening := 0.0
var return_axles: Array[Node3D] = []
var return_gangways: Array[MeshInstance3D] = []
var return_stops: Array[float] = []
var return_displays: Array[Label3D] = []
var return_distance := 0.0
var return_velocity := 0.0
var return_stop := 0
var return_waiting := true
var return_wait_seconds := 0.0
var sections: Array[Node3D] = []
var section_axles: Array[Node3D] = []
var cab_indicators: Array[RefCounted] = []
var gangways: Array[MeshInstance3D] = []
var gangway_contour := _gangway_profile()
var bellows_finish := StandardMaterial3D.new()
const CAR_SPACING := 4.83
const HALF_WHEELBASE := .91
var boarding_steps: Array[Node3D] = []
var _main_signal_stops := PackedFloat64Array()
var _return_signal_stops := PackedFloat64Array()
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
var rolling_sound: AudioStreamPlayer3D
var return_rolling_sound: AudioStreamPlayer3D
const STOP_DURATION := 6.0
const DOOR_TRAVEL_TIME := 0.85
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
	var return_axis := Curve3D.new()
	for corner in [
		[Vector2(WEST+RADIUS,SOUTH-RADIUS),PI/2],
		[Vector2(WEST+RADIUS,NORTH+RADIUS),PI],
		[Vector2(EAST-RADIUS,NORTH+RADIUS),PI*1.5],
		[Vector2(EAST-RADIUS,SOUTH-RADIUS),0.0]
	]:
		var centre: Vector2 = corner[0]
		const RETURN_RADIUS_EXTRA := 7.0
		var return_radius := RADIUS+RETURN_RADIUS_EXTRA
		var return_centre := centre + Vector2(
			1.0 if centre.x < (WEST+EAST)*.5 else -1.0,
			1.0 if centre.y < (NORTH+SOUTH)*.5 else -1.0)*RETURN_RADIUS_EXTRA
		for i in 17:
			var angle: float = corner[1] + PI*.5*i/16
			var radial := Vector3(cos(angle),0,sin(angle))
			var origin := Vector3(centre.x,.04,centre.y)
			corners.append(origin + radial * RADIUS)
			outer_corners.append(origin + radial * (RADIUS + TRACK_OFFSET))
			return_axis.add_point(Vector3(return_centre.x,.04,return_centre.y) + radial*return_radius)
	# Keep the distance origin fixed for saved driving sessions.
	var start := Vector3(-183,.04,SOUTH)
	street_axis.add_point(start)
	track.add_point(start + Vector3.BACK * TRACK_OFFSET)
	for i in corners.size():
		street_axis.add_point(corners[i])
		track.add_point(outer_corners[i])
	street_axis.add_point(start)
	track.add_point(start + Vector3.BACK * TRACK_OFFSET)
	# The inner track makes room for the island platforms without moving the road lanes.
	return_axis.add_point(start,Vector3.ZERO,Vector3.ZERO,0)
	return_axis.add_point(start)
	var length := return_axis.get_baked_length()
	var count := ceili(length/.75)
	const RETURN_TRACK_INSET := 1.15
	var station_offsets := PackedFloat32Array()
	for stop: Vector2 in STATION_CENTRES:
		station_offsets.append(return_axis.get_closest_offset(Vector3(stop.x,.04,stop.y)))
	for i in range(count+1):
		var offset := length*(count-i)/count
		var pose := _track_pose(offset,return_axis)
		var shift := RETURN_TRACK_INSET
		for station_offset in station_offsets:
			var from_stop := wrapf(offset-station_offset,-length*.5,length*.5)
			var beyond_deck := maxf(from_stop+PLATFORM_START,-from_stop-PLATFORM_END)
			var platform_blend := 1.0-smoothstep(.75,13.0,beyond_deck)
			shift = maxf(shift,lerpf(RETURN_TRACK_INSET,PLATFORM_TRACK_SPACING-TRACK_OFFSET,platform_blend))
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
	# Local batches let the compatibility renderer select lights near each stretch.
	var cells := {}
	for pose in transforms:
		var cell := Vector2i(floori(pose.origin.x/24), floori(pose.origin.z/24))
		if not cells.has(cell): cells[cell] = []
		cells[cell].append(pose)
	for poses: Array in cells.values():
		var batch := MultiMesh.new()
		batch.transform_format = MultiMesh.TRANSFORM_3D
		batch.mesh = box
		batch.instance_count = poses.size()
		for i in poses.size(): batch.set_instance_transform(i,poses[i])
		var model := MultiMeshInstance3D.new()
		model.name = label
		model.multimesh = batch
		add_child(model,true)

func _build_trackbed() -> void:
	var world := get_parent()
	var porcelain: StandardMaterial3D = world._material(Color("#d4ceba"), .46)
	var length := track.get_baked_length()
	_build_grass_reservation(world.soil_finish)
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
			if _near_platform(pole):
				continue
			var arm_color := Color("#66746f")
			get_parent()._make_roadside_solid("Contact mast", Vector3(.11, 4.79, .11),
				pole + Vector3.UP * 2.31, Color("#698076"), false, self)
			get_parent()._make_box("Contact mast base plate", Vector3(.24, .055, .24),
				pole + Vector3.UP * .01, arm_color, false, self)
			world._make_box("Contact mast concrete footing", Vector3(.31, .125, .31),
				pole - Vector3.UP * .08, Color("#969288"), false, self)
			for bolt_x in [-.086, .086]:
				for bolt_z in [-.086, .086]:
					world._make_box("Contact mast anchor nut", Vector3(.027, .019, .027),
						pole + Vector3(bolt_x, .044, bolt_z), Color("#a0a7a4"), false, self)
			var return_wire := return_track.get_closest_point(pole) + Vector3.UP * 4.24
			beam(return_wire, pole + Vector3.UP * 4.39, .07, .06, arm_color)
			beam(pole + Vector3.UP * 4.39, mid + Vector3.UP * 4.24, .07, .06, arm_color)
			get_parent()._make_box("Contact wire hanger", Vector3(.035, .049, .035),
				mid + Vector3.UP * 4.2425, Color("#54635f"), false, self)
			beam(mid + Vector3.UP * 4.207 - heading.z * .061,
				mid + Vector3.UP * 4.207 + heading.z * .061, .048, .030, Color("#54635f"))
			beam(pole + Vector3.UP * 4.65, mid - heading.x * .38 + Vector3.UP * 4.28,
				.035, .032, arm_color)
			var insulator := mid - heading.x * .21 + Vector3.UP * 4.26
			var arm_axis := (heading.x * 1.57 - Vector3.UP * .15).normalized()
			world._tube_between(self, insulator - arm_axis * .082,
				insulator + arm_axis * .082, .048, porcelain)
			for ring in [-1, 0, 1]:
				var fin_center: Vector3 = insulator + arm_axis * (.049 * ring)
				world._tube_between(self, fin_center - arm_axis * .008,
					fin_center + arm_axis * .008, .067, porcelain)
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

func _build_grass_reservation(finish: Material) -> void:
	# Join the offset edges at every section so the grass has no seams in bends.
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	surface.set_material(finish)
	var length := street_axis.get_baked_length()
	var segments := ceili(length/1.1)
	for index in range(segments+1):
		var offset := length*(index%segments)/segments
		var point := street_axis.sample_baked(offset) - Vector3.UP*.032
		var before := street_axis.sample_baked(fposmod(offset-.2,length))
		var after := street_axis.sample_baked(fposmod(offset+.2,length))
		var right := Basis.looking_at(before.direction_to(after)).x
		for side in [-1,1]:
			var edge: Vector3 = point+right*(4.075*side)
			surface.set_normal(Vector3.UP)
			surface.set_uv(Vector2(edge.x,edge.z))
			surface.add_vertex(edge)
		if index > 0:
			var first := (index-1)*2
			for vertex in [first,first+2,first+1,first+1,first+2,first+3]:
				surface.add_index(vertex)
	var grass := MeshInstance3D.new()
	grass.name = "Grass reservation"
	grass.mesh = surface.commit()
	grass.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(grass)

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

func _ready() -> void:
	var world := get_parent()
	_build_track()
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
	studs.material = world._material(Color("#f3d67b"))
	var tactile_pattern := MultiMesh.new()
	tactile_pattern.transform_format = MultiMesh.TRANSFORM_3D
	tactile_pattern.mesh = studs
	var stud_pairs := floori((PLATFORM_LENGTH-.44)/.09)+1
	tactile_pattern.instance_count = stud_pairs * 2
	for i in stud_pairs:
		for row in 2:
			var at := Vector3(1.65 + row * .08, .314, PLATFORM_START + .22 + i * .09)
			tactile_pattern.set_instance_transform(i * 2 + row, Transform3D(Basis.IDENTITY, at))
	for i in STATION_CENTRES.size():
		var point: Vector2 = STATION_CENTRES[i]
		var offset := track.get_closest_offset(Vector3(point.x,.04,point.y))
		stops.append(offset)
		var station := Node3D.new()
		add_child(station)
		stations.append(station)
		station.position = track.sample_baked(offset)
		station.look_at(track.sample_baked(offset+.2))
		# Stops lie on the straight portions with space for all three cars.
		var platform := world._make_box("Island platform", Vector3(2.55, .34, PLATFORM_LENGTH),
			Vector3(2.81, .12, PLATFORM_CENTER), Color.WHITE, false, station) as MeshInstance3D
		platform.material_override = platform_finish
		world._make_box("Tactile strip",Vector3(.18,.019,PLATFORM_LENGTH-.2),Vector3(1.69,.299,PLATFORM_CENTER),Color("#edce73"),false,station)
		world._make_box("Opposite tactile strip",Vector3(.18,.019,PLATFORM_LENGTH-.2),Vector3(3.92,.299,PLATFORM_CENTER),Color("#edce73"),false,station)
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
		var toe := station.to_global(Vector3(2.81,0,-7))
		var bottom: float = world._surface_height(toe.x,toe.z) - station.position.y
		ramp_starts.append(bottom)
		var rise := .29 - bottom
		var angle := -atan2(rise,3.0)
		var ramp := world._make_box("Platform access ramp",Vector3(2.55,.09,Vector2(3,rise).length()),Vector3(2.81,(bottom+.29)*.5,-5.5),Color("#c4bbaa"),false,station) as MeshInstance3D
		ramp.rotation.x = angle
		ramp.position -= ramp.basis.y*.045
		ramp.material_override = platform_finish
		# The level approach to the ramp crosses the tracks and the adjacent traffic lanes.
		for stripe in range(-12,15):
			var paint_at := Vector3(2.81+stripe*.68,0,-8.06)
			var street_at := station.to_global(paint_at)
			paint_at.y = world._surface_height(street_at.x,street_at.z) - station.position.y + .012
			var paint := world._make_box("Pedestrian access",Vector3(.40,.014,1.95),paint_at,Color.WHITE,false,station) as MeshInstance3D
			paint.material_override = world.marking_finish
		var roof := world._make_box("Shelter roof", Vector3(2.1, .12, 5.2),
			Vector3(3, 2.7, 0), Color.WHITE, false, station) as MeshInstance3D
		roof.material_override = roof_finish
		for edge_x in [1.95, 4.05]:
			world._make_box("Canopy folded edge", Vector3(.055, .18, 5.20), Vector3(edge_x, 2.71, 0), Color("#35464d"), false, station)
		for z in [-2.60, 2.60]:
			world._make_box("Canopy end cap", Vector3(2.14, .18, .054), Vector3(3, 2.71, z), Color("#35464d"), false, station)
		for seam in range(-4, 5):
			world._make_box("Canopy standing seam", Vector3(2.03, .022, .031), Vector3(3, 2.763, .52 * seam), Color("#687981"), false, station)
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
		world._make_roadside_solid("Bench seat",Vector3(.43,.085,2.5),Vector3(3.53,.80,0),Color("#a87547"),false,station)
		for slat in 3:
			world._make_box("Bench back slat", Vector3(.067, .083, 2.5),
				Vector3(3.72, .962 + .098 * slat, 0), Color("#a87547").lightened(.06 * slat), false, station)
		for z in [-.9,.9]:
			world._make_box("Bench leg",Vector3(.25,.44,.08),Vector3(3.53,.55,z),Color("#49565c"),false,station)
			world._make_box("Bench floor plate", Vector3(.30, .026, .15),
				Vector3(3.53, .316, z), Color("#49565c"), false, station)
			world._make_box("Bench backrest upright", Vector3(.044, .55, .065),
				Vector3(3.758, .934, z), Color("#49565c"), false, station)
			world._make_box("Bench seat bracket", Vector3(.36, .050, .10),
				Vector3(3.61, .749, z), Color("#49565c"), false, station)
			for slat in 3:
				world._make_box("Bench slat fastener", Vector3(.008, .018, .018),
					Vector3(3.686, .962 + .098 * slat, z), Color("#b4bcbf"), false, station)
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
		interior_displays.append(display)
		_fit_stop_display_frame(world, display, 1.15, .16)
		var saloon := preload("res://vehicles/tram_saloon.glb").instantiate() as Node3D
		car.add_child(saloon)
		for axle: Node3D in saloon.find_children("TramWheelset*","Node3D",true,false):
			axle.set_meta("radius",.27)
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
				var side_name := "PlatformDoor" if s == 1 else "StreetDoor"
				leaf.name = side_name + ("Ahead" if opening_direction < 0 else "Behind")
				if s == 1:
					platform_door_leaves.append(leaf)
		if i==1:
			_mark_stroller_bay(car)
			var steel := Color("#384448")
			world._make_box("Pantograph mounting tray", Vector3(1.05, .075, 1.26), Vector3(0, 2.735, .25), steel, false, car)
			var insulator: StandardMaterial3D = world._material(Color("#826650"),.39)
			var fastener: StandardMaterial3D = world._material(Color("#929c9d"),.48)
			fastener.metallic = .55
			for mount_x in [-.37, .37]:
				for mount_z in [-.15, .65]:
					var base := Vector3(mount_x,2.77,mount_z)
					world._make_box("Pantograph insulator base plate", Vector3(.186,.012,.194),
						base + Vector3.UP*.007, steel.lightened(.14), false, car)
					var core: MeshInstance3D = world._tube_between(car,base + Vector3.UP*.012,
						base + Vector3.UP*.08,.039,insulator)
					core.name = "Pantograph insulator core"
					for height in [.023,.044,.065]:
						var rib: MeshInstance3D = world._tube_between(car,base + Vector3.UP*height,
							base + Vector3.UP*(height+.005),.068,insulator)
						rib.name = "Pantograph insulator shed"
					for corner in [Vector3(-.072,0,-.076),Vector3(-.072,0,.076),
							Vector3(.072,0,-.076),Vector3(.072,0,.076)]:
						var bolt: MeshInstance3D = world._tube_between(car,base+corner+Vector3.UP*.012,
							base+corner+Vector3.UP*.024,.011,fastener)
						bolt.name = "Pantograph base fastener"
			world._make_box("Pantograph hinge bed", Vector3(.94, .07, 1.05),
				Vector3(0, 2.88, .25), steel, false, car)
			beam(Vector3(-.40, 3.53, -.54), Vector3(.40, 3.53, -.54), .095, .095, steel.lightened(.17), car)
			beam(Vector3(-.43, 4.13, 0), Vector3(.43, 4.13, 0), .065, .065, steel.lightened(.17), car)
			for side in [-1,1]:
				var heel := Vector3(side*.33,2.87,.67)
				var elbow := Vector3(side*.28,3.53,-.54)
				var crown := Vector3(side*.39,4.13,0)
				beam(heel,elbow,.065,.083,steel,car)
				beam(elbow,crown,.048,.065,steel,car)
			world._make_box("Contact shoe carrier", Vector3(1.22, .047, .17), Vector3(0, 4.145, 0), steel, false, car)
			for z in [-.049, .049]:
				world._make_box("Carbon contact strip", Vector3(1.18, .024, .045), Vector3(0, 4.178, z), Color("#262a2a"), false, car)
			for side in [-1, 1]:
				beam(Vector3(side * .59, 4.174, 0), Vector3(side * .75, 4.08, 0), .037, .051, steel, car)
		if i in [0, 2]:
			var cab := preload("res://vehicles/tram_cab.glb").instantiate() as Node3D
			var end := -1 if i == 0 else 1
			cab.rotation.y = 0 if i == 0 else PI
			car.add_child(cab)
			if i == 0:
				world._fit_occupant_glazing(cab, "Swept cab shell", "Cab safety glass")
				_fit_driver_cab(world, cab)
			var indicators := preload("res://scripts/turn_indicators.gd").new()
			indicators.fit_anchors(car, [Vector3(-.86, .825, end * 2.89)],
				[Vector3(.86, .825, end * 2.89)], Vector3(.14, .045, .024))
			cab_indicators.append(indicators)
			if i == 2:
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
			for side in [-1,1]:
				var headlight := SpotLight3D.new()
				headlight.position = Vector3(side*.86,.955,-2.97)
				headlight.rotation_degrees.x = -8
				headlight.spot_range = 24
				headlight.spot_angle = 24
				headlight.light_color = Color("#fff1dc")
				headlight.distance_fade_enabled = true
				headlight.distance_fade_begin = 38
				headlight.visible = world.last_night > .05
				headlight.light_energy = 2.8 * maxf(world.last_night,0.0)
				car.add_child(headlight)
				world.traffic_headlights.append(headlight)
			next_stop_display = sign_at(car,STATION_NAMES[next_stop],Vector3(1.23,2.48,-1.32),PI/2,.0044)
			next_stop_display.modulate = Color("#ffbd58")
			next_stop_display.outline_size = 0
			world._size_world_sign(next_stop_display, 1.64)
			_fit_stop_display_frame(world, next_stop_display, 1.68, .25)
			world._make_box("Door notice",Vector3(.035,.32,1.4),Vector3(1.21,1.04,1.46),Color("#174460"),false,car)
			var notice := sign_at(car,"We don’t go to Ekerö",Vector3(1.24,1.04,1.46),PI/2,.003)
			world._size_world_sign(notice,1.32)
	bellows_finish.albedo_color = Color("#41494b")
	bellows_finish.cull_mode = BaseMaterial3D.CULL_DISABLED
	for joint in sections.size()-1:
		var gangway := MeshInstance3D.new()
		gangway.mesh = ImmediateMesh.new()
		gangway.material_override = bellows_finish
		add_child(gangway)
		gangways.append(gangway)
	_build_full_main_train()
	distance = stops[0]
	place_sections()
	_build_return_train()
	var sample := ROLLING_SOUND.duplicate() as AudioStreamWAV
	sample.loop_mode = AudioStreamWAV.LOOP_FORWARD
	sample.loop_end = roundi(sample.get_length() * sample.mix_rate)
	rolling_sound = _rolling_source(sections[1], sample)
	return_rolling_sound = _rolling_source(return_sections[1], sample)
	onboard_rider = _new_rider(sections[1] if full_main != null else sections[0], Color("#925649"), Vector3(.36,.35,0) if full_main != null else Vector3(.36,.51,.13))
	var initial_queue_z := PLATFORM_CENTER - .83 if full_main != null else -.70
	for i in stations.size():
		platform_riders.append(_new_rider(stations[i], Color.from_hsv(.16 + i * .16, .45, .7), Vector3(2.36, .29, initial_queue_z)))
	for i in 4:
		var travel := 1 if i%2==0 else -1
		var offset := (i+.35)*length/4
		var pose := _carriageway_pose(offset,travel)
		var scene := "res://vehicles/traffic_suv_blue.glb" if travel>0 else "res://vehicles/traffic_suv_silver.glb"
		var actor: Node3D = world._spawn_traffic(scene,pose.origin.x,pose.origin.z,travel,4.8)
		var road_car: Dictionary = world.traffic_data.pop_back()
		road_car.offset = offset
		road_cars.append(road_car)
		actor.transform = pose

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

func update_rolling_sounds(listener_position: Vector3) -> void:
	_update_rolling_source(rolling_sound, sections, velocity if dwell <= 0.0 else 0.0, listener_position)
	_update_rolling_source(return_rolling_sound, return_sections, return_velocity if not return_waiting else 0.0, listener_position)

func stop_rolling_sounds() -> void:
	if is_instance_valid(rolling_sound):
		rolling_sound.stop()
		return_rolling_sound.stop()

func _update_rolling_source(source: AudioStreamPlayer3D, cars: Array[Node3D], speed: float, listener_position: Vector3) -> void:
	if speed <= .12:
		source.stop()
		return
	var closest := source.global_position
	var toward_listener_speed := 0.0
	var distance_squared := INF
	for index in cars.size():
		var pose := cars[index].global_transform
		var center := pose * Vector3(0, .3, 0)
		var front := CAB_REACH if index == 0 else CAR_SPACING * .5
		var back := CAB_REACH if index == cars.size() - 1 else CAR_SPACING * .5
		if (full_return != null and cars == return_sections) or (full_main != null and cars == sections):
			var bounds := (cars[index] as MeshInstance3D).get_aabb()
			front = -bounds.position.z
			back = bounds.end.z
		var point := Geometry3D.get_closest_point_to_segment(listener_position,
			center - pose.basis.z * front, center + pose.basis.z * back)
		var candidate_distance := point.distance_squared_to(listener_position)
		if candidate_distance < distance_squared:
			closest = point
			distance_squared = candidate_distance
			# Update from the car's motion, not the sound emitter sliding along it.
			toward_listener_speed = speed * (-pose.basis.z).dot(point.direction_to(listener_position))
	if distance_squared >= ROLLING_SOUND_RANGE * ROLLING_SOUND_RANGE:
		source.stop()
		return
	source.global_position = closest
	var pace := clampf(speed / 7.0, 0.0, 1.0)
	source.volume_db = lerpf(-32.0, -9.0, smoothstep(0.0, 1.0, pace))
	var doppler := SPEED_OF_SOUND / (SPEED_OF_SOUND - toward_listener_speed)
	source.pitch_scale = lerpf(.76, 1.0, pace) * doppler
	if not source.playing:
		source.play()

func _build_return_train() -> void:
	var world := get_parent()
	if _build_full_return_train():
		return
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
		gangway.mesh = ImmediateMesh.new()
		gangway.material_override = bellows_finish
		add_child(gangway)
		return_gangways.append(gangway)
	return_distance = return_stops[0]
	_place_train(return_track, return_distance, return_sections, return_gangways)

func _build_full_main_train() -> void:
	var train := FullTramModel.new()
	add_child(train)
	if not train.configure():
		train.free()
		push_warning("Could not load the full-length playable tram.")
		return
	full_main = train
	var world := get_parent()
	var chime := door_chime.duplicate(0) as AudioStreamPlayer3D
	for headlight in world.traffic_headlights.duplicate():
		if sections.any(func(car: Node3D): return car.is_ancestor_of(headlight)):
			world.traffic_headlights.erase(headlight)
	for car in sections:
		car.free()
	for joint in gangways:
		joint.free()
	gangways.clear()
	cab_indicators.clear()
	platform_door_leaves.clear()
	boarding_steps.clear()
	interior_displays.clear()
	sections.assign([train.cars[2], train.cars[0], train.cars[1]])
	section_axles.assign(train.axles)
	door_chime = chime
	sections[1].add_child(chime)
	for car in sections:
		_add_full_tram_passengers(car)
		_fit_full_tram_saloon(car)
	_mount_full_driver(train)
	_fit_full_end_lights(train)
	var displays := _full_destination_displays(train, STATION_NAMES[next_stop])
	front_display = displays[0]
	rear_display = displays[1]
	for car in sections:
		var display := sign_at(car, STATION_NAMES[next_stop], Vector3(0, 2.45, -1.05), 0, .002)
		display.modulate = Color("#ffbd58")
		display.outline_size = 0
		world._size_world_sign(display, 1.15)
		_fit_stop_display_frame(world, display, 1.19, .18)
		interior_displays.append(display)
	next_stop_display = interior_displays[1]
	var span := track.get_baked_length()
	for index in stations.size():
		var station := stations[index]
		var deck := station.get_node("Island platform") as MeshInstance3D
		stops[index] = _full_station_offset(index)
		train.place(track, stops[index], span)
		var doors := train.doors.doorway_centers_at(deck)
		for door in doors.size():
			var door_z := station.to_local(doors[door]).z
			for side in [-1, 1]:
				var marker := station.get_node("Boarding chevron %d %d" % [door, side]) as MeshInstance3D
				marker.position.z = door_z + side * .13

func _mount_full_driver(train: FullTramModel) -> void:
	var cab := Node3D.new()
	cab.name = "Full-length driver cab"
	cab.position.z = -1.60
	train.cars[2].add_child(cab)
	_fit_driver_cab(get_parent(), cab)

func _fit_full_end_lights(train: FullTramModel) -> void:
	var world := get_parent()
	for car: Node3D in [train.cars[2], train.cars[1]]:
		var leading := car == train.cars[2]
		var lenses := car.find_children("Round cab lens*", "MeshInstance3D", false, false)
		lenses.append_array(car.find_children("Upper cab marker*", "MeshInstance3D", false, false))
		for lens: MeshInstance3D in lenses:
			var upper := lens.name.begins_with("Upper cab marker")
			var headlamp := upper or absf(lens.position.x) > .71
			var finish := lens.get_active_material(0).duplicate() as StandardMaterial3D
			lens.material_override = finish
			finish.emission_enabled = headlamp == leading
			if not finish.emission_enabled:
				continue
			finish.emission = Color("#fff1dc") if leading else Color("#ff2836")
			finish.emission_energy_multiplier = 1.4
			if not leading or upper:
				continue
			var beam := SpotLight3D.new()
			beam.name = "A35 forward beam"
			beam.position = lens.position + Vector3(0, 0, -.05)
			beam.rotation_degrees.x = -8
			beam.spot_range = 24
			beam.spot_angle = 24
			beam.light_color = finish.emission
			beam.distance_fade_enabled = true
			beam.distance_fade_begin = 38
			beam.visible = world.last_night > .05
			beam.light_energy = 2.8 * maxf(world.last_night, 0.0)
			car.add_child(beam, true)
			world.traffic_headlights.append(beam)

func _full_destination_displays(train: FullTramModel, destination: String) -> Array[Label3D]:
	var displays: Array[Label3D] = []
	for car: Node3D in [train.cars[2], train.cars[1]]:
		var screen := car.find_child("Destination display glass*", false, false) as MeshInstance3D
		var bounds := screen.get_aabb()
		var front := -1.0 if car == train.cars[2] else 1.0
		var center := bounds.get_center()
		center.z = (bounds.position.z if front < 0 else bounds.end.z) - front * .10 * bounds.size.y + front * .008
		var display := sign_at(screen, destination, center, PI if front < 0 else 0.0, .0025)
		display.rotation.x = -atan(.20)
		display.modulate = Color("#ffc268")
		display.outline_size = 0
		get_parent()._size_world_sign(display, bounds.size.x * .85)
		displays.append(display)
	return displays

func main_track_envelope() -> Vector2:
	if full_main != null:
		return FullTramGeometry.route_envelope(track, distance, track.get_baked_length())
	return Vector2(-((sections.size() - 1) * CAR_SPACING + CAB_REACH), CAB_REACH)

func _build_full_return_train() -> bool:
	var train := FullTramModel.new()
	add_child(train)
	if not train.configure():
		train.free()
		push_warning("Could not load the full-length return tram.")
		return false
	full_return = train
	return_sections.assign([train.cars[2], train.cars[0], train.cars[1]])
	for car in return_sections:
		_add_full_tram_passengers(car)
		_fit_full_tram_saloon(car)
	return_axles.assign(train.axles)
	_mount_full_driver(train)
	_fit_full_end_lights(train)
	return_door_chime = sections[1].get_node("DoorChime").duplicate(0) as AudioStreamPlayer3D
	return_sections[1].add_child(return_door_chime)
	for index in MEETING_STATIONS:
		var deck := stations[index].get_node("Island platform") as MeshInstance3D
		return_stops.append(return_track.get_closest_offset(to_local(deck.to_global(deck.get_aabb().get_center()))))
	return_displays.assign(_full_destination_displays(train, STATION_NAMES[MEETING_STATIONS[0]]))
	var span := return_track.get_baked_length()
	for index in MEETING_STATIONS.size():
		var station := stations[MEETING_STATIONS[index]]
		var deck := station.get_node("Island platform") as MeshInstance3D
		train.place(return_track, return_stops[index], span)
		var centers := train.doors.doorway_centers_at(deck)
		for door in centers.size():
			var door_z := station.to_local(centers[door]).z
			for side in [-1, 1]:
				var stripe := station.get_node("Return door chevron %d %d" % [door, side]) as MeshInstance3D
				stripe.position.z = door_z + side * .13
	return_distance = return_stops[0]
	train.place(return_track, return_distance, return_track.get_baked_length())
	return true

func return_track_envelope() -> Vector2:
	if full_return != null:
		return FullTramGeometry.route_envelope(return_track, return_distance, return_track.get_baked_length())
	return Vector2(-((return_sections.size() - 1) * CAR_SPACING + CAB_REACH), CAB_REACH)

func _fit_driver_cab(world: Node3D, cab: Node3D) -> void:
	var driver_mount := Node3D.new()
	driver_mount.name = "TramDriver"
	driver_mount.rotation.y = PI
	cab.add_child(driver_mount)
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
	world._make_box("Driver console", Vector3(.83,.095,.23),
		Vector3(0,1.335,-2.755), shell, false, cab)
	world._make_box("Tram console display", Vector3(.22,.011,.10),
		Vector3(0,1.386,-2.779), Color("#477681"), false, cab)
	world._make_box("Traction lever", Vector3(.064,.062,.047),
		Vector3(-.143,1.391,-2.733), Color("#25292e"), false, cab)
	for key in [-1, 0, 1]:
		world._make_box("Tram console key", Vector3(.029,.012,.026),
			Vector3(.113+key*.037,1.389,-2.724), Color("#729288"), false, cab)

func _add_saloon_passengers(world: Node3D, saloon: Node3D) -> void:
	var passengers := Node3D.new()
	passengers.name = "SeatedPassengers"
	saloon.add_child(passengers)
	# The aisle and wheel covers share a baked mesh, so its bounds cannot distinguish their heights.
	const AISLE_TOP := .509
	const WHEEL_COVER_TOP := .586
	var shoe_bottom := preload("res://characters/Trainer.obj").get_aabb().position.y
	# These seat centres and the .99 m cushion top match the saloon model.
	for bay in [-1.425, 1.295]:
		for seat_x in [-.86, .462, .88]:
			for row in [-.36, .36]:
				if world.traffic_occupant_random.randf() >= .38:
					continue
				var rider: Node3D = world._add_seated_occupant(passengers, "Tram", Vector3.ZERO, false, false)
				rider.rotation.y = 0.0 if bay > 0.0 else PI
				rider.position = Vector3(seat_x, .99 - .64 * rider.scale.y - .012, -bay - row)
				var window_seat: bool = absf(seat_x) > .70
				var floor_y := WHEEL_COVER_TOP if window_seat else AISLE_TOP
				var ankle_x := .15 if window_seat else .09
				var ankle_y := (floor_y - rider.position.y) / rider.scale.y + .045 - shoe_bottom
				world._build_driving_legs(rider, "Tram passenger legs", Vector3(.16,.71,-.32), Vector3(ankle_x,ankle_y,-.32))
				rider.get_node("Tram passenger legs").show()

func _add_full_tram_passengers(car: Node3D) -> void:
	var world := get_parent()
	var seats := car.find_children("Passenger seat*", "Node3D", false, false)
	if seats.is_empty():
		return
	var passengers := Node3D.new()
	passengers.name = "SeatedPassengers"
	car.add_child(passengers)
	var shoe_bottom := preload("res://characters/Trainer.obj").get_aabb().position.y
	for index in seats.size():
		if index > 0 and world.traffic_occupant_random.randf() >= .23:
			continue
		var seat := seats[index] as Node3D
		var cushion := seat.find_child("Upholstered cushion*", false, false) as MeshInstance3D
		var floor_y := seat.position.y
		var cushion_y := floor_y + cushion.position.y + cushion.get_aabb().end.y
		var rider: Node3D = world._add_seated_occupant(passengers, "Tram", Vector3.ZERO, false, false)
		rider.rotation.y = seat.rotation.y
		rider.position = Vector3(seat.position.x, cushion_y - .64 * rider.scale.y - .012, seat.position.z)
		var ankle_y := (floor_y - rider.position.y) / rider.scale.y + .045 - shoe_bottom
		world._build_driving_legs(rider, "Tram passenger legs", Vector3(.16, .71, -.32), Vector3(.09, ankle_y, -.33))
		rider.get_node("Tram passenger legs").show()

func _fit_full_tram_saloon(car: Node3D) -> void:
	var world := get_parent()
	_saloon_fabric.shader = preload("res://environment/tram_seat_fabric.gdshader")
	var seats := car.find_children("Passenger seat*", "Node3D", false, false)
	for index in seats.size():
		for pad: MeshInstance3D in seats[index].find_children("Upholstered *", "MeshInstance3D", false, false):
			pad.material_override = _saloon_fabric
			pad.set_instance_shader_parameter("pattern_offset", float(index) * .37)
	# Simulate diffuse light bounced from the ceiling onto the interior panels.
	var interior_finishes := ["Warm saloon lining", "Slate saloon floor", "Warm grey seat shell"]
	var panels := car.find_children("*", "MeshInstance3D", true, false)
	if car is MeshInstance3D:
		panels.append(car)
	for panel: MeshInstance3D in panels:
		if panel.mesh == null or panel.material_override != null:
			continue
		for surface in panel.mesh.get_surface_count():
			var source := panel.get_active_material(surface) as StandardMaterial3D
			if source == null or source.resource_name not in interior_finishes:
				continue
			if not _saloon_fill.has(source):
				var finish := source.duplicate() as StandardMaterial3D
				finish.emission_enabled = true
				finish.emission = source.albedo_color * Color("#fff1da")
				finish.emission_energy_multiplier = .07
				_saloon_fill[source] = finish
			panel.set_surface_override_material(surface, _saloon_fill[source])
	var grab_finish: Material = world._material(Color("#eac238"), .34)
	var lamp_finish := StandardMaterial3D.new()
	lamp_finish.albedo_color = Color("#fff1c8")
	lamp_finish.emission_enabled = true
	lamp_finish.emission = Color("#ffe4ae")
	lamp_finish.emission_energy_multiplier = .38
	var middle := car.name == "Centre body"
	var vestibule_z := 0.0 if middle else (.85 if car.name == "Leading cab body" else -.85)
	var base_y := .35 if middle else .75
	for margin in [-.71, .71]:
		var z: float = vestibule_z + margin
		var pole: MeshInstance3D = world._tube_between(car, Vector3(-.57, base_y, z),
			Vector3(-.57, 2.92, z), .021, grab_finish)
		pole.name = "Yellow vestibule handrail"
	var extent := 8.6 if middle else 6.7
	var light_center := 0.0 if middle else (1.0 if car.name == "Leading cab body" else -1.0)
	for x in [-.68, .68]:
		var light: MeshInstance3D = world._make_box("Warm saloon light strip", Vector3(.075, .035, extent),
			Vector3(x, 2.937, light_center), Color.WHITE, false, car)
		light.material_override = lamp_finish

	# Three overlapping pools cover the aisle and seats in each section.
	for section in [-1, 0, 1]:
		var downlight := SpotLight3D.new()
		downlight.name = "Saloon downlight"
		downlight.position = Vector3(0, 2.89, light_center + section * extent / 3.0)
		downlight.rotation.x = -PI * .5
		downlight.light_color = Color("#ffecd3")
		downlight.light_specular = .25
		downlight.spot_range = 3.5
		downlight.spot_angle = 38.0
		downlight.spot_angle_attenuation = .45
		downlight.distance_fade_enabled = true
		downlight.distance_fade_begin = 28.0
		downlight.distance_fade_length = 12.0
		downlight.light_energy = lerpf(.65, 3.2, maxf(world.last_night, 0.0))
		car.add_child(downlight, true)
		_saloon_lights.append(downlight)

func update_saloon_lights(night: float) -> void:
	var energy := lerpf(.65, 3.2, night)
	for lamp in _saloon_lights:
		lamp.light_energy = energy
	var fill := lerpf(.07, .28, night)
	for finish: StandardMaterial3D in _saloon_fill.values():
		finish.emission_energy_multiplier = fill
	_saloon_fabric.set_shader_parameter("bounced_light", fill)

func _pose_platform_doors(leaves: Array[Node3D], steps: Array[Node3D], opening: float) -> void:
	for threshold in steps:
		threshold.position.x = lerpf(1.07, 1.40, opening)
	for i in leaves.size():
		var direction := -1 if i % 2 == 0 else 1
		leaves[i].position.z = .13 + direction * (.26 + .51 * opening)

func _track_signal_clearance(returning: bool) -> float:
	var signals := get_parent().street_signals as Node
	var route := return_track if returning else track
	var at := return_distance if returning else distance
	var span := route.get_baked_length()
	if (full_return if returning else full_main) == null:
		return signals.tram_clearance(at, span, returning)
	var stops_at_signals := _return_signal_stops if returning else _main_signal_stops
	if stops_at_signals.size() != signals.tram_crossings.size():
		stops_at_signals.clear()
		for crossing: Dictionary in signals.tram_crossings:
			var line: float = (crossing.return_offset if returning else crossing.offset) - signals.BOULEVARD_LINE
			# The nose's projected reach changes as the cars straighten. Solve for
			# the same centre stop on each approach instead of using the current pose.
			var estimate := line - FullTramGeometry.TARGET_LENGTH * .5
			var before := estimate - 4.0
			var after := estimate + 4.0
			for i in 16:
				var middle := (before + after) * .5
				var reach := FullTramGeometry.route_envelope(route, middle, span).y
				if middle + reach <= line:
					before = middle
				else:
					after = middle
			stops_at_signals.append(fposmod(before, span))
		if returning:
			_return_signal_stops = stops_at_signals
		else:
			_main_signal_stops = stops_at_signals
	return signals.tram_clearance(at, span, returning, -1.0, stops_at_signals)


func _advance_return_train(delta: float, users: Array[AABB], manual: bool) -> void:
	var meeting: int = MEETING_STATIONS[return_stop]
	if return_waiting:
		return_wait_seconds += delta
		var paired_departure := dwell > 0.0 and dwell <= 2.0 and next_stop == (meeting+1) % stops.size()
		# A player driving the other tram may choose to wait anywhere.
		var opening := 0.0
		if next_stop == (meeting+1) % stops.size() and dwell > 2.0 \
				and FullTramGeometry.at_platform_stop(return_track, return_distance, return_stops[return_stop], return_velocity):
			var opening_time := minf(minf(STOP_DURATION - dwell, return_wait_seconds), dwell - 2.0)
			if manual:
				opening_time = minf(opening_time, STOP_DURATION * 2.0 - return_wait_seconds)
			opening = smoothstep(0, DOOR_TRAVEL_TIME, opening_time)
		if not return_door_warned and opening < _return_opening - .0001:
			return_door_warned = true
			return_door_chime.play()
		_return_opening = opening
		if full_return == null:
			_pose_platform_doors(return_door_leaves, return_boarding_steps, opening)
		else:
			var deck := stations[meeting].get_node("Island platform") as MeshInstance3D
			full_return.doors.pose(return_track, return_distance, return_stops[return_stop], return_velocity, deck, opening)
		if not paired_departure and not (manual and return_wait_seconds >= STOP_DURATION * 2.0):
			return
		return_waiting = false
		return_door_warned = false
		return_wait_seconds = 0.0
		return_stop = (return_stop+1) % return_stops.size()
		for display in return_displays:
			display.text = STATION_NAMES[MEETING_STATIONS[return_stop]]
			get_parent()._fit_world_sign(display)
		# Finish the door cycle before applying motion on the next update.
		return
	var length := return_track.get_baked_length()
	var remaining := fposmod(return_stops[return_stop]-return_distance,length)
	var signal_gap: float = _track_signal_clearance(true)
	var stopping_gap := minf(remaining,signal_gap)
	var initial := return_velocity
	var half_change := SERVICE_BRAKE * delta * .5
	var approach := sqrt(maxf(0,half_change*half_change + SERVICE_BRAKE*(2*stopping_gap-initial*delta))) - half_change
	return_velocity = move_toward(initial,clampf(approach,0,7),delta*SERVICE_BRAKE)
	var requested_step := minf((initial+return_velocity)*.5*delta,stopping_gap)
	var step := _safe_tram_step(requested_step, users, return_track, return_distance) if full_return == null else _safe_full_return_step(requested_step, users, length)
	if step < requested_step or step >= stopping_gap:
		return_velocity = 0.0
	if step >= remaining-.0001:
		return_distance = return_stops[return_stop]
		return_waiting = true
	else:
		return_distance = fposmod(return_distance+step,length)
	if full_return == null:
		_place_train(return_track, return_distance, return_sections, return_gangways)
		get_parent()._roll_wheels(return_axles, -step)
	elif step > 0.0:
		_place_full_return(length)

func _place_full_return(span: float) -> void:
	_move_full_train(full_return, return_track, return_distance, span)

func _move_full_train(train: FullTramModel, route: Curve3D, at: float, span: float) -> void:
	var previous := PackedFloat32Array()
	for axle in train.axles:
		previous.append(route.get_closest_offset(to_local(axle.global_position)))
	train.place(route, at, span)
	var single_axle: Array[Node3D] = []
	for index in train.axles.size():
		var axle := train.axles[index]
		var offset := route.get_closest_offset(to_local(axle.global_position))
		var movement := wrapf(offset - previous[index], -span * .5, span * .5)
		single_axle.assign([axle])
		get_parent()._roll_wheels(single_axle, movement, -axle.get_parent().global_basis.z)

func _safe_full_return_step(step: float, users: Array[AABB], span: float) -> float:
	return _safe_full_step(step, users, return_track, return_distance, span)

func _safe_full_step(step: float, users: Array[AABB], route: Curve3D, at: float, span: float) -> float:
	if step <= 0.0:
		return 0.0
	var near: Array[AABB] = []
	var reference := route.sample_baked(at)
	for body in users:
		if body.grow(FullTramGeometry.TARGET_LENGTH * .5 + step + 3.0).has_point(reference):
			near.append(body)
	if near.is_empty():
		return step
	var samples := ceili(step / .25)
	for i in range(1, samples + 1):
		var pose := FullTramGeometry.full_train_pose(route, at + step * i / samples, span)
		var front: Transform3D = pose.footprints[2]
		var reach := FullTramGeometry.END_BODY_REACH
		var nose := front * AABB(Vector3(-1.325, -.3, -reach * .5 - .12), Vector3(2.65, 3.5, reach * .53))
		for body in near:
			if nose.intersects(body):
				return step * (i - 1) / samples
	return step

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
	if exchange_finished or index < 0: return
	var car := sections[1] if full_main != null else sections[0]
	var station := stations[index]
	var elapsed := STOP_DURATION-dwell-DOOR_TRAVEL_TIME
	var waiting := platform_riders[index]
	var inside := Vector3(.36,.35,0) if full_main != null else Vector3(.36,.51,.13)
	var outside := Vector3(2.36,.29,0) if full_main != null else Vector3(2.36,.29,.13)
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
		onboard_rider.reparent(station,true)
		waiting.reparent(car,true)
		station.set_meta("queue_side",-queue_side)
		platform_riders[index] = onboard_rider
		onboard_rider = waiting
		exchange_finished = true

func _carriageway_pose(offset: float, travel: int) -> Transform3D:
	var pose := _track_pose(offset,street_axis)
	pose.origin += pose.basis.x * LANE_OFFSET * travel
	pose.origin.y = -.015
	if travel < 0: pose.basis = pose.basis.rotated(Vector3.UP,PI)
	return pose

func _street_users(parked_bounds: Array[AABB]) -> Array[AABB]:
	var world := get_parent()
	var users: Array[AABB] = []
	if world.tram_mode==0 and world.walker.visible:
		users.append(AABB(world.walker.position-Vector3(.35,.2,.35),Vector3(.7,2,.7)))
	if world.ambulance.visible:
		var ext: Vector2 = world._player_extent()
		users.append(AABB(world.ambulance.position-Vector3(ext.x,.2,ext.y),Vector3(ext.x*2,3,ext.y*2)))
	users.append_array(parked_bounds)
	for person in world.walker_data:
		var point: Vector3 = person.actor.position
		users.append(AABB(point-Vector3(.32,.2,.32),Vector3(.64,2,.64)))
	return users

func _advance_road_cars(delta: float, users: Array[AABB], parked_bounds: Array[AABB]) -> void:
	var world := get_parent()
	var responding: Array[Node3D] = world._responding_road_vehicles()
	var road_vehicles: Array[AABB] = []
	if world.ambulance.visible:
		var reach: Vector2 = world._player_extent()
		road_vehicles.append(AABB(world.ambulance.position - Vector3(reach.x, .2, reach.y),
			Vector3(reach.x * 2, 3, reach.y * 2)))
	for traffic in world.traffic_data:
		road_vehicles.append(world._traffic_bounds(traffic))
	road_vehicles.append_array(parked_bounds)
	var occupied_crossings: Array[Vector2] = []
	for i in stations.size():
		var station := stations[i]
		var offset := street_axis.get_closest_offset(station.to_global(Vector3(0,0,-8.06)))
		for side in [-1,1]:
			var lane := _carriageway_pose(offset,side)
			var crossing := lane * AABB(Vector3(-2.1,-.2,-1.05),Vector3(4.2,2.5,2.1))
			if users.any(func(body: AABB): return crossing.intersects(body)):
				occupied_crossings.append(Vector2(offset,side))
	for car in road_cars:
		var actor: Node3D = car.actor
		var travel := int(car.direction)
		var turn: float = world._traffic_turn_intent(street_axis, car.offset, travel, actor.basis.x, 11.0)
		car.turn_signals.advance(turn, delta, world.calm_mode or world.steady_player_lights)
		var clearance: float = world.street_signals.red_clearance(actor.position,-actor.basis.z,car.length)
		clearance = minf(clearance, world._emergency_yield(car, responding))
		world._move_traffic_yield(car, delta, parked_bounds)
		var yield_offset := float(car.get("yield_offset", 0.0))
		if yield_offset > .001:
			clearance = minf(clearance, 0.0)
		var exits := road_vehicles.duplicate()
		for other in road_cars:
			if other.actor != actor:
				exits.append(other.actor.transform * AABB(Vector3(-.94, -.3, -float(other.length)),
					Vector3(1.88, 2.4, 2.0 * float(other.length))))
		clearance = minf(clearance, world.street_signals.junction_queue_gap(
			actor.position, -actor.basis.z, car.length, 2.0 * float(car.length), .94, exits))
		for crossing in occupied_crossings:
			if int(crossing.y) != travel:
				continue
			var gap := fposmod((crossing.x-float(car.offset))*travel,street_axis.get_baked_length()) - float(car.length) - .8
			clearance = minf(clearance,maxf(0,gap))
		for other in road_cars:
			if other.actor == actor or other.direction != car.direction:
				continue
			var spacing := fposmod((float(other.offset)-float(car.offset))*travel,street_axis.get_baked_length())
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
		var sweep := next * AABB(Vector3(-half_width - .04, -.3, -half_length - .5),
			Vector3(2.0 * half_width + .08, 3.1, 2.0 * half_length + .5))
		var blocked := users.any(func(body: AABB): return sweep.intersects(body)) \
			or road_vehicles.any(func(body: AABB): return sweep.intersects(body))
		if car.brake_lens:
			var braking := blocked or permitted < .01 or float(car.speed) < previous_speed - .0001
			world._set_rear_lights(car.brake_lens,braking)
		if blocked:
			car.speed = 0
			continue
		world._roll_wheels(car.wheels, actor.position.distance_to(next.origin), -actor.global_basis.z)
		actor.transform = next
		car.offset = fposmod(next_offset,street_axis.get_baked_length())

func _safe_tram_step(step: float, users: Array[AABB], route: Curve3D, offset: float) -> float:
	var safety_length := CAB_REACH + .9 + step
	var lead := _track_pose(offset,route)
	var nearby: Array[AABB] = []
	for body in users:
		if body.grow(safety_length+2).has_point(lead.origin):
			nearby.append(body)
	if nearby.is_empty(): return step
	var samples := maxi(1,ceili(step/.25))
	for i in range(1,samples+1):
		var pose := _track_pose(offset+step*i/samples,route)
		var nose := pose*AABB(Vector3(-1.28,-.3,-CAB_REACH-.12),Vector3(2.56,3.5,CAB_REACH+.12))
		for body in nearby:
			if nose.intersects(body): return step*(i-1)/samples
	return step

func platform_height(p: Vector3) -> float:
	for i in stations.size():
		var station := stations[i]
		var local := station.to_local(p)
		if local.x >= 1.47 and local.x <= 4.085 and local.z >= -7 and local.z <= PLATFORM_END:
			return station.position.y+lerpf(ramp_starts[i],.29,clampf((local.z+7)/3,0,1))
	return NAN

func _mark_stroller_bay(car: Node3D) -> void:
	var world := get_parent()
	var mat := world._make_box("Stroller bay",Vector3(1.16,.006,.85),Vector3(-.55,.514,.13),Color("#235c76"),false,car) as MeshInstance3D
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

func platform_at(p: Vector3) -> int:
	for i in stations.size():
		var local := stations[i].to_local(p)
		if local.x >= 1.48 and local.x <= 4.2 and local.z >= -3.5 and local.z <= PLATFORM_END-.2: return i
	return -1

func crosses_boarding_edge(start: Vector3, finish: Vector3) -> bool:
	var stop := open_station()
	if stop < 0 or platform_at(start) != stop: return false
	if full_main != null:
		var deck := stations[stop].get_node("Island platform") as MeshInstance3D
		for center in full_main.doors.doorway_centers_at(deck):
			var platform := stations[stop]
			var before := platform.to_local(start)
			var after := platform.to_local(finish)
			if after.x < before.x and before.x >= 1.46 and after.x <= 1.70 and absf(after.z - platform.to_local(center).z) <= .51:
				return true
		return false
	for car in sections:
		var before := car.to_local(start)
		var after := car.to_local(finish)
		if after.x < before.x and before.x >= 1.48 and after.x <= 1.70 and absf(after.z - .13) <= .5:
			return true
	return false

func _full_station_offset(index: int) -> float:
	var deck := stations[index].get_node("Island platform") as MeshInstance3D
	return track.get_closest_offset(to_local(deck.to_global(deck.get_aabb().get_center())))

func restore_trip_distance(saved_distance: float, was_full_length: bool) -> float:
	var span := track.get_baked_length()
	if was_full_length == (full_main != null):
		return fposmod(saved_distance, span)
	var previous := posmod(next_stop - 1, stops.size())
	var from_point: Vector2 = STATION_CENTRES[previous]
	var to_point: Vector2 = STATION_CENTRES[next_stop]
	var old_from := track.get_closest_offset(Vector3(from_point.x, .04, from_point.y))
	var old_to := track.get_closest_offset(Vector3(to_point.x, .04, to_point.y))
	if was_full_length:
		old_from = _full_station_offset(previous)
		old_to = _full_station_offset(next_stop)
	var progress := clampf(fposmod(saved_distance - old_from, span) / fposmod(old_to - old_from, span), 0.0, 1.0)
	return fposmod(stops[previous] + progress * fposmod(stops[next_stop] - stops[previous], span), span)

func platform_landing(index: int) -> Vector3:
	var z := PLATFORM_CENTER if full_main != null else .15
	return stations[index].to_global(Vector3(2.75, .29, z))

func passenger_eye() -> Vector3:
	return Vector3(-.2, 1.78, .35) if full_main != null else Vector3(-.18, 1.75, 1.8)

func open_station() -> int:
	if dwell < DOOR_TRAVEL_TIME or dwell > STOP_DURATION - DOOR_TRAVEL_TIME:
		return -1
	var index := posmod(next_stop - 1, stops.size())
	return index if FullTramGeometry.at_platform_stop(track, distance, stops[index], velocity) else -1

func rail_bounds() -> Array[AABB]:
	var bodies: Array[AABB] = []
	for train: Array[Node3D] in [sections, return_sections]:
		for i in train.size():
			var front := CAB_REACH if i == 0 else 2.21
			var rear := CAB_REACH if i == train.size()-1 else 2.21
			if (full_return != null and train == return_sections) or (full_main != null and train == sections):
				var car := train[i] as MeshInstance3D
				bodies.append(car.transform * car.get_aabb())
			else:
				bodies.append(train[i].transform * AABB(Vector3(-1.25, -.3, -front), Vector3(2.5, 3.5, front + rear)))
	return bodies

func car_bounds(exclude: Node3D = null) -> Array[AABB]:
	var bodies := rail_bounds()
	for item in road_cars:
		var car: Node3D = item.actor
		if car == exclude:
			continue
		var half_length := float(item.length)
		var half_width := float(item.width)
		bodies.append(car.transform * AABB(Vector3(-half_width, -.3, -half_length),
			Vector3(2.0 * half_width, 3.1, 2.0 * half_length)))
	return bodies

func distance_to_next_stop() -> float:
	return fposmod(stops[next_stop]-distance,track.get_baked_length())

func advance(delta: float, manual: bool, gas: float, brake: float) -> void:
	var world := get_parent()
	var turn: float = world._traffic_turn_intent(track, distance, 1.0, sections[0].basis.x, 14.0)
	for indicators in cab_indicators:
		indicators.advance(turn, delta, world.calm_mode or world.steady_player_lights)
	world.street_signals.advance_tram_crossings(delta)
	var parked_bounds: Array[AABB] = world._visible_parked_bounds()
	var users := _street_users(parked_bounds)
	_advance_road_cars(delta, users, parked_bounds)
	for traffic in world.traffic_data:
		if traffic.actor.is_visible_in_tree():
			users.append(world._traffic_bounds(traffic))
	if delta > 0.0:
		_advance_return_train(delta, users, manual)
	if dwell>0:
		var previous_dwell := dwell
		dwell=maxf(0,dwell-delta)
		_exchange_riders(delta)
		if previous_dwell > 1.4 and dwell <= 1.4:
			door_chime.play()
		var opening := 0.0
		var station_index := posmod(next_stop - 1, stops.size())
		if FullTramGeometry.at_platform_stop(track, distance, stops[station_index], velocity):
			opening = smoothstep(0, DOOR_TRAVEL_TIME, minf(STOP_DURATION - dwell, dwell))
		_pose_main_doors(station_index, opening)
		return
	var length := track.get_baked_length()
	var remaining := distance_to_next_stop()
	var signal_gap: float = _track_signal_clearance(false)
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
	var safe_step := _safe_tram_step(step, users, track, distance) if full_main == null else _safe_full_step(step, users, track, distance, length)
	if safe_step < step:
		step = safe_step
		velocity = 0
	if step <= 0.0 and remaining > .0001:
		return
	if remaining <= step + .0001:
		if full_main != null:
			_move_full_train(full_main, track, stops[next_stop], length)
		stop_at_station(next_stop)
		if full_main == null:
			get_parent()._roll_wheels(section_axles, -remaining)
		return
	distance = fposmod(distance + step, length)
	if full_main == null:
		place_sections()
		get_parent()._roll_wheels(section_axles, -step)
	elif step > 0.0:
		_move_full_train(full_main, track, distance, length)

func _pose_main_doors(index: int, opening: float) -> void:
	if full_main == null:
		_pose_platform_doors(platform_door_leaves, boarding_steps, opening)
	else:
		var deck := stations[index].get_node("Island platform") as MeshInstance3D
		full_main.doors.pose(track, distance, stops[index], velocity, deck, opening)

func stop_at_station(index: int) -> void:
	distance = stops[index]
	next_stop = (index + 1) % stops.size()
	var destination: String = STATION_NAMES[next_stop]
	var world := get_parent()
	for display: Label3D in [front_display, rear_display] + interior_displays:
		display.text = destination
		world._fit_world_sign(display)
	if not interior_displays.has(next_stop_display):
		var display := next_stop_display
		display.text = destination
		world._fit_world_sign(display)
	velocity = 0
	dwell = STOP_DURATION
	exchange_finished = false
	_pose_main_doors(index, 0.0)
	place_sections()

func place_sections() -> void:
	if full_main == null:
		_place_train(track, distance, sections, gangways)
	else:
		full_main.place(track, distance, track.get_baked_length())

func _tram_car_pose(route: Curve3D, offset: float, half_wheelbase := HALF_WHEELBASE) -> Transform3D:
	# The two axle centres define the chord of the track under the rigid car.
	return FullTramGeometry.track_chord_pose(route, offset, half_wheelbase, route.get_baked_length())

func _place_train(route: Curve3D, offset: float, cars: Array[Node3D], joints: Array[MeshInstance3D]) -> void:
	for i in cars.size():
		cars[i].transform = _tram_car_pose(route,offset-CAR_SPACING*i)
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

func _shape_gangway(mesh: ImmediateMesh, leading: Transform3D, trailing: Transform3D) -> void:
	# Each fold spans matching points on the two moving saloon end frames.
	mesh.clear_surfaces()
	mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	var previous := PackedVector3Array()
	# Four pleats with broad crests and recessed valleys, each sampled
	# between the same points on the two saloon frames.
	var pleat_profile := PackedFloat32Array([1.0, .989, .932, .989])
	var ring_count := 4 * pleat_profile.size()
	for ridge in range(ring_count + 1):
		var ring := PackedVector3Array()
		var inset := pleat_profile[ridge % pleat_profile.size()]
		for point in gangway_contour:
			var x := point.x*inset
			var y := 1.5+(point.y-1.5)*inset
			var start := leading * Vector3(x,y,2.19)
			var end := trailing * Vector3(x,y,-2.19)
			ring.append(start.lerp(end,float(ridge)/ring_count))
		if ridge > 0:
			for k in gangway_contour.size():
				var j := (k+1)%gangway_contour.size()
				var normal := (previous[j]-previous[k]).cross(ring[k]-previous[k]).normalized()
				for vertex in [previous[k],ring[k],previous[j],previous[j],ring[k],ring[j]]:
					mesh.surface_set_normal(normal)
					mesh.surface_add_vertex(vertex)
		previous = ring
	mesh.surface_end()
