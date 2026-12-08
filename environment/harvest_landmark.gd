extends Node3D
## The field and grain intake on the western edge of Sjöstaden.

const SITE := Vector3(-600, 0, 75)
const MAP_STOP := Vector3(-544,0,64)
const GRAIN_APRON := Rect2(18,-9,28,22)
const DELIVERY := Vector3(30, 0, -6)

const LOAD_TARGET := 12
const BARLEY_STEMS_PER_SLOT := 3
const BARLEY_SLOTS_PER_ROW := 160
const HARVEST_AREA := Rect2(-52,-6,68,31)
const DRIVING_AREA := Rect2(-55,-15,105,42)
var city: Node3D
var combine: Node3D
var wheel_pivots: Array[Node]
var reel_pivot: Node3D
var barley_wind_materials: Array[ShaderMaterial] = []
var barley: MultiMesh
var ears: MultiMesh
var stubble: MultiMesh
var straw: MultiMesh
var driving := false
var harvested: Dictionary = {}
var loaded := 0
var bounds_index := -1
var vehicle_bounds: AABB
var drive_speed := 0.0
var delivered := false
var grate_beacon: MeshInstance3D

func build(town: Node3D, plant_edge_x: float) -> void:
	city = town
	name = "Kornvik"
	position = SITE
	city.add_child(self)
	var soil := Color("#6a4b31")
	var zinc := Color("#aeb6b7")
	var blue := Color("#2c4655")
	var field: MeshInstance3D = city._make_driving_surface("Field surface", Vector3(68,.18,29),
		Vector3(-18,-.103,8), soil, true, self)
	field.material_override = city._noise_material(Color("#513724"), Color("#866449"), 3.0, .28)
	var road_start := -29.5
	var road_end := plant_edge_x - SITE.x
	var north_edge := -14.9
	var south_edge := -7.1
	for section: Rect2 in [
		Rect2(road_start,north_edge,GRAIN_APRON.position.x-road_start,south_edge-north_edge),
		Rect2(GRAIN_APRON.position.x,north_edge,GRAIN_APRON.size.x,GRAIN_APRON.position.y-north_edge),
		Rect2(GRAIN_APRON.end.x,north_edge,road_end-GRAIN_APRON.end.x,south_edge-north_edge),
	]:
		var center := section.get_center()
		city._make_driving_surface("Farm access", Vector3(section.size.x,.16,section.size.y),
			Vector3(center.x,-.10,center.y), Color("#968c78"), true, self)
	var lane_start := -36.5
	city._make_driving_surface("Farm lane to the avenue", Vector3(7.8,.16,north_edge-lane_start),
		Vector3(60,-.102,(lane_start+north_edge)*.5), Color("#968c78"), true, self)
	_add_grain_intake()
	var row_soil: Material = city._noise_material(Color("#674934"), Color("#997658"), 3.1, .24)
	for row in 16:
		var z := -5.2 + row * 1.77
		var ridge := city._make_box("Raised seed row",Vector3(65,.012,1.08),
			Vector3(-18,-.008,z),soil,false,self) as MeshInstance3D
		ridge.material_override = row_soil
		ridge.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_add_barley(city)
	var hall := city._make_box("Brewery production hall",Vector3(24,7.6,13),
		Vector3(31,3.8,15.2),zinc,true,self) as MeshInstance3D
	city.building_bounds.append(hall.global_transform * hall.get_aabb())
	city._make_box("Blue roof cornice",Vector3(24.6,.41,13.4),
		Vector3(31,7.63,15.2),blue,false,self)
	var cladding := ShaderMaterial.new()
	cladding.shader = preload("res://environment/brewery_cladding.gdshader")
	cladding.set_shader_parameter("zinc", zinc)
	hall.material_override = cladding
	_add_brewery_wall_details(blue)
	_add_brewery_roof_vents(blue, zinc)
	for x in [24.0,31.0,38.0]:
		city._make_box("Loading door surround",Vector3(4.0,3.65,.18),
			Vector3(x,1.825,8.61),blue,false,self)
		for slat in 10:
			city._make_box("Loading door slat",Vector3(3.71,.31,.14),
				Vector3(x,.23+.34*slat,8.50),zinc.darkened(.25),false,self)
		_add_loading_light(x, blue)
	city._make_box("Receiving canopy",Vector3(8.7,.25,3.4),
		Vector3(31,4.24,7.16),blue,false,self)
	_add_loading_facade_details(blue)
	for x in [21.0,25.25,29.5]:
		_silo(city,Vector3(x,5.25,24.0),zinc)
	_add_silo_transfer_equipment(zinc, blue)
	var label := Label3D.new()
	label.text = "KORNVIK"
	label.font_size = 100
	label.pixel_size = .012
	label.modulate = Color("#163044")
	label.position = Vector3(31,6.38,8.53)
	label.rotation.y = PI
	add_child(label)
	grate_beacon = city._make_box("Grain delivery beacon",Vector3(.34,.21,.23),
		DELIVERY+Vector3(1.95,1.34,.0),Color("#ffce52"),false,self)
	grate_beacon.material_override = city._material(Color("#ffce52"),.6,true)
	grate_beacon.hide()
	city._make_box("Grain delivery beacon post",Vector3(.085,1.22,.085),
		DELIVERY+Vector3(1.95,.61,.0),blue,false,self)
	combine = Node3D.new()
	combine.name = "ParkedTrionn530"
	combine.position = Vector3(2,.005,-6.8)
	combine.rotation.y = PI*.57
	add_child(combine)
	var model := preload("res://vehicles/trionn_530.glb").instantiate() as Node3D
	model.rotation.y = PI
	combine.add_child(model)
	vehicle_bounds = city._model_bounds(combine,combine)
	wheel_pivots = combine.find_children("Rolling wheel*", "Node3D", true, false)
	reel_pivot = combine.find_child("Reel rotation pivot", true, false) as Node3D
	bounds_index = city.building_bounds.size()
	city.building_bounds.append(combine.global_transform * vehicle_bounds)

