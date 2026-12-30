extends Node3D

# The ward footprint ends at the intake's rear wall. Only the intake is open.
const ORIGIN := Vector3(128, 0, -59)
const APRON_WIDTH := 9.6
const STREET_EDGE_Z := -52.8
const ENTRANCE_X := -9.30
const ENTRANCE_WALK_WIDTH := 6.60
const DOCTOR_BAY_X := 18.9
const DOCTOR_BAY_WIDTH := 5.2
const ENTRANCE_WIDTH := 6.10
const VESTIBULE_DEPTH := 1.55
const SERVICE_Z := -4.24
const WARD_DEPTH := 18.3
const WALL := Color("#d7cfba")
const BRICK := Color("#b5a389")
const METAL := Color("#303e44")
const TRIM := Color("#e9e2d0")
const GLASS := Color("#45616a")

var intake_shell: Array[MeshInstance3D] = []

func build(world: Node3D) -> void:
	name = "Harbor Town hospital"
	position = ORIGIN
	var ward_height := 10.12
	var ward_collision: MeshInstance3D = world._make_box("Sealed hospital ward", Vector3(27, ward_height, WARD_DEPTH),
		Vector3(0, ward_height * .5, -WARD_DEPTH * .5), WALL, true, self)
	ward_collision.hide()
	_build_ward_shell(world, ward_height)
	world.building_bounds.append(AABB(ORIGIN + Vector3(-13.5, -1, -WARD_DEPTH), Vector3(27, ward_height + 1, WARD_DEPTH)))
	var ward_roof: MeshInstance3D = world._make_box("Dark roof flashing", Vector3(27.18, .22, WARD_DEPTH + .16),
		Vector3(0, 10.035, -WARD_DEPTH * .5), METAL, false, self)
	var ward_roof_finish: ShaderMaterial = world._noise_material(METAL.darkened(.15), METAL.lightened(.08), 3.0, .18)
	ward_roof_finish.set_shader_parameter("roof_surface", true)
	ward_roof.material_override = ward_roof_finish
	world.ground_finishes.append(ward_roof_finish)
	var brackets: Array[Transform3D] = []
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
			brackets.append(Transform3D(Basis.IDENTITY, Vector3(drain_x,height,.155)))
	_box_batch("Roof drain brackets", Vector3(.16,.055,.31), Vector3.ZERO, world._material(METAL), brackets)
	var courses: Array[Transform3D] = []
	for band in [3.82, 6.42, 9.02]:
		for z in [.035, -WARD_DEPTH - .035]:
			courses.append(Transform3D(Basis.from_scale(Vector3(27.04,.15,.19)), Vector3(0,band,z)))
		for side in [-1.0, 1.0]:
			courses.append(Transform3D(Basis.from_scale(Vector3(.15,.15,WARD_DEPTH)), Vector3(side*13.51,band,-WARD_DEPTH*.5)))
	var windows: Array[Transform3D] = []
	var clear_panes: Array[Transform3D] = []
	var service_slot := 0
	var lit_panes: Array[Transform3D] = []
	var rear_facing := Basis(Vector3.UP, PI)
	for floor_index in 3:
		for column in 11:
			var x := (column - 5) * 2.34
			var y := 2.62 + floor_index * 2.60
			if floor_index == 0 and (absf(x) < 4.5 or x < -7):
				continue
			var pose := Transform3D(Basis.IDENTITY, Vector3(x, y, 0))
			windows.append(pose)
			_add_panes(pose, lit_panes if (column + 2 * floor_index) % 5 == 1 else clear_panes)
		for column in 11:
			var x := (column - 5) * 2.34
			var pose := Transform3D(rear_facing, Vector3(x, 2.62 + floor_index * 2.60, -WARD_DEPTH))
			windows.append(pose)
			_add_panes(pose, lit_panes if (2 * column + floor_index) % 7 == 2 else clear_panes)
			if column % 2 == 0:
				courses.append(pose * Transform3D(Basis.from_scale(Vector3(.14,2.20,.30)), Vector3(-.98,0,.13)))
		for column in 7:
			var z := -1.9 - column * 2.34
			for side in [-1.0, 1.0]:
				if floor_index == 0 and side > 0 and is_equal_approx(z, SERVICE_Z):
					service_slot = clear_panes.size()
					continue
				var pose := Transform3D(Basis(Vector3.UP, side * PI / 2),
					Vector3(side * 13.5, 2.62 + floor_index * 2.60, z))
				windows.append(pose)
				# Shade upper side rooms with deeper fins toward the afternoon sun.
				if floor_index > 0:
					var depth := .52 if side < 0 else .36
					var fin := Basis.from_scale(Vector3(.12, 2.20, depth))
					courses.append(pose * Transform3D(fin, Vector3(side*.99, 0, depth*.5-.02)))
				_add_panes(pose, lit_panes if (column + floor_index) % 5 == 3 else clear_panes)
	_build_ward_panels(windows)
	_build_ward_window_frames(world, windows, clear_panes, lit_panes, service_slot)
	_box_batch("Cast window sills", Vector3(1.76, .10, .26), Vector3(0, -.78, .11), world._material(TRIM), windows)
	_box_batch("Ward precast courses and fins", Vector3.ONE, Vector3.ZERO, world._material(TRIM, .76), courses)
	_build_facade_sign(world)
	_build_closed_entrance(world)
	_build_intake(world)
	_build_doctor_vehicle_bay(world)
	_build_service_entry(world)
	_build_helipad(world)
	_build_roof_plant(world)

func _build_service_entry(world: Node3D) -> void:
	var entry := preload("res://environment/ward_service.glb").instantiate() as Node3D
	entry.name = "Closed service entrance"
	entry.position = Vector3(13.5, 0, SERVICE_Z)
	entry.rotation.y = PI / 2
	add_child(entry)
	var edge := DOCTOR_BAY_X - DOCTOR_BAY_WIDTH * .5
	var walk_end := STREET_EDGE_Z - ORIGIN.z
	var start := SERVICE_Z - 1.4
	var walk: MeshInstance3D = world._make_driving_surface("Service entrance walk",
		Vector3(edge - 13.5, .12, walk_end - start),
		Vector3((edge + 13.5) * .5, -.08, (walk_end + start) * .5), TRIM, false, self)
	walk.material_override = world.quay_finish
	walk.add_to_group("pedestrian_only_pavement")

