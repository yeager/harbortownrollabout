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
	if get_source_file().get_file() == "taxi.glb":
		_fit_taxi_lettering(scene)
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


# Fit each line to the flatter part of the front door below the shoulder.
# Local Y faces out. Preserve the text bounds used for translated overlays.
func _fit_taxi_lettering(scene: Node) -> void:
	for part: MeshInstance3D in scene.find_children("Taxi door lettering*", "MeshInstance3D", true, false):
		var bounds := part.get_aabb()
		var old_center := part.transform * bounds.get_center()
		var side := signf(old_center.x)
		var upper := old_center.y > .85
		var slope := .032 if upper else .100
		var taper := .0205 if upper else .014
		var outward := Vector3(side, slope, -taper).normalized()
		var across := Vector3(-taper, 0, -side).normalized()
		var axes := Basis(across, outward, across.cross(outward))
		var face := bounds.get_center()
		face.y = bounds.end.y
		var target := Vector3(side * (.917 if upper else .925), old_center.y - .23, old_center.z)
		part.transform = Transform3D(axes, target - axes * face)
