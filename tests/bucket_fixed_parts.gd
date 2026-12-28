extends SceneTree
const Fixture=preload('res://tools/carrier_cab_review.gd').Fixture
func _initialize() -> void:verify.call_deferred()
func verify() -> void:
	var fixture:=Fixture.new();root.add_child(fixture)
	var builder:=preload('res://environment/work_vehicle_yard.gd').new();builder.city=fixture;fixture.add_child(builder)
	var model:=Node3D.new();fixture.add_child(model);builder.build_lift_truck(model)
	for label in ['Carrier fixed cab and running gear','Carrier fixed cockpit trim']:
		var group:=model.get_node(label) as MeshInstance3D
		assert(group.layers==1 and group.mesh.has_meta('native_group_lods'))
		assert(group.get_meta('source_surfaces_replaced')>20)
		var count:=0
		for surface in group.mesh.get_meta('native_group_lods'):count+=surface['lods'].size()
		assert(count>0)
	var lockers := model.get_node("Utility lockers/Locker panels and hardware") as MeshInstance3D
	assert(lockers.get_meta("fixed_source_meshes") == 68 and lockers.mesh.get_surface_count() == 5)
	var paint := model.get_node("Lift turret/Lift boom/Outer boom").material_override as StandardMaterial3D
	var pipes := model.get_node("Lift turret/Lift boom/Boom plumbing") as MeshInstance3D
	assert(pipes.get_meta("fixed_source_meshes") == 22 and pipes.mesh.get_surface_count() == 3)
	assert(pipes.layers == 1 and pipes.mesh.has_meta("native_group_lods"))
	var rails := model.get_node("Lift turret/Lift boom/Lift extension/Work basket/Basket rails and treads") as MeshInstance3D
	assert(rails.get_meta("fixed_source_meshes") == 21 and rails.mesh.get_surface_count() == 2)
	assert(rails.layers == 1 and rails.transform == Transform3D.IDENTITY)
	assert(pipes.get_aabb().end.z < 3.41, "Feed lines must clear the extension collar")
	assert(pipes.get_aabb().size.x > .56, "Both return elbows must project outside the boom")
	assert(paint.detail_enabled and paint.detail_normal and paint.roughness_texture)
	assert(model.find_children("Basket diagonal brace*", "MeshInstance3D", true, false).size() == 2)
	var protected_meshes:=0
	for part:MeshInstance3D in model.find_children('*','MeshInstance3D',true,false):
		var moving:=false;var cursor:Node=part
		while cursor!=model:
			var label:=String(cursor.name)
			if cursor.has_meta('moving_instrument') or label=='Work truck steering wheel' or label=='Lift turret' or label.begins_with('Front steering knuckle') or label.begins_with('Wheel axle') or label.begins_with('Outrigger'):moving=true
			cursor=cursor.get_parent()
		var label:=String(part.name)
		var optical:=label.begins_with('Mirror glass') or label.begins_with('Headlamp projector') or label.begins_with('Front amber indicator') or label.begins_with('Clear headlamp cover')
		if moving or optical:
			assert(part.layers==1,'A moving or illuminated part was absorbed into a fixed assembly')
			protected_meshes+=1
	assert(protected_meshes>80)
	print('PASS bucket fixed LODs and ',protected_meshes,' separate moving/optical meshes')
	model.free()
	for property in builder.get_property_list():
		var value=builder.get(property.name)
		if value is Node and is_instance_valid(value) and value!=builder and value.get_parent()==null:value.free()
	fixture.free();quit()