func _build_doctor_vehicle_bay(world: Node3D) -> void:
	var bay_center := Vector3(DOCTOR_BAY_X, -.08, 1.65)
	world._make_driving_surface("Doctor car bay pavement", Vector3(DOCTOR_BAY_WIDTH, .12, 9.1),
		bay_center, BRICK, false, self).material_override = world.road_finish
	for side in [-1, 1]:
		world._make_box("Doctor car bay stripe", Vector3(.09, .012, 5.85),
			Vector3(bay_center.x + side * 1.52, -.012, 1.18), TRIM, false, self)
	world._make_box("Doctor car bay end stripe", Vector3(3.13, .012, .09),
		Vector3(bay_center.x, -.012, -1.745), TRIM, false, self)


static func fit_doctor_car_paint(car: Node3D) -> void:
	var shell := car.find_child("Static_Fluorescent_yellow_lacquer", true, false) as MeshInstance3D
	var source := shell.mesh.surface_get_material(0) as StandardMaterial3D
	var paint := ShaderMaterial.new()
	paint.shader = preload("res://environment/refuse_body_enamel.gdshader")
	paint.set_shader_parameter("enamel", source.albedo_color * Color(.93, .93, .93))
	paint.set_shader_parameter("wear_height", Vector2(.36, .86))
	paint.set_shader_parameter("finish_grain", preload("res://art/surfaces/mineral.png"))
	paint.set_shader_parameter("fine_normal", preload("res://art/surfaces/fine_grain_normal.png"))
	shell.set_surface_override_material(0, paint)

static func fit_doctor_car_display(car: Node3D) -> void:
	# A static dispatch map for the parked car, drawn in the game's own colours.
	var image := Image.create_empty(120, 160, false, Image.FORMAT_RGBA8)
	image.fill(Color("#15262c"))
	image.fill_rect(Rect2i(5, 6, 110, 108), Color("#263d43"))
	image.fill_rect(Rect2i(74, 6, 41, 108), Color("#2f6675"))
	for block: Rect2i in [Rect2i(10,12,25,26), Rect2i(43,13,22,25), Rect2i(10,53,25,23),
			Rect2i(43,53,23,23), Rect2i(10,88,25,19), Rect2i(43,88,24,19)]:
		image.fill_rect(block, Color("#47605c"))
	for road: Rect2i in [Rect2i(35,6,8,108), Rect2i(5,40,69,11), Rect2i(5,78,99,9), Rect2i(65,6,9,108)]:
		image.fill_rect(road, Color("#a3b3ab"))
	image.fill_rect(Rect2i(37,80,40,4), Color("#ffc867"))
	image.fill_rect(Rect2i(67,49,4,34), Color("#ffc867"))
	image.fill_rect(Rect2i(63,46,13,9), Color("#223231"))
	image.fill_rect(Rect2i(66,48,7,5), Color("#ffe4a9"))
	var icon := Color("#adc8be")
	for tile in 3:
		image.fill_rect(Rect2i(5 + tile * 37,120,34,32), Color("#31474c"))
	# Map layers, medical destination and vehicle position.
	for row in 3:
		image.fill_rect(Rect2i(15 + row,129 + row * 5,14 - row * 2,2), icon)
	image.fill_rect(Rect2i(54,133,12,4), icon)
	image.fill_rect(Rect2i(58,129,4,12), icon)
	for row in 7:
		var half_width := mini(row + 1, 5)
		image.fill_rect(Rect2i(97 - half_width,129 + row,half_width * 2 + 1,1), icon)
	image.fill_rect(Rect2i(95,136,5,4), icon)
	_add_doctor_car_display(car, "Parked doctor car dispatch map", image, Vector2(.126,.171), Vector3(0,1.110,.595))

static func fit_doctor_car_instruments(car: Node3D) -> void:
	# Keep the dashboard shell, displays and steering visible at every distance.
	for part: MeshInstance3D in car.find_children("*", "MeshInstance3D", true, false):
		var label := String(part.name)
		if label.begins_with("Rotor mounting bell") or label == "Static_Rough_cast_brake_caliper" \
				or label.begins_with("Dashboard vent metallic rim") or label.begins_with("Console closed cup well") \
				or label.begins_with("Static_Console_") or label in ["Hazard outline",
				"Static_Matte_air_outlet_plastic", "Static_Centre_control_matte_plastic", "Static_Ivory_control_markings"]:
			part.visibility_range_end = 18.0
			part.visibility_range_end_margin = 2.0
	var image := Image.create_empty(256, 80, false, Image.FORMAT_RGBA8)
	image.fill(Color("#141e24"))
	var tick := Color("#59777e")
	var accent := Color("#9fc8c8")
	var number := Color("#e1e9e3")
	image.fill_rect(Rect2i(16,54,224,2), tick)
	image.fill_rect(Rect2i(16,54,15,2), accent)
	for mark in 13:
		var tall := 8 if mark % 3 == 0 else 4
		image.fill_rect(Rect2i(16 + mark * 18,54 - tall,2,tall), tick)
	# Zero speed, drawn without units because the car is parked.
	image.fill_rect(Rect2i(119,11,18,3), number)
	image.fill_rect(Rect2i(119,38,18,3), number)
	image.fill_rect(Rect2i(116,14,4,24), number)
	image.fill_rect(Rect2i(136,14,4,24), number)
	# A small medical status mark distinguishes the vehicle at a glance.
	image.fill_rect(Rect2i(21,19,14,4), accent)
	image.fill_rect(Rect2i(26,14,4,14), accent)
	image.fill_rect(Rect2i(222,66,18,4), Color("#697f6d"))
	image.fill_rect(Rect2i(16,66,18,4), accent)
	var housing := MeshInstance3D.new()
	housing.name = "Raised doctor car instrument surround"
	var shell := BoxMesh.new()
	shell.size = Vector3(.277,.174,.059)
	var finish := StandardMaterial3D.new()
	finish.albedo_color = Color("#283136")
	finish.roughness = .79
	shell.material = finish
	housing.mesh = shell
	housing.position = Vector3(.437,1.239,.609)
	car.add_child(housing)
	_add_doctor_car_display(car, "Parked doctor car instrument panel", image, Vector2(.244,.070), Vector3(.437,1.282,.5785))

static func _add_doctor_car_display(car: Node3D, label: String, image: Image, size: Vector2, position_on_dash: Vector3) -> void:
	var glass := StandardMaterial3D.new()
	glass.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	glass.albedo_texture = ImageTexture.create_from_image(image)
	glass.albedo_color = Color(.81,.81,.81)
	var face := QuadMesh.new()
	face.size = size
	face.material = glass
	var screen := MeshInstance3D.new()
	screen.name = label
	screen.mesh = face
	screen.position = position_on_dash
	screen.rotation.y = PI
	screen.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	car.add_child(screen)


