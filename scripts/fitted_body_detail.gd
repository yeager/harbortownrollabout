extends Node
## Adds mipmaps and levels of detail to fitted vehicle bodies loaded from GLB at run time.
##
## The editor import does both, but GLTFDocument uploads the decoded image as is and keeps
## only the full mesh. Parked cars prepare their own smaller textures and are skipped.


class FittedDetail extends GLTFDocumentExtension:
	func _import_preflight(state: GLTFState, _extensions: PackedStringArray) -> Error:
		if state.has_meta(&"parking_textures"):
			return ERR_SKIP
		var folder := Catalog.directory()
		return OK if not folder.is_empty() and state.base_path.simplify_path() == folder.simplify_path() else ERR_SKIP

	func _parse_image_data(_state: GLTFState, bytes: PackedByteArray, mime: String, image: Image) -> Error:
		if mime not in ["image/jpeg", "image/png"]:
			return OK
		var result := image.load_jpg_from_buffer(bytes) if mime == "image/jpeg" else image.load_png_from_buffer(bytes)
		return result if result != OK else image.generate_mipmaps()

	func _import_post_parse(state: GLTFState) -> Error:
		# The body shell is the first mesh. Fitted wheels and plates keep full detail.
		var meshes := state.get_meshes()
		if not meshes.is_empty():
			ShellLevels.prepare_shell(meshes[0].mesh)
		# Mipmaps alone blur side lettering seen at an angle.
		for material in state.get_materials():
			if material is BaseMaterial3D:
				material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
		return OK


const ShellLevels := preload("res://scripts/shell_levels.gd")
const Catalog := preload("res://scripts/vehicle_body_catalog.gd")
var extension := FittedDetail.new()


func _enter_tree() -> void:
	GLTFDocument.register_gltf_document_extension(extension)


func _exit_tree() -> void:
	GLTFDocument.unregister_gltf_document_extension(extension)
