extends RefCounted
## Source triangles only: does not imply actual GPU visibility, LOD or MSAA coverage.
static func inspect(game: Node, camera: Camera3D, pixel: Vector2, image_size: Vector2i) -> Dictionary:
	assert(image_size.x > 0 and image_size.y > 0)
	var viewport_rect := camera.get_viewport().get_visible_rect()
	var viewport_pixel := viewport_rect.position+pixel*viewport_rect.size/Vector2(image_size)
	var origin := camera.project_ray_origin(viewport_pixel)
	var target := origin+camera.project_ray_normal(viewport_pixel)*camera.far
	var hits := []
	for part: MeshInstance3D in game.find_children("*","MeshInstance3D",true,false):
		if part.mesh == null or not part.is_visible_in_tree() or part.layers & camera.cull_mask == 0:
			continue
		var inverse := part.global_transform.affine_inverse()
		var start := inverse*origin
		var end := inverse*target
		if part.get_aabb().intersects_segment(start,end) == null:
			continue
		var faces := part.mesh.get_faces()
		var nearest := INF
		var triangle := -1
		var facing := 0.0
		for i in range(0,faces.size(),3):
			var hit = Geometry3D.segment_intersects_triangle(start,end,faces[i],faces[i+1],faces[i+2])
			if hit != null:
				var distance := origin.distance_to(part.global_transform*Vector3(hit))
				if distance < nearest:
					nearest = distance
					triangle = i/3
					facing = (faces[i+1]-faces[i]).cross(faces[i+2]-faces[i]).normalized().dot((end-start).normalized())
		if triangle < 0: continue
		var materials := []
		for surface in part.mesh.get_surface_count():
			var material := part.get_active_material(surface)
			materials.append({"class":material.get_class() if material else "none","name":material.resource_name if material else "none","path":material.resource_path if material else "none","cull":material.cull_mode if material is BaseMaterial3D else -1,"transparency":material.transparency if material is BaseMaterial3D else -1})
		hits.append({"path":str(game.get_path_to(part)),"distance":nearest,"source_triangle":triangle,"normal_dot_ray":facing,"lod_bias":part.lod_bias,"ignore_occlusion":part.ignore_occlusion_culling,"materials":materials})
	hits.sort_custom(func(a,b):return a.distance < b.distance)
	return {"pixel":str(pixel),"viewport_pixel":str(viewport_pixel),"viewport_rect":str(viewport_rect),"image_size":str(image_size),"origin":str(origin),"target":str(target),"hits":hits.slice(0,12),"note":"Lod0 source triangles, not actual GPU visibility or multisample coverage"}