func _add_grain_intake() -> void:
	var concrete := Color("#8d9493")
	var apron := GRAIN_APRON
	var opening := Rect2(DELIVERY.x-1.82, DELIVERY.z-.86, 3.64, 1.72)
	var apron_finish: ShaderMaterial = city._noise_material(Color("#777d79"), Color("#a3a6a0"), 5.2, .15)
	apron_finish.set_shader_parameter("paving_size", Vector2(3.5, 3.8))
	city.ground_finishes.append(apron_finish)
	# The continuous driving surface supports tyres and walkers across the narrow slots.
	city._make_driving_surface("Grain receiving apron", Vector3(28,.16,22),
		Vector3(32,-.10,2), concrete, true, self).hide()
	var slabs: Array[Rect2] = [
		Rect2(apron.position.x,apron.position.y,apron.size.x,opening.position.y-apron.position.y),
		Rect2(apron.position.x,opening.end.y,apron.size.x,apron.end.y-opening.end.y),
		Rect2(apron.position.x,opening.position.y,opening.position.x-apron.position.x,opening.size.y),
		Rect2(opening.end.x,opening.position.y,apron.end.x-opening.end.x,opening.size.y),
	]
	for index in slabs.size():
		var slab := slabs[index]
		var center := slab.get_center()
		var part: MeshInstance3D = city._make_box("Grain receiving paving slab %d" % index,
			Vector3(slab.size.x,.16,slab.size.y),Vector3(center.x,-.10,center.y),concrete,false,self)
		part.material_override = apron_finish
	var frame := Color("#455357")
	var grate := Color("#626d6e")
	var wear := Color("#89928e")
	city._make_box("Grain intake recessed bed",Vector3(opening.size.x,.02,opening.size.y),
		DELIVERY+Vector3(0,-.165,0),Color("#252c2e"),false,self)
	for side in [-1,1]:
		city._make_box("Intake frame side rail",Vector3(3.64,.13,.11),
			DELIVERY+Vector3(0,-.086,side*.805),frame,false,self)
		city._make_box("Intake frame end rail",Vector3(.12,.13,1.50),
			DELIVERY+Vector3(side*1.76,-.086,0),frame,false,self)
		for x in [-1.50,-.76,0.0,.76,1.50]:
			city._make_box("Intake frame anchor head",Vector3(.067,.009,.061),
				DELIVERY+Vector3(x,-.018,side*.805),wear,false,self)
	for x in [-1.13,0.0,1.13]:
		city._make_box("Intake grate support",Vector3(.077,.085,1.52),
			DELIVERY+Vector3(x,-.104,0),frame,false,self)
	for index in 12:
		var z := (index-5.5)*.122
		city._make_box("Intake grate bar",Vector3(3.40,.053,.046),
			DELIVERY+Vector3(0,-.049,z),grate,false,self)
		city._make_box("Intake polished bar crest",Vector3(3.34,.005,.028),
			DELIVERY+Vector3(0,-.021,z),wear,false,self)

func _add_brewery_roof_vents(blue: Color, zinc: Color) -> void:
	var vents := Node3D.new()
	vents.name = "Brewery roof ventilation"
	add_child(vents)
	var galvanised: StandardMaterial3D = city._material(zinc, .46)
	galvanised.metallic = .34
	var opening := Color("#272f34")
	for x in [34.0, 39.0]:
		var base := Vector3(x, 7.835, 13.55)
		city._make_box("Vent curb flashing", Vector3(1.92,.075,1.52),
			base+Vector3.UP*.035, blue, false, vents)
		city._make_box("Raised vent curb", Vector3(1.68,.34,1.28),
			base+Vector3.UP*.205, zinc, false, vents).material_override = galvanised
		city._make_box("Recessed air plenum", Vector3(1.73,.40,1.20),
			base+Vector3.UP*.545, opening, false, vents)
		for side in [-1, 1]:
			for row in 4:
				var slat: MeshInstance3D = city._make_box("Rooftop vent louvre", Vector3(1.78,.036,.13),
					base+Vector3(0,.413+row*.085,side*.608), zinc, false, vents)
				slat.rotation.x = side * .32
				slat.material_override = galvanised
			var hood: MeshInstance3D = city._make_box("Sloped vent hood", Vector3(2.06,.075,.79),
				base+Vector3(0,.82,side*.38), zinc, false, vents)
			hood.rotation.x = side * .17
			hood.material_override = galvanised
		city._make_box("Vent hood ridge cap", Vector3(2.08,.055,.16),
			base+Vector3.UP*.892, zinc, false, vents).material_override = galvanised

