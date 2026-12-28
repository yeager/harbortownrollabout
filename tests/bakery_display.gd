extends SceneTree

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var display := preload("res://scripts/bakery_display.gd").new()
	var expected: Array[Vector3] = []
	for copy in 2:
		var bakery := preload("res://environment/bageri.glb").instantiate()
		root.add_child(bakery)
		var loaves := bakery.find_children("Bread in the window*", "MeshInstance3D", true, false)
		assert(loaves.size() == 24)
		for loaf: MeshInstance3D in loaves:
			for vertex in loaf.mesh.get_faces():
				expected.append(loaf.global_transform * vertex)
		var original: Array[Transform3D] = []
		for pane: MeshInstance3D in bakery.find_children("Insulated glazing*", "MeshInstance3D", true, false):
			if not pane.name.begins_with("Insulated glazing display"):
				original.append(pane.transform)
		assert(original.size() == 3)
		display.install(bakery)
		var frames := bakery.find_child("Bakery upper trim", true, false) as MultiMeshInstance3D
		var glass := bakery.find_child("Bakery upper glazing", true, false) as MultiMeshInstance3D
		assert(frames.multimesh == display.trim_rows and frames.multimesh.instance_count == 4)
		assert(glass.multimesh == display.upper_panes and glass.multimesh.instance_count == 12)
		assert(glass.material_override == display.glazing)
		assert(frames.multimesh.mesh.get_faces().size() == 9 * 12 * 3)
		assert(glass.multimesh.mesh.get_faces().size() == 12 * 3)
		# The dummy renderer returns identity for every MultiMesh transform.
		if DisplayServer.get_name() != "headless":
			for i in 4:
				var row := frames.multimesh.get_instance_transform(i)
				var outward: Vector3 = [Vector3.BACK, Vector3.RIGHT, Vector3.FORWARD, Vector3.LEFT][i]
				assert(row.basis.z.is_equal_approx(outward))
				var face := 6.35 if i % 2 else 5.65
				for j in 3:
					var at := glass.multimesh.get_instance_transform(i * 3 + j)
					assert(at.is_equal_approx(row * original[j]))
					assert(is_equal_approx(at.origin.dot(outward), face + .086))
					assert(at.origin.y > 4.0)
		assert(not bakery.find_child("*cladding course*", true, false))
		for title in ["Timber house shell", "Bakery timber gables"]:
			var wall := bakery.find_child(title, true, false) as MeshInstance3D
			assert(wall.get_active_material(0) == display.siding)
		assert(not bakery.find_child("Bread in the window*", true, false))
		var panels := bakery.find_children("Bread display", "MeshInstance3D", true, false)
		assert(panels.size() == 2)
		var offset := 0
		for panel: MeshInstance3D in panels:
			assert(panel.mesh == display.shelves[panel.get_parent().name] and panel.mesh.get_surface_count() == 1)
			for vertex in panel.mesh.get_faces():
				assert(expected[offset].distance_to(panel.global_transform * vertex) < .00001)
				offset += 1
		assert(offset == expected.size())
		expected.clear()
		bakery.free()
	for value in [0.0, .45, 1.0, 0.0]:
		display.set_night(value)
		for material in [display.crust,display.backing]:
			assert(is_equal_approx(material.get_shader_parameter("night"),value))
	print("Both shelf meshes preserve the full triangle stream and share daylight transitions.")
	quit()
