@tool
extends EditorScenePostImport

func _post_import(scene: Node) -> Object:
	# The GLB shares one red material between the shell and cabin controls.
	# Give the controls a separate name so neither workshop tint nor mud reaches them.
	var controls: StandardMaterial3D
	var body: StandardMaterial3D
	for part: MeshInstance3D in scene.find_children("*", "MeshInstance3D", true, false):
		for surface in part.mesh.get_surface_count():
			var base := part.get_active_material(surface) as StandardMaterial3D
			if not base or base.resource_name != "Tornado red enamel":
				continue
			if part.name.begins_with("Gauge needle") or part.name.begins_with("Rear seat buckle release"):
				if not controls:
					controls = base.duplicate()
					controls.resource_name = "Cabin control red"
					controls.metallic = 0.0
					controls.roughness = .46
				part.set_surface_override_material(surface, controls)
			else:
				body = base
	if body:
		# Keep the solid colour on the existing shader variant. Grain maps cost
		# several milliseconds on close doors in the Compatibility renderer.
		body.albedo_color *= Color(.8225, .8225, .8225)
		body.metallic = 0.0
		body.metallic_specular = .48
		body.roughness = .255
	preload("res://tools/closed_enamel_import.gd").cull_closed_parts(scene)
	return scene
