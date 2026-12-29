@tool
extends EditorScenePostImport

func _post_import(scene: Node) -> Object:
	var wheels := scene.find_children("Tire and alloy*", "MeshInstance3D", true, false)
	if wheels.size() != 4:
		push_error("Expected four everyday wheels in " + get_source_file())
		return scene
	var finish := ShaderMaterial.new()
	finish.shader = preload("res://art/surfaces/everyday_wheel.gdshader")
	finish.resource_name = "Everyday tyre and alloy"
	# The four rolling pivots share a single wheel mesh.
	var wheel := (wheels[0] as MeshInstance3D).mesh
	wheel.surface_set_material(0, finish)
	var fittings := scene.find_child("Fittings", true, false) as MeshInstance3D
	if not fittings or fittings.mesh.get_surface_count() != 1:
		push_error("Expected one everyday fittings surface in " + get_source_file())
		return scene
	var trim := ShaderMaterial.new()
	trim.shader = preload("res://art/surfaces/everyday_trim.gdshader")
	trim.resource_name = "Everyday metal and moulded trim"
	fittings.set_surface_override_material(0, trim)
	return scene