func _build_ward_shell(world: Node3D, height: float) -> void:
	var left := ENTRANCE_X - ENTRANCE_WIDTH*.5
	var right := ENTRANCE_X + ENTRANCE_WIDTH*.5
	var render_finish := ShaderMaterial.new()
	render_finish.shader = preload("res://environment/ward_render.gdshader")
	world._make_box("Ward facade behind vestibule",Vector3(27,height,WARD_DEPTH-VESTIBULE_DEPTH),
		Vector3(0,height*.5,(-WARD_DEPTH-VESTIBULE_DEPTH)*.5),WALL,false,self,render_finish)
	world._make_box("Ward facade west of entrance",Vector3(left+13.5,height,VESTIBULE_DEPTH),
		Vector3((left-13.5)*.5,height*.5,-VESTIBULE_DEPTH*.5),WALL,false,self,render_finish)
	world._make_box("Ward facade east of entrance",Vector3(13.5-right,height,VESTIBULE_DEPTH),
		Vector3((right+13.5)*.5,height*.5,-VESTIBULE_DEPTH*.5),WALL,false,self,render_finish)
	world._make_box("Ward facade above entrance",Vector3(ENTRANCE_WIDTH,height-3.05,VESTIBULE_DEPTH),
		Vector3(ENTRANCE_X,(3.05+height)*.5,-VESTIBULE_DEPTH*.5),WALL,false,self,render_finish)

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

func _build_ward_panels(windows: Array[Transform3D]) -> void:
	# All backs are embedded 5 mm into the sealed ward.
	var box := BoxMesh.new()
	box.size = Vector3(1.93, 2.17, .11)
	var arrays := box.get_mesh_arrays()
	var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
	var indices := PackedInt32Array()
	for index in arrays[Mesh.ARRAY_INDEX]:
		if normals[index].z > -.5:
			indices.append(index)
	arrays[Mesh.ARRAY_INDEX] = indices
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	var finish := ShaderMaterial.new()
	finish.shader = preload("res://environment/ward_panels.gdshader")
	mesh.surface_set_material(0, finish)
	var panels := MultiMesh.new()
	panels.transform_format = MultiMesh.TRANSFORM_3D
	panels.use_custom_data = true
	panels.mesh = mesh
	panels.instance_count = windows.size()
	var greens := [Color("#417769"), Color("#91b6a1"), Color("#659886")]
	for i in windows.size():
		var pose := windows[i].translated_local(Vector3.BACK * .05)
		var tint := BRICK
		tint.a = .82
		# Wrap three bays around the west end. Leave a 20 mm vertical joint
		# and keep the precast bands proud of both horizontal panel edges.
		if pose.origin.x < -6.5:
			var along := -pose.origin.z if pose.origin.x < -13 else pose.origin.x + 11.7
			var bay := roundi(along / 2.34)
			var level := roundi((pose.origin.y - 2.62) / 2.6)
			tint = greens[(bay + level * 2) % greens.size()]
			tint.a = .23
			pose.basis = pose.basis.scaled_local(Vector3(2.32 / 1.93, 2.43 / 2.17, 1))
			pose.origin.y -= .10
		panels.set_instance_transform(i, pose)
		panels.set_instance_custom_data(i, tint)
	var surrounds := MultiMeshInstance3D.new()
	surrounds.name = "Ward window panels"
	surrounds.multimesh = panels
	add_child(surrounds)

func _build_ward_window_frames(world: Node3D, windows: Array[Transform3D],
		clear_panes: Array[Transform3D], lit_panes: Array[Transform3D], service_slot: int) -> void:
	var source := preload("res://environment/ward_frame.glb").instantiate()
	var frame := source.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D
	var batch_frames := _mesh_batch("Ward twin frames", frame.mesh, Vector3(0,.025,.154), windows)
	batch_frames.material_override = world._material(METAL, .43)
	source.free()
	# The sealed ward has no visible interior. Encode lights and blinds on the outer glass.
	var pane := QuadMesh.new()
	pane.size = Vector2(.71, 1.37)
	pane.material = world.ward_glass
	var batch := MultiMesh.new()
	batch.transform_format = MultiMesh.TRANSFORM_3D
	batch.use_custom_data = true
	batch.mesh = pane
	batch.instance_count = clear_panes.size() + lit_panes.size()
	var slot := 0
	for group in [clear_panes, lit_panes]:
		for i in group.size():
			var pose: Transform3D = group[i]
			batch.set_instance_transform(slot, pose.translated_local(Vector3.BACK * .0175))
			# Retain the blind pattern in the rooms beyond the replaced window.
			var room: int = i + 2 if slot < clear_panes.size() and i >= service_slot else i
			batch.set_instance_custom_data(slot, Color(float(slot >= clear_panes.size()), float(room % 7 == 1), 0))
			slot += 1
	var glass := MultiMeshInstance3D.new()
	glass.name = "Ward glazing"
	glass.multimesh = batch
	add_child(glass)

func _add_panes(pose: Transform3D, panes: Array[Transform3D]) -> void:
	for side in [-1.0, 1.0]:
		panes.append(pose.translated_local(Vector3(side * .385, .025, .163)))

func _box_batch(label: String, size: Vector3, offset: Vector3, finish: Material, poses: Array[Transform3D]) -> void:
	var geometry := BoxMesh.new()
	geometry.size = size
	geometry.material = finish
	_mesh_batch(label, geometry, offset, poses)

func _mesh_batch(label: String, geometry: Mesh, offset: Vector3, poses: Array[Transform3D], parent: Node3D = self) -> MultiMeshInstance3D:
	var batch := MultiMesh.new()
	batch.transform_format = MultiMesh.TRANSFORM_3D
	batch.mesh = geometry
	batch.instance_count = poses.size()
	for index in poses.size():
		batch.set_instance_transform(index, poses[index].translated_local(offset))
	var instances := MultiMeshInstance3D.new()
	instances.name = label
	instances.multimesh = batch
	parent.add_child(instances)
	return instances

