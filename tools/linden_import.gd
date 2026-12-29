@tool
extends "res://tools/model_surface_import.gd"

# At intermediate distance keep every outline but omit the raised leaf centres.
# Leave the near triangles, vertex attributes and coarser imported levels intact.
func _post_import(scene: Node) -> Object:
	super._post_import(scene)
	var tree := scene.find_child("Kajträd", true, false) as MeshInstance3D
	if tree == null or not tree.mesh is ArrayMesh or tree.mesh.get_surface_count() != 4:
		push_warning("Unexpected linden mesh. Keeping imported detail levels.")
		return scene
	var surfaces: Array = tree.mesh.get("_surfaces")
	for i in range(1, 4):
		var levels: Array = surfaces[i].get("lods", [])
		var fan := _leaf_fans(tree.mesh.surface_get_arrays(i))
		if fan.is_empty() or levels.is_empty() or levels[0] <= .028:
			push_warning("Unexpected linden leaf topology. Keeping imported detail levels.")
			return scene
		surfaces[i].lods = [.028, fan] + levels
	var mesh := ArrayMesh.new()
	mesh.set("_surfaces", surfaces)
	mesh.resource_name = tree.mesh.resource_name
	tree.mesh = mesh
	return scene


func _leaf_fans(arrays: Array) -> PackedByteArray:
	var uv: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV]
	var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
	if uv.size() >= 65536 or indices.size() % 24 != 0:
		return PackedByteArray()
	var edges := {}
	var roots: Array[int] = []
	for i in range(0, indices.size(), 3):
		var a := indices[i + 1]
		if edges.has(a):
			return PackedByteArray()
		edges[a] = indices[i + 2]
		# Each atlas tile places the notch at 18% across and halfway up.
		var blade := (Vector2(uv[a].x, 1.0 - uv[a].y) * 104).posmod(1)
		if blade.distance_to(Vector2(.18, .50)) < .01:
			roots.append(a)
	if roots.size() * 24 != indices.size():
		return PackedByteArray()
	var compact := PackedByteArray()
	compact.resize(roots.size() * 36)
	var offset := 0
	for notch in roots:
		var a: int = edges.get(notch, -1)
		edges.erase(notch)
		for j in 6:
			var b: int = edges.get(a, -1)
			if b < 0:
				return PackedByteArray()
			edges.erase(a)
			compact.encode_u16(offset, notch)
			compact.encode_u16(offset + 2, a)
			compact.encode_u16(offset + 4, b)
			offset += 6
			a = b
		if edges.get(a, -1) != notch:
			return PackedByteArray()
		edges.erase(a)
	return compact
