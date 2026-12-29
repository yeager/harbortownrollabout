extends RefCounted
## Six planar centres, twelve curved edges and eight spherical corner patches.
## No uniform grid across flat centres. Intended for procedural colour/triplanar
## vehicle parts, with analytic normals and cached metre-sized geometry.
static var cache:={}
const SEGMENTS:=3
static func build(size:Vector3, requested_radius:float, segments := SEGMENTS) -> ArrayMesh:
	assert(segments >= 1)
	assert(size.x>0 and size.y>0 and size.z>0 and requested_radius>0)
	var radius:=minf(requested_radius,minf(size.x,minf(size.y,size.z))*.49)
	var key:=[size, radius, segments]
	if cache.has(key):return cache[key]
	var half:=size*.5;var core:=half-Vector3.ONE*radius
	var surface:=SurfaceTool.new();surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for axis in 3:
		var u:=(axis+1)%3;var v:=(axis+2)%3
		for side in [-1,1]:
			var normal:=Vector3.ZERO;normal[axis]=side
			var points:=PackedVector3Array()
			for signs:Vector2 in [Vector2(-1,-1),Vector2(1,-1),Vector2(1,1),Vector2(-1,1)]:
				var point:=Vector3.ZERO;point[axis]=side*half[axis];point[u]=signs.x*core[u];point[v]=signs.y*core[v];points.append(point)
			_triangle(surface,points[0],points[1],points[2],normal,normal,normal,size)
			_triangle(surface,points[0],points[2],points[3],normal,normal,normal,size)
		for side_u in [-1,1]:
			for side_v in [-1,1]:
				var origin:=Vector3.ZERO;origin[u]=side_u*core[u];origin[v]=side_v*core[v]
				var along:=Vector3.ZERO;along[axis]=core[axis]
				for segment in segments:
					var normals:=PackedVector3Array()
					for fraction in [float(segment)/segments,float(segment+1)/segments]:
						var normal:=Vector3.ZERO;normal[u]=side_u*(1-fraction);normal[v]=side_v*fraction;normals.append(normal.normalized())
					var a:=origin-along+normals[0]*radius;var b:=origin+along+normals[0]*radius
					var c:=origin+along+normals[1]*radius;var d:=origin-along+normals[1]*radius
					_triangle(surface,a,b,c,normals[0],normals[0],normals[1],size)
					_triangle(surface,a,c,d,normals[0],normals[1],normals[1],size)
	for x in [-1,1]:
		for y in [-1,1]:
			for z in [-1,1]:
				var signs:=Vector3(x,y,z);var origin:=core*signs
				for i in segments:
					for j in range(segments-i):
						_corner_triangle(surface,origin,signs,radius,Vector2i(i,j),Vector2i(i+1,j),Vector2i(i,j+1),size,segments)
						if i+j<segments-1:
							_corner_triangle(surface,origin,signs,radius,Vector2i(i+1,j),Vector2i(i+1,j+1),Vector2i(i,j+1),size,segments)
	surface.index()
	var mesh:=surface.commit();cache[key]=mesh;return mesh

static func _corner_triangle(surface:SurfaceTool,origin:Vector3,signs:Vector3,radius:float,a:Vector2i,b:Vector2i,c:Vector2i,size:Vector3,segments:int) -> void:
	var normals:=PackedVector3Array()
	for pair in [a,b,c]:normals.append((Vector3(pair.x,pair.y,segments-pair.x-pair.y)*signs).normalized())
	_triangle(surface,origin+normals[0]*radius,origin+normals[1]*radius,origin+normals[2]*radius,normals[0],normals[1],normals[2],size)

static func _triangle(surface:SurfaceTool,a:Vector3,b:Vector3,c:Vector3,na:Vector3,nb:Vector3,nc:Vector3,size:Vector3) -> void:
	var points:=[a,b,c];var normals:=[na,nb,nc]
	# Godot's front face is clockwise; keep the analytic outward field.
	if (b-a).cross(c-a).dot(na+nb+nc)>0:points=[a,c,b];normals=[na,nc,nb]
	var average:Vector3=na+nb+nc
	var axis:=average.abs().max_axis_index();var u:=(axis+1)%3;var v:=(axis+2)%3
	for index in 3:
		surface.set_normal(normals[index]);surface.set_uv(Vector2(points[index][u]/size[u]+.5,points[index][v]/size[v]+.5));surface.add_vertex(points[index])
