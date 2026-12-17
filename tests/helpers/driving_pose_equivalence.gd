extends RefCounted
## Exact original-builder versus first-use geometry contract.
static func compare_pose(pose:Node3D,reference:Node3D) ->int:
	var parts:=pose.find_children("*","MeshInstance3D",true,false)
	var expected:=reference.find_children("*","MeshInstance3D",true,false)
	assert(parts.size()==expected.size() and not parts.is_empty())
	for i in parts.size():
		var a:MeshInstance3D=parts[i];var b:MeshInstance3D=expected[i]
		assert(a.transform==b.transform,"Local pose differs: "+str(a.name))
		assert(a.mesh.get_surface_count()==b.mesh.get_surface_count())
		for surface in a.mesh.get_surface_count():
			assert(a.mesh.surface_get_arrays(surface)==b.mesh.surface_get_arrays(surface),"Geometry differs: "+str(a.name))
			assert(a.get_active_material(surface)==b.get_active_material(surface),"Material binding differs: "+str(a.name))
	if reference.has_meta("right_leg_joints"):assert(pose.get_meta("right_leg_joints")==reference.get_meta("right_leg_joints"))
	return parts.size()
