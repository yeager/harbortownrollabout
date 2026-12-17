extends Node3D

const BAY_LENGTH := 6.4
const BAY_WIDTH := 2.65
const STRIPE := .10
const ROAD_EDGE := 3.7
const QUAY_WALK_WIDTH := 1.65
const ASPHALT_TOP := -.038
const STATION_WALK_TOP := -.02
const STATION_BAY_START := 21.5
const STATION_BAY_COUNT := 2
const STATION_BAY_END := STATION_BAY_START + STATION_BAY_COUNT * BAY_LENGTH + .8
const PARKED_DISPLAY_WEST := 8.4
const PARKED_DISPLAY_DIVIDER := 14.35
const PARKED_DISPLAY_Z := 28.65
const STATION_CORNER_WEST := 39.0
const STATION_CORNER_DEPTH := 2.45
var bay_finish: ShaderMaterial

func build(world: Node3D) -> void:
	name = "Street parking"
	bay_finish = world.road_finish.duplicate() as ShaderMaterial
	bay_finish.set_shader_parameter("snow_retention", .60)
	world.ground_finishes.append(bay_finish)
	_build_row(world, "Stationsallén", STATION_BAY_START, world.STATION_AVENUE_Z, -1.0, STATION_BAY_COUNT, world.ROAD_HALF)
	_build_station_display(world)
	for quay in [["Norra kajgatan", 120.0, world.NORTH_QUAY_Z, -1.0, 2],
			["Södra kajgatan", 121.0, world.SOUTH_QUAY_Z, 1.0, 3]]:
		_build_row(world, quay[0], quay[1], quay[2], quay[3], quay[4], ROAD_EDGE, true)

func _build_station_display(world: Node3D) -> void:
	var road_edge: float = world.STATION_AVENUE_Z - world.ROAD_HALF
	var east := STATION_BAY_START - .8
	var walk_north := road_edge - 5.5
	var walk_south := walk_north + QUAY_WALK_WIDTH
	const CROSS_STREET_WALK_EDGE := 7.25
	world._make_driving_surface("Stationsallén west pavement link",
		Vector3(east - CROSS_STREET_WALK_EDGE, .10, QUAY_WALK_WIDTH),
		Vector3((CROSS_STREET_WALK_EDGE + east) * .5, STATION_WALK_TOP - .05, (walk_north + walk_south) * .5),
		Color.WHITE, false, self).material_override = world.sidewalk_finish
	world._make_driving_surface("Stationsallén display asphalt",
		Vector3(east - PARKED_DISPLAY_WEST, .10, road_edge - walk_south),
		Vector3((PARKED_DISPLAY_WEST + east) * .5, ASPHALT_TOP - .05, (road_edge + walk_south) * .5),
		Color.WHITE, false, self).material_override = bay_finish
	var width := east - PARKED_DISPLAY_WEST
	for side in [-1, 1]:
		_stripe(world, self, Vector3(width, .012, STRIPE),
			Vector3((PARKED_DISPLAY_WEST + east) * .5, ASPHALT_TOP + .012,
				PARKED_DISPLAY_Z + side * (BAY_WIDTH - STRIPE) * .5))
	for x in [PARKED_DISPLAY_WEST + STRIPE * .5, PARKED_DISPLAY_DIVIDER, east - STRIPE * .5]:
		_stripe(world, self, Vector3(STRIPE, .012, BAY_WIDTH),
			Vector3(x, ASPHALT_TOP + .012, PARKED_DISPLAY_Z))

