@tool
extends "res://tools/model_surface_import.gd"

# Match the 51-column atlas in build_environment.py and foliage.gdshader.
const DISTANCE := .026
const COLUMNS := 51

func _post_import(scene: Node) -> Object:
	super._post_import(scene)
	var crown := scene.find_child("Oregelbundna grengrenar", true, false) as MeshInstance3D
	if crown == null or not crown.mesh is ArrayMesh or crown.mesh.get_surface_count() != 2:
		push_warning("Unexpected spruce crown. Keeping original levels.")
		return scene
	var surfaces: Array = crown.mesh.get("_surfaces")
	for i in 2:
		var levels: Array = surfaces[i].get("lods", [])
		var compact := _shoot_indices(crown.mesh.surface_get_arrays(i), i)
		if compact.is_empty() or levels.is_empty() or levels[0] <= DISTANCE:
			push_warning("Unexpected spruce shoot layout. Keeping original levels.")
			return scene
		surfaces[i].lods = [DISTANCE, compact] + levels
	var mesh := ArrayMesh.new()
	mesh.set("_surfaces", surfaces)
	mesh.resource_name = crown.mesh.resource_name
	crown.mesh = mesh
	return scene

func _shoot_indices(arrays: Array, surface: int) -> PackedByteArray:
	var uv: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV]
	var cells := {}
	for j in uv.size():
		var p := Vector2(uv[j].x, 1.0 - uv[j].y) * COLUMNS
		var id := floori(p.x) + COLUMNS * floori(p.y)
		var col := roundi((p.x - floorf(p.x) - .06) / .44)
		var row := roundi((p.y - floorf(p.y) - .06) / .126)
		if col < 0 or col > 2 or row < 0 or row > 7:
			return PackedByteArray()
		if not cells.has(id):
			cells[id] = {}
		cells[id][row * 3 + col] = j
	var indices := PackedInt32Array()
	for id: int in cells:
		var cell: Dictionary = cells[id]
		# Lighter tips start at row four. Never bridge the material boundary.
		var low := 0 if surface == 0 else 4
		var high := 7 if cell.has(21) else 4
		if high <= low or cell.size() != (high - low + 1) * 3:
			return PackedByteArray()
		for key in range(low * 3, (high + 1) * 3):
			if not cell.has(key):
				return PackedByteArray()
		for flank in [0, 2]:
			var start := low
			while start < high:
				# Every seventeenth shoot follows the long curved branch spine.
				var stop := start + 1
				if id % 17 != 0:
					stop = high if high - start <= 3 else start + 2
				var mid := floori((start + stop) * .5)
				var a: int = cell[start * 3 + 1]
				var b: int = cell[stop * 3 + 1]
				for step in range(start, stop + 1):
					var edge: int = cell[step * 3 + flank]
					if step == mid:
						indices.append_array([a, edge, b] if flank == 2 else [a, b, edge])
					if step == stop:
						break
					var next: int = cell[(step + 1) * 3 + flank]
					var ridge := a if step < mid else b
					indices.append_array([ridge, edge, next] if flank == 2 else [ridge, next, edge])
				start = stop
	if uv.size() >= 65536:
		return indices.to_byte_array()
	var compact := PackedByteArray()
	compact.resize(indices.size() * 2)
	for j in indices.size():
		compact.encode_u16(j * 2, indices[j])
	return compact
