extends RefCounted

var glass := ShaderMaterial.new()

func _init() -> void:
	glass.shader = preload("res://environment/clinic_windows.gdshader")

func install(home: Node3D) -> void:
	# The four elevations have different pane dimensions and visibility bounds.
	var groups := {"Front": [], "Rear": [], "Left": [], "Right": []}
	groups.Front = home.find_children("Clinic window pane*", "MeshInstance3D", true, false)
	groups.Rear = home.find_children("Rear courtyard glazing*", "MeshInstance3D", true, false)
	for pane: MeshInstance3D in home.find_children("Clinic side window pane*", "MeshInstance3D", true, false):
		groups["Left" if pane.position.x < 0 else "Right"].append(pane)
	for side in groups:
		var panes: Array = groups[side]
		if panes.is_empty():
			continue
		var first: MeshInstance3D = panes[0]
		var batch := MultiMesh.new()
		batch.transform_format = MultiMesh.TRANSFORM_3D
		batch.mesh = first.mesh
		batch.instance_count = panes.size()
		var windows := MultiMeshInstance3D.new()
		windows.name = "Clinic windows " + side
		windows.multimesh = batch
		windows.material_override = glass
		first.get_parent().add_child(windows)
		for index in panes.size():
			var pane: MeshInstance3D = panes[index]
			batch.set_instance_transform(index, pane.transform)
			pane.free()
