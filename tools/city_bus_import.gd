@tool
extends "res://tools/closed_enamel_import.gd"

func _post_import(scene: Node) -> Object:
	super._post_import(scene)
	# The GLB exports separate copies, including two lengths of door rail.
	# Share only exact matches within each family. Nodes keep their own poses.
	for pattern in ["Wheel lug nut*", "Window pillar*", "Passenger door upright*",
			"Passenger door cross rail*", "Passenger door lower panel*", "Skirt mounting trim*",
			"Seat cushion*", "Seat back shell*", "Seat back upholstery*", "Seat pedestal*"]:
		var originals: Array[ArrayMesh] = []
		for part: MeshInstance3D in scene.find_children(pattern, "MeshInstance3D", true, false):
			var mesh := part.mesh as ArrayMesh
			if not mesh or mesh.get_surface_count() != 1 or mesh.get_blend_shape_count() != 0:
				continue
			for original in originals:
				if mesh.surface_get_material(0) == original.surface_get_material(0) \
						and mesh.surface_get_primitive_type(0) == original.surface_get_primitive_type(0) \
						and mesh.surface_get_arrays(0) == original.surface_get_arrays(0):
					part.mesh = original
					break
			if part.mesh == mesh and not originals.has(mesh):
				originals.append(mesh)
	return scene
