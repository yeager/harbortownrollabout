extends SceneTree
const Fixture=preload('res://tools/carrier_cab_review.gd').Fixture
func _initialize() -> void:verify.call_deferred()
func verify() -> void:
	var fixture:=Fixture.new();root.add_child(fixture)
	var builder:=preload('res://environment/container_truck_model.gd').new();builder.city=fixture;fixture.add_child(builder)
	var model:=Node3D.new();fixture.add_child(model);builder.build_container_truck(model)
	for label in ['Carrier fixed cab and running gear','Carrier fixed cockpit trim']:
		var group:=model.get_node(label) as MeshInstance3D
		assert(group.layers==1 and group.mesh.has_meta('native_group_lods'))
		assert(group.get_meta('source_surfaces_replaced')>20)
		var levels:=0
		for surface in group.mesh.get_meta('native_group_lods'):levels+=surface['lods'].size()
		assert(levels>0)
	var protected_meshes:=0
	for part:MeshInstance3D in model.find_children('*','MeshInstance3D',true,false):
		var separate:=false;var cursor:Node=part
		while cursor!=model:
			var label:=String(cursor.name)
			if cursor.is_in_group('yard_wheels') or label.begins_with('Hooklift cylinder '):separate=true
			if label in ['Work truck steering wheel','Hooklift rear hinge','Needle pivot'] or label.begins_with('Wheel axle') or label.begins_with('Front steering knuckle') or label.begins_with('Transport lock pivot') or label.begins_with('Rear guide roller pivot'):separate=true
			cursor=cursor.get_parent()
		var label:=String(part.name)
		if label.begins_with('Mirror glass') or label.begins_with('Headlamp projector') or label.begins_with('Clear headlamp cover') or label.begins_with('Front amber indicator'):separate=true
		if separate:
			assert(part.layers==1,'A mechanism, moving instrument or optical part was grouped')
			protected_meshes+=1
	assert(model.find_children('Carrier rim hardware','MeshInstance3D',true,false).size()==6)
	assert(protected_meshes>=86)
	print('PASS container fixed LODs and ',protected_meshes,' separate mechanism/optical meshes')
	model.free()
	for property in builder.get_property_list():
		var value=builder.get(property.name)
		if value is Node and is_instance_valid(value) and value!=builder and value.get_parent()==null:value.free()
	fixture.free();quit()