func _build_closed_entrance(world: Node3D) -> void:
	var facade_x := ENTRANCE_X
	var walk_start := .05
	var walk_depth := STREET_EDGE_Z - ORIGIN.z - walk_start
	var tile_depth := walk_depth / 10.0
	world._make_driving_surface("Hospital entrance walk", Vector3(ENTRANCE_WALK_WIDTH, .14, walk_depth),
		Vector3(facade_x, -.06, walk_start + walk_depth * .5), Color("#a39c8d"), false, self)
	var paving: Array[Transform3D] = []
	var covered_paving: Array[Transform3D] = []
	for row in 10:
		var target := covered_paving if row < 3 else paving
		for column in 11:
			if row > 0 and column == 5:
				continue
			target.append(Transform3D(Basis.IDENTITY,
				Vector3(facade_x + (column - 5) * .60, .012, walk_start + (row + .5) * tile_depth)))
	var paving_finish: ShaderMaterial = world._noise_material(Color("#afa694"), Color("#d4cbb9"), 10.0, .16)
	world.ground_finishes.append(paving_finish)
	var tile_size := Vector3(.584, .010, tile_depth - .016)
	_box_batch("Hospital entrance paving", tile_size, Vector3.ZERO,
		paving_finish, paving)
	_box_batch("Sheltered entrance paving", tile_size, Vector3.ZERO,
		world._material(Color("#c7bead"), .84), covered_paving)
	_build_entrance_guidance(world, walk_start, tile_depth, tile_size)
	var shrub_mesh := SphereMesh.new()
	shrub_mesh.radial_segments = 10
	shrub_mesh.rings = 5
	var shrub_finish: ShaderMaterial = world._noise_material(Color("#344d37"), Color("#526c49"), 19.0, .36)
	shrub_finish.set_shader_parameter("roof_surface", true)
	shrub_mesh.material = shrub_finish
	world.ground_finishes.append(shrub_finish)
	var aggregate: ShaderMaterial = world._noise_material(Color("#817a6a"), Color("#afa797"), 79.0, .38)
	aggregate.set_shader_parameter("triplanar_grain", true)
	world.ground_finishes.append(aggregate)
	for planter_x in [-13.02, -5.58]:
		# Walking checks use torso height. Include the shrubs above the original footprint.
		var solid: MeshInstance3D = world._make_roadside_solid("Entrance planter", Vector3(.72, .935, 1.84),
			Vector3(planter_x, .4675, 3.92), Color("#777c76"), true, self)
		solid.hide()
		var planter := preload("res://environment/hospital_planter.glb").instantiate() as Node3D
		planter.position = Vector3(planter_x, 0, 3.92)
		var bed := planter.find_child("Hospital planting bed", true, false) as MeshInstance3D
		for surface in bed.mesh.get_surface_count():
			if bed.mesh.surface_get_material(surface).resource_name == "Aggregate":
				bed.set_surface_override_material(surface, aggregate)
		add_child(planter)
		for index in 3:
			var shrub := MeshInstance3D.new()
			shrub.name = "Entrance evergreen shrub"
			shrub.mesh = shrub_mesh
			shrub.position = Vector3(planter_x, .61, 3.40 + index * .52)
			shrub.scale = Vector3(.63, .51 + .14 * (index % 2), .61)
			add_child(shrub)
	_build_vestibule_finish(world)
	world._make_box("Entrance lintel",Vector3(ENTRANCE_WIDTH,.46,.20),
		Vector3(facade_x,2.822,.15),METAL,false,self)
	world._make_box("Entrance transom",Vector3(5.70,.086,.16),
		Vector3(facade_x,2.555,.215),METAL,false,self)
	world._make_box("Entrance threshold",Vector3(ENTRANCE_WIDTH,.042,.28),
		Vector3(facade_x,.028,.125),TRIM,false,self)
	for side in [-1,1]:
		world._make_box("Entrance side casing %s" % side,Vector3(.158,2.54,.20),
			Vector3(facade_x+side*2.970,1.317,.180),METAL,false,self)
	for upright in 5:
		world._make_box("Entrance mullion %d" % upright,Vector3(.108,2.54,.18),
			Vector3(facade_x+(upright-2)*1.42,1.317,.198),METAL,false,self)
	var glass: StandardMaterial3D = world._material(Color(.31,.53,.58,.28),.19)
	glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	var markings: Array[Transform3D] = []
	for column in 4:
		var pane: MeshInstance3D = world._make_box("Locked entrance glazing %d" % column, Vector3(1.326, 2.47, .018),
			Vector3(facade_x + (column - 1.5) * 1.42, 1.28, .27), GLASS, false, self)
		markings.append(Transform3D(Basis.IDENTITY, Vector3(pane.position.x, 1.59, pane.get_aabb().end.z + pane.position.z)))
		pane.material_override = glass
		pane.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if column == 0 or column == 3:
			world._make_box("Entrance midrail", Vector3(1.35, .065, .035),
				pane.position + Vector3(0, -.18, .038), METAL, false, self)
	var film := preload("res://environment/hospital_film.glb").instantiate()
	var pattern := film.find_child("Entrance glass markings", true, false) as MeshInstance3D
	var dots := _mesh_batch("Hospital glass markings", pattern.mesh, Vector3.ZERO, markings)
	film.free()
	dots.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	dots.visibility_range_end = 28.0
	var entry := preload("res://environment/hospital_entry.glb").instantiate() as Node3D
	entry.position = Vector3(facade_x, .049, .27)
	add_child(entry)
	for side in [-1.0, 1.0]:
		world._make_roadside_solid("Entrance canopy pier", Vector3(.18, 2.99, .18),
			Vector3(facade_x + side * 2.86, 1.48, 1.75), METAL, true, self)
	var canopy: MeshInstance3D = world._make_box("Public entrance canopy", Vector3(6.5, .50, 2.19),
		Vector3(facade_x, 3.21, 1.01), TRIM, false, self)
	var canopy_finish: ShaderMaterial = world._noise_material(TRIM.darkened(.12), TRIM, 4.0, .14)
	canopy_finish.set_shader_parameter("roof_surface", true)
	canopy.material_override = canopy_finish
	world.ground_finishes.append(canopy_finish)
	_build_public_canopy_trim(world)
	var entrance: Label3D = world._station_sign("Harbor Town Hospital", Vector3(facade_x, 3.177, 2.15), .006, Color.WHITE, 0, self)
	world._size_world_sign(entrance, 6.15)
	for side in [-1.0, 1.0]:
		var fitting := Vector3(facade_x + side * 1.58, 2.942, 1.09)
		world._make_box("Entrance luminaire housing", Vector3(.96, .055, .22),
			fitting, METAL, false, self)
		world._add_entry_light(ORIGIN + fitting - Vector3.UP * .038, Vector3(.84, .022, .15), 4.5)

