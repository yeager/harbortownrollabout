extends Node3D

# The ward footprint ends at the intake's rear wall. Only the intake is open.
const ORIGIN := Vector3(128, 0, -59)
const APRON_WIDTH := 9.6
const STREET_EDGE_Z := -52.8
const WALL := Color("#d7cfba")
const BRICK := Color("#b5a389")
const METAL := Color("#303e44")
const TRIM := Color("#e9e2d0")
const GLASS := Color("#45616a")

func build(world: Node3D) -> void:
	name = "Harbor Town hospital"
	position = ORIGIN
	var ward_height := 10.12
	world._make_box("Sealed hospital ward", Vector3(27, ward_height, 20),
		Vector3(0, ward_height * .5, -10), WALL, true, self)
	world.building_bounds.append(AABB(ORIGIN + Vector3(-13.5, -1, -20), Vector3(27, ward_height + 1, 20)))
	var ward_roof: MeshInstance3D = world._make_box("Dark roof flashing", Vector3(27.18, .22, 20.16),
		Vector3(0, 10.035, -10), METAL, false, self)
	var ward_roof_finish: ShaderMaterial = world._noise_material(METAL.darkened(.15), METAL.lightened(.08), 3.0, .18)
	ward_roof_finish.set_shader_parameter("roof_surface", true)
	ward_roof.material_override = ward_roof_finish
	world.ground_finishes.append(ward_roof_finish)
	var drain_finish: StandardMaterial3D = world._material(METAL.lightened(.14), .42)
	for side in [-1.0, 1.0]:
		var drain_x: float = side * 13.15
		var run := PackedVector3Array([
			Vector3(drain_x, 9.99, .085), Vector3(drain_x, 9.74, .25),
			Vector3(drain_x, .43, .25), Vector3(drain_x, .27, .42),
		])
		for index in range(run.size() - 1):
			world._tube_between(self, run[index], run[index + 1], .062, drain_finish)
		for height in [1.05, 3.54, 6.14, 8.74]:
			world._make_box("Roof drain bracket", Vector3(.16, .055, .31),
				Vector3(drain_x, height, .155), METAL, false, self)
	for band in [3.82, 6.42, 9.02]:
		world._make_box("Precast concrete course", Vector3(27.04, .15, .19),
			Vector3(0, band, .035), TRIM, false, self)
		for side in [-1.0, 1.0]:
			world._make_box("Side concrete course", Vector3(.15, .15, 20),
				Vector3(side * 13.51, band, -10), TRIM, false, self)
	var glazing: StandardMaterial3D = world._material(GLASS, .22)
	glazing.metallic = .28
	var warm_glazing: StandardMaterial3D = world._material(Color("#9b8660"), .35, true)
	warm_glazing.emission = Color("#edc582")
	warm_glazing.emission_energy_multiplier = .36
	var windows: Array[Transform3D] = []
	var clear_panes: Array[Transform3D] = []
	var lit_panes: Array[Transform3D] = []
	for floor_index in 3:
		for column in 11:
			var x := (column - 5) * 2.34
			var y := 2.62 + floor_index * 2.60
			if floor_index == 0 and (absf(x) < 4.5 or x < -7):
				continue
			var pose := Transform3D(Basis.IDENTITY, Vector3(x, y, 0))
			windows.append(pose)
			_add_panes(pose, lit_panes if (column + 2 * floor_index) % 5 == 1 else clear_panes)
		for column in 8:
			var z := -1.9 - column * 2.34
			for side in [-1.0, 1.0]:
				var pose := Transform3D(Basis(Vector3.UP, side * PI / 2),
					Vector3(side * 13.5, 2.62 + floor_index * 2.60, z))
				windows.append(pose)
				_add_panes(pose, lit_panes if (column + floor_index) % 5 == 3 else clear_panes)
	_box_batch("Brick window panels", Vector3(1.93, 2.17, .10), Vector3.BACK * .055, world._material(BRICK), windows)
	_box_batch("Window frames", Vector3(1.62, 1.55, .12), Vector3.BACK * .114, world._material(METAL), windows)
	_box_batch("Cast window sills", Vector3(1.76, .10, .26), Vector3(0, -.78, .11), world._material(TRIM), windows)
	_box_batch("Ward glazing", Vector3(.71, 1.37, .035), Vector3.ZERO, glazing, clear_panes)
	_box_batch("Lit ward glazing", Vector3(.71, 1.37, .035), Vector3.ZERO, warm_glazing, lit_panes)
	_build_facade_sign(world)
	_build_closed_entrance(world, glazing)
	_build_intake(world)
	_build_helipad(world)

