extends Node3D
## Static hangar exhibit with an open entrance and a pedestrian perimeter.

const SITE := Vector3(-531,0,-68)
const MODEL_SCALE := .8
const GALLERY_INSET := .75
const GALLERY_RAIL_X := -15.0 - GALLERY_INSET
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
		if part.name.begins_with("Corrugated wall") or part.name in ["Back wall", "Front fascia"] \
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
	city.hangar_floor_height = (global_transform * floor_box).end.y
	city._make_driving_surface("Museum floor", floor_box.size, floor_box.get_center(), Color.TRANSPARENT, false, self).hide()
	for support: MeshInstance3D in hall.find_children("Gallery support*", "MeshInstance3D", false, false):
		var pillar := (global_transform.affine_inverse() * support.global_transform) * support.get_aabb()
		_wall(city, pillar.get_center(), pillar.size)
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
	# The height sampler uses the highest surface at each XZ. Leave the entire
	# ground aisle at X = -15 clear, including the player's shoulder width.
	for part: MeshInstance3D in hall.find_children("Overlook guard *", "MeshInstance3D", false, false):
		part.position.x += GALLERY_INSET
	for label in ["Overlook deck", "Overlook landing west strip", "Overlook landing east strip"]:
		var panel := hall.get_node(label) as MeshInstance3D
		if label != "Overlook landing east strip":
			panel.position.x += GALLERY_INSET * .5
			panel.scale.x = 1.0 - GALLERY_INSET / panel.get_aabb().size.x
		var bounds := (global_transform.affine_inverse() * panel.global_transform) * panel.get_aabb()
		var deck := global_transform * bounds
		city.gallery_deck_bounds = city.gallery_deck_bounds.merge(deck) if city.gallery_deck_bounds.has_volume() else deck
		city._make_driving_surface("Gallery deck collision", bounds.size, bounds.get_center(), Color.TRANSPARENT, true, self).hide()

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

class RailBatch:
	var parts: Array[Transform3D] = []

	func box(size: Vector3, at: Vector3, pitch := 0.0) -> void:
		parts.append(Transform3D(Basis(Vector3.RIGHT, pitch).scaled_local(size), at))

	func install(parent: Node3D, label: String, finish: Material) -> void:
		var unit := BoxMesh.new()
		unit.material = finish
		var grid := MultiMesh.new()
		grid.transform_format = MultiMesh.TRANSFORM_3D
		grid.mesh = unit
		grid.instance_count = parts.size()
		for i in parts.size():
			grid.set_instance_transform(i, parts[i])
		if DisplayServer.get_name() == "headless":
			grid.set_meta("source_transforms", parts)
		var group := MultiMeshInstance3D.new()
		group.name = label
		group.multimesh = grid
		parent.add_child(group)

func _add_exhibit_railings(city: Node3D) -> void:
	var steel := RailBatch.new()
	var foot := RailBatch.new()
	for side: int in [-1, 1]:
		_exhibit_rail(city, Vector2(side*13.1,-19.0), Vector2(side*13.1,19.5), 10, steel, foot)
	for z in [-19.0, 19.5]:
		_exhibit_rail(city, Vector2(-13.1,z), Vector2(13.1,z), 7, steel, foot, false)
	steel.install(self, "Orbiter rails", city._material(Color("#50636a")))
	foot.install(self, "Orbiter base plates", city._material(Color("#3d4d52")))
	_gallery_guards(city)

func _exhibit_rail(city: Node3D, first: Vector2, last: Vector2, panels: int,
		steel: RailBatch, foot: RailBatch, corner_posts := true) -> void:
	var middle := (first + last) * .5
	var span := (last - first).abs()
	var size := Vector3(maxf(.096,span.x), .075, maxf(.096,span.y))
	for height in [.47, 1.12]:
		steel.box(size, Vector3(middle.x,height,middle.y))
	_wall(city, Vector3(middle.x,.56,middle.y), Vector3(size.x,1.2,size.z))
	for index in range(0 if corner_posts else 1, panels + (1 if corner_posts else 0)):
		var at := first.lerp(last, float(index) / panels)
		steel.box(Vector3(.095,1.21,.095), Vector3(at.x,.605,at.y))
		foot.box(Vector3(.18,.034,.18), Vector3(at.x,.017,at.y))

