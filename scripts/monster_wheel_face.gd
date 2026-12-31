extends RefCounted
## Recessed wheel for the optional blue pickup. Measurements are in metres.

const RUBBER := Color("28282c")
const SEAL := Color("181a1d")
const ALLOY := Color("bcc3cb")
const STEEL := Color("676f78")
const PAINT := Color("e9ac32")

static var shared: ArrayMesh


static func mesh() -> ArrayMesh:
	if shared:
		return shared
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	# Follow the cross section from the centre out to the 25 inch bead seat.
	# The rubber return bridges the larger opening of the stock tyre.
	preload("res://scripts/wheel_profile.gd").turn(tool, Vector3.ZERO, 48, [
		Vector2(.489, 0), Vector2(.489, .081), Vector2(.479, .094),
		Vector2(.427, .094), Vector2(.427, .113), Vector2(.419, .122),
		Vector2(.403, .122), Vector2(.403, .199), Vector2(.411, .221),
		Vector2(.490, .265), Vector2(.515, .268), Vector2(.525, .275),
		Vector2(.525, .315), Vector2(.517, .3175), Vector2(.509, .3175),
		Vector2(.511, .339), Vector2(.545, .382), Vector2(.546, .391),
		Vector2(.438, .391), Vector2(.438, .33), Vector2(.36, .262),
		Vector2(.36, 0)
	], [STEEL, ALLOY, STEEL, SEAL, STEEL, SEAL, PAINT, PAINT, STEEL, SEAL,
			PAINT, PAINT, PAINT, SEAL, SEAL, RUBBER, RUBBER, RUBBER, SEAL, STEEL, STEEL])
	for ring in [[8, .165, .403, .024], [16, .295, .525, .012]]:
		var radius: float = ring[3]
		for i: int in ring[0]:
			var angle := TAU * i / float(ring[0])
			var centre := Vector3(ring[2], cos(angle) * ring[1], sin(angle) * ring[1])
			preload("res://scripts/wheel_profile.gd").turn(tool, centre, 6, [
				Vector2(radius, 0), Vector2(radius, radius * .8),
				Vector2(radius * .8, radius), Vector2(-.002, radius), Vector2(-.002, 0)
			], [ALLOY, ALLOY, STEEL, STEEL])
	tool.index()
	var metal := StandardMaterial3D.new()
	metal.vertex_color_use_as_albedo = true
	metal.metallic = .38
	metal.roughness = .46
	tool.set_material(metal)
	shared = tool.commit()
	return shared


# The imported tyre closes the hub opening with a flat disc on each side.
# Keep the inside backing and remove only the outboard disc at every LOD.
static func open_tyre(tyre: MeshInstance3D, pivot: Node3D, side: float) -> ArrayMesh:
	var source := tyre.mesh as ArrayMesh
	var arrays := source.surface_get_arrays(0)
	var pose := pivot.global_transform.affine_inverse() * tyre.global_transform
	var cap := PackedByteArray()
	for point: Vector3 in arrays[Mesh.ARRAY_VERTEX]:
		var local := pose * point
		cap.append(int(local.x * side > .479 and Vector2(local.y, local.z).length() < .481))
	arrays[Mesh.ARRAY_INDEX] = _open_indices(arrays[Mesh.ARRAY_INDEX], cap)
	var lods := preload("res://scripts/native_mesh_lods.gd").decode(source, 0)
	for level in lods:
		lods[level] = _open_indices(lods[level], cap)
	var result := ArrayMesh.new()
	result.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays, [], lods)
	result.surface_set_material(0, source.surface_get_material(0))
	for i in range(1, source.get_surface_count()):
		var levels := preload("res://scripts/native_mesh_lods.gd").decode(source, i)
		result.add_surface_from_arrays(source.surface_get_primitive_type(i), source.surface_get_arrays(i), [], levels)
		result.surface_set_material(i, source.surface_get_material(i))
	return result


static func _open_indices(indices: PackedInt32Array, cap: PackedByteArray) -> PackedInt32Array:
	var kept := PackedInt32Array()
	for i in range(0, indices.size(), 3):
		if cap[indices[i]] and cap[indices[i + 1]] and cap[indices[i + 2]]:
			continue
		kept.append(indices[i])
		kept.append(indices[i + 1])
		kept.append(indices[i + 2])
	return kept