func _build_entrance_guidance(world: Node3D, walk_start: float, tile_depth: float, tile_size: Vector3) -> void:
	var tile_poses: Array[Transform3D] = []
	var ribs: Array[Transform3D] = []
	var domes: Array[Transform3D] = []
	for row in range(1, 10):
		var center := Vector3(ENTRANCE_X, .012, walk_start + (row + .5) * tile_depth)
		tile_poses.append(Transform3D(Basis.IDENTITY, center))
		if row == 1 or row == 9:
			for z in 5:
				for x in 5:
					var offset := Vector3((x - 2) * .110, .005, (z - 2) * tile_depth * .17)
					domes.append(Transform3D(Basis.IDENTITY, center + offset))
		else:
			for rib in 5:
				var offset := Vector3((rib - 2) * .102, .007, 0)
				ribs.append(Transform3D(Basis.IDENTITY, center + offset))

	var stone: StandardMaterial3D = world._material(Color("#505c59"), .88)
	var raised: StandardMaterial3D = world._material(Color("#596460"), .81)
	_box_batch("Hospital tactile paving", tile_size, Vector3.ZERO, stone, tile_poses)
	_box_batch("Hospital directional ribs", Vector3(.030,.009,tile_depth - .049),
		Vector3.ZERO, raised, ribs)
	var dome := SphereMesh.new()
	dome.radius = .025
	dome.height = .014
	dome.radial_segments = 10
	dome.rings = 4
	dome.material = raised
	_mesh_batch("Hospital tactile warning domes", dome, Vector3.ZERO, domes)

func _build_public_canopy_trim(world: Node3D) -> void:
	var assembly := Node3D.new()
	assembly.name = "Public canopy lining and flashing"
	assembly.position.x = ENTRANCE_X
	add_child(assembly)
	var lining: StandardMaterial3D = world._material(Color("#c6baa5"), .67, false, "wood")
	var panels: Array[Transform3D] = []
	for index in 8:
		panels.append(Transform3D(Basis.IDENTITY, Vector3((index - 3.5) * .795, 2.946, .994)))
	var cassette := BoxMesh.new()
	cassette.size = Vector3(.779, .026, 2.025)
	cassette.material = lining
	_mesh_batch("Soffit cassettes", cassette, Vector3.ZERO, panels, assembly)
	var frame := Color("#657372")
	var channels: Array[Transform3D] = []
	for z in [-.054, 2.036]:
		channels.append(Transform3D(Basis.from_scale(Vector3(6.43, .045, .055)), Vector3(0, 2.940, z)))
	for side in [-1, 1]:
		channels.append(Transform3D(Basis.from_scale(Vector3(.055, .045, 2.035)), Vector3(side * 3.188, 2.940, .994)))
		channels.append(Transform3D(Basis.from_scale(Vector3(.035, .076, 2.186)), Vector3(side * 3.252, 3.456, 1.01)))
	var lip := Basis(Vector3.RIGHT, .085).scaled_local(Vector3(6.54, .065, .132))
	channels.append(Transform3D(lip, Vector3(0, 3.453, 2.079)))
	var section := BoxMesh.new()
	section.size = Vector3.ONE
	section.material = world._material(frame)
	_mesh_batch("Soffit channels and flashing", section, Vector3.ZERO, channels, assembly)
	world._make_box("Public entrance fascia", Vector3(6.48, .424, .032),
		Vector3(0, 3.177, 2.121), Color("#164471"), false, assembly)
	world._make_box("Folded canopy drip lip", Vector3(6.54,.041,.018),
		Vector3(0,3.409,2.142), frame.darkened(.16), false, assembly)

func _build_vestibule_finish(world: Node3D) -> void:
	world._make_box("Vestibule floor",Vector3(6.08,.067,1.73),
		Vector3(ENTRANCE_X,-.014,-.70),Color("#8d9490"),false,self)
	world._make_box("Vestibule entrance mat",Vector3(3.90,.013,.78),
		Vector3(ENTRANCE_X,.021,-.29),Color("#374848"),false,self)
	_build_vestibule_mat_trim(world)
	world._make_box("Vestibule interior wall",Vector3(6.07,2.90,.034),
		Vector3(ENTRANCE_X,1.465,-1.525),Color("#ddd5bd"),false,self)
	world._make_box("Vestibule timber dado",Vector3(6.04,.92,.035),
		Vector3(ENTRANCE_X,.49,-1.498),Color("#987759"),false,self)
	world._make_box("Vestibule timber trim",Vector3(6.04,.047,.061),
		Vector3(ENTRANCE_X,.964,-1.475),Color("#bea17b"),false,self)
	var bench := preload("res://environment/hospital_beam.glb").instantiate() as Node3D
	bench.position = Vector3(ENTRANCE_X - 1.57, .0195, -1.17)
	add_child(bench)
	var fitting := Vector3(ENTRANCE_X,2.91,-.76)
	world._make_box("Vestibule luminaire housing",Vector3(1.62,.075,.19),
		fitting,METAL,false,self)
	world._add_entry_light(ORIGIN+fitting-Vector3.UP*.045,Vector3(1.51,.023,.14),4.0)

