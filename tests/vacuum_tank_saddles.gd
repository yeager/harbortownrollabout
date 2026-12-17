extends SceneTree
const Fixture=preload('res://tools/carrier_cab_review.gd').Fixture
const Clearance=preload('res://tests/helpers/tyre_clearance.gd')
func _initialize() -> void:verify.call_deferred()
func verify() -> void:
	var fixture:=Fixture.new();root.add_child(fixture)
	var builder:=preload('res://environment/work_vehicle_yard.gd').new();builder.city=fixture;fixture.add_child(builder)
	var model:=Node3D.new();fixture.add_child(model);builder.build_vacuum_truck(model)
	var saddles:=model.find_children('Curved vacuum tank saddle*','Node3D',true,false)
	assert(saddles.size()==2)
	var report:Array=[];var minimum_dot:=1.0;var wheel_samples:=0
	for saddle:Node3D in saddles:
		assert(saddle.get_child_count()==2,'Only grouped geometry and the hidden actual base datum remain')
		var group:=saddle.get_node('Tank saddle grouped finishes') as MeshInstance3D
		assert(group.mesh.get_surface_count()==3)
		var z:float=saddle.get_meta('station')
		var faces:=group.global_transform*group.mesh.get_faces()
		for surface in group.mesh.get_surface_count():
			var arrays:=group.mesh.surface_get_arrays(surface);var vertices:PackedVector3Array=arrays[Mesh.ARRAY_VERTEX];var normals:PackedVector3Array=arrays[Mesh.ARRAY_NORMAL];var indices:PackedInt32Array=arrays[Mesh.ARRAY_INDEX]
			for index in range(0,indices.size(),3):
				var normal:=-(vertices[indices[index+1]]-vertices[indices[index]]).cross(vertices[indices[index+2]]-vertices[indices[index]]).normalized()
				for corner in 3:
					var dot:=normal.dot(normals[indices[index+corner]]);minimum_dot=minf(minimum_dot,dot);assert(dot>.70,'Saddle normal opposes a plate face')
		# An open hoop has both inner and outer walls, and no opaque disk across its bore.
		for direction in [Vector3.UP,Vector3.DOWN,Vector3.RIGHT,Vector3.LEFT]:
			var origin:=Vector3(0,2.16,z);var nearest:=INF
			for index in range(0,faces.size(),3):
				var hit:Variant=Geometry3D.segment_intersects_triangle(origin,origin+direction*1.2,faces[index],faces[index+1],faces[index+2])
				if hit!=null:nearest=minf(nearest,origin.distance_to(hit))
			assert(absf(nearest-1.010)<.0001,'Hoop bore radius must stay open')
		for x in [-.60,0.0,.60]:
			# Test saddle contours away from the narrow central hoop: no block cuts into the tank.
			var origin:=Vector3(x,2.16,z+.09);var nearest:=INF
			for index in range(0,faces.size(),3):
				var hit:Variant=Geometry3D.segment_intersects_triangle(origin,origin+Vector3.DOWN*1.3,faces[index],faces[index+1],faces[index+2])
				if hit!=null:nearest=minf(nearest,origin.distance_to(hit))
			assert(nearest>sqrt(1.010*1.010-x*x),'Cradle intrudes into the retained tank volume')
		for wheel:Node3D in model.find_children('Wheel','Node3D',true,false):
			if not wheel.is_in_group('yard_wheels'):continue
			var tire:=wheel.get_node('Tire') as MeshInstance3D;var axle:=wheel.get_parent() as Node3D;var steering:=axle.get_parent() as Node3D
			var steer:=String(steering.name).begins_with('Front steering knuckle')
			for angle in (range(-33,34,3)if steer else [0]):
				if steer:steering.rotation_degrees.y=angle
				var inverse:=tire.global_transform.affine_inverse()
				for index in range(0,faces.size(),3):
					assert(not Clearance.intersects(PackedVector3Array([inverse*faces[index],inverse*faces[index+1],inverse*faces[index+2]]),.5,.135,.01),'Saddle clips a tyre')
				wheel_samples+=1
			if steer:steering.rotation.y=0
		report.append({'station':z,'base_bottom':(group.transform*group.get_aabb()).position.y,'surfaces':3,'lods':group.mesh.get_meta('fixed_vehicle_lods')})
	var repeated:=Node3D.new();fixture.add_child(repeated);builder.build_vacuum_truck(repeated)
	var duplicates:=repeated.find_children('Curved vacuum tank saddle*','Node3D',true,false)
	for index in 2:assert(duplicates[index].get_node('Tank saddle grouped finishes').mesh==saddles[index].get_node('Tank saddle grouped finishes').mesh)
	repeated.free()
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with('--report='):
			var file:=FileAccess.open(arg.trim_prefix('--report='),FileAccess.WRITE);assert(file!=null);file.store_string(JSON.stringify({'saddles':report,'tyre_poses':wheel_samples,'minimum_normal_face_dot':minimum_dot},'\t'));file.close()
	model.free()
	for property in builder.get_property_list():
		var value=builder.get(property.name)
		if value is Node and is_instance_valid(value)and value!=builder and value.get_parent()==null:value.free()
	fixture.free();print('PASS vacuum saddles: open hoops, curved contact, retained base seats, shared LODs, tyre poses=',wheel_samples,' min_normal_face_dot=',minimum_dot);quit()
