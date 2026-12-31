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
	var rack := model.get_node("Stowed suction pipes and side guards") as MeshInstance3D
	assert(rack.mesh.get_surface_count() == 3)
	faces.append_array(rack.global_transform * rack.mesh.get_faces())
	var door := model.get_node("Tank door hinge")
	assert(door.get_node("Door bolt circle").get_meta("fixed_source_meshes") == 12)
	assert(door.get_node("Hose reel spindle/Jetting hose coil").get_meta("fixed_source_meshes") == 8)
	assert(model.get_node("Suction boom pivot/Suction hose drop/Suction hose ribs").get_meta("fixed_source_meshes") == 12)
	var drop := model.get_node("Suction boom pivot/Suction hose drop") as Node3D
	var coupling := drop.get_node("Suction coupling") as MeshInstance3D
	for step in range(101):
		var lowered := step / 100.0
		builder.pose_vacuum_hose(drop, lowered)
		var bounds := coupling.global_transform * coupling.get_aabb()
		assert(bounds.size.is_equal_approx(Vector3(.278, .22, .278)))
		assert(is_equal_approx(bounds.position.y, lerpf(1.75, .025, lowered)))
	builder.pose_vacuum_hose(drop, 0.0)
	assert(coupling.scale.is_equal_approx(Vector3.ONE) and drop.scale.is_equal_approx(Vector3.ONE))
	var enamel := model.get_node("Vacuum tank").material_override as StandardMaterial3D
	assert(not enamel.clearcoat_enabled and is_equal_approx(enamel.roughness, .54))
	assert(enamel.albedo_color.is_equal_approx(Color("#557583")))
	assert(enamel == door.get_node("Rear tank door").get_surface_override_material(1))
	assert(enamel == model.get_node("Dished front tank head").get_surface_override_material(1))
	var tank:=model.get_node('Vacuum tank') as MeshInstance3D
	var tank_mesh:=tank.mesh as CylinderMesh
	assert(tank_mesh!=null)
	for index in range(0,faces.size(),3):
		var points:=PackedVector3Array()
		for corner in 3:
			var p:=faces[index+corner]-tank.position
			points.append(Vector3(p.x,p.z,p.y))
		assert(not Clearance.intersects(points,tank_mesh.top_radius,tank_mesh.height*.5,.005),'Body equipment intrudes into the retained vacuum tank')
	# Check the actual wing radius/width envelope as well as the smaller tyres.
	for z in [1.25,2.55]:
		for side in [-1,1]:
			for index in range(0,faces.size(),3):
				var points:=PackedVector3Array()
				for corner in 3:
					var p:=faces[index+corner];points.append(Vector3(p.y-.5,p.x-side*.97,p.z-z))
				assert(not Clearance.intersects(points,.546,.184,.01),'Body equipment clips the moulded rear wing envelope')
	var poses:=0
	for wheel:Node3D in model.find_children('Wheel','Node3D',true,false):
		if not wheel.is_in_group('yard_wheels'):continue
		var tire:=wheel.get_node('Tire') as MeshInstance3D;var axle:=wheel.get_parent() as Node3D;var steering:=axle.get_parent() as Node3D
		var steer:=String(steering.name).begins_with('Front steering knuckle')
		for angle in (range(-33,34,3)if steer else [0]):
			if steer:steering.rotation_degrees.y=angle
			var inverse:=tire.global_transform.affine_inverse()
			for index in range(0,faces.size(),3):
				assert(not Clearance.intersects(PackedVector3Array([inverse*faces[index],inverse*faces[index+1],inverse*faces[index+2]]),.5,.135,.01),'Body equipment clips a tyre')
			poses+=1
		if steer:steering.rotation.y=0
	var repeated:=Node3D.new();fixture.add_child(repeated);builder.build_vacuum_truck(repeated)
	var repeated_door := repeated.get_node("Tank door hinge")
	assert(repeated_door.get_child_count() == door.get_child_count())
	assert(repeated_door.has_node("Door hinge barrel") and repeated_door.has_node("Latch handle"))
	assert(repeated.get_node("Stowed suction pipes and side guards").mesh == rack.mesh)
	assert(repeated.get_node('Supported vacuum equipment lockers/Vacuum cabinet grouped finishes').mesh==grouped.mesh)
	repeated.free()
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with('--report='):
			var file:=FileAccess.open(arg.trim_prefix('--report='),FileAccess.WRITE);assert(file!=null);file.store_string(JSON.stringify({'tyre_poses':poses,'wing_envelope_cases':4,'tank_clearance_m':.005,'render_surfaces':3,'lods':grouped.mesh.get_meta('fixed_vehicle_lods')},'\t'));file.close()
	model.free()
	for property in builder.get_property_list():
		var value=builder.get(property.name)
		if value is Node and is_instance_valid(value)and value!=builder and value.get_parent()==null:value.free()
	fixture.free();print('PASS vacuum cabinets, guards and pipe rack clear tank and rear wings; tyre poses=',poses);quit()