func _build_vestibule_mat_trim(world: Node3D) -> void:
	var steel: StandardMaterial3D = world._material(Color("#a3adae"), .48, false, "brushed")
	steel.metallic = .50
	var rubber: StandardMaterial3D = world._material(Color("#2e3839"), .91, false, "rubber")
	rubber.uv2_scale = Vector3.ONE * 12.0
	for side in [-1, 1]:
		var end: MeshInstance3D = world._make_box("Mat end frame %d" % side, Vector3(.018, .012, .78),
			Vector3(ENTRANCE_X + side * 1.941, .024, -.29), Color.WHITE, false, self)
		end.material_override = steel
		var edge: MeshInstance3D = world._make_box("Mat long frame %d" % side, Vector3(3.864, .012, .016),
			Vector3(ENTRANCE_X, .024, -.29 + side * .382), Color.WHITE, false, self)
		edge.material_override = steel
	var rails: Array[Transform3D] = []
	var inserts: Array[Transform3D] = []
	for row in 16:
		var z := -.29 + (row - 7.5) * .046
		rails.append(Transform3D(Basis.IDENTITY, Vector3(ENTRANCE_X, .028, z)))
		for panel in 3:
			inserts.append(Transform3D(Basis.IDENTITY,
				Vector3(ENTRANCE_X + (panel - 1) * 1.288, .030, z)))
	_box_batch("Vestibule mat aluminium carriers", Vector3(3.864, .006, .029), Vector3.ZERO, steel, rails)
	_box_batch("Vestibule mat rubber strips", Vector3(1.276, .007, .021), Vector3.ZERO, rubber, inserts)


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
	var fixture_source := preload("res://environment/intake_light.glb").instantiate()
	var housing := fixture_source.find_child("Housing", true, false) as MeshInstance3D
	var intake_mesh := housing.mesh.duplicate() as Mesh
	fixture_source.free()
	for surface in intake_mesh.get_surface_count():
		if intake_mesh.surface_get_material(surface).resource_name == "Opal":
			intake_mesh.surface_set_material(surface, diffuser_finish)
	const PORTAL_DEPTH := .30
	const PORTAL_CENTER := 6.75
	var wall_depth := PORTAL_CENTER - PORTAL_DEPTH * .5
	var masonry := ShaderMaterial.new()
	masonry.shader = preload("res://environment/library_brick.gdshader")
	masonry.set_shader_parameter("clay", BRICK)
	masonry.set_shader_parameter("mortar", Color("#cec4b4"))
	masonry.set_shader_parameter("mortar_recess", .0015)
	var rail_poses: Array[Transform3D] = []
	for side in [-1.0, 1.0]:
		var wall: MeshInstance3D = world._make_roadside_solid("Ambulance bay side wall", Vector3(.43, 4.15, wall_depth),
			Vector3(side * 4.24, 2.075, wall_depth * .5), BRICK, true, self)
		wall.material_override = masonry
		intake_shell.append(wall)
		world._make_roadside_solid("Portal column", Vector3(.49, 4.13, PORTAL_DEPTH),
			Vector3(side * 4.21, 2.065, PORTAL_CENTER), METAL, true, self)
		var guard := Vector3(side * 3.88, .52, 5.98)
		var post: MeshInstance3D = world._make_roadside_solid("Intake column guard",
			Vector3(.20, 1.08, .20), guard, Color("#dfa936"), true, self)
		post.mesh = _guard_ring_mesh(.10, .10, 1.02)
		post.material_override = world._material(Color("#dfa936"), .38)
		for section in [
			["Guard rounded cap", 1.038, .074, .099, .038, Color("#dfa936")],
			["Guard upper contrast band", .89, .102, .102, .082, METAL],
			["Guard lower contrast band", .70, .102, .102, .082, METAL],
			["Guard steel foot collar", .052, .110, .115, .052, METAL],
		]:
			var sleeve := MeshInstance3D.new()
			sleeve.name = section[0]
			sleeve.mesh = _guard_ring_mesh(section[2], section[3], section[4])
			sleeve.material_override = world._material(section[5], .46)
			sleeve.position = Vector3(guard.x, section[1], guard.z)
			add_child(sleeve)
		world._make_box("Guard base plate", Vector3(.29, .034, .29),
			Vector3(guard.x, 0, guard.z), METAL, false, self)
		for dx in [-.103, .103]:
			for dz in [-.103, .103]:
				var bolt := MeshInstance3D.new()
				bolt.name = "Guard anchor bolt"
				var bolt_mesh := _guard_ring_mesh(.017, .017, .016)
				bolt_mesh.radial_segments = 6
				bolt.mesh = bolt_mesh
				bolt.material_override = world._material(Color("#9ba7a7"), .34)
				bolt.position = Vector3(guard.x + dx, .024, guard.z + dz)
				add_child(bolt)
		# Five 1.10 m pads with 10 mm joints stop short of the bollard and door track.
		var wall_face: float = wall.position.x - side * wall.get_aabb().size.x * .5
		var inward := Basis.IDENTITY if side < 0 else Basis(Vector3.UP, PI)
		for index in 5:
			rail_poses.append(Transform3D(inward, Vector3(wall_face, .695, .70 + index * 1.11)))
		var line_end := drain_z - .09
		world._make_box("Ambulance bay lane line left" if side < 0 else "Ambulance bay lane line right", Vector3(lane_line_width, .008, line_end - stop_line_z),
			Vector3(side * lane_line_x, -.013, (stop_line_z + line_end) * .5), Color("#e8bc43"), false, self)
		for z in [.74, 1.91]:
			var lamp := MeshInstance3D.new()
			lamp.name = "Intake luminaire housing %s %s" % [side, z]
			lamp.mesh = intake_mesh
			lamp.position = Vector3(side * 2.1, 4.004, z)
			add_child(lamp)
	var rail_source := preload("res://environment/intake_rail.glb").instantiate()
	var pad := rail_source.find_child("Bumper", true, false) as MeshInstance3D
	var rails := _mesh_batch("Wall bumper rails", pad.mesh, Vector3.ZERO, rail_poses)
	rails.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	rail_source.free()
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
	intake_shell.append(roof)
	var roof_finish: ShaderMaterial = world._noise_material(METAL.darkened(.15), METAL.lightened(.08), 3.0, .18)
	roof_finish.set_shader_parameter("roof_surface", true)
	roof.material_override = roof_finish
	world.ground_finishes.append(roof_finish)
	world._make_box("Intake signage fascia", Vector3(9.13, .75, .14), Vector3(0, 4.27, 7.04), METAL, false, self)
	var flashing := Color("#89928e")
	world._make_box("Intake fascia folded flashing", Vector3(9.16, .055, .23),
		Vector3(0, 4.65, 7.07), flashing, false, self)
	world._make_box("Intake fascia drip lip", Vector3(9.16, .041, .032),
		Vector3(0, 4.616, 7.17), flashing, false, self)
	for x in [-2.46, 2.46]:
		var fitting := Vector3(x, 3.907, 7.15)
		world._make_box("Ambulance approach light mounting plate", Vector3(.66, .16, .037),
			fitting + Vector3(0, .051, -.075), METAL, false, self)
		world._make_box("Ambulance approach light hood", Vector3(.64, .090, .224),
			fitting, METAL.lightened(.12), false, self)
		world._add_entry_light(fitting - Vector3.UP * .049, Vector3(.53, .021, .157), 6.1, self)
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
	add_child(preload("res://environment/hospital_shutter.glb").instantiate())
	world._make_box("Ambulance stop marking", Vector3(2.0 * lane_line_x - lane_line_width, .008, .27),
		Vector3(0, -.013, stop_line_z), Color("#e8bc43"), false, self)
	var doors := preload("res://environment/hospital_transfer.glb").instantiate() as Node3D
	doors.position = Vector3(2.61, -.02, 0)
	add_child(doors)
	var transfer_sign: MeshInstance3D = world._make_box("Patient handover signboard", Vector3(2.22, .38, .17),
		Vector3(2.61, 2.79, .07), METAL, false, self)
	var transfer_label: Label3D = world._station_sign("Patient handover", Vector3(0, 0, .091),
		.0045, Color("#fff6e5"), 0, transfer_sign)
	world._size_world_sign(transfer_label, 2.02)
	for z in [.74, 1.91]:
		var light := OmniLight3D.new()
		light.position = Vector3(0, 3.76, z)
		light.light_color = Color("#ffe7bf")
		light.light_energy = 1.9
		light.omni_range = 5.8
		light.distance_fade_enabled = true
		light.distance_fade_begin = 28.0
		light.distance_fade_length = 12.0
		add_child(light)

