extends RefCounted
## The caller suspends its camera update for the one draw used by capture().

var busy := false

static func picture_folder() -> String:
	var pictures := OS.get_system_dir(OS.SYSTEM_DIR_PICTURES)
	if pictures.is_empty() or not pictures.is_absolute_path():
		pictures = OS.get_user_data_dir()
	return pictures.path_join("Harbortown Rollabout")

static func photo_pose(subject: Node3D, camera: Camera3D) -> Transform3D:
	var forward := -subject.global_basis.z.normalized()
	var right := subject.global_basis.x.normalized()
	var bounds := AABB()
	var found_mesh := false
	var to_subject := subject.global_transform.affine_inverse()
	for node in subject.find_children("*", "MeshInstance3D", true, false):
		var part := node as MeshInstance3D
		if not part.is_visible_in_tree() or part.mesh == null:
			continue
		var local_bounds := (to_subject * part.global_transform) * part.get_aabb()
		bounds = bounds.merge(local_bounds) if found_mesh else local_bounds
		found_mesh = true
	var focus := subject.to_global(bounds.get_center()) if found_mesh else subject.global_position + Vector3.UP * 1.4
	var span := maxf(bounds.size.x, bounds.size.z) if found_mesh else 4.0
	var position := focus + forward * maxf(7.0, span * 1.15) \
		+ right * maxf(4.0, span * .55) + Vector3.UP * maxf(5.0, span * .65)
	var pose := Transform3D(camera.global_basis, position)
	return pose.looking_at(focus, Vector3.UP)

func capture(viewport: Viewport, camera: Camera3D, subject: Node3D, folder := "") -> Dictionary:
	if busy:
		return {"ok": false, "error": "A screenshot is already in progress."}
	if not is_instance_valid(viewport) or not is_instance_valid(camera) or not is_instance_valid(subject):
		return {"ok": false, "error": "The camera or subject is unavailable."}
	busy = true
	var destination := folder if not folder.is_empty() else picture_folder()
	if not destination.is_absolute_path() or DirAccess.make_dir_recursive_absolute(destination) != OK:
		busy = false
		return {"ok": false, "error": "The screenshot folder could not be created."}
	var original := camera.global_transform
	var original_fov := camera.fov
	camera.global_transform = photo_pose(subject, camera)
	await RenderingServer.frame_post_draw
	var image := viewport.get_texture().get_image()
	camera.global_transform = original
	camera.fov = original_fov
	if image == null or image.is_empty():
		busy = false
		return {"ok": false, "error": "The screenshot was empty."}
	var path := destination.path_join("harbortown-%d-%d.png" % [Time.get_unix_time_from_system(), Time.get_ticks_usec() % 1000000])
	var result := image.save_png(path)
	busy = false
	if result != OK:
		return {"ok": false, "error": "The screenshot could not be saved."}
	return {"ok": true, "path": path}
