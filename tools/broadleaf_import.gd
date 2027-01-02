@tool
extends "res://tools/model_surface_import.gd"

# At intermediate distance keep every outline but omit the raised leaf centres.
# Leave the near triangles, vertex attributes and coarser imported levels intact.
func _post_import(scene: Node) -> Object:
	super._post_import(scene)
	var tree := scene.find_child("Kajträd", true, false) as MeshInstance3D
	if tree == null or not tree.mesh is ArrayMesh or tree.mesh.get_surface_count() != 4:
		push_warning("Unexpected broadleaf mesh. Keeping imported detail levels.")
		return scene
	var oak := get_source_file().get_file() == "bredkronigt_lovtrad.glb"
	var distance := .036 if oak else .028
	var surfaces: Array = tree.mesh.get("_surfaces")
	for i in range(1, 4):
		var levels: Array = surfaces[i].get("lods", [])
		var fan := _leaf_fans(tree.mesh.surface_get_arrays(i), oak)
		if fan.is_empty() or levels.is_empty() or levels[0] <= distance:
			push_warning("Unexpected leaf topology. Keeping imported detail levels.")
			return scene
		surfaces[i].lods = [distance, fan] + levels
	var mesh := ArrayMesh.new()
	mesh.set("_surfaces", surfaces)
	mesh.resource_name = tree.mesh.resource_name
	if oak and tree.mesh.shadow_mesh:
		# The shadow trunk is welded separately. Only the leaf buffers share indices.
		var shadow: ArrayMesh = tree.mesh.shadow_mesh
		var shadow_surfaces: Array = shadow.get("_surfaces")
		if shadow_surfaces.size() != surfaces.size():
			push_warning("Unexpected oak shadow surfaces. Keeping imported detail levels.")
			return scene
		for i in range(1, 4):
			var levels: Array = shadow_surfaces[i].get("lods", [])
			if levels.is_empty() or levels[0] <= distance or shadow_surfaces[i].get("index_data") != surfaces[i].index_data:
				push_warning("Unexpected oak shadow indices. Keeping imported detail levels.")
				return scene
			shadow_surfaces[i].lods = [distance, surfaces[i].lods[1]] + levels
		mesh.shadow_mesh = ArrayMesh.new()
		mesh.shadow_mesh.set("_surfaces", shadow_surfaces)
	tree.mesh = mesh
	return scene


func _leaf_fans(arrays: Array, oak: bool) -> PackedByteArray:
	var channel := Mesh.ARRAY_TEX_UV2 if oak else Mesh.ARRAY_TEX_UV
	if arrays[channel] == null or arrays[Mesh.ARRAY_INDEX] == null:
		return PackedByteArray()
	var uv: PackedVector2Array = arrays[channel]
	var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
	var sides := 6 if oak else 8
	if uv.is_empty() or uv.size() >= 65536 or indices.size() % (sides * 3) != 0:
		return PackedByteArray()
	var edges := {}
	var roots: Array[int] = []
	for i in range(0, indices.size(), 3):
		var a := indices[i + 1]
		if a >= uv.size() or edges.has(a):
			return PackedByteArray()
		edges[a] = indices[i + 2]
		# Oak blades use local UV2. Linden blades share a 104-column atlas.
		if oak:
			if uv[a].distance_to(Vector2(.06, .50)) < .002:
				roots.append(a)
			continue
		var blade := (Vector2(uv[a].x, 1.0 - uv[a].y) * 104).posmod(1)
		if blade.distance_to(Vector2(.18, .50)) < .01:
			roots.append(a)
	if roots.size() * sides * 3 != indices.size():
		return PackedByteArray()
	var compact := PackedByteArray()
	compact.resize(roots.size() * (sides - 2) * 6)
	var offset := 0
	for notch in roots:
		var a: int = edges.get(notch, -1)
		edges.erase(notch)
		for j in range(sides - 2):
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
