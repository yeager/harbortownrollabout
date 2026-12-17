extends RefCounted
## Diagnostic-only reusable pool. Original immutable mesh resources are retained.
const LODControl := preload("res://tools/ladder_world_lod_control.gd")
const Sources := preload("res://scripts/static_mesh_instances.gd").SOURCES_META
var entries:=[]
var views: Array[MultiMeshInstance3D]=[]
var levels_by_mesh:={}
var choices:=[]
var matrix_writes:=0
var allocated_groups:=0

func _init(originals: Array) -> void:
	assert(OS.get_environment("GODOT_NG_WORLD_MATRIX_CONTROL")=="1")
	assert(OS.get_environment("GODOT_NG_WORLD_MATRIX_CONTROL_RIDS").is_empty())
	var whitelist:=",";var lod_whitelist:=""
	for group: MultiMeshInstance3D in originals:
		var sources: Array=group.get_meta(Sources)
		var mesh:=group.multimesh.mesh
		if not levels_by_mesh.has(mesh):levels_by_mesh[mesh]=RenderingServer.mesh_get_surface(mesh.get_rid(),0).get("lods",[])
		var pool:={}
		for lod in levels_by_mesh[mesh].size()+1:
			var view:=group.duplicate() as MultiMeshInstance3D
			view.multimesh=group.multimesh.duplicate()
			view.multimesh.instance_count=sources.size()
			view.multimesh.visible_instance_count=0
			group.get_parent().add_child(view)
			view.hide()
			views.append(view);pool[lod]=view
			var rid:=str(view.multimesh.get_rid().get_id())
			whitelist+=rid+",";lod_whitelist+=rid+":"+str(lod)+","
		entries.append({"original":group,"sources":sources,"pool":pool})
	allocated_groups=views.size()
	OS.set_environment("GODOT_NG_WORLD_MATRIX_CONTROL_RIDS",whitelist)
	OS.set_environment("GODOT_NG_WORLD_MATRIX_CONTROL_LODS",lod_whitelist)

func update(camera: Camera3D, viewport: Window) -> void:
	choices.clear()
	for entry in entries:
		var original: MultiMeshInstance3D=entry.original
		var sources: Array=entry.sources
		var partitions:={}
		for index in sources.size():
			var source: MeshInstance3D=sources[index]
			assert(source.mesh==original.multimesh.mesh)
			var lod:=LODControl.source_lod(source,camera,viewport,levels_by_mesh[source.mesh])
			if not partitions.has(lod):partitions[lod]=[]
			partitions[lod].append(index)
			choices.append({"source":str(source.name),"lod":lod})
		for lod in entry.pool:
			var view: MultiMeshInstance3D=entry.pool[lod]
			if view.transform!=original.transform:view.transform=original.transform
			assert(view.global_transform==original.global_transform)
			var indices: Array=partitions.get(lod,[])
			var bounds:=AABB()
			for instance in indices.size():
				var index: int=indices[instance]
				var source: MeshInstance3D=sources[index]
				if view.multimesh.get_instance_transform(instance)!=source.global_transform:
					view.multimesh.set_instance_transform(instance,source.global_transform);matrix_writes+=1
				assert(view.multimesh.get_instance_transform(instance)==source.global_transform)
				var box:=original.multimesh.get_instance_transform(index)*source.get_aabb()
				bounds=box if instance==0 else bounds.merge(box)
			if not indices.is_empty() and view.multimesh.custom_aabb!=bounds:view.multimesh.custom_aabb=bounds
			if view.multimesh.visible_instance_count!=indices.size():view.multimesh.visible_instance_count=indices.size()
	assert(views.size()==allocated_groups)

func show_candidate(enabled: bool) -> void:
	for entry in entries:
		entry.original.hide()
		for source: MeshInstance3D in entry.sources:source.visible=not enabled
	for view in views:view.visible=enabled and view.multimesh.visible_instance_count>0

func identities() -> Array:
	return views.map(func(view):return str(view.multimesh.get_rid().get_id()))

func dispose() -> void:
	OS.set_environment("GODOT_NG_WORLD_MATRIX_CONTROL_RIDS","")
	OS.set_environment("GODOT_NG_WORLD_MATRIX_CONTROL_LODS","")
	for view in views:view.hide();view.queue_free()
	for entry in entries:
		entry.original.show()
		for source: MeshInstance3D in entry.sources:source.hide()
