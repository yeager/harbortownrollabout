@tool
extends EditorScenePostImport

# Keep the original material finishes on models without a paint pass.
func _post_import(scene: Node) -> Object:
	preload("res://tools/closed_enamel_import.gd").cull_closed_parts(scene)
	return scene
