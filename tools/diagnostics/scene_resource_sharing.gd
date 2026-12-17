extends RefCounted
## Read-only source-resource upper bounds, not batching eligibility or raster counts.
const Finishes = preload("res://scripts/tram_seat_instances.gd")

static func owner_key(game: Node, part: Node) -> String:
	var top := part
	while top.get_parent() != game and top.get_parent() != null: top = top.get_parent()
	var script = top.get_script() as Script
	if script != null: return "script/" + script.resource_path
	if not top.scene_file_path.is_empty(): return "scene/" + top.scene_file_path
	var label := str(top.name)
	if label.begins_with("@"):
		for child in top.get_children():
			if not str(child.name).begins_with("@"):
				label = str(child.name)
				break
		return "anonymous/" + label.get_slice("@",0) + " at " + str(top.position if top is Node3D else Vector3.ZERO)
	return "named/" + label

static func ledger_row() -> Dictionary:
	return {"mesh_nodes":0,"raw_surfaces":0,"hidden":0,"masked_layers":0,"skin_blend_overlay":0,"non_base_or_alpha_or_next_pass":0,"considered":0}

static func multimesh_ledger(game: Node, camera: Camera3D) -> Array:
	# Separate representation census: never fold instances into source-sharing bounds.
	var rows := []
	for part: MultiMeshInstance3D in game.find_children("*", "MultiMeshInstance3D", true, false):
		var resource := part.multimesh
		var count := 0 if resource == null else resource.instance_count
		var active := count if resource == null or resource.visible_instance_count < 0 else mini(count,resource.visible_instance_count)
		rows.append({"path":str(game.get_path_to(part)),"owner":owner_key(game,part),
			"visible_in_tree":part.is_visible_in_tree(),"camera_layer_match":(part.layers & camera.cull_mask) != 0,
			"instance_count":count,"active_instance_count":active,
			"mesh_surfaces":0 if resource == null or resource.mesh == null else resource.mesh.get_surface_count()})
	return rows

static func tally(total: Dictionary, owner: Dictionary, key: String, value: int) -> void:
	total[key] += value
	owner[key] += value

static func signature(material: Material) -> Array:
	var values: Array = [material.get_class()]
	for property in material.get_property_list():
		if (int(property.usage) & PROPERTY_USAGE_STORAGE) == 0: continue
		if str(property.name).begins_with("resource_"): continue
		values.append([property.name,material.get(property.name)])
	return values

static func add_group(groups: Dictionary, key: Array, path: String, mesh: Mesh, surface: int) -> void:
	if not groups.has(key):
		groups[key] = {"members":0,"mesh_class":mesh.get_class(),"surface":surface,"paths":[]}
	groups[key].members += 1
	if groups[key].paths.size() < 5: groups[key].paths.append(path)

static func summarize(groups: Dictionary) -> Dictionary:
	var repeated := []
	var represented := 0
	var reduction := 0
	for group in groups.values():
		represented += int(group.members)
		if group.members > 1:
			repeated.append(group)
			reduction += int(group.members) - 1
	repeated.sort_custom(func(a,b): return a.members > b.members)
	return {"represented_surfaces":represented,"groups":groups.size(),"maximum_source_surface_reduction":reduction,"repeated":repeated}