func _gallery_guards(city: Node3D) -> void:
	var steel := RailBatch.new()
	var amber := RailBatch.new()
	# Match the 30 imported treads. The top rail returns along both landing strips.
	var run := Vector3(0, .199, .287)
	var pitch := -atan2(run.y, run.z)
	for i in 30:
		amber.box(Vector3(2.42, .012, .055), Vector3(-18.32, .235, -8.34) + run * i)
	for x in [-19.62, -17.02]:
		var start := Vector3(x, .23, -8.2)
		for i in [0, 5, 10, 15, 20, 25, 29]:
			steel.box(Vector3(.085, 1.22, .085), start + run * i + Vector3.UP * .61)
		var mid := start + run * 14.5
		var length := run.length() * 29 + .09
		steel.box(Vector3(.115, .26, length), mid - Vector3.UP * .13, pitch)
		steel.box(Vector3(.07, .07, length), mid + Vector3.UP * .64, pitch)
		amber.box(Vector3(.09, .09, length), mid + Vector3.UP * 1.22, pitch)
		steel.box(Vector3(.09, .09, 1.12), Vector3(x, 7.265, -.41))
		_wall(city, Vector3(x, 3.75, -4.09), Vector3(.10, 7.5, 8.56))
	# Close the high end so visitors underneath cannot step onto the last tread.
	var support := Vector3(-18.32, 2.9, .29)
	var size := Vector3(2.68, 5.8, .14)
	steel.box(size, support)
	_wall(city, support, size)
	# Existing exhibit-facing rails follow the narrowed deck. Close the other three edges.
	_wall(city, Vector3(GALLERY_RAIL_X, 6.85, 10.03), Vector3(.11, 1.4, 22.0))
	_gallery_edge(city, steel, Vector2(-20.50,-.94), Vector2(-20.50,20.94), 11)
	_gallery_edge(city, steel, Vector2(-20.50,20.94), Vector2(GALLERY_RAIL_X,20.94), 3)
	_gallery_edge(city, steel, Vector2(-20.50,-.94), Vector2(-19.62,-.94), 1)
	_gallery_edge(city, steel, Vector2(-17.02,-.94), Vector2(GALLERY_RAIL_X,-.94), 1)
	steel.install(self, "Gallery steel", _gallery_finish(city, Color("#304559"), "brushed"))
	amber.install(self, "Gallery safety yellow", _gallery_finish(city, Color("#f5b432"), "paint"))

func _gallery_finish(city: Node3D, color: Color, grain: String) -> StandardMaterial3D:
	var finish: StandardMaterial3D = city._material(color, .54, false, grain)
	finish.uv2_triplanar = false
	finish.detail_enabled = false
	finish.albedo_texture = finish.detail_albedo
	finish.normal_texture = finish.detail_normal
	finish.normal_enabled = true
	finish.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	return finish

func _gallery_edge(city: Node3D, steel: RailBatch, first: Vector2, last: Vector2, count: int) -> void:
	var center := (first + last) * .5
	var span := (last - first).abs()
	# The end panels supply both corner posts on the long wall side.
	for i in range(1, count) if span.y > 0 else range(count + 1):
		var at := first.lerp(last, float(i) / count)
		steel.box(Vector3(.09, 1.05, .09), Vector3(at.x, 6.745, at.y))
	for y in [6.55, 6.91, 7.27]:
		steel.box(Vector3(span.x + .08, .08, span.y + .08), Vector3(center.x, y, center.y))
	_wall(city, Vector3(center.x, 6.85, center.y), Vector3(span.x + .09, 1.4, span.y + .09))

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
