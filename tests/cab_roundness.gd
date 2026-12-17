extends SceneTree
const Fixture=preload('res://tools/carrier_cab_review.gd').Fixture
func _initialize() -> void:run.call_deferred()
func run() -> void:
	var baseline:='';var output:=''
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with('--baseline='):baseline=arg.trim_prefix('--baseline=')
		if arg.begins_with('--output='):output=arg.trim_prefix('--output=')
	assert(baseline.is_absolute_path() and output.is_absolute_path())
	var fixture:=Fixture.new();root.add_child(fixture)
	var original=load(baseline).new();original.city=fixture;fixture.add_child(original)
	var changed=preload('res://environment/work_vehicle_yard.gd').new();changed.city=fixture;fixture.add_child(changed)
	var before:=Node3D.new();fixture.add_child(before);original.build_timber_truck(before)
	var after:=Node3D.new();fixture.add_child(after);changed.build_timber_truck(after)
	var prefixes:=['Roof cap','Lower front cab panel','Lower door panel','Formed windscreen pillar','Lift windscreen','Lift bonded','Lift cab side window','Upper side glass sash','Inner window sill','Pillar lower transition','Cab windshield cowl','Cab pillar trim']
	var verified:=0;var adjusted:=0;var cab_copy:=Node3D.new();fixture.add_child(cab_copy)
	for part:MeshInstance3D in before.find_children('*','MeshInstance3D',true,false):
		var path:=before.get_path_to(part)
		var chain:Array[int]=[];var ancestor:Node=part
		while ancestor!=before:
			chain.push_front(ancestor.get_index());ancestor=ancestor.get_parent()
		var counterpart:Node=after
		for index in chain:counterpart=counterpart.get_child(index)
		var current:=counterpart as MeshInstance3D
		assert(current!=null and current.transform==part.transform,'Keep mechanical/seat/pivot placements')
		var is_changed:bool=String(path).begins_with('Glazed cab/') and prefixes.any(func(prefix:String):return String(part.name).begins_with(prefix))
		if is_changed:
			adjusted+=1
			var copy:=current.duplicate() as MeshInstance3D;cab_copy.add_child(copy);copy.global_transform=current.global_transform;copy.layers=1;copy.show()
			for surface in current.mesh.get_surface_count():
				var arrays:=current.mesh.surface_get_arrays(surface)
				for normal:Vector3 in arrays[Mesh.ARRAY_NORMAL]:assert(normal.is_finite() and absf(normal.length()-1)<.001)
			for point:Vector3 in current.mesh.get_faces():assert(point.is_finite())
		elif not String(path).begins_with('Carrier fixed cab and running gear') and not String(path).begins_with('Amber warning beacon'):
			assert(part.mesh.get_surface_count()==current.mesh.get_surface_count())
			for surface in part.mesh.get_surface_count():
				assert(var_to_bytes(part.mesh.surface_get_arrays(surface))==var_to_bytes(current.mesh.surface_get_arrays(surface)),'Unexpected geometry change: '+str(path))
			verified+=1
	assert(adjusted>=15 and verified>100,str([adjusted,verified]))
	var doc:=GLTFDocument.new();var state:=GLTFState.new();assert(doc.append_from_scene(cab_copy,state)==OK);assert(doc.write_to_filesystem(state,output)==OK)
	print('PASS timber cab finite normals, transforms, unchanged geometry=',verified,' adjusted=',adjusted)
	fixture.free();quit()
