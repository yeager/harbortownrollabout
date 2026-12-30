@tool
extends "res://tools/model_surface_import.gd"

const Trim := preload("res://scripts/ambulance_trim_batch.gd")


func _post_import(scene: Node) -> Object:
	super._post_import(scene)
	# Keep shared finishes intact for the runtime ambulance batches.
	var protected_meshes := {}
	if get_source_file().get_file() == "ambulance.glb":
		for part: MeshInstance3D in scene.find_children("*", "MeshInstance3D", true, false):
			var label := String(part.name).get_slice(".", 0).get_slice("_", 0)
			if Trim.is_patient_fitting(part) or label in Trim.FIXED_TRIM or label in Trim.FIXED_FINISHES:
				protected_meshes[part.mesh] = true
	preload("res://tools/closed_enamel_import.gd").cull_closed_parts(scene, protected_meshes)
	return scene
