extends RefCounted
## Diagnostic-only. Keep sources and exact native geometry; group only one animation section.
const Hardware := preload("res://scripts/mixer_hardware_instances.gd")
const Instances := preload("res://scripts/static_mesh_instances.gd")
const Rescue := preload("res://environment/pancake_rescue.gd")
static func prepare(model: Node3D) -> Dictionary:
	assert(model.is_inside_tree() and not model.has_meta(&"ladder_structure_candidate"))
	var parents := {}
	for part: MeshInstance3D in model.find_children("*","MeshInstance3D",true,false):
		var chosen := false
		for prefix: String in Rescue.LADDER_PARTS:
			if String(part.name).begins_with(prefix): chosen=true
		if not chosen or not Instances._eligible(part):continue
		var finish := part.get_active_material(0)
		if not String(finish.resource_name) in Hardware.HARDWARE_FINISHES:continue
		if not parents.has(part.get_parent()): parents[part.get_parent()]=[]
		parents[part.get_parent()].append(part)
	var groups: Array[MultiMeshInstance3D]=[]
	var counts:=Vector2i.ZERO
	for parent: Node3D in parents:
		var bucket:=Node3D.new()
		bucket.name="Ladder structure candidate bucket"
		parent.add_child(bucket,true)
		for part: MeshInstance3D in parents[parent]:
			var pose:=part.global_transform
			part.reparent(bucket,true)
			assert(part.global_transform.is_equal_approx(pose))
		counts+=Hardware.build_assembly(bucket)
		for group: MultiMeshInstance3D in bucket.find_children("*","MultiMeshInstance3D",true,false):
			# Existing rescue controller assigns every LADDER_PARTS prefix to the same section.
			group.name="Ladder rung structural instances %d"%groups.size()
			groups.append(group)
	model.set_meta(&"ladder_structure_candidate",true)
	return {"counts":counts,"groups":groups}
