extends RefCounted
## Share identical imported hardware within each original parent, then instance it.
## Keeping groups under wheel/door parents preserves their movement and visibility.
const StaticMeshInstances := preload("res://scripts/static_mesh_instances.gd")
const HARDWARE_FINISHES := ["Graphite trim", "Brushed equipment metal"]

static func build(mixer: Node3D) -> Vector2i:
	var assembly := mixer.get_node_or_null("tipper/Harbor Town tipper") as Node3D
	return build_assembly(assembly)

static func build_assembly(assembly: Node3D) -> Vector2i:
	if assembly == null or not assembly.is_inside_tree() or assembly.has_meta(StaticMeshInstances.PREPARED_META):
		return Vector2i.ZERO
	share_meshes(assembly.find_children("*", "MeshInstance3D", true, false))
	return StaticMeshInstances.build(assembly, HARDWARE_FINISHES)

static func share_meshes(parts: Array) -> void:
	var candidates := {}
	for part: MeshInstance3D in parts:
		if not StaticMeshInstances._eligible(part):
			continue
		var finish := part.get_active_material(0)
		if finish == null or not String(finish.resource_name) in HARDWARE_FINISHES:
			continue
		var mesh := part.mesh as ArrayMesh
		if mesh == null:
			continue
		var geometry := mesh.surface_get_arrays(0)
		var lods: Array = RenderingServer.mesh_get_surface(mesh.get_rid(), 0).get("lods", [])
		var key := [part.get_parent(), finish, mesh.surface_get_primitive_type(0),
			mesh.surface_get_format(0), hash(geometry), hash(lods)]
		if not candidates.has(key):
			candidates[key] = []
		var match_found := false
		for earlier: MeshInstance3D in candidates[key]:
			var other := earlier.mesh as ArrayMesh
			if geometry == other.surface_get_arrays(0) \
					and lods == RenderingServer.mesh_get_surface(other.get_rid(), 0).get("lods", []):
				part.mesh = other
				match_found = true
				break
		if not match_found:
			candidates[key].append(part)
