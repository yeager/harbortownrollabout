extends SceneTree
## Inspect the imported scenes before gameplay adds overlays and dynamic lamps.
const Game := preload("res://scripts/main.gd")
const EnamelImport := preload("res://tools/closed_enamel_import.gd")


func _initialize() -> void:
	_check_shells()
	_check_enamel_vehicle(preload("res://vehicles/a_traktor.glb"), 459, 71)
	_check_enamel_vehicle(preload("res://vehicles/bargare.glb"), 402, 125)
	_check_enamel_vehicle(preload("res://vehicles/classic_fastback.glb"), 124, 61)
	_check_enamel_vehicle(preload("res://vehicles/classic_estate.glb"), 125, 67)
	_check_enamel_vehicle(preload("res://vehicles/electric_sedan.glb"), 148, 55)
	_check_enamel_vehicle(preload("res://vehicles/sport_sedan.glb"), 160, 55)
	_check_enamel_vehicle(preload("res://vehicles/porsje_911_turbo86.glb"), 121, 111)
	_check_enamel_vehicle(preload("res://vehicles/city_bus.glb"), 275, 95)
	_check_enamel_vehicle(preload("res://vehicles/rally_coupe.glb"), 700, 67)
	_check_enamel_vehicle(preload("res://vehicles/ambulance.glb"), 269, 328)
	_check_enamel_vehicle(preload("res://vehicles/brandbil.glb"), 642, 67)
	_check_enamel_vehicle(preload("res://vehicles/ladder_truck.glb"), 814, 132)
	_check_enamel_vehicle(preload("res://vehicles/polisbil.glb"), 248, 135)
	_check_enamel_vehicle(preload("res://vehicles/taxi.glb"), 265, 90)
	_check_enamel_vehicle(preload("res://vehicles/luxury_suv.glb"), 186, 114)
	_check_enamel_vehicle(preload("res://vehicles/police_minibus.glb"), 297, 71)
	var total := 0
	for id in Game.TOURING_CARS + [Game.TUK_TUK, Game.MOTOCROSS, Game.TRAIL_BUGGY, Game.GOLF_CART]:
		var path: String = Game.VEHICLE_SCENES_ALL[id]
		var instance := (load(path) as PackedScene).instantiate()
		if id == Game.CLASSIC_PICKUP:
			_check_pickup_tailgate(instance)
			_check_pickup_finishes(instance)
		var count := 0
		for part: MeshInstance3D in instance.find_children("*", "MeshInstance3D", true, false):
			for surface in part.mesh.get_surface_count():
				var material := part.get_active_material(surface) as BaseMaterial3D
				if not material or material.cull_mode != BaseMaterial3D.CULL_BACK:
					printerr("Expected backface culling on ", path, " / ", part.name, " surface ", surface)
					instance.free()
					quit(1)
					return
				count += 1
		instance.free()
		assert(count > 0, path)
		total += count
	print("Verified backface culling on ", total, " imported vehicle surfaces.")
	quit()


