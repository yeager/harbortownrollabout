extends SceneTree

func _initialize() -> void:
	var scene := preload("res://environment/lovtrad.glb").instantiate()
	var tree := scene.find_child("Kajträd", true, false) as MeshInstance3D
	var surfaces: Array = tree.mesh.get("_surfaces")
	for i in range(1, 4):
		var levels: Array = surfaces[i].lods
		if levels.size() < 4:
			printerr("Missing intermediate linden level")
			scene.free()
			quit(1)
			return
		var arrays := tree.mesh.surface_get_arrays(i)
		var original: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
		var compact: PackedByteArray = levels[1]
		if not is_equal_approx(levels[0], .028) or compact.size() * 2 != original.size() * 3:
			printerr("Unexpected intermediate linden level on surface ", i)
			scene.free()
			quit(1)
			return
		var outline := {}
		for j in range(0, original.size(), 3):
			outline[original[j + 1]] = original[j + 2]
		for offset in range(0, compact.size(), 36):
			var notch := compact.decode_u16(offset)
			var a: int = outline.get(notch, -1)
			outline.erase(notch)
			for j in range(offset, offset + 36, 6):
				var b: int = outline.get(a, -1)
				if compact.decode_u16(j) != notch or compact.decode_u16(j + 2) != a or compact.decode_u16(j + 4) != b:
					printerr("Broken leaf fan at byte ", j)
					scene.free()
					quit(1)
					return
				outline.erase(a)
				a = b
			if outline.get(a, -1) != notch:
				printerr("Leaf outline did not close")
				scene.free()
				quit(1)
				return
			outline.erase(a)
		if not outline.is_empty():
			printerr("Lost linden outline edges")
			scene.free()
			quit(1)
			return
	scene.free()
	print("All intermediate linden fans preserve their original perimeter edges.")
	quit()
