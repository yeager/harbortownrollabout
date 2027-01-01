@tool
extends "res://tools/closed_enamel_import.gd"

func _post_import(scene: Node) -> Object:
	super._post_import(scene)
	_share_dial_marks(scene, "Loading lip fastener*")
	# The grip shares graphite with the cab. Only the bed receives tyre wear.
	for label: String in ["Deck grip", "Deck traction tracks", "Flatbed loading lip"]:
		var part := scene.find_child(label, true, false) as MeshInstance3D
		var steel := part.get_active_material(0).duplicate() as StandardMaterial3D
		# Keep the brushed grain continuous around the folded loading edge.
		if label == "Flatbed loading lip":
			steel.albedo_color = Color("#99a1a1")
			steel.roughness = .36
			part.mesh.surface_set_material(0, steel)
			continue
		steel.detail_enabled = false
		steel.uv2_triplanar = false
		steel.normal_enabled = true
		steel.normal_texture = preload("res://art/surfaces/machined_normal.png")
		steel.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
		if label == "Deck grip":
			# Draw the grip before the covered enamel when the depth prepass is off.
			steel.render_priority = -1
			# The top face occupies U .625–.875 and V .25–.50.
			steel.uv1_scale = Vector3(4, 4, 1)
			steel.uv1_offset = Vector3(-2.5, -1, 0)
			steel.albedo_color = Color.WHITE
			steel.albedo_texture = preload("res://art/surfaces/recovery_deck.png")
			steel.roughness_texture = steel.albedo_texture
			steel.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_ALPHA
			steel.roughness = 1.0
			steel.normal_scale = .35
			Surface.apply_microfinish(steel, "brushed")
		else:
			steel.uv1_scale = Vector3.ONE * .5
			steel.metallic = .62
			steel.roughness = .50
			steel.albedo_color = Color("#6f7879")
			steel.normal_scale = .22
		part.mesh.surface_set_material(0, steel)
	return scene
