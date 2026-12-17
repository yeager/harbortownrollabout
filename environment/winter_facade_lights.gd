extends Node3D
## Authored facade anchors; static material batches per building, no per-bulb Light3D.
const META := &"winter_facade_anchors"
const GROUP := &"winter_decorated_facades"
var groups:Array[Node3D]=[]
var hosts:Array[Node3D]=[]
var bulb_finish:StandardMaterial3D
var paper_finish:StandardMaterial3D
var wire_finish:StandardMaterial3D
var green_finish:StandardMaterial3D
var ribbon_finish:StandardMaterial3D
var bulb_mesh:ArrayMesh
var leaf_mesh:ArrayMesh
var star_mesh:ArrayMesh
var wire_mesh: ArrayMesh
var drop_mesh: ArrayMesh
const BULB_RADIUS := .035
const DROP_WIDTH := .013
const DROP_INSET := .020
var rendered:=Vector2(-1,-1)
var counts:Dictionary={"strings":0,"stars":0,"wreaths":0,"bulbs":0,"meshes":0,"triangles":0}
var builders:Dictionary={}
static func register(host:Node3D,kind:String,data:Dictionary) -> void:
	var anchors:Array=host.get_meta(META,[])
	var entry:=data.duplicate(true)
	entry["kind"]=kind
	anchors.append(entry)
	host.set_meta(META,anchors)
	host.add_to_group(GROUP)
static func string(host:Node3D,points:PackedVector3Array,style:=0) -> void:
	register(host,"string",{"points":points,"style":style})
static func star(host:Node3D,pose:Transform3D,radius:=.22) -> void:
	register(host,"star",{"pose":pose,"radius":radius})
static func wreath(host:Node3D,pose:Transform3D) -> void:
	register(host,"wreath",{"pose":pose})
func finish(color:String,emission:=false) -> StandardMaterial3D:
	var result:=StandardMaterial3D.new()
	result.albedo_color=Color(color)
	result.roughness=.8
	result.emission_enabled=emission
	result.emission=Color("#ffdaa0")
	result.emission_energy_multiplier=0
	return result
func build(city:Node3D) -> void:
	name="Winter facade decorations"
	bulb_finish=finish("#63543c",true)
	paper_finish=finish("#d2be91",true)
	paper_finish.cull_mode=BaseMaterial3D.CULL_DISABLED
	wire_finish=finish("#2b3931")
	green_finish=finish("#31543a")
	ribbon_finish=finish("#a13e37")
	bulb_finish.resource_name="warm LED lenses"
	paper_finish.resource_name="lit paper stars"
	wire_finish.resource_name="weatherproof cable"
	green_finish.resource_name="evergreen wreaths"
	ribbon_finish.resource_name="wreath ribbons"
	bulb_mesh=octahedron(BULB_RADIUS)
	wire_mesh = _wire_segment(false)
	drop_mesh = _wire_segment(true)
	leaf_mesh=octahedron(1.0)
	star_mesh=paper_star()
	for host:Node3D in get_tree().get_nodes_in_group(GROUP):
		var group:=Node3D.new()
		group.name="Seasonal facade lights"
		host.add_child(group)
		groups.append(group)
		hosts.append(host)
		builders={}
		for entry:Dictionary in host.get_meta(META):
			match entry.kind:
				"string":add_string(entry.points,entry.style)
				"star":add_star(entry.pose,entry.radius)
				"wreath":add_wreath(entry.pose)
		for material:Material in builders:
			var part:=MeshInstance3D.new()
			part.name="Winter "+material.resource_name
			part.mesh=builders[material].commit()
			part.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			# Only the 6–13 mm cable recedes. Keep the lights visible along the canal.
			if material == wire_finish:
				part.visibility_range_end = 30.0 + part.get_aabb().size.length() * .5
				part.visibility_range_end_margin = 3.0
			group.add_child(part)
			counts.meshes+=1
			counts.triangles+=part.mesh.surface_get_array_index_len(0)/3
		group.hide()
	builders.clear()
	set_process(false)
	set_physics_process(false)
func append(material:Material,shape:Mesh,pose:Transform3D) -> void:
	if not builders.has(material):
		var builder:=SurfaceTool.new()
		builder.begin(Mesh.PRIMITIVE_TRIANGLES)
		builder.set_material(material)
		builders[material]=builder
	builders[material].append_from(shape,0,pose)
