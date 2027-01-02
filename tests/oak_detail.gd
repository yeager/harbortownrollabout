extends SceneTree

const LEAVES := 5928

func _initialize() -> void:
	var scene := preload("res://environment/bredkronigt_lovtrad.glb").instantiate()
	var tree := scene.find_child("Kajträd", true, false) as MeshInstance3D
	if not tree.mesh.shadow_mesh:
		printerr("Missing oak shadow mesh")
		scene.free()
		quit(1)
		return
	var surfaces: Array = tree.mesh.get("_surfaces")
	var shadows: Array = tree.mesh.shadow_mesh.get("_surfaces")
	var total := 0
	for i in range(1, tree.mesh.get_surface_count()):
		var arrays := tree.mesh.surface_get_arrays(i)
		var count := _check_fans(arrays)
		if count <= 0 or not _check_level(arrays, surfaces[i], shadows[i], count):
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
	print("Verified ", total, " oak leaf outlines, winding and shadow indices.")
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

# Traverse the directed edges in the full mesh once. Each intermediate blade must
# cover the same boundary, with its four triangles meeting at the base.
func _check_level(arrays: Array, surface: Dictionary, shadow: Dictionary, count: int) -> bool:
	var levels: Array = surface.get("lods", [])
	var shadow_levels: Array = shadow.get("lods", [])
	if levels.size() < 4 or levels.size() != shadow_levels.size():
		return false
	if not is_equal_approx(levels[0], .036) or levels[0] >= levels[2]:
		return false
	if levels[0] != shadow_levels[0] or levels[1] != shadow_levels[1]:
		return false
	var compact: PackedByteArray = levels[1]
	if compact.size() != count * 24:
		return false
	var uv: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV2]
	var original: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
	var edges := {}
	for j in range(0, original.size(), 3):
		edges[original[j + 1]] = original[j + 2]
	for start in range(0, compact.size(), 24):
		var base := compact.decode_u16(start)
		if base >= uv.size() or uv[base].x >= .1:
			return false
		var previous := base
		for offset in range(start, start + 24, 6):
			var a := compact.decode_u16(offset + 2)
			var b := compact.decode_u16(offset + 4)
			if compact.decode_u16(offset) != base or edges.get(previous) != a or edges.get(a) != b:
				return false
			edges.erase(previous)
			previous = a
		var last: int = edges[previous]
		if edges.get(last) != base:
			return false
		edges.erase(previous)
		edges.erase(last)
	return edges.is_empty()
