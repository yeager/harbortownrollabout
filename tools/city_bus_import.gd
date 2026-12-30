@tool
extends "res://tools/closed_enamel_import.gd"

func _post_import(scene: Node) -> Object:
	super._post_import(scene)
	# The GLB exports a separate copy of the same steel nut at every mount.
	# Share only matching geometry so a future variant keeps its own mesh.
	var first: ArrayMesh
	for nut: MeshInstance3D in scene.find_children("Wheel lug nut*", "MeshInstance3D", true, false):
		var mesh := nut.mesh as ArrayMesh
		if not mesh or mesh.get_surface_count() != 1 or mesh.get_blend_shape_count() != 0:
			continue
		if not first:
			first = mesh
		elif mesh.surface_get_material(0) == first.surface_get_material(0) \
				and mesh.surface_get_primitive_type(0) == first.surface_get_primitive_type(0) \
				and mesh.surface_get_arrays(0) == first.surface_get_arrays(0):
			nut.mesh = first
	return scene
