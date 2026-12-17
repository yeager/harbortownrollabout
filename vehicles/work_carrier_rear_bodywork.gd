extends RefCounted
## Fitted thermoplastic rear wings and connected splash flaps for native carriers.
const Batcher=preload('res://scripts/fixed_vehicle_assembly.gd')
const Frame=preload('res://vehicles/formed_work_frame.gd')
static var meshes:Dictionary={}
static var finishes:Dictionary={}

static func build(builder,parent:Node3D,axles:Array[float],steering_axles:int) -> void:
	var root:=builder._pivot(parent,'Supported rear wheel bodywork',Vector3.ZERO) as Node3D
	var dimensions:=PackedFloat64Array([steering_axles]);dimensions.append_array(PackedFloat64Array(axles))
	root.set_meta('guard_count',(axles.size()-steering_axles)*2)
	root.set_meta('flap_count',2)
	root.set_meta('axles',axles)
	var cache_key:='rear-wings/'+dimensions.to_byte_array().hex_encode()
	if Batcher.restore_lod_cached(root,'Rear bodywork grouped finishes',cache_key):return
	var plastic:=_finish('Moulded dark thermoplastic',Color('#283135'),.77,.0)
	var rubber:=_finish('Reinforced splash-flap rubber',Color('#22282c'),.93,.0)
	var steel:=_finish('Rear wing mounting steel',Color('#606b70'),.53,.65)
	var parts:Array[MeshInstance3D]=[]
	var profile:=PackedVector2Array([Vector2(-.160,.534),Vector2(.160,.534),Vector2(.168,.530),Vector2(.172,.519),Vector2(.179,.516),Vector2(.184,.520),Vector2(.184,.536),Vector2(.176,.543),Vector2(-.176,.543),Vector2(-.184,.536),Vector2(-.184,.520),Vector2(-.179,.516),Vector2(-.172,.519),Vector2(-.168,.530)])
	for index in range(steering_axles,axles.size()):
		var z:float=axles[index]
		for side in [-1,1]:
			var hub:=Vector3(side*.97,.50,z)
			parts.append(_shell(root,'Closed rear wing %s %s'%[side,index],profile,-1.37,1.37,24,hub,plastic))
			for x in [-.115,-.040,.040,.115]:
				var rib:=PackedVector2Array([Vector2(x-.007,.542),Vector2(x+.007,.542),Vector2(x+.007,.544),Vector2(x+.004,.546),Vector2(x-.004,.546),Vector2(x-.007,.544)])
				parts.append(_shell(root,'Moulded wing reinforcing rib',rib,-1.15,1.15,22,hub,plastic))
			for offset in [-.29,.29]:
				var y:=hub.y+sqrt(.543*.543-offset*offset)
				parts.append(Frame._box(builder,root,'Wing frame mounting plate',Vector3(.012,.085,.090),Vector3(side*.431,.78,z+offset),steel))
				parts.append(_tube(builder,root,'Wing diagonal support',Vector3(side*.430,.78,z+offset),Vector3(side*.815,y,z+offset),.014,steel))
				parts.append(_tube(builder,root,'Wing saddle cross tube',Vector3(side*.800,y,z+offset),Vector3(side*1.150,y,z+offset),.014,steel))
				for x in [side*.840,side*1.110]:
					var clip:=Frame._box(builder,root,'Wing retaining saddle',Vector3(.035,.024,.065),Vector3(x,y+.008,z+offset),steel)
					parts.append(clip)
				for step in [-1,1]:
					parts.append(Frame._hex(builder,root,'Wing bracket hex fastener',Vector3(side*.443,.78+step*.023,z+offset),side,.010,.012,steel))
	# Only the final axle carries the long splash flap, clamped to the wing end.
	for side in [-1,1]:
		var z:float=axles.back()+.542
		parts.append(Frame._box(builder,root,'Mounted rear splash flap %s'%side,Vector3(.350,.480,.014),Vector3(side*.97,.365,z),rubber))
		parts.append(Frame._box(builder,root,'Splash flap clamp strip',Vector3(.360,.035,.022),Vector3(side*.97,.596,z-.001),steel))
		for x in [-.125,-.042,.042,.125]:
			var fastener:=Frame._hex(builder,root,'Splash flap retaining fastener',Vector3(side*.97+x,.596,z+.015),1,.009,.010,steel)
			# The shared hex prism starts with its axis along X; these heads face aft.
			fastener.rotation.y=0
			parts.append(fastener)
	Batcher.build_lod_cached(root,parts,'Rear bodywork grouped finishes',cache_key)