func _guard_ring_mesh(top: float, bottom: float, height: float) -> CylinderMesh:
	var mesh := CylinderMesh.new()
	mesh.top_radius = top
	mesh.bottom_radius = bottom
	mesh.height = height
	mesh.radial_segments = 24
	mesh.rings = 0
	return mesh

func _plant_batch(unit: Node3D, label: String, size: Vector3, finish: Material, poses: Array[Transform3D]) -> MultiMeshInstance3D:
	var box := BoxMesh.new()
	box.size = size
	box.material = finish
	return _mesh_batch(label, box, Vector3.ZERO, poses, unit)

# Take one snapshot of the opaque casing, then extend it for the distant view.
class PlantSurface:
	var surface := SurfaceTool.new()
	var colors := PackedColorArray()

	func _init() -> void:
		surface.begin(Mesh.PRIMITIVE_TRIANGLES)

	func add(shape: Mesh, tint: Color, poses: Array[Transform3D]) -> void:
		var count: int = shape.surface_get_arrays(0)[Mesh.ARRAY_VERTEX].size()
		for pose in poses:
			surface.append_from(shape, 0, pose)
			for vertex in count:
				colors.append(tint)

	func box(size: Vector3, tint: Color, poses: Array[Transform3D]) -> void:
		var shape := BoxMesh.new()
		shape.size = size
		add(shape, tint, poses)

	func snapshot(label: String, unit: Node3D, finish: Material) -> MeshInstance3D:
		var arrays := surface.commit_to_arrays()
		arrays[Mesh.ARRAY_COLOR] = colors
		var mesh := ArrayMesh.new()
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
		var part := MeshInstance3D.new()
		part.name = label
		part.mesh = mesh
		part.material_override = finish
		unit.add_child(part)
		return part

func _build_roof_plant(world: Node3D) -> void:
	var casing := Color("#9ea7a5")
	var panel := Color("#c1c7c1")
	var sheet: StandardMaterial3D = world._material(panel, .43)
	sheet.metallic = .32
	var steel: StandardMaterial3D = world._material(Color("#53636b"), .42)
	steel.metallic = .48
	var painted: StandardMaterial3D = world._material(Color.WHITE, .72)
	painted.vertex_color_use_as_albedo = true
	painted.vertex_color_is_srgb = true
	var source := preload("res://environment/hospital_duct.glb").instantiate()
	var elbow := (source.find_child("Duct", true, false) as MeshInstance3D).mesh.duplicate() as Mesh
	source.free()
	var zinc: StandardMaterial3D = world._material(Color.WHITE, 1.0)
	zinc.albedo_texture = preload("res://art/surfaces/mooring_zinc_albedo.png")
	zinc.roughness_texture = preload("res://art/surfaces/mooring_zinc_roughness.png")
	zinc.metallic = .62
	zinc.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	elbow.surface_set_material(0, zinc)
	for side in [-1, 1]:
		var unit := Node3D.new()
		unit.name = "Hospital roof plant %s" % side
		unit.position = Vector3(side * 10.95, 10.144, -4.4)
		add_child(unit)
		var shell := PlantSurface.new()
		shell.box(Vector3(3.42, .24, 4.86), METAL, [Transform3D(Basis.IDENTITY, Vector3(0, .12, 0))])
		shell.box(Vector3(2.50, 1.37, 4.57), casing, [Transform3D(Basis.IDENTITY, Vector3(side * .34, .912, 0))])
		var ducts: Array[Transform3D] = []
		for z in [-1.12, 1.12]:
			ducts.append(Transform3D(Basis(Vector3.UP, PI if side > 0 else 0.0), Vector3(-side * .91, 0, z)))
		_mesh_batch("Roof duct elbows", elbow, Vector3.ZERO, ducts, unit)
		var cap: MeshInstance3D = world._make_box("Folded metal weather cap", Vector3(3.28, .067, 4.82),
			Vector3(0, 1.597, 0), panel, false, unit, sheet)
		cap.rotation.x = .011
		var seams: Array[Transform3D] = []
		for x in [-1.56, -.78, 0.0, .78, 1.56]:
			seams.append(cap.transform.translated_local(Vector3(x, .048, 0)))
		var ribs := _plant_batch(unit, "Standing seams", Vector3(.026, .035, 4.80), sheet, seams)
		var panels: Array[Transform3D] = []
		var hardware: Array[Transform3D] = []
		for index in 3:
			var z := (index - 1) * 1.46
			panels.append(Transform3D(Basis.IDENTITY, Vector3(side * 1.602, .90, z)))
			hardware.append(Transform3D(Basis.from_scale(Vector3(.032, .20, .09)), Vector3(side * 1.635, .91, z + .48)))
			# Bridge the two feet with a raised grip inside the roof clearance.
			for height in [.835, .985]:
				hardware.append(Transform3D(Basis.from_scale(Vector3(.048, .023, .030)), Vector3(side * 1.669, height, z + .48)))
			hardware.append(Transform3D(Basis.from_scale(Vector3(.020, .174, .030)), Vector3(side * 1.698, .91, z + .48)))
			for y in [.52, 1.28]:
				hardware.append(Transform3D(Basis.from_scale(Vector3(.052, .13, .12)), Vector3(side * 1.614, y, z - .68)))
		var doors := _plant_batch(unit, "Access doors", Vector3(.045, 1.08, 1.37), sheet, panels)
		var fittings := _plant_batch(unit, "Door hardware", Vector3.ONE, steel, hardware)
		fittings.visibility_range_end = 65.0
		fittings.visibility_range_end_margin = 3.0
		var vents: Array[Transform3D] = []
		var slats: Array[Transform3D] = []
		for face in [0.0, PI]:
			var facing := Basis(Vector3.UP, face)
			for bay in [-1, 1]:
				var opening := Transform3D(facing, Vector3(side * .34, 0, 0) + facing * Vector3(bay * .595, .92, 2.302))
				vents.append(opening)
				for index in 8:
					# Pitch down towards the outside on both ends.
					var blade := opening.translated_local(Vector3(0, -.46 + index * .132, .064))
					slats.append(blade.rotated_local(Vector3.RIGHT, .66))
		shell.box(Vector3(1.10, 1.14, .060), METAL.darkened(.55), vents)
		shell.snapshot("Air handling casing", unit, painted)
		var blade_size := Vector3(1.04, .019, .137)
		_plant_batch(unit, "Weather blades", blade_size, steel, slats)

		# Keep the pitched top of each blade at distance. Use the same poses in both
		# renderers, since headless MultiMesh transforms cannot be read back.
		var blade := QuadMesh.new()
		blade.orientation = PlaneMesh.FACE_Y
		blade.size = Vector2(blade_size.x, blade_size.z)
		blade.center_offset = Vector3.UP * blade_size.y * .5
		shell.add(blade, steel.albedo_color, slats)
		shell.add(elbow, Color("#51595f"), ducts)
		shell.add(cap.mesh, panel, [cap.transform])
		shell.add(ribs.multimesh.mesh, panel, seams)
		shell.add(doors.multimesh.mesh, panel, panels)
		var distant := shell.snapshot("Distant air handler", unit, painted)
		distant.visibility_range_begin = 32.0
		for part: GeometryInstance3D in unit.get_children():
			if part != distant:
				part.visibility_parent = part.get_path_to(distant)
		var clearance := AABB(unit.global_position + Vector3(-1.71, 0, -2.43),
			Vector3(3.42, 1.69, 4.86))
		world.building_bounds.append(clearance)


