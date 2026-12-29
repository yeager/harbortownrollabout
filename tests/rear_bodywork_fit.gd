extends SceneTree
const Fixture=preload('res://tools/carrier_cab_review.gd').Fixture
const Clearance=preload('res://tests/helpers/tyre_clearance.gd')
func _initialize() -> void:verify.call_deferred()
func verify() -> void:
	var fixture:=Fixture.new();root.add_child(fixture)
	var poses:=0;var report:Array=[];var minimum_dot:=1.0
	for variant in [['timber','build_timber_truck',4],['vacuum','build_vacuum_truck',4],['pump','build_pump_truck',4],['marking','build_marking_truck',4],['bucket','build_lift_truck',2]]:
		var builder:=preload('res://environment/work_vehicle_yard.gd').new();builder.city=fixture;fixture.add_child(builder)
		var model:=Node3D.new();fixture.add_child(model);builder.call(variant[1],model)
		var bodywork:=model.get_node('Supported rear wheel bodywork') as Node3D
		assert(bodywork.get_meta('guard_count')==variant[2] and bodywork.get_meta('flap_count')==2)
		assert(bodywork.get_child_count()==1,'Fixed construction parts must leave the render culler')
		var grouped:=bodywork.get_node('Rear bodywork grouped finishes') as MeshInstance3D
		if variant[0] in ["timber", "bucket", "pump"]:
			var rear_limit := (grouped.global_transform * grouped.get_aabb()).end.z
			var rear_count := 0
			for support in model.find_children("Outrigger *", "Node3D", false, false):
				if not support.has_node("Jack pad") or support.position.z < 0:
					continue
				rear_count += 1
				var pad := support.get_node("Jack pad") as MeshInstance3D
				var bounds := pad.global_transform * pad.get_aabb()
				assert(bounds.position.z > rear_limit)
				assert(bounds.position.y > .22 and absf(support.position.x) < 1.13)
			assert(rear_count == 2)
		if variant[0] == "timber":
			var crane := preload("res://environment/timber_crane.gd").new(model)
			for deployed in [true, false]:
				crane.set_active(deployed)
				for support in crane.supports:
					var pad := support.get_node("Jack pad") as MeshInstance3D
					var bounds := pad.global_transform * pad.get_aabb()
					assert(bounds.position.z > (grouped.global_transform * grouped.get_aabb()).end.z)
					assert(is_equal_approx(bounds.position.y, 0.0 if deployed else .23))
					assert(is_equal_approx(absf(support.position.x), 1.47 if deployed else 1.12))
		assert(grouped.mesh.get_surface_count()==3)
		var surfaces:=grouped.global_transform*grouped.mesh.get_faces()
		for surface in grouped.mesh.get_surface_count():
			var arrays:=grouped.mesh.surface_get_arrays(surface)
			var vertices:PackedVector3Array=arrays[Mesh.ARRAY_VERTEX];var normals:PackedVector3Array=arrays[Mesh.ARRAY_NORMAL];var indices:PackedInt32Array=arrays[Mesh.ARRAY_INDEX]
			for index in range(0,indices.size(),3):
				var a:=vertices[indices[index]];var b:=vertices[indices[index+1]];var c:=vertices[indices[index+2]]
				var normal:=-(b-a).cross(c-a).normalized()
				for corner in 3:
					var dot:=normals[indices[index+corner]].dot(normal);minimum_dot=minf(minimum_dot,dot)
					assert(dot>.7,'Rear bodywork normal opposes a manufactured face')
		for wheel:Node3D in model.find_children('Wheel','Node3D',true,false):
			if not wheel.is_in_group('yard_wheels'):continue
			var tire:=wheel.get_node('Tire') as MeshInstance3D;var axle:=wheel.get_parent() as Node3D;var steering:=axle.get_parent() as Node3D
			var steer:=String(steering.name).begins_with('Front steering knuckle')
			for angle in (range(-33,34,3)if steer else [0]):
				if steer:steering.rotation_degrees.y=angle
				var inverse:=tire.global_transform.affine_inverse()
				for index in range(0,surfaces.size(),3):
					var triangle:=PackedVector3Array([inverse*surfaces[index],inverse*surfaces[index+1],inverse*surfaces[index+2]])
					assert(not Clearance.intersects(triangle,.5,.135,.01),'Rear bodywork clips a tyre: %s %s angle %s'%[variant[0],steering.name,angle])
				poses+=1
			if steer:steering.rotation.y=0
			else:
				var center:=model.to_local(tire.global_position);var nearest:=INF
				for index in range(0,surfaces.size(),3):
					var point:Variant=Geometry3D.segment_intersects_triangle(center,center+Vector3.UP*.65,surfaces[index],surfaces[index+1],surfaces[index+2])
					if point!=null:nearest=minf(nearest,point.y-center.y)
				assert(absf(nearest-.534)<.0001,'The inner crown must retain static tyre clearance')
		var repeated:=Node3D.new();fixture.add_child(repeated);builder.call(variant[1],repeated)
		assert(repeated.get_node('Supported rear wheel bodywork/Rear bodywork grouped finishes').mesh==grouped.mesh)
		repeated.free()
		report.append({'vehicle':variant[0],'guards':variant[2],'flaps':2,'render_mesh_nodes':1,'render_surfaces':3,'lods':grouped.mesh.get_meta('fixed_vehicle_lods')})
		print('PASS rear bodywork ',variant[0],': closed crown, static tyre clearance and shared grouped resources')
		model.free()
		for property in builder.get_property_list():
			var value=builder.get(property.name)
			if value is Node and is_instance_valid(value)and value!=builder and value.get_parent()==null:value.free()
		builder.free()
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with('--report='):
			var file:=FileAccess.open(arg.trim_prefix('--report='),FileAccess.WRITE);assert(file!=null)
			file.store_string(JSON.stringify({'vehicles':report,'tyre_poses':poses,'minimum_normal_face_dot':minimum_dot},'\t'));file.close()
	fixture.free();print('REAR_BODYWORK poses=',poses,' min_normal_face_dot=',minimum_dot);quit()