func _add_brewery_wall_details(blue: Color) -> void:
	var concrete: Material = city._noise_material(Color("#73746e"), Color("#a4a39a"), 2.8, .26)
	var flashing := blue.lightened(.20)
	for x in [19.0, 43.0]:
		var curb := city._make_box("Brewery side concrete plinth", Vector3(.16,.56,12.79),
			Vector3(x,.28,15.2), Color("#888981"), false, self) as MeshInstance3D
		curb.material_override = concrete
		for z in [8.70,21.70]:
			city._make_box("Brewery folded corner flashing", Vector3(.22,7.10,.22),
				Vector3(x,4.05,z), flashing, false, self)
	for interval in [Vector2(19.10,21.78),Vector2(26.22,28.78),Vector2(33.22,35.78),Vector2(40.22,41.83)]:
		var width: float = interval.y - interval.x
		var x: float = (interval.x + interval.y) * .5
		var curb := city._make_box("Brewery front concrete plinth", Vector3(width,.56,.14),
			Vector3(x,.28,8.66), Color("#888981"), false, self) as MeshInstance3D
		curb.material_override = concrete
		city._make_box("Brewery plinth flashing", Vector3(width,.050,.16),
			Vector3(x,.57,8.65), flashing, false, self)
	city._make_box("Brewery service door frame", Vector3(.94,2.24,.13),
		Vector3(42.38,1.12,8.65), blue, false, self)
	city._make_box("Brewery service door leaf", Vector3(.82,2.10,.053),
		Vector3(42.38,1.075,8.562), flashing, false, self)
	city._make_box("Brewery service door latch", Vector3(.16,.043,.061),
		Vector3(42.59,1.06,8.521), Color("#333b3d"), false, self)
	for z in [12.10,16.10]:
		city._make_box("Brewery louver frame", Vector3(.19,1.28,2.34),
			Vector3(18.96,4.99,z), flashing, false, self)
		city._make_box("Brewery louver shadow box", Vector3(.07,1.10,2.13),
			Vector3(18.838,4.99,z), Color("#353d3e"), false, self)
		for index in 9:
			var slat := city._make_box("Brewery ventilation louver", Vector3(.17,.067,2.13),
				Vector3(18.80,4.49 + index * .124,z), flashing, false, self) as MeshInstance3D
			slat.rotation.z = .29

func _add_loading_light(x: float, blue: Color) -> void:
	var fixture := Node3D.new()
	fixture.name = "Loading dock wall light %d" % int(x)
	fixture.position = Vector3(x, 3.93, 8.70)
	add_child(fixture)
	city._make_box("Wall light mounting plate", Vector3(.43,.27,.11),
		Vector3(0,0,-.045), blue.lightened(.12), false, fixture)
	city._make_box("Wall light housing", Vector3(.48,.22,.33),
		Vector3(0,0,-.20), blue.darkened(.37), false, fixture)
	for side in [-1, 1]:
		city._make_box("Wall light cooling fin", Vector3(.038,.038,.23),
			Vector3(side * .15,.124,-.18), blue.darkened(.29), false, fixture)
	var beam: SpotLight3D = city._add_entry_light(Vector3(0,-.118,-.245),
		Vector3(.396,.029,.215), 9.0, fixture)
	beam.name = "Loading dock beam"
	beam.basis = Basis.looking_at(Vector3(0, -1, -.57), Vector3.UP)
	beam.spot_angle = 51.0
	beam.light_color = Color("#ffdfb4")
	beam.distance_fade_enabled = true
	beam.distance_fade_begin = 45.0

func _add_loading_facade_details(blue: Color) -> void:
	var gutter := blue.lightened(.20)
	city._make_box("Rain gutter bed", Vector3(24.4,.045,.29),
		Vector3(31,7.41,8.38), gutter, false, self)
	for z in [8.24, 8.52]:
		city._make_box("Rain gutter lip", Vector3(24.4,.145,.045),
			Vector3(31,7.48,z), gutter, false, self)
	for x in [18.82, 43.18]:
		city._make_box("Rain gutter end cap", Vector3(.045,.15,.29),
			Vector3(x,7.47,8.38), gutter, false, self)
	for x in [20.3, 41.7]:
		_add_downpipe(x, gutter)
	var backing := Color("#65716f")
	var rubber := Color("#282d2e")
	for door in [24.0,31.0,38.0]:
		for side in [-1,1]:
			var x: float = door + 1.98 * side
			city._make_box("Dock bumper mount", Vector3(.29,.64,.07),
				Vector3(x,.46,8.46), backing, false, self)
			for pad in 3:
				city._make_box("Dock bumper rubber pad", Vector3(.22,.15,.16),
					Vector3(x,.28 + .175 * pad,8.36), rubber, false, self)

