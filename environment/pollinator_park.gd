extends Node3D
## Original pocket park inspired by Prästgårdsparken, Vallentuna.
## Source links, placement and visual evidence: docs/model-reviews/pollinator-park-20261216/.
const Urban := preload("res://environment/city_infill.gd")
const PATHS := [Rect2(-1,-1.7,2,5.7), Rect2(-7.6,4,15.2,2), Rect2(-1,6,2,9.8),
	Rect2(-7.6,-7,1.8,11),Rect2(5.8,-7,1.8,11),Rect2(-5.8,-7,11.6,1.8)]
const BENCH_PADS := [Rect2(-4.4,6,2.2,1.1),Rect2(2.2,6,2.2,1.1)]
var lot: Node3D
var obstacles: Array[AABB] = []
var paving: Array[MeshInstance3D] = []
var bed_bounds: Array[AABB] = []
var palette: Dictionary

func build(city: Node3D) -> void:
	name = "North avenue pollinator park"
	position = Vector3(-220,-.2,-75)
	lot = Urban.Lot.new()
	lot.name = "Pollinator park details"
	add_child(lot)
	var helper = city.city_infill
	palette = {
		"wood":helper.material("pollinator cedar", "#a88761",.85,"wood"),
		"red":helper.material("insect hotel red timber", "#9b5146",.85,"wood"),
		"steel":helper.material("pollinator bench steel", "#425557",.55,"brushed"),
		"edge":helper.material("rounded garden sandstone", "#b0a58e"),
		"soil":helper.material("pollinator dark soil", "#554738"),
		"leaf":helper.material("sage foliage", "#52734a",.9,"leaf"),
		"violet":helper.material("catmint violet flowers", "#8e7ca7",.9,""),
		"yellow":helper.material("coneflower petals", "#d8b456",.9,""),
		"heart":helper.material("coneflower dark heart", "#76543b",.9,""),
		"hole":helper.material("insect nesting cavities", "#302f2b",.95,""),
	}
	for side in [-1,1]:
		_bed(Vector3(side*3.8,0,-1.1),side)
		# Seat top .45 m above the +.065 m path, with supports grounded in paving.
		helper._bench(lot,Vector3(side*3.3,.0425,6.55),palette)
	_hotel(Vector3(0,0,-3.5))
	lot.finish()
	for bounds:AABB in lot.props:
		var registered := lot.global_transform * bounds
		city.roadside_solids.append(registered)
		obstacles.append(registered)
	for area:Rect2 in PATHS + BENCH_PADS:
		var at := Vector3(area.get_center().x,.1325,area.get_center().y)
		var surface:MeshInstance3D=city._make_driving_surface("Pollinator pedestrian path",Vector3(area.size.x,.265,area.size.y),at,Color.WHITE,false,self)
		surface.material_override=city.sidewalk_finish
		surface.add_to_group("pedestrian_only_pavement")
		paving.append(surface)

func _bed(at:Vector3,side:int) -> void:
	# One continuous oval rim: open soil inset, no overlapping flat caps.
	var shape := SurfaceTool.new()
	shape.begin(Mesh.PRIMITIVE_TRIANGLES)
	shape.set_smooth_group(-1)
	var rx := 1.65
	var rz := 3.25
	for i in 32:
		var a := TAU*i/32.0
		var b := TAU*(i+1)/32.0
		var outer_a := Vector3(cos(a)*rx,0,sin(a)*rz)
		var outer_b := Vector3(cos(b)*rx,0,sin(b)*rz)
		var inner_a := Vector3(cos(a)*(rx-.12),0,sin(a)*(rz-.12))
		var inner_b := Vector3(cos(b)*(rx-.12),0,sin(b)*(rz-.12))
		for face in [[outer_a,outer_b,outer_b+Vector3.UP*.43,outer_a+Vector3.UP*.43],
			[inner_b,inner_a,inner_a+Vector3.UP*.43,inner_b+Vector3.UP*.43],
			[outer_a+Vector3.UP*.43,outer_b+Vector3.UP*.43,inner_b+Vector3.UP*.43,inner_a+Vector3.UP*.43]]:
			for index in [0,1,2,0,2,3]: shape.add_vertex(at+face[index])
	shape.generate_normals()
	shape.index()
	lot.add(palette.edge,shape.commit(),Transform3D.IDENTITY,"continuous oval planter rim")
	var soil:=CylinderMesh.new()
	soil.top_radius=1
	soil.bottom_radius=1
	soil.height=.06
	soil.radial_segments=32
	lot.add(palette.soil,soil,Transform3D(Basis.IDENTITY.scaled(Vector3(rx-.13,1,rz-.13)),at+Vector3.UP*.345),"recessed oval soil")
	lot.obstacle(at+Vector3.UP*.55,Vector3(rx*2,1.1,rz*2))
	bed_bounds.append(AABB(at-Vector3(rx,0,rz),Vector3(rx*2,1.1,rz*2)))
	for row in 7:
		for column in 3:
			var center:=at+Vector3((column-1)*.70,.38,(row-3)*.74)
			# Elliptical inset keeps leaves within the stone edge.
			if pow((center.x-at.x)/(rx-.3),2)+pow((center.z-at.z)/(rz-.3),2)>.78:continue
			_plant(center,row+column+side)