static func inspect(game: Node3D, camera: Camera3D) -> Dictionary:
	var native := {}
	var equivalent := {}
	var native_frustum := {}
	var equivalent_frustum := {}
	var original_materials := {}
	var canonical_cache := {}
	var buckets := {}
	var representatives: Array[Material] = []
	var planes: Array[Plane] = camera.get_frustum()
	var considered := 0
	var excluded := 0
	var started := Time.get_ticks_usec()
	var ledger := ledger_row()
	var owners := {}
	for part: MeshInstance3D in game.find_children("*","MeshInstance3D",true,false):
		var owner := owner_key(game, part)
		if not owners.has(owner): owners[owner] = ledger_row()
		tally(ledger, owners[owner], "mesh_nodes", 1)
		if part.mesh == null: continue
		var surfaces := part.mesh.get_surface_count()
		tally(ledger, owners[owner], "raw_surfaces", surfaces)
		if not part.is_visible_in_tree():
			tally(ledger, owners[owner], "hidden", surfaces)
			continue
		if (part.layers & camera.cull_mask) == 0:
			tally(ledger, owners[owner], "masked_layers", surfaces)
			continue
		if part.skin != null or (part.mesh is ArrayMesh and part.mesh.get_blend_shape_count() > 0) or part.material_overlay != null:
			excluded += part.mesh.get_surface_count()
			tally(ledger, owners[owner], "skin_blend_overlay", surfaces)
			continue
		var bounds: AABB = part.global_transform * part.get_aabb()
		var potentially_in_view: bool = game._traffic_in_view(planes,bounds.get_center(),bounds.size.length()*.5)
		var path := str(game.get_path_to(part))
		for surface in part.mesh.get_surface_count():
			var material := part.get_active_material(surface) as BaseMaterial3D
			if material == null or material.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED or material.next_pass != null:
				excluded += 1
				tally(ledger, owners[owner], "non_base_or_alpha_or_next_pass", 1)
				continue
			considered += 1
			tally(ledger, owners[owner], "considered", 1)
			original_materials[material] = true
			if not canonical_cache.has(material):
				var key := hash(signature(material))
				if not buckets.has(key): buckets[key] = []
				var found := -1
				for candidate in buckets[key]:
					if Finishes.same_finish(material, representatives[candidate]): found = candidate; break
				if found < 0:
					found = representatives.size()
					representatives.append(material)
					buckets[key].append(found)
				canonical_cache[material] = found
			var native_key := [part.mesh, surface, material]
			var equivalent_key := [part.mesh, surface, canonical_cache[material]]
			add_group(native,native_key,path,part.mesh,surface)
			add_group(equivalent,equivalent_key,path,part.mesh,surface)
			if potentially_in_view:
				add_group(native_frustum,native_key,path,part.mesh,surface)
				add_group(equivalent_frustum,equivalent_key,path,part.mesh,surface)
	var actual := summarize(native)
	var possible := summarize(equivalent)
	var actual_view := summarize(native_frustum)
	var possible_view := summarize(equivalent_frustum)
	assert(actual.represented_surfaces == considered and possible.represented_surfaces == considered)
	assert(actual_view.represented_surfaces == possible_view.represented_surfaces)
	assert(ledger.raw_surfaces == ledger.hidden + ledger.masked_layers + ledger.skin_blend_overlay + ledger.non_base_or_alpha_or_next_pass + considered)
	return {"scope":"Read-only visible-in-tree opaque BaseMaterial source surfaces; all actors included. Frustum is conservative sphere overlap, not raster visibility. Equivalent properties do not prove immutability, automatic instancing eligibility, compatible render state or an FPS gain. No resource assignments changed.",
		"source_ledger":ledger,"owner_ledger":owners,"multimesh_ledger":multimesh_ledger(game,camera),
		"camera":str(camera.global_transform),"engine":Engine.get_version_info().string,"display":DisplayServer.get_name(),
		"summary":{"surfaces":considered,"excluded_surfaces":excluded,"material_identities":original_materials.size(),"property_equivalent_materials":representatives.size(),
			"native_maximum_reduction":actual.maximum_source_surface_reduction,"equivalent_maximum_reduction":possible.maximum_source_surface_reduction,
			"frustum_surfaces":actual_view.represented_surfaces,"frustum_native_maximum_reduction":actual_view.maximum_source_surface_reduction,
			"frustum_equivalent_maximum_reduction":possible_view.maximum_source_surface_reduction,"inspection_us":Time.get_ticks_usec()-started},
		"native":actual,"equivalent":possible,"native_frustum":actual_view,"equivalent_frustum":possible_view}
