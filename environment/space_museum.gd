extends Node3D
## Static hangar exhibit with an open entrance and a pedestrian perimeter.

const SITE := Vector3(-531,0,-68)
const MODEL_SCALE := .8
const FORECOURT_SOUTH_Z := SITE.z + 35.0 * MODEL_SCALE
const MAP_STOP := Vector3(-527,0,-42)

func build(city: Node3D, street_edge_x: float) -> void:
	name = "Rymdhamnen"
	position = SITE
	rotation.y = PI
	scale = Vector3.ONE * MODEL_SCALE
	city.add_child(self)
	var exhibit := preload("res://environment/rymdhamnen.glb").instantiate() as Node3D
	# The exported entrance faces +Z. The forecourt and entrance opening sit at local -Z.
	exhibit.rotation.y = PI
	# The continuous folded finish replaces the sparse raised strips on both gables.
	for seam in exhibit.find_children("*gable standing seam*", "MeshInstance3D", true, false):
		seam.free()
	var hall := exhibit.get_node("Rymdhamnen") as Node3D
	_instance_gussets(hall)
	_instance_truss_members(hall)
	# Keep transparent glass individually sortable and cull the two elevations independently.
	for label in ["Clerestory mullion", "Clerestory channel frame"]:
		var sides := [[], []]
		for part: MeshInstance3D in hall.find_children(label + "*", "MeshInstance3D", false, false):
			sides[int(part.position.x > 0)].append(part)
		for index in sides.size():
			_instance_parts(hall, "%s group %d" % [label, index], sides[index])
	add_child(exhibit)
	var roofing := ShaderMaterial.new()
	roofing.shader = preload("res://environment/hangar_roof.gdshader")
	var cladding := ShaderMaterial.new()
	cladding.shader = preload("res://environment/hangar_cladding.gdshader")
	for part in exhibit.find_children("*", "MeshInstance3D", true, false):
		if part.name.begins_with("Corrugated wall") or part.name.begins_with("Entrance wing cladding") \
				or part.name.match("Clerestory wall *pier*") or part.name in ["Back wall", "Entrance closed gable", "Rear closed gable"]:
			part.material_override = cladding
		if part.name == "Back wall":
			var painted := cladding.duplicate() as ShaderMaterial
			painted.set_shader_parameter("painted", true)
			painted.set_shader_parameter("mural", preload("res://environment/orbiter_mural.svg"))
			part.material_override = painted
		if part.name.begins_with("Folded roof sheet"):
			part.material_override = roofing
		if part.name in ["Entrance closed gable", "Rear closed gable"]:
			_flatten_gable_normals(part)
		# Only solid courses can hide the exhibit. Leave the windows and doorway open.
		if part.name.begins_with("Corrugated wall") or part.name == "Back wall" \
				or part.name.begins_with("Entrance wing cladding") or part.name.begins_with("Folded roof sheet"):
			city.building_occluder_cores.append(part)
	var fascia := ShaderMaterial.new()
	fascia.shader = preload("res://environment/hangar_fascia.gdshader")
	exhibit.find_child("Front fascia", true, false).material_override = fascia
	_add_roof_drainage(city)
	_add_entrance_markers()
	_add_side_paths(city)
	_add_forecourt(city, street_edge_x)
	# Keep the east gallery aisle open at local X = 15.
	var tug := preload("res://vehicles/aircraft_tug.glb").instantiate() as Node3D
	tug.name = "Aircraft towing tractor"
	tug.scale = Vector3.ONE / MODEL_SCALE
	tug.rotation.y = PI
	var floor_mesh := exhibit.find_child("Hangar floor",true,false) as MeshInstance3D
	var floor_box := (global_transform.affine_inverse() * floor_mesh.global_transform) * floor_mesh.get_aabb()
	tug.position = Vector3(18.35, floor_box.end.y, 0)
	add_child(tug)
	_wall(city,tug.position + Vector3.UP * .88 / MODEL_SCALE,Vector3(2.98,1.755,8.83) / MODEL_SCALE)
	# Recess the lenses in the soffit of the imported entrance marquee.
	for x in [-4.85, -2.43, 0.0, 2.43, 4.85]:
		var fitting := Vector3(x, 5.075, -27.18)
		city._make_box("Marquee downlight housing", Vector3(.91,.10,.29),
			fitting, Color("#37484e"), false, self)
		city._make_box("Marquee downlight trim", Vector3(.82,.024,.234),
			fitting - Vector3.UP*.054, Color("#8d999a"), false, self)
		var downlight: SpotLight3D = city._add_entry_light(
			fitting - Vector3.UP*.068, Vector3(.735,.018,.175), 8.0, self)
		downlight.name = "Marquee downlight"
		downlight.spot_angle = 33.0
	for z in [-16.0, -4.0, 8.0, 20.0]:
		var lamp := OmniLight3D.new()
		lamp.position = Vector3(0,12.5,z)
		lamp.omni_range = 22.0
		lamp.light_energy = 2.2
		lamp.light_color = Color("#fff1d7")
		add_child(lamp)
	const BACK_WALL_Z := 26.35
	const BACK_WALL_DEPTH := .44
	const FRONT_WALL_Z := -26.35
	const FRONT_WALL_DEPTH := .42
	var front_inner := FRONT_WALL_Z + FRONT_WALL_DEPTH * .5
	var rear_inner := BACK_WALL_Z - BACK_WALL_DEPTH * .5
	var side_wall_z := (front_inner + rear_inner) * .5
	for side in [-1,1]:
		_wall(city, Vector3(side * 21.35, 9.5, side_wall_z), Vector3(.43, 19, rear_inner - front_inner))
	_wall(city,Vector3(0,9.5,BACK_WALL_Z),Vector3(42.7,19,BACK_WALL_DEPTH))
	for side in [-1,1]:
		_wall(city,Vector3(side*13.85,8.35,FRONT_WALL_Z),Vector3(15.1,16.7,FRONT_WALL_DEPTH))
	_add_exhibit_railings(city)
	for index in 30:
		var step := Vector3(-18.32,-8.2+index*.287,.13+index*.199)
		city._make_driving_surface("Gallery stair collision",Vector3(2.65,.20,.34),
			Vector3(step.x,step.z,step.y),Color.TRANSPARENT,true,self).hide()
	for deck in [
		[Vector3(-17.75,6,10.6125),Vector3(5.65,.44,20.775)],
		[Vector3(-15.95,6,-.3875),Vector3(2.05,.44,1.225)],
		[Vector3(-20.12,6,-.3875),Vector3(.91,.44,1.225)],
	]:
		city._make_driving_surface("Gallery deck collision",deck[1],deck[0],Color.TRANSPARENT,true,self).hide()

