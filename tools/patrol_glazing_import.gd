@tool
extends "res://tools/model_surface_import.gd"

# Transparent surfaces on one instance tie in the renderer's depth sort.
# Give the rear glass its own centre so it sorts correctly from either end.
func _post_import(scene: Node) -> Object:
	super._post_import(scene)
	var cabin := scene.find_child("Roof and cabin", true, false) as MeshInstance3D
	if not cabin or not cabin.mesh is ArrayMesh or cabin.mesh.get_surface_count() != 3:
		push_error("Expected a three-surface vehicle cabin")
		return scene
	var source := cabin.mesh as ArrayMesh
	if source.surface_get_material(2).resource_name != "Rear privacy glazing":
		push_error("Unexpected vehicle cabin surface order")
		return scene
	var rear := MeshInstance3D.new()
	rear.name = "Rear privacy glazing"
	rear.mesh = _section(source, true)
	cabin.mesh = _section(source, false)
	cabin.add_child(rear)
	rear.owner = scene
	preload("res://tools/closed_enamel_import.gd").cull_closed_parts(scene)
	return scene

func _section(source: ArrayMesh, rear: bool) -> ArrayMesh:
	var result := source.duplicate() as ArrayMesh
	result.shadow_mesh = null
	for index in range(source.get_surface_count() - 1, -1, -1):
		if (index == 2) != rear:
			result.surface_remove(index)
	if source.shadow_mesh:
		result.shadow_mesh = _section(source.shadow_mesh, rear)
	return result