func _add_downpipe(x: float, color: Color) -> void:
	var pipe := SurfaceTool.new()
	pipe.begin(Mesh.PRIMITIVE_TRIANGLES)
	# Follow the gutter outlet, the offset toward the wall and the lower shoe.
	var path := PackedVector3Array([
		Vector3(x,7.43,8.38), Vector3(x,7.17,8.38), Vector3(x,7.04,8.39),
		Vector3(x,6.91,8.45), Vector3(x,6.78,8.47), Vector3(x,.42,8.47),
		Vector3(x,.29,8.44), Vector3(x,.20,8.36), Vector3(x,.16,8.24),
	])
	var rings: Array[PackedVector3Array] = []
	for index in path.size():
		var before := path[maxi(index - 1, 0)]
		var after := path[mini(index + 1, path.size() - 1)]
		var tangent := (after - before).normalized()
		var across := tangent.cross(Vector3.RIGHT)
		var ring := PackedVector3Array()
		for section in 12:
			var angle := TAU * section / 12.0
			ring.append(path[index] + .076 * (cos(angle) * Vector3.RIGHT + sin(angle) * across))
		rings.append(ring)
	for index in rings.size() - 1:
		for section in 12:
			var following := (section + 1) % 12
			var a := rings[index][section]
			var b := rings[index][following]
			var c := rings[index+1][section]
			var d := rings[index+1][following]
			for vertex in [a,c,b,b,c,d]:
				pipe.add_vertex(vertex)
	pipe.generate_normals()
	pipe.set_material(city._material(color,.54))
	var part := MeshInstance3D.new()
	part.name = "Rainwater downpipe"
	part.mesh = pipe.commit()
	add_child(part)
	for y in [1.12,3.1,5.08,6.53]:
		city._make_box("Downpipe wall clamp", Vector3(.19,.064,.21),
			Vector3(x,y,8.51), color.darkened(.21), false, self)

func _silo(town: Node3D, at: Vector3, color: Color) -> void:
	for segment in 2:
		var shape := CylinderMesh.new()
		shape.top_radius = 1.74 if segment == 0 else .30
		shape.bottom_radius = 1.74
		shape.height = 10.5 if segment == 0 else 1.1
		var silo := MeshInstance3D.new()
		silo.name = "Grain silo shell" if segment == 0 else "Silo cone roof"
		silo.mesh = shape
		silo.position = at + Vector3.UP*(.16 + 5.8*segment)
		silo.material_override = town._material(color,.36)
		add_child(silo)
	var base := at - Vector3.UP * 5.25
	_silo_round_detail("Silo concrete plinth", base + Vector3.UP * .065,
		2.03, .17, 64, town._material(Color("#97938a"), .92))
	_silo_round_detail("Silo foundation flange", base + Vector3.UP * .171,
		1.90, .042, 64, town._material(color.darkened(.26), .52))
	var rim_material: Material = town._material(color.darkened(.14), .48)
	for ring in 10:
		_silo_round_detail("Silo shell seam", base + Vector3.UP * (1.21 + ring * 1.05),
			1.758, .034, 64, rim_material)
	var washer_material: Material = town._material(color.darkened(.33), .55)
	var nut_material: Material = town._material(color.lightened(.18), .42)
	for anchor in 8:
		var angle := anchor * TAU / 8.0
		var radial := Vector3(cos(angle), 0, sin(angle))
		var stiffener := town._make_box("Silo wall stiffener", Vector3(.11, 10.1, .10),
			base + radial * 1.745 + Vector3.UP * 5.24, color.darkened(.10), false, self) as Node3D
		stiffener.rotation.y = -angle
		var foot := town._make_box("Silo anchor plate", Vector3(.26, .032, .21),
			base + radial * 1.82 + Vector3.UP * .211, color.darkened(.20), false, self) as Node3D
		foot.rotation.y = -angle
		_silo_round_detail("Silo anchor washer", base + radial * 1.895 + Vector3.UP * .235,
			.047, .016, 12, washer_material)
		_silo_round_detail("Silo anchor nut", base + radial * 1.895 + Vector3.UP * .256,
			.031, .028, 6, nut_material)
	town.building_bounds.append(AABB(to_global(base-Vector3(1.74,0,1.74)),Vector3(3.48,11.76,3.48)))

