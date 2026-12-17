extends SceneTree
func _initialize() -> void:verify.call_deferred()
func verify() -> void:
	# Geometry3D rays use real_t precision; the independent float64 audit checks
	# interpolation more tightly on the same exported primitive arrays.
	var checked:=0
	for dimensions in [Vector3(.010,.008,24),Vector3(.043,.016,24),Vector3(.078,1.94,24),Vector3(.176,.27,24),Vector3(.50,.27,24),Vector3(1.01,5.55,24),Vector3(.023,1.715,16),Vector3(.023,2.355,16),Vector3(.018,8.15,12),Vector3(.018,7.35,12)]:
		var original:=CylinderMesh.new();original.top_radius=dimensions.x;original.bottom_radius=dimensions.x;original.height=dimensions.y;original.radial_segments=int(dimensions.z)
		assert(original.rings==4)
		var linear:=original.duplicate() as CylinderMesh;linear.rings=0
		assert(original.get_aabb()==linear.get_aabb())
		var old:=original.get_mesh_arrays();var optimized:=linear.get_mesh_arrays()
		assert(old[Mesh.ARRAY_INDEX].size()==optimized[Mesh.ARRAY_INDEX].size()*3,'Redundant length rings must remove two thirds of the triangles')
		for sector in 25:
			var angle:=TAU*(sector+.37)/25.0;var radial:=Vector3(sin(angle),0,cos(angle))
			for row in 9:
				var centre:=Vector3(0,dimensions.y*(row/8.0-.5)*.97,0)
				var a:=_sample(old,centre+radial*(dimensions.x+.1),centre)
				var b:=_sample(optimized,centre+radial*(dimensions.x+.1),centre)
				assert((a[0]as Vector3).distance_to(b[0])<.00001)
				assert((a[1]as Vector3).distance_to(b[1])<.001,'Interpolated normals changed: %s %s %s delta=%s'%[dimensions,sector,row,(a[1]as Vector3).distance_to(b[1])])
				assert((a[2]as Vector2).distance_to(b[2])<.001,'UV interpolation changed on a straight wall')
				checked+=1
		for side in [-1,1]:
			for sector in 13:
				var angle:=TAU*(sector+.37)/13.0
				for fraction in [.0,.25,.5,.75]:
					var centre:=Vector3(sin(angle)*dimensions.x*fraction,0,cos(angle)*dimensions.x*fraction)
					var a:=_sample(old,centre+Vector3.UP*side*(dimensions.y*.5+.1),centre)
					var b:=_sample(optimized,centre+Vector3.UP*side*(dimensions.y*.5+.1),centre)
					assert((a[0]as Vector3).distance_to(b[0])<.00001 and (a[1]as Vector3).distance_to(b[1])<.001 and (a[2]as Vector2).distance_to(b[2])<.001)
					checked+=1
	print('PASS straight cylinders: ',checked,' surface/normal/UV samples, unchanged bounds/radial caps, two thirds fewer triangles at 12/16/24 radial segments');quit()
func _sample(arrays:Array,start:Vector3,end:Vector3) -> Array:
	var positions:PackedVector3Array=arrays[Mesh.ARRAY_VERTEX];var normals:PackedVector3Array=arrays[Mesh.ARRAY_NORMAL];var uv:PackedVector2Array=arrays[Mesh.ARRAY_TEX_UV];var indices:PackedInt32Array=arrays[Mesh.ARRAY_INDEX]
	# Normalize all three dimensions before the float32 ray/barycentric query.
	# Uniform scaling alone leaves long thin tram rails ill-conditioned.
	var minimum:=positions[0];var maximum:=positions[0]
	for point in positions:minimum=minimum.min(point);maximum=maximum.max(point)
	var scale:=Vector3.ONE*1000.0/(maximum-minimum)
	var nearest:=INF;var result:Array=[]
	for index in range(0,indices.size(),3):
		var a:=positions[indices[index]]*scale;var b:=positions[indices[index+1]]*scale;var c:=positions[indices[index+2]]*scale
		var hit:Variant=Geometry3D.segment_intersects_triangle(start*scale,end*scale,a,b,c)
		if hit==null:continue
		if (start*scale).distance_squared_to(hit)>=nearest:continue
		var v0:=b-a;var v1:=c-a;var v2:Vector3=hit-a
		var denominator:=v0.dot(v0)*v1.dot(v1)-v0.dot(v1)**2
		var weight_b:float=(v1.dot(v1)*v2.dot(v0)-v0.dot(v1)*v2.dot(v1))/denominator
		var weight_c:float=(v0.dot(v0)*v2.dot(v1)-v0.dot(v1)*v2.dot(v0))/denominator
		var weight_a:=1.0-weight_b-weight_c
		nearest=(start*scale).distance_squared_to(hit)
		result=[hit/scale,(normals[indices[index]]*weight_a+normals[indices[index+1]]*weight_b+normals[indices[index+2]]*weight_c).normalized(),uv[indices[index]]*weight_a+uv[indices[index+1]]*weight_b+uv[indices[index+2]]*weight_c]
	assert(not result.is_empty());return result