# The imported loft averages roof and end normals into the broad metal faces.
# The shared cladding uses world coordinates and needs only positions and normals.
static func _flatten_gable_normals(part: MeshInstance3D) -> void:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	surface.set_smooth_group(-1)
	for point in part.mesh.get_faces():
		surface.add_vertex(point)
	surface.generate_normals()
	surface.index()
	part.mesh = surface.commit()

func _add_exhibit_railings(city: Node3D) -> void:
	var steel := Color("#50636a")
	var foot := Color("#3d4d52")
	for side: int in [-1, 1]:
		_exhibit_rail(city, Vector2(side*13.1,-19.0), Vector2(side*13.1,19.5), 10, steel, foot)
	for z in [-19.0, 19.5]:
		_exhibit_rail(city, Vector2(-13.1,z), Vector2(13.1,z), 7, steel, foot, false)

func _exhibit_rail(city: Node3D, first: Vector2, last: Vector2, panels: int,
		steel: Color, foot: Color, corner_posts := true) -> void:
	var middle := (first + last) * .5
	var span := (last - first).abs()
	var size := Vector3(maxf(.096,span.x), .075, maxf(.096,span.y))
	for height in [.47, 1.12]:
		city._make_box("Orbiter guardrail", size, Vector3(middle.x,height,middle.y), steel,false,self)
	_wall(city, Vector3(middle.x,.56,middle.y), Vector3(size.x,1.2,size.z))
	for index in range(0 if corner_posts else 1, panels + (1 if corner_posts else 0)):
		var at := first.lerp(last, float(index) / panels)
		city._make_box("Orbiter guardrail post",Vector3(.095,1.21,.095),
			Vector3(at.x,.605,at.y),steel,false,self)
		city._make_box("Orbiter guardrail foot",Vector3(.18,.034,.18),
			Vector3(at.x,.017,at.y),foot,false,self)

