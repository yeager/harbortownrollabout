extends RefCounted
## Test-only scene-membership control. Allocations remain alive in both modes.
const LazyPose = preload("res://tools/experiments/lazy_driving_pose.gd")
var entries: Array = []
var detached := false

func prepare(game: Node) -> void:
	assert(entries.is_empty())
	for node in game.find_children("*", "Node3D", true, false):
		if node.get_script() != LazyPose or node.realized:
			continue
		assert(not node.visible)
		node.materialize()
		var children: Array = []
		for child in node.get_children():
			children.append({"node": child, "transform": child.transform})
		entries.append({"root": node, "children": children})
	assert(not entries.is_empty())

func check_hidden() -> void:
	for entry in entries:
		assert(is_instance_valid(entry.root) and not entry.root.visible)

func set_detached(value: bool) -> void:
	check_hidden()
	if value == detached:
		return
	for entry in entries:
		for child in entry.children:
			if value:
				assert(child.node.get_parent() == entry.root)
				entry.root.remove_child(child.node)
			else:
				assert(child.node.get_parent() == null)
				entry.root.add_child(child.node)
			assert(child.node.transform == child.transform)
	detached = value

func restore() -> void:
	set_detached(false)
	for entry in entries:
		assert(entry.root.get_child_count() == entry.children.size())
		for index in entry.children.size():
			assert(entry.root.get_child(index) == entry.children[index].node)

func mesh_count() -> int:
	var count := 0
	for entry in entries:
		for child in entry.children:
			count += int(child.node is MeshInstance3D)
			count += child.node.find_children("*", "MeshInstance3D", true, false).size()
	return count
