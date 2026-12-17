extends SceneTree
const Fixture=preload("res://tools/carrier_cab_review.gd").Fixture
const Rams=preload("res://vehicles/vacuum_door_hydraulics.gd")
func _initialize() -> void:verify.call_deferred()
func verify() -> void:
	var output:=""
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--output-dir="):output=arg.trim_prefix("--output-dir=")
	assert(output.is_absolute_path());DirAccess.make_dir_recursive_absolute(output)
	var fixture:=Fixture.new();root.add_child(fixture)
	var builder:=preload("res://environment/work_vehicle_yard.gd").new();builder.city=fixture;fixture.add_child(builder)
	var model:=Node3D.new();builder.build_vacuum_truck(model)
	# Factory must solve the pose without depending on global transforms/SceneTree.
	builder.pose_vacuum_service_door(model,95);fixture.add_child(model)
	var originals:Array[MeshInstance3D]=[];var links:Array[MeshInstance3D]=[];var meshes:Dictionary={};var faces:Dictionary={};var reverse_meshes:Dictionary={};var original_faces:Dictionary={}
	var surfaces:=0;var triangles:=0
	for part:MeshInstance3D in model.find_children("*","MeshInstance3D",true,false):
		if part.layers==0 or not part.is_visible_in_tree():continue
		if _owner(part,model)!=null:
			links.append(part);surfaces+=part.mesh.get_surface_count();triangles+=part.mesh.get_faces().size()/3
			faces[part]=part.mesh.get_faces();reverse_meshes[part]=part.mesh.generate_triangle_mesh()
		else:originals.append(part);meshes[part]=part.mesh.generate_triangle_mesh();original_faces[part]=part.mesh.get_faces()
	assert(links.size()>6 and links.size()<20)
	var hits:Array=[];var lengths:Array=[];var max_error:=0.0;var previous:=0.0
	for degree in range(96):
		builder.pose_vacuum_service_door(model,degree)
		assert(is_equal_approx(model.get_node("Suction boom pivot").rotation.y,.40 if degree>0 else 0.0))
		for side in [-1,1]:
			var ram:=model.get_node("Door hydraulic ram %d"%side) as Node3D
			var mount:=model.get_node("Tank door hinge/Door ram upper mount %d"%side) as Node3D
			var base:Vector3=ram.position;var tip:Vector3=model.to_local(mount.global_position)
			var length:=base.distance_to(tip);var direction:Vector3=(tip-base).normalized()
			if side==1:
				assert(length>=previous-.000001);previous=length;lengths.append(length)
			assert(ram.basis.is_conformal() and ram.basis.determinant()>0)
			max_error=maxf(max_error,ram.basis.z.distance_to(direction))
			assert(max_error<.00001)
			var rod:=ram.get_node("Sliding chrome piston rod") as MeshInstance3D
			var rod_end:Vector3=ram.transform*(rod.transform*Vector3(0,.5,0))
			max_error=maxf(max_error,rod_end.distance_to(tip-direction*Rams.EYE_OFFSET));assert(max_error<.00001)
			var exposed:=length-Rams.EYE_OFFSET-.745
			assert(exposed>.05 and .75-exposed>.09,"Piston exits its designed .75m rod envelope")
		for link in links:
			var bounds:=link.global_transform*link.get_aabb();var owner_node:=_owner(link,model)
			for other in originals:
				if not bounds.intersects(other.global_transform*other.get_aabb()):continue
				# Curved saddle is welded 5mm into outer shell; arm starts at the hinge bearing.
				if String(owner_node.name).begins_with("Door ram fixed mount") and other.name=="Vacuum tank":continue
				if String(owner_node.name).begins_with("Door ram upper mount") and other.has_meta("vacuum_bearing"):continue
				var hit:=_edge_hit(link,other,faces[link],meshes[other])
				if hit.is_empty():hit=_edge_hit(other,link,original_faces[other],reverse_meshes[link])
				if not hit.is_empty():
					hits.append({"degree":degree,"link":str(link.get_path()),"other":str(other.get_path()),"at":str(hit.position)});break
			if not hits.is_empty():break
		if not hits.is_empty():break
	var report:={"poses":lengths.size(),"collisions":hits,"visible_new_meshes":links.size(),"visible_new_surfaces":surfaces,"base_triangles":triangles,"min_pin_distance_m":lengths.min(),"max_pin_distance_m":lengths.max(),"max_endpoint_direction_error":max_error,"scope":"Bidirectional link/original triangle-edge queries at 96 discrete poses; intended welded saddle/hinge contacts excluded; not continuous or containment proof. Rod engagement checked analytically."}
	var f:=FileAccess.open(output.path_join("report.json"),FileAccess.WRITE);f.store_string(JSON.stringify(report,"\t"));f.close()
	assert(hits.is_empty(),JSON.stringify(hits))
	for degree in [0,45,95]:
		builder.pose_vacuum_service_door(model,degree)
		var copy:=model.duplicate() as Node3D;fixture.add_child(copy)
		var parts:=copy.find_children("*","MeshInstance3D",true,false);parts.reverse()
		for part:MeshInstance3D in parts:
			if part.layers==0 or not part.is_visible_in_tree():part.free()
		var document:=GLTFDocument.new();var state:=GLTFState.new()
		assert(document.append_from_scene(copy,state)==OK);assert(document.write_to_filesystem(state,output.path_join("vacuum-%d.glb"%degree))==OK);copy.free()
	model.free()
	for property in builder.get_property_list():
		var value=builder.get(property.name)
		if value is Node and is_instance_valid(value) and value!=builder and value.get_parent()==null:value.free()
	fixture.free();print("PASS vacuum door hydraulics: 96 current link poses, rod engagement, local factory construction and original-body clearance");quit()

func _owner(part:Node,model:Node) -> Node:
	var cursor:=part
	while cursor!=model:
		if cursor.has_meta("vacuum_hydraulic_part"):return cursor
		cursor=cursor.get_parent()
	return null

func _edge_hit(source:MeshInstance3D,target:MeshInstance3D,points:PackedVector3Array,bvh:TriangleMesh) -> Dictionary:
	var relative:Transform3D=target.global_transform.affine_inverse()*source.global_transform
	for i in range(0,points.size(),3):
		for edge in 3:
			var a:Vector3=relative*points[i+edge];var b:Vector3=relative*points[i+(edge+1)%3]
			var hit:=bvh.intersect_segment(a,b)
			if hit.is_empty():continue
			var at:Vector3=target.to_global(hit.position)
			if at.distance_to(target.to_global(a))>.002 and at.distance_to(target.to_global(b))>.002:return {"position":at}
	return {}