# The local +Y end faces down into the opaque octahedral lens. Its four
# corners lie inside |x| + |y| + |z| <= BULB_RADIUS. Keep all exposed faces.
func _wire_segment(drop: bool) -> ArrayMesh:
	assert(DROP_INSET + DROP_WIDTH < BULB_RADIUS)
	# Uniform finishes only need positions and normals. Copy the used corners
	# once per template, retaining the separate face normals at sharp edges.
	var source := BoxMesh.new().surface_get_arrays(0)
	var positions := PackedVector3Array()
	var normals := PackedVector3Array()
	var indices := PackedInt32Array()
	var remap := {}
	for index: int in source[Mesh.ARRAY_INDEX]:
		var normal: Vector3 = source[Mesh.ARRAY_NORMAL][index]
		if drop and normal.y > .99:
			continue
		if not remap.has(index):
			remap[index] = positions.size()
			positions.append(source[Mesh.ARRAY_VERTEX][index])
			normals.append(normal)
		indices.append(remap[index])
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = positions
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_INDEX] = indices
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return mesh

func rod(a:Vector3,b:Vector3,thickness:float,material:Material,shape:Mesh=wire_mesh) -> void:
	var direction:=b-a
	if direction.length()<.00001:return
	var basis:=Basis(Quaternion(Vector3.UP,direction.normalized())).scaled_local(Vector3(thickness,direction.length(),thickness))
	append(material,shape,Transform3D(basis,(a+b)*.5))
func bulb(at:Vector3) -> void:
	append(bulb_finish,bulb_mesh,Transform3D(Basis.IDENTITY,at))
	counts.bulbs+=1
func add_string(points:PackedVector3Array,style:int) -> void:
	counts.strings+=1
	for leg in points.size()-1:
		var length:=points[leg].distance_to(points[leg+1])
		var steps:=maxi(2,ceili(length/.14))
		var previous:=points[leg]
		for index in range(1,steps+1):
			var t:=index/float(steps)
			var point:=points[leg].lerp(points[leg+1],t)-Vector3.UP*(.055*sin(PI*t))
			rod(previous,point,.009,wire_finish)
			var drop:=.045
			if style%3==1 and index%2==0:drop=.13+.055*(index%3)
			rod(point,point-Vector3.UP*(drop-DROP_INSET),DROP_WIDTH,wire_finish,drop_mesh)
			bulb(point-Vector3.UP*drop)
			previous=point
func add_star(pose:Transform3D,radius:float) -> void:
	counts.stars+=1
	append(paper_finish,star_mesh,pose.scaled_local(Vector3.ONE*radius))
	rod(pose*Vector3(0,radius,0),pose*Vector3(0,radius+.065,0),.006,wire_finish)
func add_wreath(pose:Transform3D) -> void:
	counts.wreaths+=1
	for index in 16:
		var angle:=index*TAU/16
		var center:=Vector3(cos(angle)*.23,sin(angle)*.23,0)
		var basis:=Basis(Vector3.BACK,angle).scaled_local(Vector3(.10,.065,.045))
		append(green_finish,leaf_mesh,pose*Transform3D(basis,center))
		if index%3==0:bulb(pose*(center+Vector3(0,0,.065)))
	for side in [-1,1]:
		var a:=pose*Vector3(side*.015,-.20,.06)
		var b:=pose*Vector3(side*.11,-.39,.06)
		rod(a,b,.055,ribbon_finish)
	rod(pose*Vector3(-.14,-.18,.06),pose*Vector3(.14,-.18,.06),.085,ribbon_finish)
static func decoration_strength(winter: bool, night: float) -> float:
	return smoothstep(.06, .40, clampf(night, 0, 1)) if winter else 0.0

func update_lights(winter:bool,night:float) -> void:
	if bulb_finish==null:return
	var dusk:=decoration_strength(winter, night)
	var state:=Vector2(1 if winter else 0,dusk)
	if state==rendered:return
	if state.x != rendered.x:
		for group in groups: group.visible = winter
	rendered = state
	bulb_finish.emission_energy_multiplier=3.0*dusk
	paper_finish.emission_energy_multiplier=1.7*dusk
static func octahedron(radius:float) -> ArrayMesh:
	var builder:=SurfaceTool.new()
	builder.begin(Mesh.PRIMITIVE_TRIANGLES)
	var ring:=[Vector3.RIGHT,Vector3.BACK,Vector3.LEFT,Vector3.FORWARD]
	for index in 4:
		for vertex:Vector3 in [Vector3.UP,ring[index],ring[(index+1)%4],Vector3.DOWN,ring[(index+1)%4],ring[index]]:builder.add_vertex(vertex*radius)
	builder.generate_normals()
	builder.index()
	return builder.commit()
static func paper_star() -> ArrayMesh:
	var builder:=SurfaceTool.new()
	builder.begin(Mesh.PRIMITIVE_TRIANGLES)
	for index in 14:
		var angle:=PI*.5+index*TAU/14
		var next:=angle+TAU/14
		var a:=Vector3(cos(angle),sin(angle),0)*(1.0 if index%2==0 else .43)
		var b:=Vector3(cos(next),sin(next),0)*(.43 if index%2==0 else 1.0)
		for vertex:Vector3 in [Vector3(0,0,.18),b,a,Vector3(0,0,-.08),a,b]:builder.add_vertex(vertex)
	builder.generate_normals()
	builder.index()
	return builder.commit()
