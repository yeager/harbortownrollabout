extends RefCounted
## Dished cap with a short rim; an optional inward crown forms a real thin shell.
## Depths fit the fictional body's retained envelope; no vessel-code claim.
static var meshes:Dictionary={}
static func build(builder,parent:Node3D,label:String,radius:float,depth:float,at:Vector3,forward:=false, wall:=0.0) -> MeshInstance3D:
	var key:=Vector3(radius,depth,wall)
	if not meshes.has(key):meshes[key]=_mesh(radius,depth,wall)
	var head:=MeshInstance3D.new();head.name=label;head.mesh=meshes[key]
	if wall>0:
		var lining:StandardMaterial3D=builder.city._material(Color("#78878a"),.66);lining.metallic=.63
		head.set_surface_override_material(0,lining)
		head.set_surface_override_material(1,builder.city._material(Color.WHITE,.58))
		head.lod_bias=4.0 # Retain lip/crown detail where this head meets the rolled wall.
	else:head.material_override=builder.city._material(Color.WHITE,.58)
	head.position=at
	if forward:head.rotation.y=PI
	head.set_meta('dished_head_radius',radius);head.set_meta('dished_head_depth',depth);head.set_meta('wall_thickness',wall)
	parent.add_child(head);return head

static func _mesh(radius:float,depth:float,wall:=0.0) -> ArrayMesh:
	var profile:=PackedVector2Array([Vector2(0,-depth*.5),Vector2(radius,-depth*.5),Vector2(radius,-depth*.28)])
	for index in range(1,13):
		var angle:=PI*.5*index/12.0
		profile.append(Vector2(radius*cos(angle),depth*(-.28+.78*sin(angle))))
	profile[profile.size()-1].x=0
	if wall>0:
		assert(wall<depth*.25 and wall<radius*.1)
		# Replace the solid flat back disk with the inward-facing crown and short lip.
		var inside:=PackedVector2Array()
		for index in range(12,-1,-1):
			var angle:=PI*.5*index/12.0
			inside.append(Vector2((radius-wall)*cos(angle),depth*(-.28+.78*sin(angle))-wall))
		inside[0].x=0
		inside.append(Vector2(radius-wall,-depth*.5))
		inside.append_array(profile.slice(1))
		profile=inside
	return lathe(profile,13 if wall>0 else 0)

static func lathe(profile:PackedVector2Array,split_at:=0) -> ArrayMesh:
	var imported:=ImporterMesh.new()
	var ranges:=[[0,profile.size()-1]] if split_at==0 else [[0,split_at],[split_at,profile.size()-1]]
	for edges in ranges:
		var surface:=SurfaceTool.new();surface.begin(Mesh.PRIMITIVE_TRIANGLES)
		for edge in range(edges[0],edges[1]):
			for sector in 24:
				var a:=TAU*sector/24.0;var b:=TAU*(sector+1)/24.0
				var points:=[_point(profile[edge],a),_point(profile[edge],b),_point(profile[edge+1],b),_point(profile[edge+1],a)]
				var normals:=[_normal(profile,edge,edge,a),_normal(profile,edge,edge,b),_normal(profile,edge,edge+1,b),_normal(profile,edge,edge+1,a)]
				_triangle(surface,points[0],points[1],points[2],normals[0],normals[1],normals[2])
				_triangle(surface,points[0],points[2],points[3],normals[0],normals[2],normals[3])
		surface.index()
		var original:=surface.commit()
		imported.add_surface(Mesh.PRIMITIVE_TRIANGLES,original.surface_get_arrays(0))
	imported.generate_lods(60.0,0.0,[])
	var mesh:=imported.get_mesh()
	var levels:Array=[]
	for part in imported.get_surface_count():
		for level in imported.get_surface_lod_count(part):levels.append({'surface':part,'triangles':imported.get_surface_lod_indices(part,level).size()/3,'threshold':imported.get_surface_lod_size(part,level)})
	mesh.set_meta('head_lods',levels)
	return mesh

static func _point(point:Vector2,angle:float) -> Vector3:
	return Vector3(sin(angle)*point.x,cos(angle)*point.x,point.y)
static func _normal(profile:PackedVector2Array,edge:int,corner:int,angle:float) -> Vector3:
	if profile[corner].x==0:return Vector3(0,0,-1 if corner==0 else 1)
	var delta:=profile[edge+1]-profile[edge]
	var normal:=Vector2(delta.y,-delta.x).normalized()
	var neighbor:=edge-1 if corner==edge else edge+1
	if neighbor>=0 and neighbor<profile.size()-1:
		var other_delta:=profile[neighbor+1]-profile[neighbor]
		var other:=Vector2(other_delta.y,-other_delta.x).normalized()
		if normal.dot(other)>.90:normal=(normal+other).normalized()
	return Vector3(sin(angle)*normal.x,cos(angle)*normal.x,normal.y)
static func _triangle(surface:SurfaceTool,a:Vector3,b:Vector3,c:Vector3,na:Vector3,nb:Vector3,nc:Vector3) -> void:
	if (b-a).cross(c-a).length_squared()<1e-20:return
	var points:=[a,b,c];var normals:=[na,nb,nc]
	if (b-a).cross(c-a).dot(na+nb+nc)>0:points=[a,c,b];normals=[na,nc,nb]
	for index in 3:surface.set_normal(normals[index]);surface.add_vertex(points[index])
