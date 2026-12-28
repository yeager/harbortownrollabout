@tool
extends "res://tools/model_surface_import.gd"

func _post_import(scene: Node) -> Object:
	super._post_import(scene)
	# The tyre mesh has metre-scale UVs. Keep the shared seat rubber unchanged.
	var finishes := {}
	for wheel in scene.find_children("All terrain tire*", "MeshInstance3D", true, false):
		for index in wheel.mesh.get_surface_count():
			var source := wheel.get_active_material(index) as StandardMaterial3D
			if not finishes.has(source):
				var rubber := source.duplicate() as StandardMaterial3D
				rubber.detail_enabled = false
				rubber.normal_enabled = true
				rubber.normal_texture = rubber.detail_normal
				rubber.normal_scale = .65
				rubber.albedo_color *= Color(.92, .92, .92)
				rubber.uv2_triplanar = false
				rubber.uv1_scale = Vector3.ONE * 5.0
				finishes[source] = rubber
			wheel.set_surface_override_material(index, finishes[source])
	return scene
