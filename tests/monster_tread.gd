extends SceneTree

func _initialize() -> void:
	var model := preload("res://vehicles/monster_truck.glb").instantiate()
	# Each piston carries both seats. Each cap carries eight nuts and each
	# graphite axle carries its own housing. The pickup still hides the bolts.
	for spec in [["Shock absorber piston rod*",4,564], ["Wheel hub cap*",4,924],
			["Wheel bolt beadlock*",4,1088], ["Solid axle*",2,584], ["Differential cover bolt*",2,680]]:
		var parts := model.find_children(spec[0], "MeshInstance3D", true, false)
		assert(parts.size() == spec[1])
		for part: MeshInstance3D in parts:
			assert(part.mesh.get_surface_count() == 1)
			assert(part.mesh.get_faces().size() == spec[2]*3)
	for pattern in ["Suspension spring*", "Solid axle*"]:
		var part := model.find_child(pattern, true, false) as MeshInstance3D
		var finish := part.get_active_material(0) as StandardMaterial3D
		assert(finish.normal_enabled and finish.normal_texture and finish.roughness_texture)
		assert((finish.metallic_texture != null) == (pattern == "Solid axle*"))
	var rod := model.find_child("Shock absorber piston rod*", true, false) as MeshInstance3D
	var metal := rod.get_active_material(0) as StandardMaterial3D
	assert(metal.detail_enabled and metal.detail_uv_layer == BaseMaterial3D.DETAIL_UV_1)
	assert(not metal.uv2_triplanar and metal.roughness_texture and metal.metallic_texture)
	var wheels := model.find_children("All terrain tire*", "MeshInstance3D", true, false)
	assert(wheels.size() == 4)
	for wheel: MeshInstance3D in wheels:
		var chevrons := 0
		for surface in wheel.mesh.get_surface_count():
			var rubber := wheel.get_active_material(surface) as StandardMaterial3D
			assert(rubber.normal_enabled and rubber.normal_texture and rubber.roughness_texture)
			assert(not rubber.detail_enabled and not rubber.uv2_triplanar)
			var arrays := wheel.mesh.surface_get_arrays(surface)
			assert(arrays[Mesh.ARRAY_TEX_UV] != null)
			if rubber.resource_name != "Chevron tread":
				continue
			chevrons += 1
			assert(rubber.vertex_color_use_as_albedo and rubber.albedo_color.r < .4)
			var colours: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
			var low := 1.0
			var high := 0.0
			for colour in colours:
				low = minf(low, colour.r)
				high = maxf(high, colour.r)
			assert(high - low > .30)
		assert(chevrons == 1)
	model.free()
	print("Four tyres with distinct crown wear and UV-mapped rubber verified.")
	quit()
