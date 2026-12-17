extends SceneTree
const Fixture=preload('res://tools/carrier_cab_review.gd').Fixture
const Clearance=preload('res://tests/helpers/tyre_clearance.gd')
const Frame=preload('res://vehicles/formed_work_frame.gd')
func _initialize() -> void:verify.call_deferred()
func verify() -> void:
	var fixture:=Fixture.new();root.add_child(fixture)
	var poses:=0;var supports:=0;var minimum_normal_dot:=1.0
	var report:Array=[]
	for variant in [['timber','build_timber_truck'],['vacuum','build_vacuum_truck'],['pump','build_pump_truck'],['marking','build_marking_truck'],['bucket','build_lift_truck']]:
		var builder:=preload('res://environment/work_vehicle_yard.gd').new();builder.city=fixture;fixture.add_child(builder)
		var model:=Node3D.new();fixture.add_child(model);builder.call(variant[1],model)
		var frame:=model.find_child('Formed commercial frame',true,false) as Node3D
		assert(frame!=null and absf(float(frame.get_meta('outside_width'))-.85)<.00001)
		assert(absf(float(frame.get_meta('profile_height'))-.27)<.00001)
		var surfaces:Array=[]
		for scope:Node3D in [frame]+model.find_children('Supported body subframe*','Node3D',true,false):
			for part:MeshInstance3D in scope.find_children('*','MeshInstance3D',true,false):
				if part.layers!=0 and part.is_visible_in_tree():surfaces.append([part.name,part.global_transform*part.mesh.get_faces()])
		for scope:Node3D in [frame]+model.find_children('Supported body subframe*','Node3D',true,false):
			for part:MeshInstance3D in scope.find_children('*','MeshInstance3D',true,false):
				if part.layers==0:continue
				for surface in part.mesh.get_surface_count():
					var arrays:=part.mesh.surface_get_arrays(surface)
					var vertices:PackedVector3Array=arrays[Mesh.ARRAY_VERTEX]
					var normals:PackedVector3Array=arrays[Mesh.ARRAY_NORMAL]
					var indices:PackedInt32Array=arrays[Mesh.ARRAY_INDEX]
					for index in range(0,indices.size(),3):
						var a:=vertices[indices[index]];var b:=vertices[indices[index+1]];var c:=vertices[indices[index+2]]
						var normal:=-(b-a).cross(c-a).normalized()
						for corner in 3:
							var shading:=normals[indices[index+corner]]
							assert(absf(shading.length()-1)<.0001)
							minimum_normal_dot=minf(minimum_normal_dot,shading.dot(normal))
							assert(shading.dot(normal)>.7,'Frame normal: %s surface=%s triangle=%s dot=%s shading=%s face=%s points=%s'%[part.name,surface,index/3,shading.dot(normal),shading,normal,[a,b,c]])
		for side in [-1,1]:
			var rail:=frame.find_child('Chassis rail %s'%side,true,false) as MeshInstance3D
			assert(rail!=null)
			var points:=rail.global_transform*rail.mesh.get_faces()
			var nearest:=INF
			for index in range(0,points.size(),3):
				var point:Variant=Geometry3D.segment_intersects_triangle(Vector3(side*.37,.71,0),Vector3(side*.45,.71,0),points[index],points[index+1],points[index+2])
				if point!=null:
					nearest=minf(nearest,absf(point.x))
			assert(absf(nearest-.4155)<.0001,'Cavity must reach the inner web, not a solid block')
			for index in range(0,points.size(),3):
				assert(Geometry3D.segment_intersects_triangle(Vector3(side*.37,.71,0),Vector3(side*.30,.71,0),points[index],points[index+1],points[index+2])==null,'Channel opens inboard')
		for support:Node3D in model.find_children('Supported body subframe*','Node3D',true,false):
			var deck_name:=String(support.get_meta('body_node'))
			var deck:=model.get_node(deck_name) as MeshInstance3D
			var bottom:float=(deck.transform*deck.get_aabb()).position.y
			var grouped:=support.get_node('Body support grouped steel') as MeshInstance3D
			var bounds:=grouped.transform*grouped.get_aabb()
			assert(absf(bounds.position.y-.844)<.0001 and absf(bounds.end.y-bottom-.002)<.0001,'Subframe must seat on frame and body floor')
			supports+=2
		for wheel:Node3D in model.find_children('Wheel','Node3D',true,false):
			if not wheel.is_in_group('yard_wheels'):continue
			var tire:=wheel.get_node('Tire') as MeshInstance3D
			var axle:=wheel.get_parent() as Node3D
			var steering:=axle.get_parent() as Node3D
			var steer:=String(steering.name).begins_with('Front steering knuckle')
			for angle in (range(-33,34,3) if steer else [0]):
				if steer:steering.rotation_degrees.y=angle
				var inverse:=tire.global_transform.affine_inverse()
				for surface in surfaces:
					var points:PackedVector3Array=surface[1]
					for index in range(0,points.size(),3):
						var triangle:=PackedVector3Array([inverse*points[index],inverse*points[index+1],inverse*points[index+2]])
						assert(not Clearance.intersects(triangle,.5,.135,.002),'New frame clips tyre: %s %s angle %s part %s'%[variant[0],steering.name,angle,surface[0]])
				poses+=1
			if steer:steering.rotation.y=0
		var grouped:=frame.get_node('Formed frame grouped steel') as MeshInstance3D
		assert(frame.find_children('*','MeshInstance3D',true,false).size()==3,'Keep only the grouped mesh and two inspection rails')
		var lods:Array=grouped.mesh.get_meta('fixed_vehicle_lods')
		assert(lods.size()==2)
		for surface in lods:assert(not surface.lods.is_empty(),'Detailed frame surfaces need distance LODs')
		var repeated:=Node3D.new();fixture.add_child(repeated);builder.call(variant[1],repeated)
		var cached:=repeated.find_child('Formed commercial frame',true,false).get_node('Formed frame grouped steel') as MeshInstance3D
		assert(cached.mesh==grouped.mesh,'Repeated trucks must share cached grouped LOD resources')
		repeated.free()
		report.append({'vehicle':variant[0],'frame_mesh_nodes':3,'frame_surfaces':2,'lods':lods,'cached_mesh_shared':true})
		print('PASS formed frame ',variant[0],': channel cavity, body seats and all wheel clearances')
		model.free()
		for property in builder.get_property_list():
			var value=builder.get(property.name)
			if value is Node and is_instance_valid(value) and value!=builder and value.get_parent()==null:value.free()
		builder.free()
	for mesh:ArrayMesh in Frame.channel_meshes.values():assert(mesh.surface_get_material(0)==null,'Cached geometry must stay independent of instance finishes')
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with('--report='):
			var file:=FileAccess.open(arg.trim_prefix('--report='),FileAccess.WRITE);assert(file!=null)
			file.store_string(JSON.stringify({'vehicles':report,'wheel_poses':poses,'supported_channels':supports,'minimum_normal_face_dot':minimum_normal_dot},'\t'));file.close()
	fixture.free();print('FRAME_FIT poses=',poses,' supported_channels=',supports,' min_normal_face_dot=',minimum_normal_dot);quit()
