extends RefCounted

const MIRRORS := preload("res://vehicles/classic_estate_mirror.glb")


static func fit(model: Node3D) -> void:
	var left := model.find_child("Mirror", true, false) as MeshInstance3D
	var right := model.find_child("Mirror_001", true, false) as MeshInstance3D
	if not left or not right:
		return
	var mirrors := MIRRORS.instantiate()
	mirrors.name = "Estate mirrors"
	left.get_parent().add_child(mirrors)
	left.free()
	right.free()
