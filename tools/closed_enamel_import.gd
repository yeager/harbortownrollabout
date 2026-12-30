@tool
extends "res://tools/solid_enamel_import.gd"

const TWO_SIDED_PAINT := [
	"White satin bodywork", "Rescue red enamel", "classic_fastback enamel",
	"classic_estate enamel", "electric_sedan enamel", "sport_sedan enamel", "Body enamel",
	"Tornado red enamel", "city_bus enamel",
	"BWM turquoise enamel", "BWM Y5 N70i body finish",
]


# A finish can be shared by a closed bolt and an open lining. Keep the
# original resource for open parts and all repaintable or transparent panels.
func _post_import(scene: Node) -> Object:
	super._post_import(scene)
	cull_closed_parts(scene)
	return scene


static func cull_closed_parts(scene: Node, protected_meshes: Dictionary = {}) -> void:
	var solids := {}
	for part: MeshInstance3D in scene.find_children("*", "MeshInstance3D", true, false):
		var mesh := part.mesh as ArrayMesh
		if not mesh or protected_meshes.has(mesh) or mesh.get_surface_count() != 1 or mesh.get_blend_shape_count() != 0:
			continue
		if part.material_override or part.get_surface_override_material(0):
			continue
		var finish := part.get_active_material(0) as StandardMaterial3D
		if not finish or finish.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED \
				or finish.cull_mode != BaseMaterial3D.CULL_DISABLED or finish.resource_name in TWO_SIDED_PAINT:
			continue
		if not _closed_at_all_distances(mesh):
			continue
		if not solids.has(finish):
			var solid := finish.duplicate() as StandardMaterial3D
			solid.cull_mode = BaseMaterial3D.CULL_BACK
			solids[finish] = solid
		mesh.surface_set_material(0, solids[finish])


static func _closed_at_all_distances(mesh: ArrayMesh) -> bool:
	if mesh.surface_get_primitive_type(0) != Mesh.PRIMITIVE_TRIANGLES:
		return false
	var arrays := mesh.surface_get_arrays(0)
	if arrays[Mesh.ARRAY_INDEX] == null:
		return false
	var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	# Weld only exact positions across normal and texture seams.
	var welded := PackedInt32Array()
	var first := {}
	for i in vertices.size():
		if not first.has(vertices[i]):
			first[vertices[i]] = i
		welded.append(first[vertices[i]])
	var levels := preload("res://scripts/native_mesh_lods.gd").decode(mesh, 0).values()
	levels.append(arrays[Mesh.ARRAY_INDEX])
	for indices: PackedInt32Array in levels:
		if not _closed_shell(vertices, welded, indices):
			return false
	return true


static func _closed_shell(vertices: PackedVector3Array, welded: PackedInt32Array, indices: PackedInt32Array) -> bool:
	if indices.is_empty() or indices.size() % 3 != 0:
		return false
	var edges := {}
	var volume := 0.0
	var origin := vertices[indices[0]]
	for i in range(0, indices.size(), 3):
		var a := welded[indices[i]]
		var b := welded[indices[i + 1]]
		var c := welded[indices[i + 2]]
		# Godot fronts wind clockwise. Translate before measuring small fittings.
		volume += (vertices[b] - origin).cross(vertices[a] - origin).dot(vertices[c] - origin)
		for edge in [Vector2i(a, b), Vector2i(b, c), Vector2i(c, a)]:
			if edge.x == edge.y or edges.has(edge):
				return false
			edges[edge] = i
	if volume <= 0.0:
		return false
	# Traverse twins from one triangle. Reject holes, disconnected shells
	# and separate inward-facing components hidden by a positive total volume.
	var pending: Array[int] = [0]
	var seen := {0: true}
	while not pending.is_empty():
		var face: int = pending.pop_back()
		for j in 3:
			var reverse := Vector2i(welded[indices[face + (j + 1) % 3]], welded[indices[face + j]])
			var neighbor: int = edges.get(reverse, -1)
			if neighbor < 0:
				return false
			if not seen.has(neighbor):
				seen[neighbor] = true
				pending.append(neighbor)
	return seen.size() * 3 == indices.size()
