extends RefCounted
static var lod_meshes:Dictionary={}
static var native_group_lods:Dictionary={}
## Combine explicitly selected, immutable procedural parts by material identity.
## Imported meshes with authored LODs and moving/illuminated parts are not callers.
static func build(root: Node3D, candidates: Array[MeshInstance3D], label: String, minimum_group_size: int = 2, with_lods: bool = false) -> int:
	if root.has_node(label):return 0
	var groups:={}
	for part in candidates:
		if not part.visible or part.layers!=1 or part.mesh==null or part.mesh.get_surface_count()!=1:
			continue
		if part.material_overlay or part.visibility_range_begin!=0 or part.visibility_range_end!=0 \
				or part.cast_shadow!=GeometryInstance3D.SHADOW_CASTING_SETTING_ON:
			continue
		var finish:=part.get_active_material(0) as StandardMaterial3D
		if finish==null or finish.next_pass or finish.emission_enabled \
				or finish.transparency!=BaseMaterial3D.TRANSPARENCY_DISABLED \
				or finish.uv1_triplanar or finish.uv2_triplanar:
			continue
		var pose:=Transform3D.IDENTITY
		var cursor:Node3D=part
		while cursor!=root:
			pose=cursor.transform*pose
			cursor=cursor.get_parent() as Node3D
			assert(cursor!=null,"A fixed assembly candidate must belong to its root")
		if pose.basis.determinant()<=0 or not pose.basis.is_conformal():continue
		if not groups.has(finish):groups[finish]=[]
		groups[finish].append([part,pose])
	var combined:=ArrayMesh.new()
	var originals:Array[MeshInstance3D]=[]
	for finish in groups:
		if groups[finish].size()<minimum_group_size:continue
		var expected_triangles:=0
		var surface:=SurfaceTool.new();surface.begin(Mesh.PRIMITIVE_TRIANGLES)
		surface.set_material(finish)
		for entry in groups[finish]:
			var part:MeshInstance3D=entry[0]
			var arrays:=part.mesh.surface_get_arrays(0)
			expected_triangles+=arrays[Mesh.ARRAY_INDEX].size()/3 if arrays[Mesh.ARRAY_INDEX]!=null else arrays[Mesh.ARRAY_VERTEX].size()/3
			var indexed:Mesh=part.mesh
			if arrays[Mesh.ARRAY_INDEX]==null:
				# Mixing indexed and unindexed append_from inputs otherwise leaves
				# the unindexed vertices outside the combined index buffer.
				var indices:=PackedInt32Array();indices.resize(arrays[Mesh.ARRAY_VERTEX].size())
				for index in indices.size():indices[index]=index
				arrays[Mesh.ARRAY_INDEX]=indices
				var normalized:=ArrayMesh.new();normalized.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
				indexed=normalized
			surface.append_from(indexed,0,entry[1]);originals.append(part)
		surface.commit(combined)
		var last:=combined.get_surface_count()-1
		var actual_triangles:=combined.surface_get_array_index_len(last)/3 if combined.surface_get_array_index_len(last)>0 else combined.surface_get_array_len(last)/3
		assert(expected_triangles==actual_triangles,'Fixed assembly must retain all source triangles')
	if originals.is_empty():return 0
	var batch:=MeshInstance3D.new();batch.name=label;batch.mesh=combined
	root.add_child(batch)
	for part in originals:part.layers=0
	batch.set_meta('fixed_source_meshes',originals.size())
	batch.set_meta('source_surfaces_replaced',originals.size())
	if with_lods:_add_native_group_lods(batch)
	return originals.size()-combined.get_surface_count()


