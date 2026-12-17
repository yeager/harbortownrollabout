extends SceneTree
const Fixture=preload('res://tools/carrier_cab_review.gd').Fixture
func _initialize() -> void:verify.call_deferred()
func verify() -> void:
	var fixture:=Fixture.new();root.add_child(fixture)
	var builder:=preload('res://environment/work_vehicle_yard.gd').new();builder.city=fixture;fixture.add_child(builder)
	var model:=Node3D.new();fixture.add_child(model);builder.build_vacuum_truck(model)
	var front:=model.get_node('Dished front tank head') as MeshInstance3D
	var rear:=model.get_node('Tank door hinge/Rear tank door') as MeshInstance3D
	assert(front.cast_shadow==GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED)
	assert(rear.cast_shadow==GeometryInstance3D.SHADOW_CASTING_SETTING_ON)
	assert(model.get_node('Vacuum tank inner wall').cast_shadow==GeometryInstance3D.SHADOW_CASTING_SETTING_ON)
	var minimum_dot:=1.0;var report:Array=[]
	for head:MeshInstance3D in [front,rear]:
		var radius:float=head.get_meta('dished_head_radius');var depth:float=head.get_meta('dished_head_depth')
		var bounds:=head.get_aabb()
		assert(absf(bounds.size.x-radius*2)<.00001 and absf(bounds.size.y-radius*2)<.00001)
		assert(absf(bounds.position.z+depth*.5)<.00001 and absf(bounds.end.z-depth*.5)<.00001)
		var faces:=head.mesh.get_faces()
		var triangles:=0
		assert(head.mesh.get_surface_count()==2 and head.get_meta("wall_thickness")>0)
		for part in head.mesh.get_surface_count():
			var arrays:=head.mesh.surface_get_arrays(part);var vertices:PackedVector3Array=arrays[Mesh.ARRAY_VERTEX];var normals:PackedVector3Array=arrays[Mesh.ARRAY_NORMAL];var indices:PackedInt32Array=arrays[Mesh.ARRAY_INDEX]
			triangles+=indices.size()/3
			for index in range(0,indices.size(),3):
				var normal:=-(vertices[indices[index+1]]-vertices[indices[index]]).cross(vertices[indices[index+2]]-vertices[indices[index]]).normalized()
				for corner in 3:
					var dot:=normal.dot(normals[indices[index+corner]]);minimum_dot=minf(minimum_dot,dot);assert(dot>.70,"Head normals oppose the manufactured crown")
			for point in vertices:
				assert(Vector2(point.x,point.y).length()<=radius+.00001 and absf(point.z)<=depth*.5+.00001,"Replacement head exceeds its original envelope")
		var heights:Array[float]=[]
		for fraction in [0.0,.5,.9]:
			var height:=-INF
			for index in range(0,faces.size(),3):
				var hit:Variant=Geometry3D.segment_intersects_triangle(Vector3(radius*fraction,0,depth),Vector3(radius*fraction,0,-depth),faces[index],faces[index+1],faces[index+2])
				if hit!=null:height=maxf(height,hit.z)
			heights.append(height)
		assert(heights[0]>heights[1] and heights[1]>heights[2],'The exterior crown must be dished, not a flat cylinder cap')
		assert(head.mesh.surface_get_material(0)==null)
		assert(not head.mesh.get_meta('head_lods').is_empty())
		report.append({'head':String(head.name),'radius_m':radius,'depth_m':depth,'triangles':triangles,'material_surfaces':head.mesh.get_surface_count(),'sampled_crown_z':heights,'lods':head.mesh.get_meta('head_lods')})
	var front_bounds:=front.transform*front.get_aabb();var cab_end:=-INF
	for part:MeshInstance3D in model.get_node('Glazed cab').find_children('*','MeshInstance3D',true,false):
		var bounds:=part.global_transform*part.get_aabb();cab_end=maxf(cab_end,bounds.end.z)
	assert(front_bounds.position.z>cab_end+.10,'The formed front head intrudes into the retained cab')
	var repeated:=Node3D.new();fixture.add_child(repeated);builder.build_vacuum_truck(repeated)
	assert(repeated.get_node('Dished front tank head').mesh==front.mesh)
	assert(repeated.get_node('Tank door hinge/Rear tank door').mesh==rear.mesh);repeated.free()
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with('--report='):
			var file:=FileAccess.open(arg.trim_prefix('--report='),FileAccess.WRITE);assert(file!=null);file.store_string(JSON.stringify({'heads':report,'cab_gap_m':front_bounds.position.z-cab_end,'minimum_normal_face_dot':minimum_dot},'\t'));file.close()
	model.free()
	for property in builder.get_property_list():
		var value=builder.get(property.name)
		if value is Node and is_instance_valid(value)and value!=builder and value.get_parent()==null:value.free()
	fixture.free();print('PASS vacuum heads: curved crowns, original rear envelope, cab gap and shared LODs; min_normal_face_dot=',minimum_dot);quit()
