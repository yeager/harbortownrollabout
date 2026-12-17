extends SceneTree
const Fixture=preload('res://tools/carrier_cab_review.gd').Fixture
const Clearance=preload('res://tests/helpers/tyre_clearance.gd')
func _initialize() -> void:run.call_deferred()
func run() -> void:
	var fixture:=Fixture.new();root.add_child(fixture)
	var builder:=preload('res://environment/work_vehicle_yard.gd').new();builder.city=fixture;fixture.add_child(builder)
	var model:=Node3D.new();fixture.add_child(model);builder.build_timber_truck(model)
	var surfaces:Array=[]
	for part:MeshInstance3D in model.get_node('Glazed cab').find_children('*','MeshInstance3D',true,false):
		if not part.is_visible_in_tree():continue
		surfaces.append([part.name,part.global_transform*part.mesh.get_faces()])
	var poses:=0
	for wheel:Node3D in model.find_children('Wheel','Node3D',true,false):
		if not wheel.is_in_group('yard_wheels'):continue
		var tire:=wheel.get_node('Tire') as MeshInstance3D
		var steering:=wheel.get_parent().get_parent() as Node3D
		var steer:=String(steering.name).begins_with('Front steering knuckle')
		for angle in (range(-33,34,3) if steer else [0]):
			if steer:steering.rotation_degrees.y=angle
			var inverse:=tire.global_transform.affine_inverse()
			for surface in surfaces:
				var points:PackedVector3Array=surface[1]
				for i in range(0,points.size(),3):
					var triangle:=PackedVector3Array([inverse*points[i],inverse*points[i+1],inverse*points[i+2]])
					assert(not Clearance.intersects(triangle,.5,.135,.002),'Cab/tyre contact: %s %s'%[surface[0],angle])
			poses+=1
		if steer:steering.rotation.y=0
	print('PASS timber cab tyre clearance ',poses,' wheel poses')
	fixture.free();quit()
