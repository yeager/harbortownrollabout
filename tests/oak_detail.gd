extends SceneTree

const LEAVES := 5928

func _initialize() -> void:
	var scene := preload("res://environment/bredkronigt_lovtrad.glb").instantiate()
	var tree := scene.find_child("Kajträd", true, false) as MeshInstance3D
	var total := 0
	for i in range(1, tree.mesh.get_surface_count()):
		var count := _check_fans(tree.mesh.surface_get_arrays(i))
		if count <= 0:
			printerr("Broken oak leaf fan or silhouette coordinates on surface ", i)
			scene.free()
			quit(1)
			return
		total += count
	scene.free()
	if total != LEAVES:
		printerr("Unexpected oak leaf count ", total)
		quit(1)
		return
	print("Verified ", total, " independent seven-vertex oak leaves.")
	quit()

func _check_fans(arrays: Array) -> int:
	if arrays[Mesh.ARRAY_TEX_UV2] == null:
		return -1
	var uv: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV2]
	var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
	var uses := PackedInt32Array()
	uses.resize(uv.size())
	for index in indices:
		uses[index] += 1
	var centers := 0
	var bases := 0
	for i in uv.size():
		if uv[i].distance_to(Vector2(.50, .51)) < .002:
			if uses[i] != 6:
				return -1
			centers += 1
		elif uses[i] != 2:
			return -1
		elif uv[i].x < .1:
			bases += 1
	return centers if bases == centers and uv.size() == centers * 7 else -1