## Cache native fixed geometry with distance LODs; imported authored meshes are not callers.
static func build_lod_cached(root:Node3D,parts:Array[MeshInstance3D],label:String,key:String,keep_prefix:="") -> void:
	var grouped:MeshInstance3D
	if lod_meshes.has(key):
		var restored:=restore_lod_cached(root,label,key)
		assert(restored)
		grouped=root.get_node(label) as MeshInstance3D
	else:
		build(root,parts,label,1)
		grouped=root.get_node(label) as MeshInstance3D
		var source:=grouped.mesh as ArrayMesh
		var imported:=ImporterMesh.new()
		for surface in source.get_surface_count():
			imported.add_surface(Mesh.PRIMITIVE_TRIANGLES,source.surface_get_arrays(surface),[],{},source.surface_get_material(surface))
		imported.generate_lods(60.0,0.0,[])
		var ready:=imported.get_mesh()
		var levels:Array=[]
		for surface in source.get_surface_count():
			var original:=source.surface_get_arrays(surface)
			assert(original==imported.get_surface_arrays(surface),'LOD generation must retain exact CPU source arrays')
			var uploaded:=ready.surface_get_arrays(surface)
			for field in [Mesh.ARRAY_VERTEX,Mesh.ARRAY_INDEX,Mesh.ARRAY_TEX_UV]:
				assert(original[field]==uploaded[field],'LOD mesh changed base positions, indices or UV')
			var counts:Array=[]
			for level in imported.get_surface_lod_count(surface):
				counts.append({'triangles':imported.get_surface_lod_indices(surface,level).size()/3,'threshold':imported.get_surface_lod_size(surface,level)})
			levels.append({'base_triangles':source.surface_get_array_index_len(surface)/3,'lods':counts})
		ready.set_meta('fixed_vehicle_lods',levels)
		ready.set_meta('fixed_assembly_metadata',{
			'fixed_source_meshes':grouped.get_meta('fixed_source_meshes'),
			'source_surfaces_replaced':grouped.get_meta('source_surfaces_replaced')})
		grouped.mesh=ready;lod_meshes[key]=ready
	# Retain only explicitly requested source nodes. Other immutable construction
	# parts leave the render culler after their geometry has been grouped.
	for part in parts:
		if not keep_prefix.is_empty() and String(part.name).begins_with(keep_prefix):part.layers=0
		else:part.free()


## Geometry-keyed LOD resources, with each instance retaining its current finishes.
## Only explicitly selected opaque native cab/cockpit groups call this path.
static func _add_native_group_lods(group:MeshInstance3D) -> void:
	var source:=group.mesh as ArrayMesh
	var arrays_by_surface:Array=[];var materials:Array[Material]=[]
	var digest:=HashingContext.new();digest.start(HashingContext.HASH_SHA256)
	for surface in source.get_surface_count():
		var arrays:=source.surface_get_arrays(surface);arrays_by_surface.append(arrays)
		materials.append(group.get_active_material(surface))
		for field in Mesh.ARRAY_MAX:
			var value:Variant=arrays[field]
			digest.update(PackedInt32Array([surface,field,typeof(value)]).to_byte_array())
			if value!=null:digest.update(value.to_byte_array())
	var key:=digest.finish().hex_encode()
	if not native_group_lods.has(key):
		var imported:=ImporterMesh.new()
		for arrays in arrays_by_surface:imported.add_surface(Mesh.PRIMITIVE_TRIANGLES,arrays)
		imported.generate_lods(60.0,0.0,[])
		var ready:=imported.get_mesh();var levels:Array=[]
		for surface in source.get_surface_count():
			var original:Array=arrays_by_surface[surface]
			assert(original==imported.get_surface_arrays(surface),'Native cab LOD generation changed source arrays')
			var uploaded:=ready.surface_get_arrays(surface)
			for field in [Mesh.ARRAY_VERTEX,Mesh.ARRAY_INDEX,Mesh.ARRAY_TEX_UV]:assert(original[field]==uploaded[field])
			var counts:Array=[]
			for level in imported.get_surface_lod_count(surface):counts.append({'triangles':imported.get_surface_lod_indices(surface,level).size()/3,'threshold':imported.get_surface_lod_size(surface,level)})
			levels.append({'base_triangles':source.surface_get_array_index_len(surface)/3,'lods':counts})
		ready.set_meta('native_group_lods',levels);native_group_lods[key]=ready
	group.mesh=native_group_lods[key]
	assert(group.mesh.get_surface_count()==materials.size())
	for surface in materials.size():group.set_surface_override_material(surface,materials[surface])
	group.set_meta('native_lod_geometry_key',key)

## Restore an already-built immutable native assembly before allocating its parts.
static func restore_lod_cached(root:Node3D,label:String,key:String) -> bool:
	if not lod_meshes.has(key):return false
	assert(not root.has_node(label),'An immutable assembly must only be restored once')
	var grouped:=MeshInstance3D.new();grouped.name=label;grouped.mesh=lod_meshes[key]
	var metadata:Dictionary=grouped.mesh.get_meta('fixed_assembly_metadata')
	for field in metadata:grouped.set_meta(field,metadata[field])
	root.add_child(grouped);return true
