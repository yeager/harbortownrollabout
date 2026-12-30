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
		var door := bakery.find_child("Bakery glazed door", true, false) as MeshInstance3D
		var fittings: Array[PackedVector3Array] = [PackedVector3Array(), PackedVector3Array()]
		var finishes: Array[Material] = [null, null]
		for part: MeshInstance3D in door.find_children("*", "MeshInstance3D", false, false):
			if part.name == "Bakery door kick plate":
				continue
			var index := 0 if part.name.contains("screw") else 1
			if finishes[index] == null:
				finishes[index] = part.get_active_material(0)
			assert(part.get_active_material(0) == finishes[index])
			fittings[index].append_array(part.transform * part.mesh.get_faces())
		var sheets := bakery.find_child("Graphite pitched roof", true, false) as MeshInstance3D
		var steel := bakery.find_child("Standing seams on roof slope", true, false) as MeshInstance3D
		var sources := [sheets.get_active_material(0), steel.get_active_material(0)]
		var metal: Array[PackedVector3Array] = [PackedVector3Array(), PackedVector3Array()]
		for item: MeshInstance3D in sheets.get_parent().find_children("*", "MeshInstance3D", false, false):
			var group_index := sources.find(item.get_active_material(0))
			if group_index >= 0:
				metal[group_index].append_array(item.transform * item.mesh.get_faces())
		var stack := bakery.find_child("Staggered chimney brickwork", true, false) as MeshInstance3D
		var original_stack := stack.mesh
		var trim_colors: Array[Color] = []
		for part: MeshInstance3D in bakery.find_children("Upper window*", "MeshInstance3D", true, false):
			trim_colors.append(part.get_active_material(0).albedo_color)
		assert(trim_colors.size() == 9 and trim_colors.count(trim_colors[0]) in [3, 6])
		var grouped := {}
		var materials := {}
		for title in ["Shop window jamb", "Oak bread shelf", "Awning mounting bolt"]:
			var parts := bakery.find_children(title + "*", "MeshInstance3D", true, false)
			assert(parts.size() == 4)
			grouped[title] = PackedVector3Array()
			materials[title] = parts[0].get_active_material(0)
			for part: MeshInstance3D in parts:
				assert(part.get_active_material(0) == materials[title])
				grouped[title].append_array(bakery.global_transform.affine_inverse() * part.global_transform * part.mesh.get_faces())
		display.install(bakery)
		assert(bakery.find_child("Bakery signboard",true,false).material_override == display.fascia)
		for title in grouped:
			var batch := bakery.get_node(title + " group") as MeshInstance3D
			assert(batch.mesh == display.fittings[title])
			assert(batch.get_active_material(0) == materials[title])
			var vertices := batch.mesh.get_faces()
			assert(vertices.size() == grouped[title].size())
			for i in vertices.size():
				assert(vertices[i].distance_to(grouped[title][i]) < .00001)
		check_braces(bakery, display.awning_brace)
		assert(stack.mesh == display.brickwork)
		assert(stack.mesh.get_faces() == original_stack.get_faces())
		# Inspect the serialized index buffers because surface_get_lods is not script-bound.
		var surfaces := display.brickwork._get_surfaces()
		assert(surfaces.size() == 6)
		var total := 0
		for i in surfaces.size():
			assert(stack.get_active_material(i) == original_stack.surface_get_material(i))
			var lods: Array = surfaces[i].lods
			assert(lods.size() == 2 and is_equal_approx(lods[0], .013))
			var packed: PackedByteArray = lods[1]
			assert(surfaces[i].vertex_count < 65536)
			assert(packed.size() * 10 == surfaces[i].index_data.size())
			total += packed.size()
		assert(total == 396 * 2 * 3 * 2, "Two distant triangles per brick with 16-bit indices")
		assert(metal[0].size() == 2256 and metal[1].size() == 5532)
		for group_index in 2:
			var title := "Bakery roof sheets" if group_index == 0 else "Bakery folded steel"
			var assembly := bakery.find_child(title, true, false) as MeshInstance3D
			assert(assembly.mesh == display.roof[group_index])
			assert(assembly.get_active_material(0) == (display.roof_finish if group_index == 0 else sources[1]))
			var faces := assembly.transform * assembly.mesh.get_faces()
			assert(faces.size() == metal[group_index].size())
			# Allow 0.15 mm for vertex compression over the combined 13 m span.
			for vertex in faces.size():
				assert(faces[vertex].distance_to(metal[group_index][vertex]) < .00015)
		var pane_glass := bakery.find_child("Door glass", true, false) as MeshInstance3D
		assert(pane_glass.material_override == display.door_glass)
		assert(door.get_child_count() == 3)
		for index in 2:
			var group := door.get_node("Door screws" if index == 0 else "Door pull assembly") as MeshInstance3D
			assert(group.mesh == display.hardware[index] and group.get_active_material(0) == finishes[index])
			var actual := group.transform * group.mesh.get_faces()
			assert(actual.size() == fittings[index].size() and not actual.is_empty())
			for vertex in actual.size():
				assert(actual[vertex].distance_to(fittings[index][vertex]) < .00001)
		var frames := bakery.find_child("Bakery window trim", true, false) as MultiMeshInstance3D
		var glass := bakery.find_child("Bakery glazing", true, false) as MultiMeshInstance3D
		var flashing := bakery.find_child("Bakery window flashings",true,false) as MultiMeshInstance3D
		assert(flashing.multimesh == display.metal_rows and flashing.multimesh.instance_count == 6)
		var folds := flashing.multimesh.mesh.get_faces()
		assert(folds.size() == 24*36)
		for x: float in [-4.08,0.0,4.08]:
			# Check the underside just inside the front of the wooden support.
			for point in [Vector3(x,3.8955,5.756), Vector3(x,5.465,5.720)]:
				var bottom := INF
				for k in range(0,folds.size(),3):
					var hit = Geometry3D.segment_intersects_triangle(point-Vector3.UP*.01,
						point+Vector3.UP*.05,folds[k],folds[k+1],folds[k+2])
					if hit != null: bottom = minf(bottom,hit.y)
				assert(bottom <= point.y and bottom >= point.y-.003)
		assert(frames.multimesh == display.trim_rows and frames.multimesh.instance_count == 6)
		assert(glass.multimesh == display.window_panes and glass.multimesh.instance_count == 21)
		assert(glass.material_override == display.glazing)
		var service := bakery.find_child("Bakery service entrance",true,false) as MeshInstance3D
		assert(service.mesh == display.rear_joinery and service.mesh.get_surface_count() == 1)
		var rear := service.get_aabb()
		assert(rear.end.z >= -5.65 and rear.position.z > -6.1)
		assert(rear.position.y <= 0.0 and is_equal_approx(rear.end.y,5.95))
		for point in service.mesh.get_faces():
			if absf(point.x) < 6.0: assert(point.y < 3.0)
		assert(service.get_active_material(0) == frames.multimesh.mesh.surface_get_material(0))
		if DisplayServer.get_name() != "headless":
			for i in 3:
				var at := glass.multimesh.get_instance_transform(18+i)
				var opening := at * glass.multimesh.mesh.get_aabb()
				assert(is_equal_approx(opening.get_center().x,(i-1)*4.08))
				assert(opening.end.y < 2.7 and opening.position.y > 1.3)
				assert(is_equal_approx(opening.position.z,-5.905))
				if i == 1:
					assert(opening.size.x > 1.78, "Both door leaves must share one illuminated pane")
		assert(frames.multimesh.mesh.get_faces().size() == 9 * 12 * 3)
		var timber := frames.multimesh.mesh
		assert(timber.get_surface_count() == 1)
		var paint := timber.surface_get_material(0) as StandardMaterial3D
		assert(paint.vertex_color_use_as_albedo and paint.vertex_color_is_srgb)
		assert(paint.cull_mode == BaseMaterial3D.CULL_BACK)
		var colors: PackedColorArray = timber.surface_get_arrays(0)[Mesh.ARRAY_COLOR]
		assert(colors.size() == 9 * 24)
		for i in colors.size():
			var tint := trim_colors[i / 24]
			for channel in 3:
				assert(absf(tint[channel] - colors[i][channel]) <= 1.0 / 255.0)
		assert(glass.multimesh.mesh.get_faces().size() == 12 * 3)
		# The dummy renderer returns identity for every MultiMesh transform.
		if DisplayServer.get_name() != "headless":
			for i in 6:
				var row := frames.multimesh.get_instance_transform(i)
				assert(flashing.multimesh.get_instance_transform(i).is_equal_approx(row))
				var outward: Vector3 = [Vector3.BACK, Vector3.RIGHT, Vector3.FORWARD, Vector3.LEFT, Vector3.RIGHT, Vector3.LEFT][i]
				assert(row.basis.z.is_equal_approx(outward))
				var face := 6.35 if i % 2 or i >= 4 else 5.65
				for j in 3:
					var at := glass.multimesh.get_instance_transform(i * 3 + j)
					assert(at.is_equal_approx(row * original[j]))
					assert(is_equal_approx(at.origin.dot(outward), face + .086))
					assert(at.origin.y > 4.0 if i < 4 else is_equal_approx(at.origin.y,2.08))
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
		for material in [display.crust,display.backing,display.door_glass,display.fascia]:
			assert(is_equal_approx(material.get_shader_parameter("night"),value))
	print("Both shelf meshes preserve the full triangle stream and share daylight transitions.")
	quit()