func _add_silo_transfer_equipment(zinc: Color, blue: Color) -> void:
	var tower_x := 17.1
	var silo_z := 24.0
	var dark_zinc := zinc.darkened(.22)
	var plinth: MeshInstance3D = city._make_box("Elevator concrete foundation",Vector3(1.75,.27,1.58),
		Vector3(tower_x,.125,silo_z),Color("#8d8980"),true,self)
	city.building_bounds.append(plinth.global_transform * plinth.get_aabb())
	var boot: MeshInstance3D = city._make_box("Grain elevator boot",Vector3(1.36,1.23,1.08),
		Vector3(tower_x,.858,silo_z),dark_zinc,true,self)
	city.building_bounds.append(boot.global_transform * boot.get_aabb())
	for x in [tower_x-.295,tower_x+.295]:
		city._make_box("Grain elevator belt leg",Vector3(.34,11.42,.51),
			Vector3(x,6.70,silo_z),zinc,false,self)
		for height in [2.4,4.4,6.4,8.4,10.4]:
			city._make_box("Grain elevator flange",Vector3(.41,.058,.61),
				Vector3(x,height,silo_z),dark_zinc,false,self)
	city._make_box("Grain elevator head casing",Vector3(1.12,1.29,.89),
		Vector3(tower_x,12.58,silo_z),dark_zinc,false,self)
	city._make_box("Grain elevator drive cover",Vector3(.40,.47,.47),
		Vector3(tower_x-.69,12.58,silo_z),blue,false,self)
	city._make_box("Silo distribution conveyor",Vector3(12.64,.42,.49),
		Vector3(23.41,12.25,silo_z),zinc,false,self)
	city._make_box("Silo conveyor weather cover",Vector3(12.70,.072,.59),
		Vector3(23.41,12.487,silo_z),dark_zinc,false,self)
	var chute_material: Material = city._material(dark_zinc,.48)
	for x in [21.0,25.25,29.5]:
		_silo_round_detail("Silo conveyor drop chute",Vector3(x,11.83,silo_z),
			.23,.59,24,chute_material)
		city._make_box("Silo conveyor support saddle",Vector3(.28,.64,.65),
			Vector3(x,11.91,silo_z),blue,false,self)
	city._make_box("Elevator service platform",Vector3(1.61,.14,1.18),
		Vector3(tower_x,11.05,24.53),blue,false,self)
	for x in [16.34,17.86]:
		city._make_box("Elevator platform rail post",Vector3(.05,1.04,.05),
			Vector3(x,11.62,25.07),blue,false,self)
		city._make_box("Elevator platform end rail",Vector3(.048,.051,1.03),
			Vector3(x,12.10,24.58),blue,false,self)
	for height in [11.63,12.10]:
		for x in [16.54,17.66]:
			city._make_box("Elevator platform rail",Vector3(.43,.05,.05),
				Vector3(x,height,25.07),blue,false,self)
	for x in [16.91,17.29]:
		city._make_box("Elevator ladder upright",Vector3(.046,11.5,.046),
			Vector3(x,6.30,25.09),blue,false,self)
	for rung in 30:
		city._make_box("Elevator ladder rung",Vector3(.41,.035,.038),
			Vector3(tower_x,.80+rung*.36,25.09),dark_zinc,false,self)
	for height in [1.35,4.7,8.0,10.85]:
		city._make_box("Elevator ladder mounting bracket",Vector3(.45,.065,.84),
			Vector3(tower_x,height,24.67),blue,false,self)

func _silo_round_detail(part_name: String, center: Vector3, radius: float,
		height: float, segments: int, material: Material) -> void:
	var shape := CylinderMesh.new()
	shape.top_radius = radius
	shape.bottom_radius = radius
	shape.height = height
	shape.radial_segments = segments
	var part := MeshInstance3D.new()
	part.name = part_name
	part.mesh = shape
	part.material_override = material
	part.position = center
	add_child(part)

func _barley_finish(color: Color) -> ShaderMaterial:
	var material := ShaderMaterial.new()
	material.shader = preload("res://environment/barley_wind.gdshader")
	material.set_shader_parameter("plant_color", color)
	material.set_shader_parameter("field_ground", global_position.y)
	barley_wind_materials.append(material)
	material.set_shader_parameter("wind_strength", 0.0 if city.calm_mode else 1.0)
	return material

func set_calm_mode(enabled: bool) -> void:
	for material in barley_wind_materials:
		material.set_shader_parameter("wind_strength", 0.0 if enabled else 1.0)

func _add_barley(town: Node3D) -> void:
	var stalk := CylinderMesh.new()
	stalk.bottom_radius = .016
	stalk.top_radius = .011
	stalk.height = .65
	stalk.radial_segments = 5
	stalk.rings = 0
	var stem_mesh := ArrayMesh.new()
	stem_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, stalk.surface_get_arrays(0))
	stem_mesh.surface_set_material(0, _barley_finish(Color("#bba052")))
	_add_barley_leaves(stem_mesh)
	var stem_count := 16 * BARLEY_SLOTS_PER_ROW * BARLEY_STEMS_PER_SLOT
	var heads := MultiMeshInstance3D.new()
	heads.name = "Barley ears"
	heads.multimesh = MultiMesh.new()
	heads.multimesh.transform_format = MultiMesh.TRANSFORM_3D
	heads.multimesh.use_colors = true
	heads.multimesh.mesh = _barley_ear_mesh()
	heads.multimesh.instance_count = stem_count
	heads.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(heads)
	ears = heads.multimesh
	var plants := MultiMeshInstance3D.new()
	plants.name = "Barley rows"
	plants.multimesh = MultiMesh.new()
	plants.multimesh.transform_format = MultiMesh.TRANSFORM_3D
	plants.multimesh.use_colors = true
	plants.multimesh.mesh = stem_mesh
	plants.multimesh.instance_count = stem_count
	plants.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	barley = plants.multimesh
	var cut_stalk := _cut_barley_stalk(town)
	var cut_plants := MultiMeshInstance3D.new()
	cut_plants.name = "Barley stubble"
	cut_plants.multimesh = MultiMesh.new()
	cut_plants.multimesh.transform_format = MultiMesh.TRANSFORM_3D
	cut_plants.multimesh.mesh = cut_stalk
	cut_plants.multimesh.instance_count = stem_count
	cut_plants.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	stubble = cut_plants.multimesh
	add_child(cut_plants)
	var fragment := _loose_straw_mesh(town)
	var fragments := MultiMeshInstance3D.new()
	fragments.name = "Loose cut straw"
	fragments.multimesh = MultiMesh.new()
	fragments.multimesh.transform_format = MultiMesh.TRANSFORM_3D
	fragments.multimesh.use_colors = true
	fragments.multimesh.mesh = fragment
	fragments.multimesh.instance_count = stem_count
	fragments.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	straw = fragments.multimesh
	add_child(fragments)
	for row in 16:
		for column in BARLEY_SLOTS_PER_ROW:
			_pose_barley(row,column,true)
	for index in stem_count:
		var straw_shade := .83 + .17 * cos(index * 3.13)
		straw.set_instance_color(index, Color(straw_shade, straw_shade, straw_shade))
	add_child(plants)

