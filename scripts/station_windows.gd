extends RefCounted

# Keep each facade independently cullable. Only batch matching static trim
# and opaque office windows. The transparent vestibule remains separate.
static func install(model: Node3D, office_glass: ShaderMaterial) -> void:
	var station := model.get_node_or_null("Polisstation") as Node3D
	if not station:
		return
	var groups := {}
	for pattern: String in ["Window dark reveal*", "Window granite sill*", "Window mullion*", "Raised brick window header*",
			"Front glazing*", "Rear glazing*", "Side glazing*"]:
		for part: MeshInstance3D in station.find_children(pattern, "MeshInstance3D", false, false):
			if not part.visible or part.layers != 1 or part.mesh.get_surface_count() != 1:
				continue
			var glass := "glazing" in pattern
			if glass:
				var finish := part.get_active_material(0) as BaseMaterial3D
				if not finish or finish.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED:
					continue
			var p := part.position
			var face := (1 if p.x > 0 else 2) if absf(p.x) > 6.4 else (3 if p.z > 0 else 4)
			# The two known office pane profiles use local coordinates, ignoring UVs.
			var geometry: Variant = part.get_aabb() if glass else part.mesh.surface_get_arrays(0)
			var key := [face, part.get_active_material(0), geometry, part.cast_shadow, glass]
			if not groups.has(key):
				groups[key] = []
			groups[key].append(part)
	for parts: Array in groups.values():
		if parts.size() < 3:
			continue
		var first: MeshInstance3D = parts[0]
		var batch := MultiMesh.new()
		batch.transform_format = MultiMesh.TRANSFORM_3D
		batch.mesh = first.mesh
		batch.instance_count = parts.size()
		for i in parts.size():
			batch.set_instance_transform(i, parts[i].transform)
			parts[i].layers = 0
		var trim := MultiMeshInstance3D.new()
		trim.name = "StationOfficeGlass" if "glazing" in first.name else "StationWindowTrim"
		trim.multimesh = batch
		trim.material_override = office_glass if "glazing" in first.name else first.get_active_material(0)
		trim.cast_shadow = first.cast_shadow
		station.add_child(trim, true)