static func _finish(label:String,color:Color,roughness:float,metallic:float) -> StandardMaterial3D:
	if not finishes.has(label):
		var finish:=StandardMaterial3D.new();finish.resource_name=label
		finish.albedo_color=color;finish.roughness=roughness;finish.metallic=metallic
		if metallic==0:finish.metallic_specular=.28
		finishes[label]=finish
	return finishes[label]

static func _tube(builder,parent:Node3D,label:String,a:Vector3,b:Vector3,radius:float,finish:Material) -> MeshInstance3D:
	var part=builder._cylinder(parent,label,radius,a.distance_to(b),(a+b)*.5,Color.WHITE,b-a) as MeshInstance3D
	part.material_override=finish
	return part

static func _shell(parent:Node3D,label:String,profile:PackedVector2Array,start:float,end:float,segments:int,at:Vector3,finish:Material) -> MeshInstance3D:
	var key:=profile.to_byte_array().hex_encode()+'/'+PackedFloat64Array([start,end,segments]).to_byte_array().hex_encode()
	if not meshes.has(key):meshes[key]=_sweep(profile,start,end,segments)
	var part:=MeshInstance3D.new();part.name=label;part.mesh=meshes[key];part.position=at;part.material_override=finish;parent.add_child(part)
	return part

static func _sweep(profile:PackedVector2Array,start:float,end:float,segments:int) -> ArrayMesh:
	var surface:=SurfaceTool.new();surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for segment in segments:
		var a:=lerpf(start,end,float(segment)/segments)
		var b:=lerpf(start,end,float(segment+1)/segments)
		for edge in profile.size():
			var next:=(edge+1)%profile.size()
			var points:=[_point(profile[edge],a),_point(profile[edge],b),_point(profile[next],b),_point(profile[next],a)]
			var normals:=[_normal(profile,edge,edge,a),_normal(profile,edge,edge,b),_normal(profile,edge,next,b),_normal(profile,edge,next,a)]
			_triangle(surface,points[0],points[1],points[2],normals[0],normals[1],normals[2])
			_triangle(surface,points[0],points[2],points[3],normals[0],normals[2],normals[3])
	var scaled:=PackedVector2Array()
	for point in profile:scaled.append(point*1000.0)
	var caps:=Geometry2D.triangulate_polygon(scaled)
	assert(caps.size()==(profile.size()-2)*3)
	for angle in [start,end]:
		var normal:=Vector3(0,-sin(angle),cos(angle))*(1 if angle==end else -1)
		for index in range(0,caps.size(),3):
			_triangle(surface,_point(profile[caps[index]],angle),_point(profile[caps[index+1]],angle),_point(profile[caps[index+2]],angle),normal,normal,normal)
	surface.index();return surface.commit()

static func _point(point:Vector2,angle:float) -> Vector3:
	return Vector3(point.x,point.y*cos(angle),point.y*sin(angle))

static func _normal(profile:PackedVector2Array,edge:int,corner:int,angle:float) -> Vector3:
	var vector:=profile[(edge+1)%profile.size()]-profile[edge]
	var normal:=Vector2(vector.y,-vector.x).normalized()
	var adjacent:=(edge+profile.size()-1)%profile.size() if corner==edge else (edge+1)%profile.size()
	var other_edge:=profile[(adjacent+1)%profile.size()]-profile[adjacent]
	var other:=Vector2(other_edge.y,-other_edge.x).normalized()
	if normal.dot(other)>.85:normal=(normal+other).normalized()
	return Vector3(normal.x,normal.y*cos(angle),normal.y*sin(angle))

static func _triangle(surface:SurfaceTool,a:Vector3,b:Vector3,c:Vector3,na:Vector3,nb:Vector3,nc:Vector3) -> void:
	var points:=[a,b,c];var normals:=[na,nb,nc]
	if (b-a).cross(c-a).dot(na+nb+nc)>0:points=[a,c,b];normals=[na,nc,nb]
	for index in 3:surface.set_normal(normals[index]);surface.add_vertex(points[index])