func _build_facade_sign(world: Node3D) -> void:
	var at := Vector3(0, 9.57, .13)
	var fascia: MeshInstance3D = world._make_box("Hospital illuminated sign", Vector3(10.6, .86, .23),
		at, METAL, false, self)
	var cross_finish: StandardMaterial3D = world._material(Color("#e02931"), .33, true)
	cross_finish.emission = Color("#ff1b2b")
	world.traffic_running_lenses.append(cross_finish)
	var horizontal: MeshInstance3D = world._make_box("Red hospital cross horizontal", Vector3(.59, .19, .074),
		Vector3(-4.46, 0, .15), Color.WHITE, false, fascia)
	horizontal.material_override = cross_finish
	for side in [-1, 1]:
		var upright: MeshInstance3D = world._make_box("Red hospital cross vertical %d" % side,
			Vector3(.19, .20, .074), Vector3(-4.46, side * .195, .15), Color.WHITE, false, fascia)
		upright.material_override = cross_finish
	var title: Label3D = world._station_sign("Harbor Town Hospital", Vector3(.44, 0, .153),
		.009, Color("#fff5df"), 0, fascia)
	title.name = "Hospital facade name"
	world._size_world_sign(title, 8.45)

func _add_panes(pose: Transform3D, panes: Array[Transform3D]) -> void:
	for side in [-1.0, 1.0]:
		panes.append(pose.translated_local(Vector3(side * .385, .025, .176)))

func _box_batch(label: String, size: Vector3, offset: Vector3, finish: Material, poses: Array[Transform3D]) -> void:
	var geometry := BoxMesh.new()
	geometry.size = size
	geometry.material = finish
	var batch := MultiMesh.new()
	batch.transform_format = MultiMesh.TRANSFORM_3D
	batch.mesh = geometry
	batch.instance_count = poses.size()
	for index in poses.size():
		batch.set_instance_transform(index, poses[index].translated_local(offset))
	var instances := MultiMeshInstance3D.new()
	instances.name = label
	instances.multimesh = batch
	add_child(instances)