func _check_enamel_vehicle(scene: PackedScene, expected_culled: int, expected_retained: int) -> void:
	var model := scene.instantiate()
	var model_name := scene.resource_path.get_file().get_basename()
	if model_name == "luxury_suv":
		_check_suv_lamps(model)
	var paint: Array = Game.REPAINTABLE.get(model_name, [])
	var glass_count := 0
	var culled := 0
	var retained := 0
	for part: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
		for surface in part.mesh.get_surface_count():
			var material := part.get_active_material(surface) as StandardMaterial3D
			assert(material)
			if model_name == "ladder_truck" and (part.name == &"Windscreen" or part.name.begins_with("Cab side glazing")):
				assert(material.cull_mode == BaseMaterial3D.CULL_DISABLED)
			# The coupe already uses single-sided transparent glass on its two-material roof.
			if model_name == "porsje_911_turbo86" and part.name == &"Curved roof and glazing" and material.resource_name == "Glazing":
				assert(material.cull_mode == BaseMaterial3D.CULL_BACK)
				assert(material.transparency == BaseMaterial3D.TRANSPARENCY_ALPHA_DEPTH_PRE_PASS)
				glass_count += 1
				continue
			if material.cull_mode == BaseMaterial3D.CULL_BACK:
				assert(material.transparency == BaseMaterial3D.TRANSPARENCY_DISABLED)
				assert(material.resource_name not in paint)
				assert(material.resource_name not in ["Rescue red enamel", "city_bus enamel", "Cabin control red", "Tornado red enamel"])
				assert(part.mesh.get_surface_count() == 1)
				assert(EnamelImport._closed_at_all_distances(part.mesh), String(part.name))
				culled += 1
			else:
				assert(material.cull_mode == BaseMaterial3D.CULL_DISABLED)
				retained += 1
	assert(glass_count == (1 if model_name == "porsje_911_turbo86" else 0))
	assert(culled == expected_culled and retained == expected_retained)
	model.free()
	print(scene.resource_path, " surfaces with backface culling ", culled, ", double-sided ", retained)


func _check_shells() -> void:
	var vertices := PackedVector3Array([Vector3.ZERO, Vector3.RIGHT, Vector3.UP, Vector3.BACK])
	var welded := PackedInt32Array([0, 1, 2, 3])
	var shell := PackedInt32Array([0, 1, 2, 0, 3, 1, 0, 2, 3, 1, 3, 2])
	assert(EnamelImport._closed_shell(vertices, welded, shell))
	assert(not EnamelImport._closed_shell(vertices, welded, shell.slice(3)))
	assert(not EnamelImport._closed_shell(vertices, welded, shell + shell.slice(0, 3)))
	var reversed := shell.duplicate()
	reversed.reverse()
	assert(not EnamelImport._closed_shell(vertices, welded, reversed))
	# A closed source is insufficient if simplification opens a seam.
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_INDEX] = shell
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays, [], {0.01: shell.slice(3)})
	assert(not EnamelImport._closed_at_all_distances(mesh))
	var second := shell.duplicate()
	for i in second.size():
		second[i] += 4
	for i in 4:
		vertices.append(vertices[i] + Vector3.RIGHT * 2)
		welded.append(i + 4)
	assert(not EnamelImport._closed_shell(vertices, welded, shell + second))

func _check_suv_lamps(model: Node3D) -> void:
	var skin := TriangleMesh.new()
	var faces := PackedVector3Array()
	for panel_name in ["SUV continuous sculpted body", "Split tailgate"]:
		var panel := model.find_child(panel_name, true, false) as MeshInstance3D
		faces.append_array(panel.transform * panel.mesh.get_faces())
	assert(skin.create_from_faces(faces))
	var carriers := model.find_children("Smoked rear lamp carrier*", "MeshInstance3D", true, false)
	assert(carriers.size() == 2)
	for part: MeshInstance3D in carriers:
		var lamp := TriangleMesh.new()
		assert(lamp.create_from_faces(part.transform * part.mesh.get_faces()))
		var side := signf((part.transform * part.get_aabb()).get_center().x)
		# Follow the lens centre from the hatch onto the curved rear wing.
		for x: float in [.34, .55, .72, .765, .80, .82]:
			var probe := Vector3(side * x, 1.05 + .062 * x, -2.7)
			var body := skin.intersect_ray(probe, Vector3.BACK)
			var face := lamp.intersect_ray(probe, Vector3.BACK)
			var back := lamp.intersect_ray(probe + Vector3.BACK * .74, Vector3.FORWARD)
			assert(not body.is_empty() and not face.is_empty() and not back.is_empty())
			assert(face.position.z < body.position.z and body.position.z < back.position.z)


