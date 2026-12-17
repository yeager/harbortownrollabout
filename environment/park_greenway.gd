extends Node3D
## A connected pedestrian park behind the workshops. Existing vegetation is retained.
## References and review: docs/model-reviews/park-greenway-20261216/.
const Urban := preload("res://environment/city_infill.gd")
const PATHS := [
	Rect2(34, 42.25, 2, 35.75),
	Rect2(-39, 59, 73, 2),
	Rect2(-39, 61, 2, 15),
	Rect2(-39, 76, 73, 2),
	Rect2(4, 61, 2, 2),
	Rect2(-26, 61, 2, 4),
	Rect2(-37, 68, 7, 2),
]
var zones: Array[Node3D] = []
var surfaces: Array[MeshInstance3D] = []
var raised_steps: Array[MeshInstance3D] = []
var obstacles: Array[AABB] = []
var world: Node3D
var flower_garden: Node3D
var grove: Node3D

func build(city: Node3D) -> void:
	name = "Workshop park greenway"
	world = city
	var helper = city.city_infill
	var palette := {
		"wood": helper.material("park oak timber", "#9b7955", .84, "wood"),
		"steel": helper.material("park dark steel", "#3e5251", .5, "brushed"),
		"stone": helper.material("park pale stone", "#b3ac98"),
		"leaf": helper.material("park green leaves", "#577b49", .90, "leaf"),
		"flower": helper.material("park yellow flowers", "#d8b15d", .85, ""),
		"soil": helper.material("park planter soil", "#514333"),
		"board_light": helper.material("park chess ivory enamel", "#dfd8bd", .58, ""),
		"board_dark": helper.material("park chess forest enamel", "#324b45", .58, ""),
	}
	var gravel: ShaderMaterial = city._noise_material(Color("#9b8e73"), Color("#c4b79b"), 5.0, .13)
	var rubber: ShaderMaterial = city._noise_material(Color("#ab7e60"), Color("#c49b78"), 8.0, .08)
	city.ground_finishes.append_array([gravel, rubber])
	var connection := _zone("Park walking loop", Vector3(0, -.2, 0))
	for area: Rect2 in PATHS: _surface(connection, area, .065, gravel, "Park gravel path")
	var picnic := _zone("Park picnic clearing", Vector3(-25, -.2, 69))
	_surface(picnic, Rect2(-5, -4, 11, 8), .065, gravel, "Picnic gravel clearing")
	_picnic_table(picnic, Vector3(-2, .265, -1.7), palette, true)
	_picnic_table(picnic, Vector3(2.6, .265, 1.8), palette, true)
	# A low planted edge frames the clearing without enclosing the walking routes.
	helper._planter(picnic, Vector3(-4.2, 0, 3.2), Vector2(1.0, 1.0), palette, true)
	var play := _zone("Park nature play", Vector3(5, -.2, 69))
	_surface(play, Rect2(-8, -6, 16, 12), .065, rubber, "Nature play soft floor")
	# Low, solid timber tops are real supporting surfaces, not floating decorations.
	var beam := _block(play, Vector3(-3, .265, -1), Vector3(.42, .24, 4.5), palette.wood, "Low balance beam")
	raised_steps.append(beam)
	for index in 5:
		var at := Vector3(1.4 + (index%2)*1.0, .265, -3.4 + index*1.35)
		var height: float = [.12, .22, .32, .22, .12][index]
		raised_steps.append(_block(play, at, Vector3(.72, height, .72), palette.wood, "Timber stepping block"))
	# Seats face the play area and leave the north/south approaches open.
	helper._bench(play, Vector3(-5.5, .075, 3.7), palette)
	helper._bench(play, Vector3(5.2, .075, 3.7), palette)
	for zone in zones:
		zone.finish()
		for bounds: AABB in zone.props:
			var registered := zone.global_transform * bounds
			world.roadside_solids.append(registered)
			obstacles.append(registered)
	grove = preload("res://environment/park_oak_grove.gd").new()
	add_child(grove)
	grove.build(city)
	flower_garden = preload("res://environment/park_flower_garden.gd").new()
	add_child(flower_garden)
	flower_garden.build(city)
	obstacles.append_array(flower_garden.obstacles)
	surfaces.append_array(flower_garden.paving)

func _zone(label: String, at: Vector3) -> Node3D:
	var zone := Urban.Lot.new()
	zone.name = label
	zone.position = at
	add_child(zone)
	zones.append(zone)
	return zone

func _surface(zone: Node3D, area: Rect2, top: float, finish: Material, label: String) -> MeshInstance3D:
	var thickness := top + .2
	var at := Vector3(area.get_center().x, thickness*.5, area.get_center().y)
	var surface: MeshInstance3D = world._make_driving_surface(label, Vector3(area.size.x, thickness, area.size.y), at, Color.WHITE, false, zone)
	surface.material_override = finish
	surface.add_to_group("park_greenway_surfaces")
	surface.add_to_group("pedestrian_only_pavement")
	surfaces.append(surface)
	return surface

func _block(zone: Node3D, base: Vector3, size: Vector3, finish: Material, label: String) -> MeshInstance3D:
	var block: MeshInstance3D = world._make_driving_surface(label, size, base + Vector3.UP*size.y*.5, Color.WHITE, false, zone)
	block.material_override = finish
	var bounds := block.global_transform * block.get_aabb()
	bounds = bounds.expand(Vector3(bounds.position.x, -2, bounds.position.z))
	world.roadside_solids.append(bounds)
	obstacles.append(bounds)
	return block

func _picnic_table(zone: Node3D, at: Vector3, p: Dictionary, chess := false) -> void:
	# Table 0.76m and seats 0.45m above the paving, with 0.15m knee gaps.
	for slat in 5:
		zone.box(p.wood, at + Vector3(0, .7225, -.32+slat*.16), Vector3(2.25, .075, .14), "picnic tabletop slat")
	for side in [-1, 1]:
		zone.box(p.wood, at + Vector3(0, .4125, side*.70), Vector3(2.25, .075, .32), "picnic bench seat")
		for x in [-.67, .67]:
			zone.box(p.steel, at + Vector3(x, .41, side*.28), Vector3(.085, .72, .085), "picnic table leg")
			zone.box(p.steel, at + Vector3(x, .25, side*.70), Vector3(.085, .43, .085), "picnic bench leg")
	for x in [-.67, .67]:
		zone.box(p.steel, at + Vector3(x, .29, 0), Vector3(.10, .09, 1.62), "picnic cross support")
	if chess:
		# A fixed enamel board bridges the timber drainage gaps. No extra floor obstacle.
		# 0.64 m playing area, 0.03 m border; seats face the board across the table.
		zone.box(p.steel, at + Vector3.UP*.766, Vector3(.70, .012, .70), "chess board backing")
		var tile := PlaneMesh.new()
		tile.size = Vector2(.08, .08)
		for row in 8:
			for column in 8:
				var finish: Material = p.board_light if (row+column)%2 == 0 else p.board_dark
				var centre := at + Vector3((column-3.5)*.08, .7725, (row-3.5)*.08)
				zone.add(finish, tile, Transform3D(Basis.IDENTITY, centre), "fixed chess square")
	zone.obstacle(at + Vector3.UP*.43, Vector3(2.3, .84, 1.75))