func _build_closed_entrance(world: Node3D, glass: Material) -> void:
	var facade_x := -9.30
	var walk_start := .05
	var walk_depth := STREET_EDGE_Z - ORIGIN.z - walk_start
	var tile_depth := walk_depth / 10.0
	world._make_driving_surface("Hospital entrance walk", Vector3(6.60, .14, walk_depth),
		Vector3(facade_x, -.06, walk_start + walk_depth * .5), Color("#a39c8d"), false, self)
	var paving: Array[Transform3D] = []
	var covered_paving: Array[Transform3D] = []
	for row in 10:
		var target := covered_paving if row < 3 else paving
		for column in 11:
			target.append(Transform3D(Basis.IDENTITY,
				Vector3(facade_x + (column - 5) * .60, .012, walk_start + (row + .5) * tile_depth)))
	var paving_finish: ShaderMaterial = world._noise_material(Color("#afa694"), Color("#d4cbb9"), 10.0, .16)
	world.ground_finishes.append(paving_finish)
	var tile_size := Vector3(.584, .010, tile_depth - .016)
	_box_batch("Hospital entrance paving", tile_size, Vector3.ZERO,
		paving_finish, paving)
	_box_batch("Sheltered entrance paving", tile_size, Vector3.ZERO,
		world._material(Color("#c7bead"), .84), covered_paving)
	var shrub_mesh := SphereMesh.new()
	shrub_mesh.radial_segments = 10
	shrub_mesh.rings = 5
	var shrub_finish: ShaderMaterial = world._noise_material(Color("#344d37"), Color("#526c49"), 19.0, .36)
	shrub_finish.set_shader_parameter("roof_surface", true)
	shrub_mesh.material = shrub_finish
	world.ground_finishes.append(shrub_finish)
	for planter_x in [-13.02, -5.58]:
		world._make_roadside_solid("Entrance planter", Vector3(.72, .41, 1.84),
			Vector3(planter_x, .205, 3.92), Color("#777c76"), true, self)
		world._make_box("Planter soil", Vector3(.61, .026, 1.72),
			Vector3(planter_x, .414, 3.92), Color("#51483b"), false, self)
		for index in 3:
			var shrub := MeshInstance3D.new()
			shrub.name = "Entrance evergreen shrub"
			shrub.mesh = shrub_mesh
			shrub.position = Vector3(planter_x, .61, 3.40 + index * .52)
			shrub.scale = Vector3(.63, .51 + .14 * (index % 2), .61)
			add_child(shrub)
	world._make_box("Entrance surround", Vector3(6.1, 3.05, .20), Vector3(facade_x, 1.525, .15), METAL, false, self)
	for column in 4:
		var pane: MeshInstance3D = world._make_box("Locked entrance glazing", Vector3(1.31, 2.42, .06),
			Vector3(facade_x + (column - 1.5) * 1.42, 1.28, .27), GLASS, false, self)
		pane.material_override = glass
		world._make_box("Entrance midrail", Vector3(1.35, .065, .035),
			pane.position + Vector3(0, -.18, .038), METAL, false, self)
	for side in [-1.0, 1.0]:
		world._make_box("Door pull", Vector3(.08, .42, .08),
			Vector3(facade_x + side * .27, 1.21, .36), TRIM, false, self)
		world._make_roadside_solid("Entrance canopy pier", Vector3(.18, 2.99, .18),
			Vector3(facade_x + side * 2.86, 1.48, 1.75), METAL, true, self)
	var canopy: MeshInstance3D = world._make_box("Public entrance canopy", Vector3(6.5, .50, 2.19),
		Vector3(facade_x, 3.21, 1.01), TRIM, false, self)
	var canopy_finish: ShaderMaterial = world._noise_material(TRIM.darkened(.12), TRIM, 4.0, .14)
	canopy_finish.set_shader_parameter("roof_surface", true)
	canopy.material_override = canopy_finish
	world.ground_finishes.append(canopy_finish)
	var entrance: Label3D = world._station_sign("Harbor Town Hospital", Vector3(facade_x, 3.22, 2.12), .007, METAL, 0, self)
	world._size_world_sign(entrance, 6.15)
	for side in [-1.0, 1.0]:
		var fitting := Vector3(facade_x + side * 1.58, 2.942, 1.09)
		world._make_box("Entrance luminaire housing", Vector3(.96, .055, .22),
			fitting, METAL, false, self)
		world._add_entry_light(ORIGIN + fitting - Vector3.UP * .038, Vector3(.84, .022, .15), 4.5)