func _add_forecourt(city: Node3D, street_edge_x: float) -> void:
	var concrete := Color("#8e9697")
	var street_edge_local := (SITE.x - street_edge_x) / MODEL_SCALE
	var forecourt := Rect2(street_edge_local, -35.0, 22.5 - street_edge_local, 10.0)
	var opening := Rect2(-6.60, -27.72, 13.20, .36)
	# Keep the walking surface continuous while the concrete mesh leaves room for the channel.
	city._make_driving_surface("Rymdhamnen forecourt", Vector3(forecourt.size.x,.14,forecourt.size.y),
		Vector3(forecourt.get_center().x,-.082,forecourt.get_center().y), concrete, false, self).hide()
	var slabs: Array[Rect2] = [
		Rect2(forecourt.position.x, forecourt.position.y, forecourt.size.x, opening.position.y - forecourt.position.y),
		Rect2(forecourt.position.x, opening.end.y, forecourt.size.x, forecourt.end.y - opening.end.y),
		Rect2(forecourt.position.x, opening.position.y, opening.position.x - forecourt.position.x, opening.size.y),
		Rect2(opening.end.x, opening.position.y, forecourt.end.x - opening.end.x, opening.size.y),
	]
	var pavement := Node3D.new()
	pavement.name = "Hangar forecourt paving"
	add_child(pavement)
	for slab in slabs:
		var middle := slab.get_center()
		city._make_box("Forecourt concrete slab", Vector3(slab.size.x,.14,slab.size.y),
			Vector3(middle.x,-.082,middle.y), concrete, false, pavement)
	var drain := Node3D.new()
	drain.name = "Hangar entrance trench drain"
	add_child(drain)
	var center := Vector3(0,0,opening.get_center().y)
	var frame := Color("#727a7a")
	city._make_box("Recessed channel bed", Vector3(13.20,.025,.36),
		center + Vector3.DOWN * .11, Color("#222a2e"), false, drain)
	for side in [-1, 1]:
		city._make_box("Trench frame side rail", Vector3(13.20,.06,.044),
			center + Vector3(0,-.042,side*.158), frame, false, drain)
	for index in 13:
		city._make_box("Trench panel end seam", Vector3(.045,.054,.272),
			center + Vector3((index-6)*1.096,-.038,0), frame, false, drain)

	var rib := BoxMesh.new()
	rib.size = Vector3(.036,.054,.272)
	rib.material = city._material(Color("#495256"), .62)
	var grid := MultiMesh.new()
	grid.transform_format = MultiMesh.TRANSFORM_3D
	grid.mesh = rib
	grid.instance_count = 132
	for index in grid.instance_count:
		var x := (floori(index / 11.0) - 6)*1.096 + (index % 11 + 1)*1.096/12.0
		grid.set_instance_transform(index, Transform3D(Basis.IDENTITY, center + Vector3(x,-.040,0)))
	var grates := MultiMeshInstance3D.new()
	grates.name = "Trench drain iron grate ribs"
	grates.multimesh = grid
	drain.add_child(grates)

func _add_entrance_markers() -> void:
	var source := preload("res://environment/hangar_marker.glb").instantiate()
	var plate := source.find_child("Plate", true, false) as MeshInstance3D
	var faces := plate.mesh.get_faces()
	source.free()
	var enamel := StandardMaterial3D.new()
	enamel.albedo_texture = preload("res://environment/hangar_marker.svg")
	enamel.roughness = .42
	enamel.emission_enabled = true
	enamel.emission_texture = enamel.albedo_texture
	enamel.emission_energy_multiplier = .18
	# Follow the perimeter from the street end, past the mural and down to the forecourt.
	for side: int in [-1, 0, 1]:
		var surface := SurfaceTool.new()
		surface.begin(Mesh.PRIMITIVE_TRIANGLES)
		surface.set_material(enamel)
		surface.set_smooth_group(-1)
		for station in [-12.0, 12.0]:
			for point in faces:
				surface.set_uv(Vector2(.5 + point.x / 4.0, .5 - point.y / 1.6))
				if side == 0:
					surface.add_vertex(Vector3(station + point.x, 3.2 + point.y, 26.57 + point.z))
				else:
					surface.add_vertex(Vector3(side * (21.565 + point.z), 3.2 + point.y, station - side * point.x))
		surface.generate_normals()
		surface.index()
		var marker := MeshInstance3D.new()
		marker.name = "Entrance markers %d" % side
		marker.mesh = surface.commit()
		marker.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(marker)

func _add_side_paths(city: Node3D) -> void:
	# Local Z -19 meets the dead end of the connecting street. The opposite
	# path meets the forecourt at -25 and the rink paving at -25.25.
	var runs: Array[Rect2] = [
		Rect2(-24.565, -19, 3, 45.57),
		Rect2(-24.565, 26.57, 49.13, 2.73),
		Rect2(21.565, -25, 3, 51.57),
		Rect2(22.5, -25.25, 2.065, .25),
	]
	for run in runs:
		var center := run.get_center()
		var path: MeshInstance3D = city._make_driving_surface("Museum visitor path",
			Vector3(run.size.x, .14, run.size.y), Vector3(center.x, -.082, center.y), Color.WHITE, false, self)
		path.material_override = city.sidewalk_finish
		path.add_to_group("pedestrian_only_pavement")

