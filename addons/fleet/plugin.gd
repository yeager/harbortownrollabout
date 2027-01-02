@tool
extends EditorPlugin

class FleetExport extends EditorExportPlugin:
	const Cast := preload("res://characters/quay_cast.gd")
	const Players := preload("res://characters/local_portraits.gd")
	const Catalog := preload("res://scripts/vehicle_body_catalog.gd")

	func _get_name() -> String:
		return "FittedFleet"

	func _export_begin(_features: PackedStringArray, _debug: bool, _path: String, _flags: int) -> void:
		# The runtime GLTF loader needs original bytes. Only ship catalog entries.
		for path in Catalog.files() + Players.files() + Cast.files():
			var data := FileAccess.get_file_as_bytes(path)
			if data.is_empty():
				get_export_platform().add_message(EditorExportPlatform.EXPORT_MESSAGE_ERROR, "Fitted models", "Missing or empty file " + path)
				continue
			add_file(path, data, false)


var exporter := FleetExport.new()


func _enter_tree() -> void:
	add_export_plugin(exporter)


func _exit_tree() -> void:
	remove_export_plugin(exporter)
