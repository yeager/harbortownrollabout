extends SceneTree

func _initialize() -> void:
	var truck := preload("res://vehicles/ladder_truck.glb").instantiate()
	var counts := {"Rescue red enamel": 0, "Satin locker aluminium": 0, "Ladder tyre rubber": 0}
	var valid := true
	var bumper_panels := 0
	var fasteners := {}
	var rungs := {}
	for part: MeshInstance3D in truck.find_children("*", "MeshInstance3D", true, false):
		if part.name.begins_with("Wheel hex nut"):
			fasteners[part.mesh] = fasteners.get(part.mesh, 0) + 1
		elif part.name.begins_with("Ladder rung"):
			rungs[part.mesh] = rungs.get(part.mesh, 0) + 1
		for index in part.mesh.get_surface_count():
			var mat := part.get_active_material(index) as StandardMaterial3D
			if part.name.begins_with("Front bumper ") and not part.name.begins_with("Front bumper fog lamp"):
				bumper_panels += 1
				if not mat or mat.resource_name != "Ladder bumper enamel" or mat.metallic != 0.0 \
						or mat.albedo_color.v < .65 or mat.albedo_color.s > .1 \
						or not mat.normal_enabled or not mat.normal_texture or not mat.roughness_texture \
						or not (part.mesh.surface_get_format(index) & Mesh.ARRAY_FORMAT_TEX_UV):
					printerr("Unexpected bumper finish on ", part.name)
					valid = false
				continue
			if not mat or not counts.has(mat.resource_name):
				continue
			counts[mat.resource_name] += 1
			var metal := mat.resource_name == "Satin locker aluminium"
			if metal != part.name.begins_with("Ribbed aluminium locker shutter") or (
					(mat.resource_name == "Ladder tyre rubber") != part.name.begins_with("Road tire")):
				valid = false
			if not mat.normal_enabled or not mat.normal_texture or not mat.roughness_texture:
				valid = false
			if metal and (mat.metallic < .7 or not mat.metallic_texture):
				valid = false
			if not metal and mat.metallic != 0.0:
				valid = false
			if not (part.mesh.surface_get_format(index) & Mesh.ARRAY_FORMAT_TEX_UV):
				valid = false
	# Keep both nut variants distinct even though they have the same finish.
	if fasteners.values() != [30, 30] or rungs.values() != [20]:
		printerr("Unexpected shared fittings. Reimport ladder_truck.glb and check the nut and rung variants.")
		valid = false
	print("Ladder materials ", counts, " bumper panels ", bumper_panels, " valid ", valid)
	truck.free()
	quit(0 if valid and bumper_panels == 5 and counts["Rescue red enamel"] >= 50 and counts["Satin locker aluminium"] == 6 and counts["Ladder tyre rubber"] == 6 else 1)
