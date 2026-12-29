extends SceneTree
const Clearance=preload('res://tests/helpers/tyre_clearance.gd')
const Fixture=preload('res://tools/carrier_cab_review.gd').Fixture
func _initialize() -> void:verify.call_deferred()
func verify() -> void:
	var builder_path:='res://environment/work_vehicle_yard.gd'
	var output:=''
	var allow:=false
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with('--builder='):builder_path=arg.trim_prefix('--builder=')
		if arg.begins_with('--output='):output=arg.trim_prefix('--output=')
		if arg=='--allow-intersections':allow=true
	var fixture:=Fixture.new();root.add_child(fixture)
	var results: Array=[]
	for variant in [['timber',[-3.05,1.57,2.77],4.22],['vacuum',[-3.08,1.25,2.55],4.36],
		['pump',[-3.1,-.72,1.62,2.85],4.45],['marking',[-3.07,1.53,2.65],3.87]]:
		var builder=load(builder_path).new();builder.city=fixture;fixture.add_child(builder)
		var model:=Node3D.new();fixture.add_child(model)
		var axles:Array[float]=[]
		for axle in variant[1]:axles.append(float(axle))
		if variant[0] == "marking" and builder.has_method("_build_marking_carrier"):
			builder._build_marking_carrier(model)
		else:
			builder._carrier(model,Color('#406b87'),axles,float(variant[2]),true,2 if variant[0]=='pump' else 1)
		builder._build_work_truck_cockpit(model)
		var surfaces:Array=[]
		var cab:=model.get_node('Glazed cab')
		for panel:MeshInstance3D in cab.find_children('*','MeshInstance3D',true,false):
			if panel.visible:surfaces.append([panel.name,panel.global_transform*panel.mesh.get_faces()])
		for scope:Node3D in model.find_children('Lift entry steps*','Node3D',false,false)+model.find_children('Container front bumper','Node3D',false,false):
			for panel:MeshInstance3D in scope.find_children('*','MeshInstance3D',true,false):
				surfaces.append([panel.name,panel.global_transform*panel.mesh.get_faces()])
		# The old entry slabs are included in the before-geometry comparison.
		for panel:MeshInstance3D in model.find_children('Entry step*','MeshInstance3D',false,false):
			surfaces.append([panel.name,panel.global_transform*panel.mesh.get_faces()])
		for knuckle:Node3D in model.find_children('Front steering knuckle*','Node3D',false,false):
			if absf(knuckle.position.z-axles[0])>.01:continue
			var tire:=knuckle.find_child('Tire',true,false) as MeshInstance3D
			assert(tire!=null)
			for angle in range(-33,34,3):
				knuckle.rotation_degrees.y=angle
				var inverse:=tire.global_transform.affine_inverse()
				var hits:={}
				for surface in surfaces:
					var vertices:PackedVector3Array=surface[1]
					for index in range(0,vertices.size(),3):
						var triangle:=PackedVector3Array([inverse*vertices[index],inverse*vertices[index+1],inverse*vertices[index+2]])
						if Clearance.intersects(triangle,.5,.135):hits[surface[0]]=true;break
				results.append({'vehicle':variant[0],'side':signf(knuckle.position.x),'angle_deg':angle,'intersections':hits.keys()})
			knuckle.rotation.y=0
		model.free()
		for property in builder.get_property_list():
			var value=builder.get(property.name)
			if value is Node and is_instance_valid(value) and value!=builder and value.get_parent()==null:value.free()
		builder.free()
	fixture.free()
	if not output.is_empty():
		var file:=FileAccess.open(output,FileAccess.WRITE);assert(file!=null);file.store_string(JSON.stringify(results,'\t'));file.close()
	var blocked:=results.filter(func(row):return not row.intersections.is_empty())
	print('CARRIER_CLEARANCE poses=',results.size(),' blocked=',blocked.size())
	if not blocked.is_empty():print('CARRIER_FIRST_CLASH ',blocked[0])
	assert(allow or blocked.is_empty(),'Cab or entry clips a steered front tyre')
	quit()
