extends Node3D
## A planted resting garden inside the workshop park loop; existing shrubs remain.
## References, placement and checks: docs/model-reviews/park-flower-garden-20261216/.
const Urban := preload("res://environment/city_infill.gd")
const PATHS := [Rect2(-11,-1,21,2), Rect2(-1,-6.5,2,5.5), Rect2(-1,1,2,6.5),
	Rect2(-4.9,4.7,3.4,2.8), Rect2(1.5,4.7,3.4,2.8)]
const BED_CENTRES := [Vector3(-3.2,0,-3.1),Vector3(3.2,0,-3.1),
	Vector3(-3.2,0,2.7),Vector3(3.2,0,2.7)]
var lot: Node3D
var obstacles: Array[AABB] = []
var paving: Array[MeshInstance3D] = []
var palette: Dictionary
var bed_rim: ArrayMesh
var petal: ArrayMesh
var rim_placements: Array[Transform3D] = []
var flower_count := 0
var bench_tops: Array[Vector3] = []

func build(city: Node3D) -> void:
	name = "Workshop flower garden"
	position = Vector3(24,-.2,68.5)
	lot = Urban.Lot.new()
	lot.name = "Garden material batches"
	add_child(lot)
	var helper = city.city_infill
	palette = {
		"edge":helper.material("flower garden warm limestone", "#b3a68a",.86),
		"soil":helper.material("flower garden soil", "#514333",.95),
		"leaf":helper.material("flower garden sage leaves", "#63805a",.9,"leaf"),
		"grass":helper.material("flower garden grass blades", "#879258",.9,"leaf"),
		"violet":helper.material("flower garden violet", "#977cb1",.87,""),
		"cream":helper.material("flower garden cream petals", "#e4d9b0",.87,""),
		"gold":helper.material("flower garden gold petals", "#d4a449",.87,""),
		"heart":helper.material("flower garden seed heads", "#74503c",.9,""),
		"wood":helper.material("flower garden oak slats", "#a08158",.82,"wood"),
		"steel":helper.material("flower garden bench steel", "#3e5150",.56,"brushed"),
	}
	bed_rim = _arc_strip(1.0,1.10,0,TAU,0,.50,40)
	petal = _leaf_blade()
	for index in BED_CENTRES.size(): _bed(BED_CENTRES[index],index)
	for side in [-1,1]: _bench(Vector3(side*3.2,.265,8.0))
	lot.finish()
	for bounds:AABB in lot.props:
		var registered := lot.global_transform*bounds
		city.roadside_solids.append(registered)
		obstacles.append(registered)
	for area:Rect2 in PATHS:
		var surface:MeshInstance3D = city._make_driving_surface("Flower garden pedestrian paving",
			Vector3(area.size.x,.265,area.size.y),Vector3(area.get_center().x,.1325,area.get_center().y),Color.WHITE,false,self)
		surface.material_override = city.sidewalk_finish
		surface.add_to_group("pedestrian_only_pavement")
		paving.append(surface)

func _bed(at:Vector3,index:int) -> void:
	# Continuous open oval wall, with soil below the coping; no stone cap over soil.
	var placement := Transform3D(Basis.IDENTITY.scaled(Vector3(1.22,1,1.10)),at)
	lot.add(palette.edge,bed_rim,placement,"open limestone oval rim")
	rim_placements.append(placement)
	var soil := CylinderMesh.new()
	soil.top_radius = .98
	soil.bottom_radius = .98
	soil.height = .07
	soil.radial_segments = 32
	lot.add(palette.soil,soil,Transform3D(placement.basis,at+Vector3.UP*.405),"inset oval soil")
	lot.obstacle(at+Vector3.UP*.70,Vector3(2.684,1.4,2.42))
	for row in 3:
		for column in 3:
			var offset := Vector3((column-1)*.62,0,(row-1)*.52)
			_plant(at+offset+Vector3.UP*.44,index*9+row*3+column,index)
	for angle in [0.4,2.5,4.4]:
		var center := at+Vector3(cos(angle)*.91,.44,sin(angle)*.79)
		for blade in 7:
			var yaw:float = blade*2.399+index
			var basis := Basis(Vector3.UP,yaw)*Basis(Vector3.RIGHT,-.9)
			lot.add(palette.grass,petal,Transform3D(basis.scaled_local(Vector3(.11,.7,.42+(blade%3)*.06)),center),"arching ornamental grass blade")