func _build_intake(world: Node3D) -> void:
	# Meet the north edge of Östra allén at the same grade without overlapping it.
	var apron_depth := STREET_EDGE_Z - ORIGIN.z
	var stop_line_z := 1.20
	var lane_line_x := 2.31
	var lane_line_width := .105
	var apron: MeshInstance3D = world._make_driving_surface("Ambulance bay and apron", Vector3(APRON_WIDTH, .12, apron_depth),
		Vector3(0, -.08, apron_depth * .5), Color("#777c79"), true, self)
	apron.material_override = world._noise_material(Color("#6d7371"), Color("#858b86"), 13.0, .21)
	var drain_z := apron_depth - .22
	var channel: MeshInstance3D = world._make_box("Intake drainage channel", Vector3(7.56, .006, .155),
		Vector3(0, -.015, drain_z), METAL, false, self)
	channel.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var grate_poses: Array[Transform3D] = []
	for slot in 108:
		grate_poses.append(Transform3D(Basis.IDENTITY, Vector3((slot - 53.5) * .07, -.007, drain_z)))
	_box_batch("Intake drain grate", Vector3(.042, .010, .141), Vector3.ZERO,
		world._material(Color("#828a8e"), .53), grate_poses)
	var diffuser_finish: StandardMaterial3D = world._material(Color("#f4e5bd"), .38, true)
	for side in [-1.0, 1.0]:
		world._make_roadside_solid("Ambulance bay side wall", Vector3(.43, 4.15, 6.90),
			Vector3(side * 4.24, 2.075, 3.45), BRICK, true, self)
		world._make_roadside_solid("Portal column", Vector3(.49, 4.13, .30),
			Vector3(side * 4.21, 2.065, 6.75), METAL, true, self)
		var guard := Vector3(side * 3.88, .52, 5.98)
		world._make_roadside_solid("Intake column guard", Vector3(.20, 1.08, .20),
			guard, Color("#dfa936"), true, self)
		world._make_box("Guard base plate", Vector3(.31, .034, .31),
			guard - Vector3.UP * .52, METAL, false, self)
		for band in [.18, .37]:
			world._make_box("Guard contrast band", Vector3(.204, .082, .204),
				guard + Vector3.UP * band, METAL, false, self)
		world._make_box("Wall bumper rail", Vector3(.14, .18, 6.45),
			Vector3(side * 3.99, .77, 3.36), METAL, false, self)
		var line_end := drain_z - .09
		world._make_box("Ambulance bay lane line left" if side < 0 else "Ambulance bay lane line right", Vector3(lane_line_width, .008, line_end - stop_line_z),
			Vector3(side * lane_line_x, -.013, (stop_line_z + line_end) * .5), Color("#e8bc43"), false, self)
		for z in [2.05, 5.55]:
			world._make_box("Intake luminaire housing", Vector3(1.26, .08, .23),
				Vector3(side * 2.1, 4.065, z), METAL, false, self)
			var diffuser: MeshInstance3D = world._make_box("Intake luminaire diffuser", Vector3(1.16, .025, .15),
				Vector3(side * 2.1, 4.017, z), Color("#f4e5bd"), false, self)
			diffuser.material_override = diffuser_finish
	var arrow_mesh := SurfaceTool.new()
	arrow_mesh.begin(Mesh.PRIMITIVE_TRIANGLES)
	var head := Vector3(0, -.011, apron_depth - 1.92)
	for offset in [Vector3.ZERO, Vector3(.39, 0, .57), Vector3(-.39, 0, .57)]:
		arrow_mesh.add_vertex(head + offset)
	arrow_mesh.generate_normals()
	var arrow := MeshInstance3D.new()
	arrow.name = "Ambulance entry arrowhead"
	arrow.mesh = arrow_mesh.commit()
	arrow.material_override = world._material(Color("#e8bc43"), .78)
	arrow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(arrow)
	world._make_box("Ambulance entry arrow shaft", Vector3(.18, .006, .76),
		head + Vector3(0, -.003, .95), Color("#e8bc43"), false, self).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var roof: MeshInstance3D = world._make_box("Ambulance intake roof", Vector3(9.12, .49, 7.06),
		Vector3(0, 4.34, 3.51), METAL, true, self)
	var roof_finish: ShaderMaterial = world._noise_material(METAL.darkened(.15), METAL.lightened(.08), 3.0, .18)
	roof_finish.set_shader_parameter("roof_surface", true)
	roof.material_override = roof_finish
	world.ground_finishes.append(roof_finish)
	world._make_box("Intake signage fascia", Vector3(9.13, .75, .14), Vector3(0, 4.27, 7.04), METAL, false, self)
	var intake: Label3D = world._station_sign("Ambulance intake", Vector3(.27, 4.30, 7.12), .0115, Color("#fff6e5"), 0, self)
	world._size_world_sign(intake, 6.65)
	var cross_center := Vector3(-3.24, 4.30, 7.13)
	var cross_finish: StandardMaterial3D = world._material(Color("#72c6b3"), .33, true)
	world.traffic_running_lenses.append(cross_finish)
	var crossbar: MeshInstance3D = world._make_box("Intake crossbar", Vector3(.49, .13, .055),
		cross_center, Color.WHITE, false, self)
	crossbar.material_override = cross_finish
	for side in [-1.0, 1.0]:
		var upright: MeshInstance3D = world._make_box("Intake cross upright", Vector3(.13, .18, .055),
			cross_center + Vector3.UP * side * .155, Color.WHITE, false, self)
		upright.material_override = cross_finish
	for section in 5:
		world._make_box("Raised door section", Vector3(7.98, .08, .206),
			Vector3(0, 3.99, 5.82 + section * .218), Color("#a5acab"), false, self)
	var hinges: Array[Transform3D] = []
	for joint in 4:
		for hinge_x in [-3.70, -1.23, 1.23, 3.70]:
			hinges.append(Transform3D(Basis.IDENTITY, Vector3(hinge_x, 3.941, 5.929 + joint * .218)))
	_box_batch("Raised door hinge plates", Vector3(.082, .024, .135), Vector3.ZERO,
		world._material(Color("#5e696a"), .48), hinges)
	world._make_box("Door bottom seal", Vector3(8, .042, .065),
		Vector3(0, 3.938, 6.72), METAL, false, self)
	for side in [-1.0, 1.0]:
		world._make_box("Door vertical guide", Vector3(.074, 3.68, .10),
			Vector3(side * 4.035, 1.89, 6.66), METAL, false, self)
		world._make_box("Door overhead guide", Vector3(.083, .085, 1.495),
			Vector3(side * 4.035, 3.98, 5.6625), METAL, false, self)
		var bend_center := Vector3(side * 4.035, 3.73, 6.41)
		for segment in 6:
			var angle := (segment + .5) * PI / 12.0
			var bend: MeshInstance3D = world._make_box("Door guide bend", Vector3(.078, .078, .072),
				bend_center + Vector3(0, sin(angle), cos(angle)) * .25, METAL, false, self)
			bend.rotation.x = PI * .5 - angle
	world._make_box("Ambulance stop marking", Vector3(2.0 * lane_line_x - lane_line_width, .008, .27),
		Vector3(0, -.013, stop_line_z), Color("#e8bc43"), false, self)
	world._make_box("Closed inner transfer doors", Vector3(2.0, 2.47, .14),
		Vector3(2.61, 1.235, .13), METAL, false, self)
	world._make_box("Staff door meeting rail", Vector3(.026, 2.31, .035),
		Vector3(2.61, 1.22, .218), TRIM, false, self)
	var brushed_metal := Color("#9aa4a6")
	for side in [-1.0, 1.0]:
		world._make_box("Transfer door kick plate", Vector3(.88, .32, .018),
			Vector3(2.61 + side * .50, .24, .207), brushed_metal, false, self)
		var handle_x: float = 2.61 + side * .19
		for height in [.94, 1.20]:
			world._make_box("Transfer door handle bracket", Vector3(.048, .048, .075),
				Vector3(handle_x, height, .235), brushed_metal, false, self)
		world._make_box("Transfer door pull handle", Vector3(.039, .30, .038),
			Vector3(handle_x, 1.07, .279), brushed_metal, false, self)
	var transfer_sign: MeshInstance3D = world._make_box("Patient handover signboard", Vector3(2.22, .38, .09),
		Vector3(2.61, 2.79, .11), METAL, false, self)
	var transfer_label: Label3D = world._station_sign("Patient handover", Vector3(0, 0, .051),
		.0045, Color("#fff6e5"), 0, transfer_sign)
	world._size_world_sign(transfer_label, 2.02)
	for z in [2.05, 5.55]:
		var light := OmniLight3D.new()
		light.position = Vector3(0, 3.76, z)
		light.light_color = Color("#ffe7bf")
		light.light_energy = 1.9
		light.omni_range = 5.8
		light.distance_fade_enabled = true
		light.distance_fade_begin = 28.0
		light.distance_fade_length = 12.0
		add_child(light)

