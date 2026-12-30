@tool
extends "res://tools/solid_enamel_import.gd"

func apply_finish(mat: StandardMaterial3D) -> void:
	if mat.resource_name == "Rescue red enamel":
		super.apply_finish(mat)

func _post_import(scene: Node) -> Object:
	super._post_import(scene)
	# The shutters share the original metal with mirrors and instruments.
	var finishes: Dictionary[String, StandardMaterial3D] = {}
	var glazing := {}
	for part: MeshInstance3D in scene.find_children("*", "MeshInstance3D", true, false):
		# The cab becomes transparent only when the game fits the truck.
		if part.name == &"Windscreen" or part.name.begins_with("Cab side glazing"):
			glazing[part.mesh] = true
			continue
		var shutter := part.name.begins_with("Ribbed aluminium locker shutter")
		if not shutter and not part.name.begins_with("Road tire"):
			continue
		var kind := "brushed" if shutter else "rubber"
		if not finishes.has(kind):
			var mat := part.mesh.surface_get_material(0).duplicate() as StandardMaterial3D
			mat.resource_name = "Satin locker aluminium" if shutter else "Ladder tyre rubber"
			mat.roughness = .43 if shutter else .84
			mat.metallic = .85 if shutter else 0.0
			mat.normal_enabled = true
			mat.normal_texture = preload("res://art/surfaces/machined_normal.png") if shutter else preload("res://art/surfaces/fine_grain_normal.png")
			mat.normal_scale = .32 if shutter else .55
			mat.uv1_scale = Vector3(3, 10, 1) if shutter else Vector3(24, 8, 1)
			Surface.apply_microfinish(mat, kind)
			finishes[kind] = mat
		part.mesh.surface_set_material(0, finishes[kind])
	preload("res://tools/closed_enamel_import.gd").cull_closed_parts(scene, glazing)
	return scene
