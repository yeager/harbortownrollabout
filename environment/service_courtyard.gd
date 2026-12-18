extends Node3D
## Original timber pavilion and planted rest courtyard south of the work vehicle yard.
## Inspired by FOJAB's Sveavägen 44 timber/glass pavilion and garden terraces.
const Urban:=preload("res://environment/city_infill.gd")
const PATHS:=[Rect2(-9,3.4,18,3.8),Rect2(-1,7.2,2,10.8)]
var lot:Node3D
var obstacles:Array[AABB]=[]
var buildings:Array[AABB]=[]
var paving:Array[MeshInstance3D]=[]
var shell:ArrayMesh
func build(city:Node3D) -> void:
	name="Service yard timber courtyard"
	position=Vector3(-166,-.2,89)
	rotation.y=PI
	lot=Urban.Lot.new()
	lot.name="Timber pavilion and garden furniture"
	add_child(lot)
	var helper=city.city_infill
	var p:Dictionary={
		"wood":helper.material("courtyard cedar", "#b69771",.85,"wood"),
		"slat":helper.material("courtyard pale battens", "#cbb38e",.85,"wood"),
		"roof":helper.material("courtyard zinc roof", "#546764",.65,"brushed"),
		"stone":helper.material("courtyard stone plinth", "#aca797"),
		"frame":helper.material("courtyard dark joinery", "#4a5b56",.6,"brushed"),
		"steel":helper.material("courtyard furniture steel", "#405251",.55,"brushed"),
		"glass":helper.glass,
		"soil":helper.material("courtyard planting soil", "#564a3e"),
		"leaf":helper.material("courtyard planting leaves", "#5d7e4c",.9,"leaf"),
		"flower":helper.material("courtyard planting flowers", "#b4a1b9",.9,""),
	}
	lot.box(p.stone,Vector3(0,.1325,0),Vector3(16,.265,6.8),"grounded stone plinth")
	shell=_closed_shell()
	lot.add(p.wood,shell,Transform3D.IDENTITY,"closed sloping pavilion shell")
	var pitch:float=-atan(.6/6.8)
	lot.add(p.roof,lot.unit_box,Transform3D(Basis(Vector3.RIGHT,pitch).scaled_local(Vector3(16.9,.14,7.6)),Vector3(0,3.91,0)),"overhanging zinc roof")
	for side in [-1,1]:
		for index in 21:
			lot.box(p.slat,Vector3(side*8.025,1.90,-3.2+index*.32),Vector3(.055,3.25,.045),"side timber batten")
		for x in [-5.9,-2.9,2.9,5.9]:
			helper._window(lot,Vector3(x,2.05,side*3.4),0.0 if side==1 else PI,p,true)
		for z in [-1.6,1.6]:
			helper._window(lot,Vector3(side*8,2.05,z),side*PI*.5,p)
	# Recessed-looking opaque glass avoids extra transparency and interior draw cost.
	lot.box(p.frame,Vector3(0,1.60,3.51),Vector3(1.7,2.68,.16),"entrance door surround")
	lot.box(p.glass,Vector3(0,1.59,3.605),Vector3(1.40,2.40,.035),"entrance door glass")
	lot.box(p.steel,Vector3(.48,1.45,3.67),Vector3(.045,.42,.055),"door pull handle")
	lot.box(p.frame,Vector3(0,2.83,3.62),Vector3(1.75,.10,.08),"door head trim")
	for index in 49:
		var x:float=-7.7+index*.32
		lot.box(p.slat,Vector3(x,.66,3.43),Vector3(.045,.55,.055),"front sill batten")
		lot.box(p.slat,Vector3(x,3.46,3.43),Vector3(.045,.40,.055),"front upper batten")
	# Four porch posts and open timber slats keep the centre entrance clear.
	for x in [-7.7,-2.0,2.0,7.7]:
		lot.box(p.wood,Vector3(x,1.84,7),Vector3(.16,3.15,.16),"pergola post")
		lot.obstacle(Vector3(x,1.84,7),Vector3(.20,3.15,.20))
	for z in [3.7,7.0]:lot.box(p.wood,Vector3(0,3.40,z),Vector3(15.6,.18,.16),"pergola cross beam")
	for index in 32:
		lot.box(p.slat,Vector3(-7.6+index*.49,3.55,5.35),Vector3(.095,.12,3.55),"pergola roof slat")
	for side in [-1,1]:
		city.park_greenway._picnic_table(lot,Vector3(side*4.5,.265,5.4),p)
		helper._planter(lot,Vector3(side*7.7,.265,5.4),Vector2(1.0,1.6),p,true)
	lot.obstacle(Vector3(0,2.33,0),Vector3(16,4.66,6.8),true)
	lot.finish()
	for bounds:AABB in lot.buildings:
		var registered:=lot.global_transform*bounds
		city.building_bounds.append(registered)
		buildings.append(registered)
	for bounds:AABB in lot.props:
		var registered:=lot.global_transform*bounds
		city.roadside_solids.append(registered)
		obstacles.append(registered)
	for area:Rect2 in PATHS:
		var at:=Vector3(area.get_center().x,.1325,area.get_center().y)
		var floor_mesh:MeshInstance3D=city._make_driving_surface("Service courtyard pedestrian paving",Vector3(area.size.x,.265,area.size.y),at,Color.WHITE,false,self)
		floor_mesh.material_override=city.sidewalk_finish
		floor_mesh.add_to_group("pedestrian_only_pavement")
		paving.append(floor_mesh)

func _closed_shell() -> ArrayMesh:
	var vertices:=[Vector3(-8,.265,-3.4),Vector3(8,.265,-3.4),Vector3(8,.265,3.4),Vector3(-8,.265,3.4),
		Vector3(-8,3.55,-3.4),Vector3(8,3.55,-3.4),Vector3(8,4.15,3.4),Vector3(-8,4.15,3.4)]
	var surface:=SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	surface.set_smooth_group(-1)
	for face in [[0,3,2,1],[4,5,6,7],[3,7,6,2],[0,1,5,4],[0,4,7,3],[1,2,6,5]]:
		for index in [0,1,2,0,2,3]:
			var vertex:Vector3=vertices[face[index]]
			surface.set_uv(Vector2(vertex.x+vertex.z,vertex.y)*.25)
			surface.add_vertex(vertex)
	surface.generate_normals()
	surface.index()
	return surface.commit()
