extends RefCounted
## Read-only CPU-side content evidence, not a GPU draw-state or timing proof.
var resources := {}
var active := {}
var unsupported := {}
var retain_details := false
var resource_details := {}

func digest(value: Variant) -> String:
	if value is Resource: return resource_digest(value)
	if value is Object or typeof(value) in [TYPE_RID,TYPE_CALLABLE,TYPE_SIGNAL]:
		var kind := type_string(typeof(value))
		unsupported[kind] = int(unsupported.get(kind,0)) + 1
		return ("unsupported:"+kind).sha256_text()
	if value is Array:
		var members := PackedStringArray()
		for item in value: members.append(digest(item))
		return ("array:"+":".join(members)).sha256_text()
	if value is Dictionary:
		var members := PackedStringArray()
		for key in value: members.append(digest(key)+":"+digest(value[key]))
		members.sort()
		return ("dictionary:"+":".join(members)).sha256_text()
	var context := HashingContext.new()
	context.start(HashingContext.HASH_SHA256)
	context.update(var_to_bytes(value))
	return context.finish().hex_encode()

func stored(object: Object, node := false) -> Array:
	var values := []
	var names := PackedStringArray()
	for property in object.get_property_list():
		var name := str(property.name)
		if (int(property.usage) & PROPERTY_USAGE_STORAGE) == 0: continue
		if name.begins_with("resource_") or name.begins_with("metadata/"): continue
		if node and ((int(property.usage) & PROPERTY_USAGE_SCRIPT_VARIABLE) != 0 or name in [
			"script","name","owner","unique_name_in_owner","scene_file_path","node_paths",
			"transform","position","rotation","rotation_degrees","quaternion","scale","basis",
			"top_level","visible","visibility_parent","skeleton"]): continue
		names.append(name)
	names.sort()
	for name in names: values.append([name,digest(object.get(name))])
	return values

func resource_digest(resource: Resource) -> String:
	if resources.has(resource): return resources[resource]
	if active.has(resource):
		unsupported["resource_cycle"] = int(unsupported.get("resource_cycle",0)) + 1
		return "resource_cycle".sha256_text()
	active[resource] = true
	var fields := stored(resource)
	var values := [resource.get_class(),fields]
	var extra := {}
	if resource is MultiMesh:
		if DisplayServer.get_name() == "headless" and resource.instance_count > 0:
			unsupported["multimesh_readback_unavailable"] = int(unsupported.get("multimesh_readback_unavailable",0)) + 1
		var instances := []
		for i in resource.instance_count:
			var instance := [resource.get_instance_transform(i) if resource.transform_format == MultiMesh.TRANSFORM_3D else resource.get_instance_transform_2d(i)]
			if resource.use_colors: instance.append(resource.get_instance_color(i))
			if resource.use_custom_data: instance.append(resource.get_instance_custom_data(i))
			instances.append(instance)
		values.append([resource.transform_format,resource.instance_count,resource.visible_instance_count,
			resource.use_colors,resource.use_custom_data,resource.custom_aabb,instances])
		if retain_details:
			var numeric := []
			for instance in instances:
				var row := []
				for item in instance:
					if item is Transform3D:
						row.append([item.basis.x.x,item.basis.x.y,item.basis.x.z,item.basis.y.x,item.basis.y.y,item.basis.y.z,item.basis.z.x,item.basis.z.y,item.basis.z.z,item.origin.x,item.origin.y,item.origin.z])
					elif item is Color: row.append([item.r,item.g,item.b,item.a])
					else: row.append(var_to_str(item))
				numeric.append(row)
			extra["instances"] = numeric
	if resource is Texture2D:
		var image: Image = resource.get_image()
		if image == null:
			unsupported["texture_without_image"] = int(unsupported.get("texture_without_image",0)) + 1
		else:
			values.append([image.get_width(),image.get_height(),image.get_format(),image.has_mipmaps(),digest(image.get_data())])
			if retain_details: extra["image"] = values[-1]
	var result := digest(values)
	resources[resource] = result
	if retain_details and resource is FontFile:
		extra["font_glyphs"] = preload("res://tools/diagnostics/font_cache_regions.gd").inspect(resource)
	if retain_details: resource_details[result] = {"class":resource.get_class(),"source_path":resource.resource_path,"fields":fields,"extra":extra}
	active.erase(resource)
	return result

func explain(game: Node3D, paths: Array) -> Dictionary:
	resources.clear();active.clear();unsupported.clear();resource_details.clear()
	retain_details = true
	var nodes := {}
	var missing := []
	for path: String in paths:
		var node := game.get_node_or_null(NodePath(path))
		if node == null:
			missing.append(path)
			continue
		var fields := stored(node,true)
		nodes[path] = {"class":node.get_class(),"fields":fields,
			"global_pose":var_to_bytes(node.global_transform).hex_encode() if node is Node3D else "",
			"visible_in_tree":node.is_visible_in_tree() if node is Node3D else true}
	return {"nodes":nodes,"resources":resource_details,"missing":missing,"unsupported":unsupported,
		"scope":"Selective stored-property digests, exact world pose bytes, numeric MultiMesh readback and texture image metadata/data digests; no assignments or timing evidence."}

func inspect(game: Node3D) -> Dictionary:
	resources.clear();active.clear();unsupported.clear()
	retain_details = false
	var records := {}
	var classes := {}
	for part: Node in game.find_children("*","Node",true,false):
		if not (part is GeometryInstance3D or part is Light3D or part is Camera3D or part is WorldEnvironment): continue
		var row := [part.get_class(),part.global_transform if part is Node3D else Transform3D.IDENTITY,
			part.is_visible_in_tree() if part is Node3D else true,stored(part,true)]
		if part is MeshInstance3D:
			var finishes := []
			if part.mesh != null:
				for surface in part.mesh.get_surface_count(): finishes.append(resource_digest(part.get_active_material(surface)) if part.get_active_material(surface) != null else "null")
			row.append(finishes)
			var skeleton := part.get_node_or_null(part.skeleton) as Skeleton3D
			if skeleton != null:
				var bones := []
				for bone in skeleton.get_bone_count(): bones.append([skeleton.get_bone_parent(bone),skeleton.get_bone_rest(bone),skeleton.get_bone_global_pose(bone)])
				row.append([skeleton.global_transform,bones])
		var key := digest(row)
		if not records.has(key): records[key] = {"count":0,"class":part.get_class(),"paths":[]}
		records[key].count += 1
		if records[key].paths.size() < 3: records[key].paths.append(str(game.get_path_to(part)))
		classes[part.get_class()] = int(classes.get(part.get_class(),0)) + 1
	return {"schema":1,"records":records,"classes":classes,"resource_count":resources.size(),"unsupported":unsupported,
		"scope":"CPU stored native render-node/resource properties, transforms, tree visibility, active mesh materials, texture pixels and referenced skeleton poses. Includes hidden nodes. Excludes GPU draw state, global shader parameters, shader clock equivalence, render-pass selection and non-render-node simulation. No assignments; no timing proof."}
