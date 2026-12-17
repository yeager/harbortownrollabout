extends SceneTree
const Fixture=preload('res://tools/carrier_cab_review.gd').Fixture
const Clearance=preload('res://tests/helpers/tyre_clearance.gd')
func _initialize() -> void:verify.call_deferred()
func verify() -> void:
	var fixture:=Fixture.new();root.add_child(fixture)
	var builder:=preload('res://environment/work_vehicle_yard.gd').new();builder.city=fixture;fixture.add_child(builder)
	var model:=Node3D.new();fixture.add_child(model);builder.build_vacuum_truck(model)
	var lockers:=model.get_node('Supported vacuum equipment lockers') as Node3D
	assert(lockers.get_child_count()==1,'Fixed cabinet construction parts must leave the culler')
	var grouped:=lockers.get_node('Vacuum cabinet grouped finishes') as MeshInstance3D
	assert(grouped.mesh.get_surface_count()==3)
	var faces:=grouped.global_transform*grouped.mesh.get_faces()
	var tank:=model.get_node('Vacuum tank') as MeshInstance3D
	var tank_mesh:=tank.mesh as CylinderMesh
	assert(tank_mesh!=null)
	for index in range(0,faces.size(),3):
		var points:=PackedVector3Array()
		for corner in 3:
			var p:=faces[index+corner]-tank.position
			points.append(Vector3(p.x,p.z,p.y))
		assert(not Clearance.intersects(points,tank_mesh.top_radius,tank_mesh.height*.5,.005),'A cabinet or mounting bracket intrudes into the retained vacuum tank')
	# Check the actual wing radius/width envelope as well as the smaller tyres.
	for z in [1.25,2.55]:
		for side in [-1,1]:
			for index in range(0,faces.size(),3):
				var points:=PackedVector3Array()
				for corner in 3:
					var p:=faces[index+corner];points.append(Vector3(p.y-.5,p.x-side*.97,p.z-z))
				assert(not Clearance.intersects(points,.546,.184,.01),'Cabinet clips the moulded rear wing envelope')
	var poses:=0
	for wheel:Node3D in model.find_children('Wheel','Node3D',true,false):
		if not wheel.is_in_group('yard_wheels'):continue
		var tire:=wheel.get_node('Tire') as MeshInstance3D;var axle:=wheel.get_parent() as Node3D;var steering:=axle.get_parent() as Node3D
		var steer:=String(steering.name).begins_with('Front steering knuckle')
		for angle in (range(-33,34,3)if steer else [0]):
			if steer:steering.rotation_degrees.y=angle
			var inverse:=tire.global_transform.affine_inverse()
			for index in range(0,faces.size(),3):
				assert(not Clearance.intersects(PackedVector3Array([inverse*faces[index],inverse*faces[index+1],inverse*faces[index+2]]),.5,.135,.01),'Cabinet or bracket clips a tyre')
			poses+=1
		if steer:steering.rotation.y=0
	var repeated:=Node3D.new();fixture.add_child(repeated);builder.build_vacuum_truck(repeated)
	assert(repeated.get_node('Supported vacuum equipment lockers/Vacuum cabinet grouped finishes').mesh==grouped.mesh)
	repeated.free()
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with('--report='):
			var file:=FileAccess.open(arg.trim_prefix('--report='),FileAccess.WRITE);assert(file!=null);file.store_string(JSON.stringify({'tyre_poses':poses,'wing_envelope_cases':4,'tank_clearance_m':.005,'render_surfaces':3,'lods':grouped.mesh.get_meta('fixed_vehicle_lods')},'\t'));file.close()
	model.free()
	for property in builder.get_property_list():
		var value=builder.get(property.name)
		if value is Node and is_instance_valid(value)and value!=builder and value.get_parent()==null:value.free()
	fixture.free();print('PASS vacuum cabinets clear tank and rear wings; tyre poses=',poses);quit()
