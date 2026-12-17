extends RefCounted
## Diagnostic-only raster visibility and physics clearance gate. Never use in timed frames.
## Opaque ID override deliberately tests the subject silhouette, not its material fidelity.

static func inspect(tree: SceneTree, camera: Camera3D, subject: Node3D, output: String) -> Dictionary:
	assert(DisplayServer.get_name() != "headless" and output.is_absolute_path())
	var pose := camera.global_transform
	var viewport := camera.get_viewport()
	assert(viewport.get_camera_3d() == camera)
	var query := PhysicsShapeQueryParameters3D.new()
	var sphere := SphereShape3D.new()
	sphere.radius = .35
	query.shape = sphere
	query.transform = Transform3D(Basis.IDENTITY, camera.global_position)
	query.collide_with_areas = false
	query.collide_with_bodies = true
	query.collision_mask = 0xffffffff
	var collisions := camera.get_world_3d().direct_space_state.intersect_shape(query, 64)
	var blocked_by: Array[String] = []
	for hit in collisions:
		blocked_by.append(str(hit.collider.get_path()))
	var original: Array[Dictionary] = []
	var shader := Shader.new()
	shader.code = "shader_type spatial; render_mode unshaded, fog_disabled; uniform vec3 id_color=vec3(1.0,0.0,1.0); void fragment(){ ALBEDO=id_color; }"
	var marker := ShaderMaterial.new()
	marker.shader = shader
	for node in subject.find_children("*", "GeometryInstance3D", true, false):
		if (node is MeshInstance3D or node is MultiMeshInstance3D) and node.is_visible_in_tree() and (node.layers & camera.cull_mask) != 0:
			original.append({"node": node, "material": node.material_override, "overlay": node.material_overlay})
			node.material_override = marker
			node.material_overlay = null
	assert(not original.is_empty())
	for frame in 4:
		await tree.process_frame
		await RenderingServer.frame_post_draw
	var mask := viewport.get_texture().get_image()
	# A second colour rejects unrelated magenta city signs, paint and sky pixels.
	marker.set_shader_parameter("id_color", Vector3(0,1,1))
	for frame in 4:
		await tree.process_frame
		await RenderingServer.frame_post_draw
	var second_mask := viewport.get_texture().get_image()
	assert(second_mask.get_size() == mask.get_size())
	for item in original:
		item.node.material_override = item.material
		item.node.material_overlay = item.overlay
	# Drain the diagnostic draws before any timing/warmup or normal screenshot.
	for frame in 4:
		await tree.process_frame
		await RenderingServer.frame_post_draw
	assert(camera.global_transform == pose)
	for item in original:
		assert(item.node.material_override == item.material and item.node.material_overlay == item.overlay)
	var restored := viewport.get_texture().get_image()
	assert(mask.save_png(output + "-mask.png") == OK)
	assert(second_mask.save_png(output + "-cyan-mask.png") == OK)
	assert(restored.save_png(output + "-restored.png") == OK)
	var pixels := 0
	var left := mask.get_width(); var right := -1
	var top := mask.get_height(); var bottom := -1
	for y in mask.get_height():
		for x in mask.get_width():
			var color := mask.get_pixel(x, y)
			var cyan := second_mask.get_pixel(x, y)
			if color.r > .55 and color.b > .55 and color.g < .15 and cyan.g > .55 and cyan.b > .55 and cyan.r < .15:
				pixels += 1
				left = mini(left, x); right = maxi(right, x)
				top = mini(top, y); bottom = maxi(bottom, y)
	var fraction := float(pixels) / float(mask.get_width() * mask.get_height())
	var width_fraction := float(maxi(0, right-left+1)) / mask.get_width()
	var height_fraction := float(maxi(0, bottom-top+1)) / mask.get_height()
	return {"accepted": blocked_by.is_empty() and fraction >= .025 and width_fraction >= .20 and height_fraction >= .12,
		"method": "two-colour opaque raster ID plus physics clearance", "image_size": [mask.get_width(),mask.get_height()],
		"subject": str(subject.get_path()), "camera": str(pose), "clearance_radius_m": .35,
		"colliders": blocked_by, "marked_instances": original.size(), "visible_pixels": pixels,
		"pixel_fraction": fraction, "width_fraction": width_fraction, "height_fraction": height_fraction,
		"thresholds": {"pixel_fraction": .025, "width_fraction": .20, "height_fraction": .12},
		"scope": "Opaque raster silhouette and 0.35m physics-body clearance; not material fidelity or a full mesh containment proof"}