func _loose_straw_mesh(town: Node3D) -> ArrayMesh:
	# Two strips meet along the curled center of a split piece of straw.
	var cross_sections := [
		Vector3(-.011, -.002, -.092), Vector3(-.006, .001, -.035),
		Vector3(.006, .003, .031), Vector3(.019, .007, .091),
	]
	var widths := [.006, .010, .007, .002]
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for row in cross_sections.size():
		var center: Vector3 = cross_sections[row]
		var width: float = widths[row]
		surface.set_color(Color("#b39665"))
		surface.add_vertex(center + Vector3(-width, -.003, 0))
		surface.set_color(Color("#e1c28a"))
		surface.add_vertex(center)
		surface.set_color(Color("#ceb27a"))
		surface.add_vertex(center + Vector3(width, -.004, 0))
	for row in cross_sections.size() - 1:
		for band in 2:
			var corner := row * 3 + band
			for vertex in [corner, corner + 1, corner + 3, corner + 1, corner + 4, corner + 3]:
				surface.add_index(vertex)
	surface.generate_normals()
	var finish: StandardMaterial3D = town._material(Color.WHITE, .94)
	finish.vertex_color_use_as_albedo = true
	finish.cull_mode = BaseMaterial3D.CULL_DISABLED
	surface.set_material(finish)
	return surface.commit()


func _cut_barley_stalk(town: Node3D) -> ArrayMesh:
	const SIDES := 8
	# Lower outside, cut rim, inside of the rim, then down into the hollow.
	var profile := PackedVector2Array([
		Vector2(-.075,.012), Vector2(.075,.009),
		Vector2(.075,.0055), Vector2(.032,.0055),
	])
	var pale_edge := Color("#e6cb87")
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for band in 3:
		for side in SIDES:
			for corner in [Vector2i(0,0), Vector2i(0,1), Vector2i(1,1),
					Vector2i(0,0), Vector2i(1,1), Vector2i(1,0)]:
				var station: int = band + corner.x
				var ring := profile[station]
				var angle := TAU * posmod(side + corner.y, SIDES) / SIDES
				var radial := Vector3(cos(angle),0,sin(angle))
				var slant: float = radial.x * ring.y * .24 if station in [1,2] else 0.0
				var normal := radial if band == 0 else (Vector3(-.24,1,0).normalized() if band == 1 else -radial)
				var tint := Color("#ab8846").lerp(Color("#caac64"), float(corner.x)) if band == 0 else pale_edge
				if band == 2:
					tint = pale_edge.lerp(Color("#4b3b20"), float(corner.x))
				surface.set_normal(normal)
				surface.set_color(tint)
				surface.add_vertex(radial * ring.y + Vector3.UP * (ring.x + slant))
	var finish: StandardMaterial3D = town._material(Color.WHITE, .9)
	finish.vertex_color_use_as_albedo = true
	surface.set_material(finish)
	surface.index()
	return surface.commit()

func _add_barley_leaves(mesh: ArrayMesh) -> void:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	const SECTIONS := 4
	for leaf in 2:
		var side := -1.0 if leaf == 0 else 1.0
		var root_height := -.08 if leaf == 0 else .109
		var reach := .295 if leaf == 0 else .233
		var rise := .135 if leaf == 0 else .116
		var first := leaf * (3 * SECTIONS + 1)
		for section in SECTIONS:
			var t := float(section) / SECTIONS
			var center := Vector3(side * (.007 + t * reach),
				root_height + rise * sin(t * PI) - .020 * t, side * .058 * t * t)
			var width := lerpf(.009, .030, sin(t * PI)) * (1.0 - .34 * t)
			var fold := sin(t * PI) * .014
			surface.set_color(Color("#a98f4a").lerp(Color("#c8ad67"), t))
			surface.add_vertex(center + Vector3(0,-fold,-width))
			surface.set_color(Color("#beaa5d").lerp(Color("#dcc384"), t))
			surface.add_vertex(center)
			surface.set_color(Color("#998143").lerp(Color("#bba05e"), t))
			surface.add_vertex(center + Vector3(0,-fold * .55,width))
		surface.set_color(Color("#cfb77d"))
		surface.add_vertex(Vector3(side * (.007 + reach),root_height - .020,side * .058))
		for row in SECTIONS - 1:
			var a := first + row * 3
			for band in 2:
				var left := a + band
				_add_leaf_triangle(surface,left,left + 3,left + 1,side)
				_add_leaf_triangle(surface,left + 1,left + 3,left + 4,side)
		var last := first + (SECTIONS - 1) * 3
		_add_leaf_triangle(surface,last,last + 3,last + 1,side)
		_add_leaf_triangle(surface,last + 1,last + 3,last + 2,side)
	surface.set_material(_barley_finish(Color.WHITE))
	surface.generate_normals()
	surface.commit(mesh)

