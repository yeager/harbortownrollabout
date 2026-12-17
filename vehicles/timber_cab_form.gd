extends RefCounted
## Coherent rounded front returns on the timber variant, before fixed-part batching.
## Cockpit, floor, wheels and mechanical pivots retain their original coordinates.
static func fit(cab:Node3D) -> void:
	var prefixes:=['Roof cap','Lower front cab panel','Lower door panel','Formed windscreen pillar','Lift windscreen','Lift bonded','Lift cab side window','Upper side glass sash','Inner window sill','Pillar lower transition','Cab windshield cowl','Cab pillar trim']
	for part:MeshInstance3D in cab.find_children('*','MeshInstance3D',true,false):
		if not prefixes.any(func(prefix:String):return String(part.name).begins_with(prefix)):continue
		var relative:=part.transform
		var ancestor:=part.get_parent()
		while ancestor!=cab:
			assert(ancestor is Node3D)
			relative=ancestor.transform*relative;ancestor=ancestor.get_parent()
		var result:=ArrayMesh.new()
		for surface in part.mesh.get_surface_count():
			var arrays:=part.mesh.surface_get_arrays(surface)
			var vertices:PackedVector3Array=arrays[Mesh.ARRAY_VERTEX]
			var normals:PackedVector3Array=arrays[Mesh.ARRAY_NORMAL]
			var uv:PackedVector2Array=arrays[Mesh.ARRAY_TEX_UV] if arrays[Mesh.ARRAY_TEX_UV]!=null else PackedVector2Array()
			var indices:PackedInt32Array=arrays[Mesh.ARRAY_INDEX] if arrays[Mesh.ARRAY_INDEX]!=null else PackedInt32Array()
			var st:=SurfaceTool.new();st.begin(Mesh.PRIMITIVE_TRIANGLES)
			for index in range(0,indices.size() if not indices.is_empty() else vertices.size(),3):
				var corners:Array=[]
				for corner in 3:
					var i:=indices[index+corner] if not indices.is_empty() else index+corner
					corners.append([relative*vertices[i],(relative.basis.inverse().transposed()*normals[i]).normalized(),uv[i] if not uv.is_empty() else Vector2.ZERO])
				_triangle(st,corners,relative,not uv.is_empty())
			st.index()
			if not uv.is_empty() and arrays[Mesh.ARRAY_TANGENT]!=null:st.generate_tangents()
			st.commit(result)
			result.surface_set_material(surface,part.mesh.surface_get_material(surface))
		part.mesh=result

static func _triangle(st:SurfaceTool,c:Array,relative:Transform3D,has_uv:bool) -> void:
	# Clip at common transverse stations. Independent longest-edge recursion
	# creates T junctions when adjacent curved triangles stop at different depths.
	var polygons:Array=[c]
	for station in range(-8,9):
		var plane:=station*.14
		var next:Array=[]
		for polygon:Array in polygons:
			var xs:Array=polygon.map(func(v:Array):return v[0].x)
			if xs.min()>=plane or xs.max()<=plane:
				next.append(polygon);continue
			var low:Array=[];var high:Array=[]
			for i in polygon.size():
				var a:Array=polygon[i];var b:Array=polygon[(i+1)%polygon.size()]
				if a[0].x<=plane:low.append(a)
				if a[0].x>=plane:high.append(a)
				if (a[0].x<plane and b[0].x>plane) or (a[0].x>plane and b[0].x<plane):
					var t:float=(plane-a[0].x)/(b[0].x-a[0].x)
					var point:Vector3=a[0].lerp(b[0],t);point.x=plane
					var vertex:Array=[point,a[1].lerp(b[1],t).normalized(),a[2].lerp(b[2],t)]
					low.append(vertex);high.append(vertex)
			if low.size()>=3:next.append(low)
			if high.size()>=3:next.append(high)
		polygons=next
	for polygon:Array in polygons:
		for i in range(1,polygon.size()-1):
			var cross:Vector3=(polygon[i][0]-polygon[0][0]).cross(polygon[i+1][0]-polygon[0][0])
			if cross.length_squared()>1e-16:_emit(st,[polygon[0],polygon[i],polygon[i+1]],relative,has_uv)

static func _emit(st:SurfaceTool,c:Array,relative:Transform3D,has_uv:bool) -> void:
	for v:Array in c:
		var p:Vector3=v[0];var n:Vector3=v[1]
		var u:=clampf((absf(p.x)-.60)/.56,0,1)
		var t:=clampf((p.z+.95)/.50,0,1)
		var weight:=1.0-smoothstep(0.0,1.0,t)
		var dx:=.075*2*u*signf(p.x)/.56*weight if u>0 and u<1 else 0.0
		var dz:=-.075*u*u*6*t*(1-t)/.50
		p.z+=.075*u*u*weight
		n=Vector3(n.x-dx*n.z/(1+dz),n.y,n.z/(1+dz)).normalized()
		st.set_normal((relative.basis.transposed()*n).normalized())
		if has_uv:st.set_uv(v[2])
		st.add_vertex(relative.affine_inverse()*p)