func _build_helipad(world: Node3D) -> void:
	var center: Vector3 = world.HOSPITAL_HELIPAD - ORIGIN
	var deck := CylinderMesh.new()
	deck.top_radius = 8.4
	deck.bottom_radius = 8.4
	deck.height = .3
	deck.radial_segments = 48
	var platform := MeshInstance3D.new()
	platform.name = "Hospital rooftop helipad"
	platform.mesh = deck
	var deck_finish: ShaderMaterial = world._noise_material(Color("#283639"), Color("#435355"), 3.4, .22)
	deck_finish.set_shader_parameter("roof_surface", true)
	# Keep enough contrast around the landing marks after snowfall.
	deck_finish.set_shader_parameter("snow_retention", .45)
	platform.material_override = deck_finish
	world.ground_finishes.append(deck_finish)
	platform.position = center - Vector3.UP * .15
	add_child(platform)
	var stripe := TorusMesh.new()
	stripe.inner_radius = 7.71
	stripe.outer_radius = 7.84
	stripe.rings = 64
	stripe.ring_segments = 6
	var perimeter := MeshInstance3D.new()
	perimeter.name = "Helipad perimeter marking"
	perimeter.mesh = stripe
	perimeter.material_override = world._material(Color("#d9be55"), .78)
	perimeter.position = center + Vector3.UP * .008
	perimeter.scale.y = .09
	add_child(perimeter)
	for side in [-1.0, 1.0]:
		world._make_box("Helipad H upright", Vector3(.37, .012, 3.5),
			center + Vector3(side * .95, .012, 0), Color("#f5f2d8"), false, self)
	world._make_box("Helipad H crossbar", Vector3(1.70, .012, .36),
		center + Vector3(0, .012, 0), Color("#f5f2d8"), false, self)
	var lamp: StandardMaterial3D = world._material(Color("#61dca0"), .32, true)
	lamp.emission = Color("#27e282")
	lamp.emission_energy_multiplier = 1.5
	var lamp_base := CylinderMesh.new()
	lamp_base.top_radius = .105
	lamp_base.bottom_radius = .145
	lamp_base.height = .055
	lamp_base.radial_segments = 16
	lamp_base.material = world._material(METAL, .44)
	var lens := CylinderMesh.new()
	lens.top_radius = .062
	lens.bottom_radius = .080
	lens.height = .041
	lens.radial_segments = 16
	lens.material = lamp
	for index in 12:
		var angle := TAU * index / 12
		var pos := center + Vector3(cos(angle) * 8.11, 0, sin(angle) * 8.11)
		var housing := MeshInstance3D.new()
		housing.name = "Helipad light housing"
		housing.mesh = lamp_base
		housing.position = pos + Vector3.UP * .0275
		add_child(housing)
		var marker := MeshInstance3D.new()
		marker.name = "Helipad green perimeter light"
		marker.mesh = lens
		marker.position = Vector3.UP * .048
		marker.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		housing.add_child(marker)
	var mast_foot := Vector3(-11.55, 10.145, -16.7)
	world._make_box("Rooftop windsock mast foot", Vector3(.34, .09, .34),
		mast_foot + Vector3.UP * .045, METAL, false, self)
	world._make_box("Rooftop windsock mast", Vector3(.083, 2.3, .083),
		mast_foot + Vector3.UP * 1.15, TRIM, false, self)
	var windsock := Node3D.new()
	windsock.name = "Helipad windsock swivel"
	windsock.position = mast_foot + Vector3.UP * 2.26
	add_child(windsock)
	world._build_windsock_fabric(windsock)
