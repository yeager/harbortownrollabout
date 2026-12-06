extends Node3D
## Static hangar exhibit with an open entrance and a pedestrian perimeter.

const SITE := Vector3(-531,0,-68)
const MAP_STOP := Vector3(-527,0,-42)

func build(city: Node3D) -> void:
	name = "Rymdhamnen"
	position = SITE
	rotation.y = PI
	scale = Vector3.ONE*.80
	city.add_child(self)
	var exhibit := preload("res://environment/rymdhamnen.glb").instantiate() as Node3D
	# The exported entrance faces +Z. The forecourt and entrance opening sit at local -Z.
	exhibit.rotation.y = PI
	add_child(exhibit)
	_add_roof_drainage(city)
	_add_forecourt(city)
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
	_wall(city,Vector3(-21.35,9.5,0),Vector3(.43,19,53))
	_wall(city,Vector3(21.35,9.5,0),Vector3(.43,19,53))
	_wall(city,Vector3(0,9.5,26.35),Vector3(42.7,19,.44))
	for side in [-1,1]:
		_wall(city,Vector3(side*13.85,8.35,-26.35),Vector3(15.1,16.7,.42))
	_wall(city,Vector3(0,3.8,2.0),Vector3(8.9,7.6,34))
	_wall(city,Vector3(7.5,3.6,10),Vector3(9.0,7.2,10.8))
	_wall(city,Vector3(-7.5,3.6,10),Vector3(9.0,7.2,10.8))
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

func _add_forecourt(city: Node3D) -> void:
	var concrete := Color("#8e9697")
	var forecourt := Rect2(-22.5, -35.0, 45.0, 10.0)
	var opening := Rect2(-6.60, -27.72, 13.20, .36)
	# Keep the walking surface continuous while the concrete mesh leaves room for the channel.
	city._make_driving_surface("Rymdhamnen forecourt", Vector3(45,.14,10),
		Vector3(0,-.082,-30), concrete, false, self).hide()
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

func _add_roof_drainage(city: Node3D) -> void:
	var drainage := Node3D.new()
	drainage.name = "Hangar roof drainage"
	add_child(drainage)
	var zinc := Color("#657a80")
	var joint := Color("#42565d")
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
			city._make_box("Gutter outlet box", Vector3(.43,.47,.48),
				Vector3(0,18.61,0), joint,false,pipe)
			city._make_box("Rectangular rainwater pipe", Vector3(.24,17.92,.31),
				Vector3(0,9.43,0), zinc,false,pipe)
			for y in [2.4,6.8,11.2,15.6]:
				city._make_box("Pipe retaining strap", Vector3(.40,.078,.36),
					Vector3(-side*.045,y,0),joint,false,pipe)
			city._make_box("Downspout outlet shoe", Vector3(.49,.24,.31),
				Vector3(side*.119,.38,0),zinc,false,pipe)
			city._make_box("Recessed outlet opening", Vector3(.018,.168,.233),
				Vector3(side*.368,.38,0),joint.darkened(.64),false,pipe)

func _wall(city: Node3D, at: Vector3, size: Vector3) -> void:
	city.building_bounds.append(global_transform * AABB(at-size*.5,size))
	city._make_box("Exhibit collision",size,at,Color.TRANSPARENT,true,self).hide()