func _build_helipad(world: Node3D) -> void:
	var center: Vector3 = world.HOSPITAL_HELIPAD - ORIGIN
	var deck := CylinderMesh.new()
	deck.top_radius = 8.4
	deck.bottom_radius = 8.4
	deck.height = .3
	deck.radial_segments = 48
	deck.rings = 0
	var platform := MeshInstance3D.new()
	platform.name = "Hospital rooftop helipad"
	platform.mesh = deck
	var deck_finish := ShaderMaterial.new()
	deck_finish.shader = preload("res://environment/helipad.gdshader")
	platform.material_override = deck_finish
	world.ground_finishes.append(deck_finish)
	platform.position = center - Vector3.UP * .15
	add_child(platform)
	var lamp: StandardMaterial3D = world._material(Color("#61dca0"), .32, true)
	lamp.emission = Color("#27e282")
	lamp.emission_energy_multiplier = 1.5
	var fixture := preload("res://environment/helipad_light.glb").instantiate()
	var light_mesh := (fixture.find_child("Base", true, false) as MeshInstance3D).mesh.duplicate() as Mesh
	var plate: Material
	fixture.free()
	for surface in light_mesh.get_surface_count():
		if light_mesh.surface_get_material(surface).resource_name == "Green diffuser":
			light_mesh.surface_set_material(surface, lamp)
		elif light_mesh.surface_get_material(surface).resource_name == "Safety yellow":
			plate = light_mesh.surface_get_material(surface)
	var poses: Array[Transform3D] = []
	for index in 12:
		var angle := TAU * index / 12
		var pos := center + Vector3(cos(angle) * 8.11, 0, sin(angle) * 8.11)
		poses.append(Transform3D(Basis.IDENTITY, pos))
	# Switch the entire ring together. Both meshes have the same bounds and lamp centres.
	var near_lights := _mesh_batch("Helipad perimeter lights", light_mesh, Vector3.ZERO, poses)
	var distant := preload("res://environment/helipad_light_far.glb").instantiate()
	var simplified := ArrayMesh.new()
	for part: MeshInstance3D in distant.find_children("*", "MeshInstance3D", true, false):
		simplified.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, part.mesh.surface_get_arrays(0))
		simplified.surface_set_material(simplified.get_surface_count() - 1, lamp if part.name == "Lens" else plate)
	distant.free()
	var far_lights := _mesh_batch("Distant helipad lights", simplified, Vector3.ZERO, poses)
	far_lights.visibility_range_begin = 16.0
	near_lights.visibility_parent = near_lights.get_path_to(far_lights)
	var mast_foot := Vector3(-11.55, 10.145, -16.7)
	world._make_box("Rooftop windsock mast foot", Vector3(.34, .09, .34),
		mast_foot + Vector3.UP * .045, METAL, false, self)
	world._make_box("Rooftop windsock mast", Vector3(.083, 2.3, .083),
		mast_foot + Vector3.UP * 1.15, TRIM, false, self)
	_detail_windsock_mast(world, mast_foot)
	var windsock := Node3D.new()
	windsock.name = "Helipad windsock swivel"
	windsock.position = mast_foot + Vector3.UP * 2.26
	add_child(windsock)
	world._build_windsock_fabric(windsock)


func _detail_windsock_mast(world: Node3D, foot: Vector3) -> void:
	var hardware := Node3D.new()
	hardware.name = "Windsock mast hardware"
	hardware.position = foot
	add_child(hardware)
	var steel: StandardMaterial3D = world._material(METAL, .43)
	for x in [-.116, .116]:
		for z in [-.116, .116]:
			var bolt := MeshInstance3D.new()
			bolt.name = "Windsock base anchor"
			bolt.mesh = _guard_ring_mesh(.019, .025, .023)
			bolt.material_override = steel
			bolt.position = Vector3(x,.097,z)
			hardware.add_child(bolt)
		var brace: MeshInstance3D = world._make_box("Windsock mast heel brace",
			Vector3(.038,.19,.075),Vector3(x*.54,.167,0),METAL,false,hardware)
		brace.rotation.z = signf(x) * .54
	world._make_box("Windsock beacon extension", Vector3(.055,.38,.055),
		Vector3(0,2.46,0), TRIM, false, hardware)
	var collar := MeshInstance3D.new()
	collar.name = "Windsock beacon footing"
	collar.mesh = _guard_ring_mesh(.096,.077,.074)
	collar.position.y = 2.67
	collar.material_override = steel
	hardware.add_child(collar)
	var lens := MeshInstance3D.new()
	lens.name = "Red windsock obstruction beacon"
	lens.mesh = _guard_ring_mesh(.064,.090,.139)
	lens.position.y = 2.767
	var red: StandardMaterial3D = world._material(Color("#c92923"), .31, true)
	red.emission = Color("#f33a28")
	red.emission_energy_multiplier = 1.65
	lens.material_override = red
	hardware.add_child(lens)