func _add_roof_drainage(city: Node3D) -> void:
	var drainage := Node3D.new()
	drainage.name = "Hangar roof drainage"
	add_child(drainage)
	var zinc := Color("#657a80")
	var joint := Color("#42565d")
	var source := preload("res://environment/hangar_shoe.glb").instantiate()
	var outlet: Mesh = source.find_children("*", "MeshInstance3D", true, false)[0].mesh
	source.free()
	var finish: StandardMaterial3D = city._material(zinc, .47)
	finish.metallic = .54
	var hardware: StandardMaterial3D = city._material(joint, .53)
	hardware.metallic = .43
	var unit := BoxMesh.new()
	unit.size = Vector3.ONE
	for side in [-1, 1]:
		var gutter_x: float = side * 21.60
		city._make_box("Gutter bed", Vector3(.56,.064,53.35),
			Vector3(gutter_x,18.86,0), zinc,false,drainage)
		for edge in [-.245,.245]:
			city._make_box("Folded gutter rim", Vector3(.065,.245,53.35),
				Vector3(gutter_x+edge,18.986,0), zinc,false,drainage)
		for end in [-1, 1]:
			city._make_box("Gutter stop end", Vector3(.55,.245,.052),
				Vector3(gutter_x,18.987,end*26.66), joint,false,drainage)
			var pipe_at := Vector3(side*21.73,0,end*24.85)
			var pipe := Node3D.new()
			pipe.name = "Hangar downspout %d %d" % [side,end]
			pipe.position = pipe_at
			drainage.add_child(pipe)
			# Group only the fixed hardware at this corner. Keep other elevations cullable.
			var fixtures := SurfaceTool.new()
			fixtures.begin(Mesh.PRIMITIVE_TRIANGLES)
			fixtures.set_material(hardware)
			fixtures.append_from(unit, 0, Transform3D(Basis.from_scale(Vector3(.43,.47,.48)), Vector3(0,18.61,0)))
			for y in [2.4,6.8,11.2,15.6]:
				fixtures.append_from(unit, 0, Transform3D(Basis.from_scale(Vector3(.40,.078,.36)), Vector3(-side*.045,y,0)))
			var bands := MeshInstance3D.new()
			bands.name = "Collector and four retaining straps"
			bands.mesh = fixtures.commit()
			pipe.add_child(bands)
			city._make_box("Rectangular rainwater pipe", Vector3(.24,17.92,.31),
				Vector3(0,9.43,0), zinc,false,pipe,finish)
			var shoe := MeshInstance3D.new()
			shoe.name = "Open outlet shoe"
			shoe.mesh = outlet
			shoe.material_override = finish
			shoe.rotation.y = PI if side < 0 else 0.0
			pipe.add_child(shoe)

func _wall(city: Node3D, at: Vector3, size: Vector3) -> void:
	city.building_bounds.append(global_transform * AABB(at-size*.5,size))
	city._make_box("Exhibit collision",size,at,Color.TRANSPARENT,true,self).hide()

# Nine spans repeat the same web at each transverse position.
# The web length changes with distance from the ridge.
static func _instance_truss_members(hall: Node3D) -> void:
	var slots := {}
	for member: MeshInstance3D in hall.find_children("Roof truss vertical web*", "MeshInstance3D", false, false):
		var x := roundi(member.position.x)
		if not slots.has(x):
			slots[x] = []
		slots[x].append(member)
	for x in slots:
		_instance_parts(hall, "Truss vertical web %d" % x, slots[x])

# Keep the 28 identical plates on each span separately cullable.
static func _instance_gussets(exhibit: Node3D) -> void:
	var spans := {}
	for plate: MeshInstance3D in exhibit.find_children("Roof truss gusset plate*", "MeshInstance3D", false, false):
		var station := roundi(plate.position.z)
		if not spans.has(station):
			spans[station] = []
		spans[station].append(plate)
	for station in spans:
		_instance_parts(exhibit, "Truss plates %d" % station, spans[station])

static func _instance_parts(exhibit: Node3D, label: String, parts: Array) -> void:
	var first: MeshInstance3D = parts[0]
	var grid := MultiMesh.new()
	grid.transform_format = MultiMesh.TRANSFORM_3D
	grid.mesh = first.mesh
	grid.instance_count = parts.size()
	for i in parts.size():
		grid.set_instance_transform(i, parts[i].transform)
	var group := MultiMeshInstance3D.new()
	group.name = label
	group.multimesh = grid
	group.cast_shadow = first.cast_shadow
	group.layers = first.layers
	group.lod_bias = first.lod_bias
	exhibit.add_child(group)
	for part in parts:
		part.free()