func _add_leaf_triangle(surface: SurfaceTool, a: int, b: int, c: int, side: float) -> void:
	surface.add_index(a)
	surface.add_index(b if side > 0 else c)
	surface.add_index(c if side > 0 else b)

func _barley_ear_mesh() -> ArrayMesh:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	# The tapered rachis links the grains to the stalk along the full ear.
	surface.set_color(Color("#b98c46"))
	for edge in 4:
		var step := Vector3.RIGHT.rotated(Vector3.UP, edge*PI*.5)
		var next := step.rotated(Vector3.UP, PI*.5)
		var lower := Vector3.DOWN * .084
		var upper := Vector3.UP * .104
		for point in [lower+step*.006, lower+next*.006, upper+step*.003,
				upper+step*.003, lower+next*.006, upper+next*.003]:
			surface.add_vertex(point)
	# One grain per node, alternating sides on a two-row barley ear.
	for index in 10:
		var side := 1.0 if index % 2 == 0 else -1.0
		var y := -.064 + index * .016
		var base := Vector3(0, y - .018, 0)
		var tip := Vector3(side * .032, y + .021, 0)
		var width := .014 - index * .00061
		var ring := PackedVector3Array([
			Vector3(side * .005, y, 0),
			Vector3(side * .018, y, width),
			Vector3(side * .033, y, 0),
			Vector3(side * .018, y, -width),
		])
		for edge in 4:
			var grain_color := Color("#d2a350") if edge % 2 == 0 else Color("#ebc878")
			surface.set_color(grain_color)
			var next := (edge + 1) % 4
			var first := ring[edge] if side > 0 else ring[next]
			var second := ring[next] if side > 0 else ring[edge]
			for point in [base, first, second, tip, second, first]:
				surface.add_vertex(point)
		# A darker root blends into a long, pale, pointed awn.
		var awn_offset := 1.0 if index % 4 < 2 else -1.0
		surface.set_color(Color("#caa15c"))
		surface.add_vertex(tip - Vector3.BACK*.0015)
		surface.add_vertex(tip + Vector3.BACK*.0015)
		surface.set_color(Color("#efd59b"))
		surface.add_vertex(tip + Vector3(side*(.037-index*.002), .126+index*.002, awn_offset*.019))
	surface.set_material(_barley_finish(Color.WHITE))
	surface.generate_normals()
	return surface.commit()

func _pose_barley(row: int, column: int, visible: bool) -> void:
	var x := -50.2+column*.408 + .12*sin(column*5.31+row*.88)
	var z := -5.2+row*1.77 + .13*cos(column*14.37+row)
	var first := (row * BARLEY_SLOTS_PER_ROW + column) * BARLEY_STEMS_PER_SLOT
	var ripening_patch := .53 + .24 * sin(x * .19 + z * .13) + .18 * cos(x * .31 - z * .37)
	for stem in BARLEY_STEMS_PER_SLOT:
		var phase := column * 18.62 + row * .74 + stem * 2.07
		var height := .88 + .18 * sin(phase)
		var offset := stem - 1
		var root_point := Vector3(x + offset * .10, 0, z + offset * .32 + .09 * cos(phase))
		var basis := Basis.from_scale(Vector3(.76,height,.76))
		basis = basis.rotated(Vector3.UP, column * 2.4 + row + stem * 1.46)
		var lean := basis.rotated(Vector3.RIGHT, .115 * sin(phase * 1.23))
		lean = lean.rotated(Vector3.BACK, .16 * cos(phase * .73))
		var stem_center := root_point + lean.y * .31
		var maturity := clampf(ripening_patch + .11 * sin(phase * 2.3), 0.0, 1.0)
		var ear_basis := lean.rotated(lean.x.normalized(), lerpf(.04, .69, maturity))
		# Keep the pivot at the base of the ear so nodding cannot pull it off the stalk.
		var ear_base := root_point + lean.y * .601
		var ear_center := ear_base + ear_basis.y * .084
		if not visible:
			stem_center.y = -1.0
			ear_center.y = -1.0
		barley.set_instance_transform(first + stem,Transform3D(lean,stem_center))
		ears.set_instance_transform(first + stem, Transform3D(ear_basis, ear_center))
		ears.set_instance_color(first + stem, Color("#c7c394").lerp(Color("#fff0d4"), maturity))
		barley.set_instance_color(first + stem, Color("#abb286").lerp(Color("#fff2da"), maturity))
		var point := root_point
		point.y = -1.0 if visible else .065 * height
		stubble.set_instance_transform(first + stem,Transform3D(basis,point))
		var scatter := Vector3(.16 * sin(phase * 2.71),0,.20 * cos(phase * 1.61))
		point += scatter
		point.y = -1.0 if visible else .016 + .005 * sin(phase)
		var fragment_scale := Vector3(.68 + absf(cos(phase)) * .45,1.0,.62 + absf(sin(phase)) * .61)
		var fragment_basis := Basis(Vector3.UP,phase * 1.32).scaled_local(fragment_scale)
		straw.set_instance_transform(first + stem,Transform3D(fragment_basis,point))

