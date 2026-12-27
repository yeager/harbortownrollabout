extends SceneTree

func _initialize() -> void:
	var clinic := preload("res://environment/vardcentral.glb").instantiate()
	var panes := {}
	# The dummy renderer returns identity for every MultiMesh transform.
	var graphical := DisplayServer.get_name() != "headless"
	var count := 0
	for part: MeshInstance3D in clinic.find_children("*", "MeshInstance3D", true, false):
		if part.name != "Door sensor lens" and part.get_active_material(0).resource_name == "Reflective blue window glass":
			panes[part.transform] = [part.get_parent(), part.get_aabb(), part.mesh]
	assert(panes.size() == 44)
	var windows := preload("res://scripts/clinic_windows.gd").new()
	windows.install(clinic)
	assert(clinic.find_child("Door sensor lens", true, false) != null)
	var groups := clinic.find_children("Clinic windows *", "MultiMeshInstance3D", true, false)
	assert(groups.size() == 4)
	for group: MultiMeshInstance3D in groups:
		var batch := group.multimesh
		count += batch.instance_count
		assert(group.material_override == windows.glass)
		if not graphical:
			continue
		for index in batch.instance_count:
			var pose := batch.get_instance_transform(index)
			assert(panes.has(pose))
			var original: Array = panes[pose]
			assert(original[0] == group.get_parent())
			assert(batch.mesh.get_aabb().is_equal_approx(original[1]))
			assert(batch.mesh.get_faces().size() == original[2].get_faces().size())
			panes.erase(pose)
	assert(not clinic.find_child("Clinic window pane*", true, false))
	assert(not clinic.find_child("Clinic side window pane*", true, false))
	assert(not clinic.find_child("Rear courtyard glazing*", true, false))
	if graphical:
		assert(count == 44 and panes.is_empty())
	var clear := 0
	for part: MeshInstance3D in clinic.find_children("*", "MeshInstance3D", true, false):
		if part.get_active_material(0).resource_name == "Clinic clear entrance glass":
			clear += 1
	assert(clear == 4)
	clinic.free()
	print("44 panes across four elevations and four separate entrance panes. Transform and bounds readback ", graphical)
	quit()
