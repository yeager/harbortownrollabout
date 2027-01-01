extends SceneTree

func _initialize() -> void:
	call_deferred("check_model")

func check_model() -> void:
	var model := preload("res://vehicles/brandbil.glb").instantiate()
	root.add_child(model)
	var locker := preload("res://scripts/fire_locker.gd").new()
	locker.fit(model)
	# Six complete bands replace the 48 imported paint squares.
	var reflectors := model.find_children("Locker reflective*", "MeshInstance3D", true, false)
	var active_bands := 0
	for part: MeshInstance3D in reflectors:
		var active := part.name.begins_with("Locker reflective checker band")
		assert(part.visible == active and part.is_transform_notification_enabled() == active)
		if active:
			active_bands += 1
		else:
			assert(part not in locker.fittings)
	assert(active_bands == 6 and reflectors.size() == 54)
	var seams := model.find_children("Shutter seam*", "MeshInstance3D", true, false)
	var batch := model.find_child("Fixed shutter seams", true, false) as MeshInstance3D
	var folded := seams.filter(func(part): return part.layers == 0)
	if batch == null or folded.size() != 69 or not batch.is_transform_notification_enabled() or batch.mesh.get_surface_count() != 1:
		printerr("Fixed shutter seams were not grouped")
		quit(1)
		return
	for part: MeshInstance3D in seams:
		if part.is_transform_notification_enabled() != (part in locker.fittings):
			printerr("Only the opening shutter's original seams should track movement")
			quit(1)
			return
	if not locker.panel or locker.fittings.is_empty() or locker.work_lights.size() != 2 or not locker.hose_pack:
		printerr("Incomplete shutter or work lights on imported fire engine")
		quit(1)
		return
	var closed_position := locker.panel.position
	locker.advance(2, true)
	if locker.panel.scale.y >= .1 or not locker.work_lights.all(func(light): return light.visible) or not locker.hose_pack.visible:
		printerr("Shutter did not open with work lights")
		quit(1)
		return
	locker.advance(2, false, true)
	if not locker.panel.position.is_equal_approx(closed_position) or not locker.work_lights.all(func(light): return light.visible) or locker.hose_pack.visible:
		printerr("Reversing should light the ground with the shutter closed")
		quit(1)
		return
	locker.advance(.1, false)
	if locker.work_lights.any(func(light): return light.visible) or not locker.fittings.all(func(part): return part.visible and is_equal_approx(part.position.y,part.get_meta("closed_y"))):
		printerr("Work lights or shutter fittings did not reset")
		quit(1)
		return
	print("Imported fire engine grouped %d fixed seams, opened and closed the shutter, restored fittings and switched both work lights." % folded.size())
	quit()