func _check_pickup_tailgate(model: Node3D) -> void:
	var surfaces := {}
	for label in ["Body and fittings", "Everyday enamel", "Tail lamp", "Reverse lamp"]:
		var part := model.find_child(label, true, false) as MeshInstance3D
		var placement := part.transform
		var parent := part.get_parent() as Node3D
		while parent:
			placement = parent.transform * placement
			parent = parent.get_parent() as Node3D
		var surface := TriangleMesh.new()
		assert(surface.create_from_faces(placement * part.mesh.get_faces()))
		surfaces[label] = surface
	var fittings: TriangleMesh = surfaces["Body and fittings"]
	# Probe the opening behind each tyre, including both upper corners.
	for side in [-1, 1]:
		for axle in [-1.49, 1.49]:
			# The enamel must follow the raised lip above both arch corners.
			for offset in [-.413, .413]:
				var corner := Vector3(side * 1.1, .772, axle + offset)
				var wing: Dictionary = surfaces["Everyday enamel"].intersect_ray(corner, Vector3.LEFT * side)
				assert(not wing.is_empty() and wing.position.x * side > .91)
			for offset in [-.39, -.22, 0, .22, .39]:
				for height in [.35, .59, .77]:
					var origin := Vector3(side * 1.1, height, axle + offset)
					var hit := fittings.intersect_ray(origin, Vector3.LEFT * side)
					assert(not hit.is_empty() and hit.position.x * side > .43)
	var grip := fittings.intersect_ray(Vector3(0, 1.217, -3), Vector3.BACK)
	var recess := fittings.intersect_ray(Vector3(0, 1.18, -3), Vector3.BACK)
	assert(not grip.is_empty() and not recess.is_empty())
	assert(grip.position.z < recess.position.z - .02)
	for side in [-1, 1]:
		for label in ["Tail lamp", "Reverse lamp"]:
			var height := 1.094 if label == "Tail lamp" else .927
			for dx in [-.04, 0, .04]:
				var probe := Vector3(side * .805 + dx, height, -3)
				var lens: Dictionary = surfaces[label].intersect_ray(probe, Vector3.BACK)
				var bezel := fittings.intersect_ray(probe, Vector3.BACK)
				var paint: Dictionary = surfaces["Everyday enamel"].intersect_ray(probe, Vector3.BACK)
				assert(not lens.is_empty() and not bezel.is_empty() and not paint.is_empty())
				assert(lens.position.z < bezel.position.z and bezel.position.z < paint.position.z)


func _check_pickup_finishes(model: Node3D) -> void:
	var body := model.find_child("Body and fittings", true, false) as MeshInstance3D
	var finish := body.get_active_material(0) as StandardMaterial3D
	assert(finish.roughness_texture and finish.roughness_texture == finish.metallic_texture)
	assert(finish.roughness_texture_channel == BaseMaterial3D.TEXTURE_CHANNEL_GREEN)
	assert(finish.metallic_texture_channel == BaseMaterial3D.TEXTURE_CHANNEL_BLUE)
	var atlas := finish.roughness_texture.get_image()
	var wheels := model.find_children("Tire and alloy*", "MeshInstance3D", true, false)
	assert(wheels.size() == 4)
	for part: MeshInstance3D in [body] + wheels:
		assert(part.get_active_material(0) == finish)
		var data := part.mesh.surface_get_arrays(0)
		var colours: PackedColorArray = data[Mesh.ARRAY_COLOR]
		var uv: PackedVector2Array = data[Mesh.ARRAY_TEX_UV]
		var seen := {}
		for i in uv.size():
			var sample := atlas.get_pixelv(Vector2i(uv[i] * Vector2(atlas.get_size())))
			var tint := colours[i]
			if tint.r > .9 and tint.b < .65:
				assert(sample.b < .05 and sample.g > .28)
				seen.cream = true
			elif tint.r > .65 and tint.b > .7:
				assert(sample.b > .55 and sample.g < .3)
				seen.chrome = true
			elif part != body and tint.r < .03 and tint.b > .02:
				assert(sample.b < .02 and sample.g > .8)
				seen.rubber = true
		assert(seen.has("chrome") and seen.has("cream"))
		assert(part == body or seen.has("rubber"))