func _build_row(world: Node3D, street: String, start_x: float, street_z: float, side: float, count: int, road_half_width: float, connect_quay_walk := false) -> void:
	var row := Node3D.new()
	row.name = street
	add_child(row)
	var length := count * BAY_LENGTH
	var lane_edge := street_z + side * road_half_width
	var bays_z := lane_edge + side * BAY_WIDTH * .5
	var midpoint := start_x + length * .5
	var asphalt: MeshInstance3D = world._make_driving_surface("Parallel parking asphalt",
		Vector3(length + 1.6, .10, BAY_WIDTH + .12), Vector3(midpoint, ASPHALT_TOP - .05, bays_z), Color.WHITE, true, row)
	asphalt.material_override = bay_finish

	var kerb_z := lane_edge + side * (BAY_WIDTH + .11)
	# Leave space for the display vehicle to turn onto the avenue before the kerb.
	var kerb_opening := 0.0 if connect_quay_walk else 1.4
	var kerb_length := length + 1.6 - kerb_opening
	var kerb: MeshInstance3D = world._make_roadside_solid("Parking kerb", Vector3(kerb_length, .19, .18),
		Vector3(midpoint + kerb_opening * .5, -.005, kerb_z), Color("#aaa79e"), true, row)
	var joint_finish: StandardMaterial3D = world._material(Color("#6e6b64"), .92)
	var blocks := ceili(kerb_length / 1.05)
	_add_joints(kerb, "Kerb top joints", Vector3(.009, .002, .18), Vector3(0, .096, 0), joint_finish, blocks, kerb_length)
	_add_joints(kerb, "Kerb face joints", Vector3(.009, .126, .002), Vector3(0, .032, -side * .091), joint_finish, blocks, kerb_length)
	var path_y := .01 if connect_quay_walk else STATION_WALK_TOP - .08
	var path: MeshInstance3D = world._make_driving_surface("Parking pavement",
		Vector3(length + 1.6, .16, QUAY_WALK_WIDTH), Vector3(midpoint, path_y, kerb_z + side * .86), Color.WHITE, true, row)
	path.material_override = world.sidewalk_finish
	if connect_quay_walk:
		var outer_edge := path.position.z + side * QUAY_WALK_WIDTH * .5
		var bay_start := start_x - .8
		var bay_end := start_x + length + .8
		# Widen the two ends of the bay so the pavement can turn around the parking.
		for connector: Vector2 in [Vector2(bay_start - QUAY_WALK_WIDTH, bay_start),
				Vector2(bay_end, bay_end + QUAY_WALK_WIDTH)]:
			_quay_walk(world, row, connector, Vector2(lane_edge, outer_edge))
		var road_span: Vector2 = world.EAST_QUAY_ROAD_SPAN
		var roadside := Vector2(lane_edge, lane_edge + side * QUAY_WALK_WIDTH)
		_quay_walk(world, row, Vector2(road_span.x, bay_start - QUAY_WALK_WIDTH), roadside)
		_quay_walk(world, row, Vector2(bay_end + QUAY_WALK_WIDTH, road_span.y + QUAY_WALK_WIDTH), roadside)
	else:
		var from_x := start_x + length + .8
		var north := path.position.z - QUAY_WALK_WIDTH * .5 + .15
		var south := lane_edge - STATION_CORNER_DEPTH + QUAY_WALK_WIDTH
		world._make_driving_surface("Parkgatan pavement link",
			Vector3(STATION_CORNER_WEST - from_x, .10, south - north),
			Vector3((from_x + STATION_CORNER_WEST) * .5, STATION_WALK_TOP - .05, (north + south) * .5),
			Color.WHITE, false, row).material_override = world.sidewalk_finish

	for edge in [-1.0, 1.0]:
		_stripe(world, row, Vector3(length + STRIPE, .012, STRIPE),
			Vector3(midpoint, ASPHALT_TOP + .012, bays_z + edge * (BAY_WIDTH - STRIPE) * .5))
	for edge in range(count + 1):
		_stripe(world, row, Vector3(STRIPE, .012, BAY_WIDTH),
			Vector3(start_x + edge * BAY_LENGTH, ASPHALT_TOP + .012, bays_z))
	for bay in count:
		var mark := Marker3D.new()
		mark.name = "Parking bay %d" % (bay + 1)
		mark.position = Vector3(start_x + (bay + .5) * BAY_LENGTH, ASPHALT_TOP, bays_z)
		row.add_child(mark)
		mark.add_to_group("street_parking_bays")

	var pole_at := Vector3(start_x - .35 if side > 0 else start_x + length + .35, .09, kerb_z + side * .25)
	_add_parking_sign(world, row, pole_at)

func _quay_walk(world: Node3D, parent: Node3D, x: Vector2, z: Vector2) -> void:
	world._make_driving_surface("Outer quay pavement",
		Vector3(x.y - x.x, .16, absf(z.y - z.x)),
		Vector3((x.x + x.y) * .5, .01, (z.x + z.y) * .5),
		Color.WHITE, false, parent).material_override = world.sidewalk_finish

func _stripe(world: Node3D, row: Node3D, size: Vector3, at: Vector3) -> void:
	var paint: MeshInstance3D = world._make_box("White parking line", size, at, Color.WHITE, false, row)
	paint.material_override = world.marking_finish
	paint.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func _add_parking_sign(world: Node3D, row: Node3D, at: Vector3) -> void:
	var stem: MeshInstance3D = world._make_roadside_solid("Parking sign pole", Vector3(.065, 1.92, .065),
		at + Vector3.UP * .96, Color("#788286"), true, row)
	var plate := Node3D.new()
	plate.name = "Parking sign"
	plate.position = Vector3.UP * 1.21
	plate.rotation.y = PI * .5
	stem.add_child(plate)
	world._make_box("White sign rim", Vector3(.54, .54, .032), Vector3.ZERO, Color("#f5f5ed"), false, plate)
	for face in [-1.0, 1.0]:
		world._make_box("Blue parking sign face", Vector3(.498, .498, .012),
			Vector3.BACK * face * .022, Color("#175499"), false, plate)
		var label: Label3D = world._station_sign("P", Vector3.BACK * face * .031, .0075, Color.WHITE,
			0.0 if face > 0 else PI, plate)
		label.double_sided = false

# Each kerb retains its own culling bounds, transform and visibility.
func _add_joints(kerb: Node3D, label: String, size: Vector3, offset: Vector3,
		finish: Material, blocks: int, length: float) -> void:
	var box := BoxMesh.new()
	box.size = size
	var instances := MultiMesh.new()
	instances.transform_format = MultiMesh.TRANSFORM_3D
	instances.mesh = box
	instances.instance_count = blocks - 1
	for joint in range(1, blocks):
		offset.x = (float(joint) / blocks - .5) * length
		instances.set_instance_transform(joint - 1, Transform3D(Basis.IDENTITY, offset))
	var batch := MultiMeshInstance3D.new()
	batch.name = label
	batch.multimesh = instances
	batch.material_override = finish
	batch.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	kerb.add_child(batch)