func can_board() -> bool:
	return is_instance_valid(combine) and city.walker.visible and not city.scooter.visible \
		and city.walker.global_position.distance_to(combine.global_position) < 7.0

func checkpoint() -> Dictionary:
	return {
		"position": combine.position, "heading": combine.rotation.y,
		"cells": harvested.keys(), "delivered": delivered, "driving": driving,
	}

func restore_checkpoint(saved: Variant) -> void:
	if not saved is Dictionary or not saved.get("position") is Vector3 \
			or not saved.get("heading") is float or not saved.get("cells") is Array \
			or not saved.get("delivered") is bool or not saved.get("driving") is bool:
		return
	var position_in_field: Vector3 = saved.position
	if not position_in_field.is_finite() or not is_finite(saved.heading) \
			or not _can_drive_to(position_in_field) or not is_equal_approx(position_in_field.y, .005):
		return
	var cells: Array = saved.cells
	if cells.size() > LOAD_TARGET or (saved.delivered and cells.size() != LOAD_TARGET):
		return
	var restored := {}
	for cell in cells:
		if not cell is Vector2i or cell.x < 0 or cell.x >= 16 or cell.y < 0 or cell.y >= 16 or restored.has(cell):
			return
		restored[cell] = true
	_reset_barley()
	harvested = restored
	for cell: Vector2i in harvested:
		_pose_cell(cell, false)
	combine.position = position_in_field
	combine.rotation.y = saved.heading
	city.building_bounds[bounds_index] = combine.global_transform * vehicle_bounds
	delivered = saved.delivered
	loaded = 0 if delivered else harvested.size()
	grate_beacon.visible = loaded == LOAD_TARGET
	drive_speed = 0.0
	driving = saved.driving and city.walker.visible and not city.scooter.visible

func _reset_barley() -> void:
	for cell: Vector2i in harvested:
		_pose_cell(cell, true)
	harvested.clear()

func _pose_cell(cell: Vector2i, standing: bool) -> void:
	for column in 10:
		_pose_barley(cell.y, cell.x * 10 + column, standing)

func _can_drive_to(point: Vector3) -> bool:
	return DRIVING_AREA.has_point(Vector2(point.x, point.z)) and (point.x <= 18 or point.z <= 3.8)

func board() -> void:
	if delivered:
		_reset_barley()
		delivered = false
	driving = true
	drive_speed = 0.0
	city.phone.receive("Drive over the grain grate at Kornvik." if loaded == LOAD_TARGET else "Harvest barley with the combine.")

func leave() -> void:
	driving = false
	drive_speed = 0.0
	city.walker.global_position = combine.to_global(Vector3(3.1,0,1.3))

func hint() -> String:
	if delivered:
		return tr("Barley delivered to Kornvik.")
	if loaded < LOAD_TARGET:
		return tr("Harvest barley with the combine.") + "  %d/%d" % [loaded,LOAD_TARGET]
	return tr("Drive over the grain grate at Kornvik.")

func advance(keys: Vector2, delta: float) -> void:
	drive_speed = move_toward(drive_speed, -keys.y * (3.4 if keys.y < 0 else 1.65), delta * 5.2)
	combine.rotate_y(-keys.x * delta * .91 * signf(drive_speed))
	var movement := -combine.basis.z * drive_speed * delta
	var next := combine.position + movement
	if not _can_drive_to(next):
		return
	combine.position = next
	city.building_bounds[bounds_index] = combine.global_transform * vehicle_bounds
	for wheel: Node3D in wheel_pivots:
		wheel.rotate_x(drive_speed * delta / maxf(.2,wheel.position.y))
	if drive_speed > .05 and not delivered and loaded < LOAD_TARGET:
		var reaping := false
		for sample in [-1.8, 0.0, 1.8]:
			if loaded == LOAD_TARGET:
				break
			var header := to_local(combine.to_global(Vector3(sample,0,-3.55)))
			var crop := Vector2(header.x,header.z)
			if HARVEST_AREA.has_point(crop):
				reaping = true
				_cut_barley(crop)
		if reaping:
			reel_pivot.rotate_x(delta * drive_speed / .349)
	if loaded == LOAD_TARGET and combine.position.distance_to(DELIVERY) < 3.5:
		city._reward_delivery(15)
		city.phone.record_delivery("Barley delivered to Kornvik.", "")
		city.phone.receive("Barley delivered to Kornvik.")
		loaded = 0
		delivered = true
		grate_beacon.hide()
		city._save_checkpoint()

func _cut_barley(point: Vector2) -> void:
	if not HARVEST_AREA.has_point(point):
		return
	var row := clampi(roundi((point.y+5.2)/1.77),0,15)
	var section := clampi(floori((point.x+50.2)/4.08),0,15)
	var key := Vector2i(section,row)
	if harvested.has(key):
		return
	harvested[key] = true
	loaded += 1
	_pose_cell(key, false)
	if loaded == LOAD_TARGET:
		grate_beacon.show()
		city.phone.receive("Drive over the grain grate at Kornvik.")
		city._save_checkpoint()
