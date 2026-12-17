extends RefCounted
## Crew visibility relative to a legitimately camera-culled vehicle.
## Never excuse a hidden crew/actor or an unregistered hidden vehicle.
static func visible(person:Node3D,model:Node3D,camera_culled:bool) -> bool:
	if not is_instance_valid(person) or not person.is_inside_tree():return false
	if person.is_visible_in_tree():return true
	if not is_instance_valid(model) or not model.is_inside_tree() or not camera_culled or model.visible:return false
	var parent:=model.get_parent() as Node3D
	if parent==null or not parent.is_visible_in_tree():return false
	var node:Node=person
	while node!=model:
		if node==null:return false
		if node is Node3D and not node.visible:return false
		node=node.get_parent()
	return true
