extends RefCounted
## Diagnostic-only: partition the original sources by their current native-style LOD.
const Sources := preload("res://scripts/static_mesh_instances.gd").SOURCES_META

static func f32(value: float) -> float:
	return PackedFloat32Array([value])[0]

static func source_lod(source: MeshInstance3D, camera: Camera3D, viewport: Window, cached_levels: Variant = null) -> int:
	var threshold:=f32(viewport.mesh_lod_threshold/float(viewport.size.x))
	if threshold<=0:return 0
	var bounds:=source.global_transform*source.get_aabb()
	var distance:=1.0
	if camera.projection!=Camera3D.PROJECTION_ORTHOGONAL:
		var point:=camera.global_position
		var gap:=Vector3.ZERO.max(bounds.position-point).max(point-bounds.end)
		distance=gap.length()
	var multiplier:=f32(camera.get_camera_projection().get_lod_multiplier())
	distance=f32(distance*multiplier)
	if distance<=0:return 0
	var scale:=source.global_basis.get_scale().abs()
	var model_scale:=f32(maxf(scale.x,maxf(scale.y,scale.z)))
	var model_bias:=f32(model_scale*source.lod_bias)
	var levels: Array=RenderingServer.mesh_get_surface(source.mesh.get_rid(),0).get("lods",[]) if cached_levels==null else cached_levels
	var selected:=0
	for index in levels.size():
		var screen_size:=f32(f32(float(levels[index].edge_length)*model_bias)/distance)
		if screen_size>threshold:break
		selected=index+1
	return selected

static func capture(game: Node3D, originals: Array, label: String, folder: String, viewport: Window) -> Array:
	assert(OS.get_environment("GODOT_NG_WORLD_MATRIX_CONTROL")=="1")
	assert(OS.get_environment("GODOT_NG_WORLD_MATRIX_CONTROL_RIDS").is_empty())
	assert(viewport.mesh_lod_threshold>0 and game.camera.projection==Camera3D.PROJECTION_PERSPECTIVE)
	var temporary: Array[MultiMeshInstance3D]=[]
	var choices:=[]
	var whitelist:=","
	var lod_whitelist:=""
	for group: MultiMeshInstance3D in originals:
		var sources: Array=group.get_meta(Sources)
		var partitions:={}
		for index in sources.size():
			var source: MeshInstance3D=sources[index]
			var lod:=source_lod(source,game.camera,viewport)
			if not partitions.has(lod):partitions[lod]=[]
			partitions[lod].append(index)
			choices.append({"source":str(source.name),"group":str(group.name),"lod":lod})
		for lod in partitions:
			var indices: Array=partitions[lod]
			var view:=group.duplicate() as MultiMeshInstance3D
			view.multimesh=group.multimesh.duplicate()
			view.multimesh.instance_count=indices.size()
			var bounds:=AABB()
			var subset:=[]
			for instance in indices.size():
				var index: int=indices[instance]
				var source: MeshInstance3D=sources[index]
				view.multimesh.set_instance_transform(instance,source.global_transform)
				assert(view.multimesh.get_instance_transform(instance)==source.global_transform)
				var box:=group.multimesh.get_instance_transform(index)*source.get_aabb()
				bounds=box if instance==0 else bounds.merge(box)
				subset.append(source)
			view.multimesh.custom_aabb=bounds
			view.set_meta(Sources,subset)
			group.get_parent().add_child(view)
			assert(view.global_transform==group.global_transform)
			view.hide()
			temporary.append(view)
			var rid:=str(view.multimesh.get_rid().get_id())
			whitelist+=rid+",";lod_whitelist+=rid+":"+str(lod)+","
	OS.set_environment("GODOT_NG_WORLD_MATRIX_CONTROL_RIDS",whitelist)
	OS.set_environment("GODOT_NG_WORLD_MATRIX_CONTROL_LODS",lod_whitelist)
	var records:=[]
	for stage in 4:
		for group: MultiMeshInstance3D in originals:
			group.visible=stage==1
			for source: MeshInstance3D in group.get_meta(Sources):source.visible=stage in [0,3]
		for group: MultiMeshInstance3D in temporary:group.visible=stage==2
		for frame in 12:
			await game.get_tree().process_frame
			await RenderingServer.frame_post_draw
		var filename:="%s-pass-%d.png"%[label,stage]
		assert(viewport.get_texture().get_image().save_png(folder.path_join(filename))==OK)
		records.append({"label":label,"stage":stage,"representation":["sources","local_instances","world_lod_instances","sources"][stage],"image":filename,"draws":viewport.get_render_info(Viewport.RENDER_INFO_TYPE_VISIBLE,Viewport.RENDER_INFO_DRAW_CALLS_IN_FRAME),"shadow_draws":viewport.get_render_info(Viewport.RENDER_INFO_TYPE_SHADOW,Viewport.RENDER_INFO_DRAW_CALLS_IN_FRAME),"primitives":RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME),"actor":str(game.ambulance.global_transform),"camera":str(game.camera.global_transform),"lod_partitions":temporary.size()})
	OS.set_environment("GODOT_NG_WORLD_MATRIX_CONTROL_RIDS","")
	OS.set_environment("GODOT_NG_WORLD_MATRIX_CONTROL_LODS","")
	for group: MultiMeshInstance3D in temporary:
		group.hide();group.queue_free()
	for group: MultiMeshInstance3D in originals:
		group.show()
		for source: MeshInstance3D in group.get_meta(Sources):source.hide()
	var file:=FileAccess.open(folder.path_join(label+"-lod-choices.json"),FileAccess.WRITE)
	file.store_string(JSON.stringify(choices,"  "));file.close()
	return records
