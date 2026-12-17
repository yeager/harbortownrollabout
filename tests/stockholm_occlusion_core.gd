extends SceneTree

func _initialize() -> void:
	var baseline: Array = JSON.parse_string(FileAccess.get_file_as_string("res://docs/test-reviews/stockholm-occlusion-20261215/geometry-before.json"))
	for entry in baseline:
		var home = preload("res://environment/stockholm_apartment.gd").new()
		var pane := StandardMaterial3D.new()
		pane.albedo_color = Color(.3,.4,.5)
		home.build(int(entry.floors),bool(entry.atlas),Color(.7,.5,.4),pane)
		var surfaces := []
		for part: MeshInstance3D in home.find_children("*","MeshInstance3D",true,false):
			for i in part.mesh.get_surface_count():
				var data: Dictionary = RenderingServer.mesh_get_surface(part.mesh.get_rid(),i)
				data.erase("material")
				surfaces.append(var_to_bytes(data).hex_encode().sha256_text())
		assert(surfaces == entry.surfaces,"Visible geometry changed")
		var mesh: Mesh = home.opaque_core_mesh.mesh
		var mat: StandardMaterial3D = mesh.surface_get_material(0)
		assert(mat.transparency == BaseMaterial3D.TRANSPARENCY_DISABLED)
		var bounds: AABB = home.opaque_core_bounds
		var cube := BoxMesh.new()
		cube.size = Vector3.ONE
		var expected := cube.get_faces()
		var actual := mesh.get_faces()
		assert(expected.size() == 36 and actual.size() >= 36)
		for i in 36:
			assert(actual[i].distance_to(expected[i]*bounds.size+bounds.get_center()) < .00001,"Actual core triangles differ")
		var inner := bounds.grow(-.18)
		for yaw in [0.0,PI,.73]:
			var placement := Transform3D(Basis(Vector3.UP,yaw),Vector3(-36,2,-66))
			for corner in 8:
				var world_corner := placement*inner.get_endpoint(corner)
				for face in range(0,36,3):
					var plane := Plane(placement*actual[face],placement*actual[face+1],placement*actual[face+2])
					# Winding is inward in Godot's clockwise mesh convention.
					var side := signf(plane.distance_to(placement*bounds.get_center()))
					assert(plane.distance_to(world_corner)*side > .179,"Occluder leaves solid geometry")
		home.free()
	print("PASS: four unchanged house variants; actual opaque core triangles; 0.18m containment at three rotations")
	quit()
