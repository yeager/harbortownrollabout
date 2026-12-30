extends SceneTree
## Inspect the imported scenes before gameplay adds overlays and dynamic lamps.
const Game := preload("res://scripts/main.gd")


func _initialize() -> void:
	var total := 0
	for id in Game.TOURING_CARS + [Game.TUK_TUK, Game.MOTOCROSS, Game.TRAIL_BUGGY, Game.GOLF_CART]:
		var path: String = Game.VEHICLE_SCENES_ALL[id]
		var instance := (load(path) as PackedScene).instantiate()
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
