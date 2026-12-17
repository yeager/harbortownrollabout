extends SceneTree
const Candidate=preload('res://scripts/parked_vehicle_batch.gd')
func _initialize() -> void:verify.call_deferred()
func verify() -> void:
	var models:Array[Node3D]=[];var meshes:Array[ArrayMesh]=[];var counts:Array[Vector2i]=[]
	for at in [Vector3.ZERO,Vector3(12000,500,-30000)]:
		var model:=preload('res://vehicles/winter_tool_carrier.glb').instantiate() as Node3D
		model.position=at;model.rotation=Vector3(.1,.4,.05);model.scale=Vector3.ONE*1.25;root.add_child(model);models.append(model)
		var originals:=model.find_children('*','MeshInstance3D',true,false)
		var snapshots:Array=[]
		for part:MeshInstance3D in originals:snapshots.append([part.transform,part.mesh,part.get_active_material(0),part.visible,part.layers])
		var count:=Candidate.build_immutable_display(model);assert(count.x-count.y>150);counts.append(count)
		var masked:=0
		for index in originals.size():
			var part:MeshInstance3D=originals[index];var before:Array=snapshots[index]
			assert([part.transform,part.mesh,part.get_active_material(0),part.visible]==before.slice(0,4),'Grouping must retain inspection nodes and their private source materials')
			if part.layers!=before[4]:assert(part.layers==0);masked+=1
		assert(masked==count.x)
		var group:=model.get_node('Batched park geometry') as MeshInstance3D;meshes.append(group.mesh)
		var second:=Candidate.build_immutable_display(model);assert(second==Vector2i.ZERO)
	assert(counts[0]==counts[1])
	var levels:=0
	for surface in meshes[0].get_surface_count():
		assert(meshes[0].surface_get_arrays(surface)==meshes[1].surface_get_arrays(surface),'World position must not alter local display geometry')
		assert(meshes[0].surface_get_material(surface)==meshes[1].surface_get_material(surface))
		var near:=Candidate._native_lods(meshes[0],surface);var far:=Candidate._native_lods(meshes[1],surface)
		assert(near==far,'World position must not alter imported LOD index topology');levels+=near.size()
	assert(levels>0)
	print('PASS immutable display ',counts[0],' source nodes retained; local arrays/materials/native LODs identical at distant world poses; levels=',levels)
	for model in models:model.free()
	quit()
