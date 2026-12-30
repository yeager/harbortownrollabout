@tool
extends "res://tools/model_surface_import.gd"

# A small repeating strip keeps both hems on the fabric at every mesh detail level.
# The neutral padding above and below the tape prevents wrap onto the middle panel.
static func _binding() -> ImageTexture:
	var strip := Image.create(16, 128, false, Image.FORMAT_RGBA8)
	strip.fill(Color("#383b3c00"))
	strip.fill_rect(Rect2i(0, 40, 16, 48), Color("#1c2023ce"))
	strip.fill_rect(Rect2i(0, 42, 16, 3), Color("#585958aa"))
	strip.fill_rect(Rect2i(0, 83, 16, 2), Color("#121518e0"))
	for row in [51, 76]:
		strip.fill_rect(Rect2i(2, row, 11, 3), Color("#70736e9a"))
		strip.fill_rect(Rect2i(3, row + 3, 10, 2), Color("#13181aaa"))
	strip.generate_mipmaps()
	return ImageTexture.create_from_image(strip)

func _post_import(scene: Node) -> Object:
	super._post_import(scene)
	var canvas := scene.find_child("Woven hood textile", true, false) as MeshInstance3D
	if not canvas or not canvas.mesh is ArrayMesh or canvas.mesh.get_surface_count() != 1:
		push_error("Missing convertible canvas shell")
		return scene
	var source := canvas.mesh as ArrayMesh
	var arrays := source.surface_get_arrays(0)
	var binding := PackedVector2Array()
	for point: Vector3 in arrays[Mesh.ARRAY_VERTEX]:
		# The outer Bob sections turn down from 713 to 744 mm on each side.
		# Place the tape between them, with an 8 mm stitch repeat along the fold.
		var across := clampf((absf(point.x) - .729) / .064 + .5, .08, .92)
		binding.append(Vector2((-point.z - 1.15) / .008, across))
	arrays[Mesh.ARRAY_TEX_UV2] = binding
	var mesh := ArrayMesh.new()
	var lods := preload("res://scripts/native_mesh_lods.gd").decode(source, 0)
	# The shared shadow mesh expects the same position encoding as the visible surface.
	var flags := source.surface_get_format(0) & Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays, [], lods, flags)
	var cloth := source.surface_get_material(0) as StandardMaterial3D
	cloth.detail_enabled = true
	cloth.detail_uv_layer = BaseMaterial3D.DETAIL_UV_2
	cloth.detail_albedo = _binding()
	mesh.surface_set_material(0, cloth)
	mesh.surface_set_name(0, source.surface_get_name(0))
	mesh.shadow_mesh = source.shadow_mesh
	canvas.mesh = mesh
	return scene