func check_braces(bakery: Node3D, shared: Mesh) -> void:
	var arms := bakery.find_children("Awning bracket*", "MeshInstance3D", true, false)
	var canopy := bakery.find_child("Bakery awning", true, false) as MeshInstance3D
	var plates := bakery.find_children("Awning mounting plate*", "MeshInstance3D", true, false)
	assert(arms.size() == 2 and plates.size() == 2)
	assert(shared.get_faces().size() == 60 * 3)
	for plate: MeshInstance3D in plates:
		var arm := (arms[0] if arms[0].position.x == plate.position.x else arms[1]) as MeshInstance3D
		assert(arm.position == plate.position and arm.mesh == shared)
		assert(arm.get_active_material(0) == plate.get_active_material(0))
		var overlap := plate.get_aabb().end.z - arm.get_aabb().position.z
		assert(overlap > 0 and overlap < .003)
		var contacts := AABB()
		var first := true
		for point in shared.get_faces():
			var local := canopy.to_local(arm.to_global(point))
			var inset := local.y - canopy.get_aabb().position.y
			assert(inset < .003)
			if inset >= 0:
				assert(canopy.get_aabb().has_point(local))
				contacts = AABB(local, Vector3.ZERO) if first else contacts.expand(local)
				first = false
		assert(contacts.size.z > 1.0, "Both ends must seat under the canopy")
