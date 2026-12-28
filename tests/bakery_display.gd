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
		display.install(bakery)
		var rear := bakery.find_child("Rear bakery windows",true,false) as Node3D
		assert(rear.find_children("*","MeshInstance3D",false,false).size() == 4)
		for pane: MeshInstance3D in rear.find_children("*","MeshInstance3D",false,false):
			assert((rear.transform * pane.transform * pane.get_aabb()).end.z < -5.59)
			assert(pane.mesh == display.window_trim or pane.material_override == display.glazing)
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