func _plant(at:Vector3,seed:int,kind:int) -> void:
	for stem in 2:
		var yaw:float = seed*2.399+stem*2.1
		var height:float = .28+(seed%4)*.045+stem*.08
		var tip := at+Vector3(cos(yaw)*.12,height,sin(yaw)*.12)
		var direction := tip-at
		var stem_basis := Basis(Quaternion(Vector3.UP,direction.normalized())).scaled_local(Vector3(.018,direction.length(),.018))
		lot.add(palette.leaf,lot.unit_box,Transform3D(stem_basis,(at+tip)*.5),"perennial stem")
		for side in [-1,1]:
			var basis := Basis(Vector3.UP,yaw+side*1.1)*Basis(Vector3.RIGHT,-.22)
			lot.add(palette.leaf,petal,Transform3D(basis.scaled_local(Vector3(.22,.40,.25)),at+direction*.42),"folded perennial leaf")
		if kind == 0:
			var floret := SphereMesh.new()
			floret.radius = .5
			floret.height = 1
			floret.radial_segments = 6
			floret.rings = 2
			for level in 4:
				var width:float = .105-level*.018
				lot.add(palette.violet,floret,Transform3D(Basis.IDENTITY.scaled(Vector3(width,.065,width)),tip+Vector3.UP*level*.045),"tapered violet flower spike")
		else:
			var finish:Material = palette.cream if kind%2==1 else palette.gold
			for blade in 8:
				var angle := blade*TAU/8
				lot.add(finish,petal,Transform3D(Basis(Vector3.UP,angle).scaled_local(Vector3(.15,.16,.17)),tip),"radial daisy petal")
			var heart := SphereMesh.new()
			heart.radius = .5
			heart.height = 1
			heart.radial_segments = 8
			heart.rings = 2
			lot.add(palette.heart,heart,Transform3D(Basis.IDENTITY.scaled(Vector3(.115,.08,.115)),tip+Vector3.UP*.035),"raised flower seed head")
		flower_count += 1

func _bench(at:Vector3) -> void:
	# 0.45m seat height, 0.48m seat depth, radial slats with real drainage gaps.
	for index in 18:
		var angle := lerpf(-.56,.56,index/17.0)
		lot.add(palette.wood,_arc_strip(2.50,2.98,angle-.027,angle+.027,.38,.45,1),Transform3D(Basis.IDENTITY,at),"radial oak bench slat")
	lot.add(palette.steel,_arc_strip(2.64,2.71,-.58,.58,.30,.37,20),Transform3D(Basis.IDENTITY,at),"curved bench steel bearer")
	for angle in [-.45,0.0,.45]:
		var foot := at+Vector3(sin(angle)*2.68,0,-cos(angle)*2.68)
		lot.box(palette.steel,foot+Vector3.UP*.15,Vector3(.075,.30,.075),"bench ground leg")
		lot.box(palette.steel,foot+Vector3.UP*.0125,Vector3(.17,.025,.19),"bench foot plate")
		lot.box(palette.steel,foot+Vector3.UP*.34,Vector3(.075,.08,.48),"bench radial support",-angle)
	bench_tops.append(at+Vector3(0,.45,-2.74))
	lot.obstacle(at+Vector3(0,.25,-2.70),Vector3(3.30,.50,.92))

func _leaf_blade() -> ArrayMesh:
	# Folded, pointed blade with a central ridge; both sides have real geometry.
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var points := [Vector3.ZERO,Vector3(-.32,.07,.45),Vector3(0,.16,.50),Vector3(.32,.07,.45),Vector3(0,.03,1)]
	for face in [[0,1,2],[0,2,3],[1,4,2],[2,4,3]]:
		for index in face: surface.add_vertex(points[index])
		for index in [face[2],face[1],face[0]]: surface.add_vertex(points[index])
	surface.generate_normals()
	surface.index()
	return surface.commit()

func _arc_strip(inner:float,outer:float,start:float,end:float,bottom:float,top:float,segments:int) -> ArrayMesh:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	surface.set_smooth_group(-1)
	for index in segments:
		var a := lerpf(start,end,index/float(segments))
		var b := lerpf(start,end,(index+1)/float(segments))
		var oa := Vector3(sin(a)*outer,bottom,-cos(a)*outer)
		var ob := Vector3(sin(b)*outer,bottom,-cos(b)*outer)
		var ia := Vector3(sin(a)*inner,bottom,-cos(a)*inner)
		var ib := Vector3(sin(b)*inner,bottom,-cos(b)*inner)
		var up := Vector3.UP*(top-bottom)
		var faces := [[oa,ob,ob+up,oa+up],[ib,ia,ia+up,ib+up],
			[oa+up,ob+up,ib+up,ia+up],[ob,oa,ia,ib]]
		# Omit coincident end caps for a closed full circle.
		if end-start<TAU-.0001:
			if index==0: faces.append([ia,oa,oa+up,ia+up])
			if index==segments-1: faces.append([ob,ib,ib+up,ob+up])
		for face in faces:
			for vertex in [0,1,2,0,2,3]: surface.add_vertex(face[vertex])
	surface.generate_normals()
	surface.index()
	return surface.commit()
