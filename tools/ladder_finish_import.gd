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
		# Keep the separate fog lamp optics and rubber bezels on the light apron.
		if part.name.begins_with("Front bumper ") and part.mesh.surface_get_material(0).resource_name.begins_with("Rescue red enamel"):
			if not finishes.has("bumper"):
				var enamel := StandardMaterial3D.new()
				enamel.resource_name = "Ladder bumper enamel"
				enamel.albedo_color = Color("#c2c5c3")
				enamel.roughness = .36
				enamel.metallic_specular = .32
				enamel.normal_enabled = true
				enamel.normal_texture = preload("res://art/surfaces/fine_grain_normal.png")
				enamel.normal_scale = .28
				enamel.uv1_scale = Vector3.ONE * 12.0
				Surface.apply_microfinish(enamel, "paint")
				finishes["bumper"] = enamel
			part.mesh.surface_set_material(0, finishes["bumper"])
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
	_share_fittings(scene)
	return scene

# Retain independent mounts for the working ladder, wheels and lockers.
static func _share_fittings(scene: Node) -> void:
	var originals := {}
	for part: MeshInstance3D in scene.find_children("*", "MeshInstance3D", true, false):
		var mesh := part.mesh as ArrayMesh
		if not mesh or mesh.get_surface_count() != 1 or mesh.get_blend_shape_count() or part.skin:
			continue
		var arrays := mesh.surface_get_arrays(0)
		var key := [String(part.name).get_slice("_", 0), mesh.surface_get_material(0),
			mesh.surface_get_primitive_type(0), hash(arrays)]
		if not originals.has(key):
			originals[key] = mesh
			continue
		var first: ArrayMesh = originals[key]
		if first != mesh and first.surface_get_arrays(0) == arrays \
				and preload("res://scripts/native_mesh_lods.gd").decode(first, 0) == preload("res://scripts/native_mesh_lods.gd").decode(mesh, 0):
			part.mesh = first