func _plant(at:Vector3,seed:int) -> void:
	var leaf:=SphereMesh.new()
	leaf.radius=.5
	leaf.height=1
	leaf.radial_segments=6
	leaf.rings=2
	var petal_shape:=SphereMesh.new()
	petal_shape.radius=.5
	petal_shape.height=1
	petal_shape.radial_segments=6
	petal_shape.rings=1
	for stem in 2:
		var angle:=seed*2.399+stem*TAU/2
		var tip:=at+Vector3(cos(angle)*.14,.28+stem*.08,sin(angle)*.14)
		lot.box(palette.leaf,(at+tip)*.5,Vector3(.022,tip.y-at.y,.022),"flower stem")
		for side in [-1,1]:
			var basis:=Basis(Vector3.UP,angle).scaled_local(Vector3(.24,.065,.09))
			lot.add(palette.leaf,leaf,Transform3D(basis,(at+tip)*.5+Vector3(cos(angle),0,sin(angle))*side*.085),"lanceolate perennial leaf")
		if posmod(seed,3)==0:
			for petal in 8:
				var a:=TAU*petal/8
				var basis:=Basis(Vector3.UP,a).scaled_local(Vector3(.14,.035,.065))
				lot.add(palette.yellow,petal_shape,Transform3D(basis,tip+Vector3(cos(a),0,sin(a))*.085),"coneflower petal")
			lot.add(palette.heart,leaf,Transform3D(Basis.IDENTITY.scaled(Vector3(.10,.09,.10)),tip+Vector3.UP*.035),"coneflower seed head")
		else:
			for floret in 3:
				lot.add(palette.violet,leaf,Transform3D(Basis.IDENTITY.scaled(Vector3(.095,.065,.095)),tip+Vector3.UP*floret*.055),"catmint flower spike")

func _hotel(at:Vector3) -> void:
	for side in [-1,1]:
		lot.box(palette.red,at+Vector3(side*.71,1.47,0),Vector3(.12,1.9,.45),"hotel outer post")
		lot.box(palette.red,at+Vector3(side*.58,.40,0),Vector3(.10,.8,.16),"hotel ground leg")
	lot.box(palette.red,at+Vector3(0,1.5,-.21),Vector3(1.42,1.90,.06),"hotel backing")
	for y in [.55,1.12,1.74,2.38]:
		lot.box(palette.red,at+Vector3(0,y,0),Vector3(1.42,.09,.45),"hotel shelf")
	lot.box(palette.red,at+Vector3(0,1.48,0),Vector3(.075,1.8,.45),"hotel divider")
	# Two pitched roof boards, sloping to the sides; closed backing below the ridge.
	for side in [-1,1]:
		var slope:float=-side*.64
		var basis:=Basis(Vector3.BACK,slope).scaled_local(Vector3(1.06,.08,.64))
		lot.add(palette.wood,lot.unit_box,Transform3D(basis,at+Vector3(side*.43,2.65,0)),"pitched cedar roof board")
	lot.box(palette.wood,at+Vector3(0,2.97,0),Vector3(.10,.065,.64),"hotel roof ridge cap")
	# Nesting tubes have visible open bores and dark recessed ends.
	var tube:=_nesting_tube()
	var disk:=SurfaceTool.new()
	disk.begin(Mesh.PRIMITIVE_TRIANGLES)
	for index in 8:
		var a:=TAU*index/8.0
		var b:=TAU*(index+1)/8.0
		for vertex in [Vector3(0,0,-.10),Vector3(cos(b)*.031,sin(b)*.031,-.10),Vector3(cos(a)*.031,sin(a)*.031,-.10)]:disk.add_vertex(vertex)
	disk.generate_normals()
	disk.index()
	var bore:=disk.commit()
	for tier in 3:
		for side in [-1,1]:
			for row in 3:
				for column in 4:
					var center:=at+Vector3(side*.36+(column-1.5)*.11,.69+tier*.6+row*.12,.02)
					var basis:=Basis.IDENTITY
					lot.add(palette.wood,tube,Transform3D(basis,center),"open nesting reed")
					lot.add(palette.hole,bore,Transform3D(basis,center),"recessed nesting bore")
	lot.obstacle(at+Vector3.UP*1.5,Vector3(1.8,3,.65))

func _nesting_tube() -> ArrayMesh:
	var surface:=SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	surface.set_smooth_group(-1)
	for index in 8:
		var a:=TAU*index/8.0
		var b:=TAU*(index+1)/8.0
		var oa:=Vector3(cos(a)*.042,sin(a)*.042,.155)
		var ob:=Vector3(cos(b)*.042,sin(b)*.042,.155)
		var ia:=Vector3(cos(a)*.031,sin(a)*.031,.155)
		var ib:=Vector3(cos(b)*.031,sin(b)*.031,.155)
		var depth:=Vector3(0,0,-.31)
		for face in [[oa,ob,ob+depth,oa+depth],[ib,ia,ia+depth,ib+depth],[oa,ia,ib,ob]]:
			for vertex in [0,1,2,0,2,3]:surface.add_vertex(face[vertex])
	surface.generate_normals()
	surface.index()
	return surface.commit()
