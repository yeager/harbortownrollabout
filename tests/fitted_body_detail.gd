extends SceneTree
## Fitted bodies loaded at run time need mipmaps, anisotropic filtering and shell LODs.
## Run with HARBORTOWN_VEHICLE_BODIES=res://vehicle_bodies in the editor build.


func _initialize() -> void:
	run.call_deferred()


func run() -> void:
	var loader = load("res://scripts/local_vehicle_bodies.gd").new()
	assert(not loader.folder.is_empty(), "Set HARBORTOWN_VEHICLE_BODIES")
	for key in ["helicopter", "medical", "patrol", "museum_mustang", "museum_spitfire", "museum_transport", "museum_twin", "museum_triplane", "museum_chin_fighter", "museum_camo_jet", "museum_silver_jet", "museum_twin_tail", "museum_tall_tail", "red", "steel", "tridem"]:
		var body: Node3D = loader._load_shell(key)
		assert(body, key)
		var textures := 0
		var shell := 0
		for part: MeshInstance3D in body.find_children("*", "MeshInstance3D", true, false):
			for surface in part.mesh.get_surface_count():
				var data := RenderingServer.mesh_get_surface(part.mesh.get_rid(), surface)
				if not data.get("lods", []).is_empty():
					shell = maxi(shell, part.mesh.surface_get_array_index_len(surface) / 3)
				var material := part.get_active_material(surface) as BaseMaterial3D
				if not material:
					continue
				if key == "museum_triplane":
					_check_triplane_paint(material)
				for slot in BaseMaterial3D.TEXTURE_MAX:
					var texture := material.get_texture(slot)
					if not texture:
						continue
					textures += 1
					assert(texture.get_image().has_mipmaps(), "%s: texture slot %d has no mipmaps" % [key, slot])
					assert(material.texture_filter == BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC, key)
		assert(textures > 0, key)
		assert(shell > 10000, "%s: dense shell has no LODs" % key)
		body.free()
	# Parked cars keep their own 1024 pixel textures.
	loader.parking_images = loader.ParkingImages.new()
	GLTFDocument.register_gltf_document_extension(loader.parking_images)
	var parked: Node = loader._decode(loader.folder.path_join("red.glb")).instantiate()
	var largest := 0
	for part: MeshInstance3D in parked.find_children("*", "MeshInstance3D", true, false):
		var material := part.get_active_material(0) as BaseMaterial3D
		if material and material.albedo_texture:
			largest = maxi(largest, material.albedo_texture.get_width())
	assert(largest == 1024)
	parked.free()
	loader.stop_loading()
	print("Fitted body detail: mipmaps, filtering and shell LODs verified on 16 models; parked textures stay at 1024.")
	quit()


func _check_triplane_paint(material: BaseMaterial3D) -> void:
	# Sample the fitted atlas, excluding pale insignia and dark mechanical parts.
	var colour := material.albedo_texture.get_image()
	var surface := material.roughness_texture.get_image()
	assert(colour.get_size() == surface.get_size())
	assert(material.roughness_texture_channel == BaseMaterial3D.TEXTURE_CHANNEL_GREEN)
	var red := 0
	var satin := 0
	for y in range(8, colour.get_height(), 16):
		for x in range(8, colour.get_width(), 16):
			var paint := colour.get_pixel(x, y)
			if paint.r - maxf(paint.g, paint.b) < .28:
				continue
			red += 1
			var roughness := surface.get_pixel(x, y).g * material.roughness
			if roughness >= .40 and roughness <= .75:
				satin += 1
	assert(red > 1000 and satin >= .95 * red, "Check the triplane's red fabric finish")
