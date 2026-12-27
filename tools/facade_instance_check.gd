extends RefCounted
## Diagnostic only. Reading native buffers back can stall the renderer.

const PREFIXES := ["Side cladding course", "Front cladding course", "Copper standing seam",
	"Gutter support bracket", "Downpipe collar", "Downpipe anchor"]

var groups: Array[MultiMeshInstance3D] = []

func _prepare(model: Node3D) -> bool:
	var original := {}
	var shared := {}
	var selected: Array[MeshInstance3D] = []
	for part: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
		if not part.mesh is ArrayMesh or part.mesh.get_surface_count() != 1:
			continue
		if not PREFIXES.any(func(prefix): return String(part.name).begins_with(prefix)):
			continue
		var data := RenderingServer.mesh_get_surface(part.mesh.get_rid(), 0)
		if not data.has("vertex_data") or data.vertex_data.is_empty():
			continue
		original[part] = part.mesh
		var key := [data, part.get_active_material(0)]
		if not shared.has(key):
			shared[key] = part.mesh
		part.mesh = shared[key]
		selected.append(part)
	if selected.is_empty():
		return false
	const Instances = preload("res://scripts/static_mesh_instances.gd")
	var counts := Instances.build(model, [], selected)
	for part: MeshInstance3D in selected:
		part.mesh = original[part]
	var before := groups.size()
	for group: MultiMeshInstance3D in model.find_children("*", "MultiMeshInstance3D", true, false):
		if group.has_meta(Instances.SOURCES_META) and original.has(group.get_meta(Instances.SOURCES_META)[0]):
			groups.append(group)
	print("Facade ", model.name, " | grouped sources ", counts.x, " | instances ", counts.y)
	return counts.y > 0 and groups.size() - before == counts.y

func _enable(enabled: bool) -> void:
	for group in groups:
		group.visible = enabled
		for source: MeshInstance3D in group.get_meta(&"static_detail_sources"):
			source.visible = not enabled

func _capture(tree: SceneTree) -> Dictionary:
	var counts := Vector2i.ZERO
	var stable := true
	for sample in 18:
		await tree.process_frame
		await RenderingServer.frame_post_draw
		if sample < 12:
			continue
		var current := Vector2i(
			RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME),
			RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME))
		if sample > 12 and counts != current:
			stable = false
		counts = current
	return {"counts": counts, "stable": stable and counts.x > 0 and counts.y > 0,
		"pixels": tree.root.get_texture().get_image().get_data()}

func check(game: Node, frame: int) -> bool:
	var tree := game.get_tree()
	var baseline := await _capture(tree)
	if groups.is_empty():
		if not _prepare(game.get_node("Bageriet")) or not _prepare(game.get_node("Biblioteket")):
			printerr("Missing facade instance groups")
			return false
	_enable(true)
	var candidate := await _capture(tree)
	_enable(false)
	var restored := await _capture(tree)
	var valid: bool = baseline.stable and candidate.stable and restored.stable \
		and baseline.counts == restored.counts and not baseline.pixels.is_empty() \
		and baseline.pixels == restored.pixels and baseline.pixels == candidate.pixels
	print("Facade frame ", frame, " | baseline ", baseline.counts, " | candidate ", candidate.counts,
		" | restored ", restored.counts, " | stable counts and identical images ", valid)
	return valid
