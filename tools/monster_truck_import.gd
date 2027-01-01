@tool
extends "res://tools/model_surface_import.gd"

func _post_import(scene: Node) -> Object:
	super._post_import(scene)
	# Use the authored UVs so the grain follows the moving springs and axle tubes.
	for part: MeshInstance3D in scene.find_children("*", "MeshInstance3D", true, false):
		for index in part.mesh.get_surface_count():
			var mat := part.get_active_material(index) as StandardMaterial3D
			if not mat: continue
			if mat.resource_name.begins_with("Brushed") and mat.uv2_triplanar:
				mat.detail_uv_layer = BaseMaterial3D.DETAIL_UV_1
				mat.uv2_triplanar = false
				mat.uv1_scale = Vector3.ONE * 5.0
			if mat.normal_enabled or mat.resource_name not in ["Candy apple red", "Graphite tube frame"]:
				continue
			var painted := mat.resource_name == "Candy apple red"
			Surface.apply_microfinish(mat, "paint" if painted else "brushed")
			mat.normal_texture = mat.detail_normal
			mat.normal_enabled = true
			mat.normal_scale = .18 if painted else .28
			mat.uv1_scale = Vector3.ONE * 6.0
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
