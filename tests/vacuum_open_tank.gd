extends SceneTree
const Fixture=preload('res://tools/carrier_cab_review.gd').Fixture
func _initialize() -> void:verify.call_deferred()
func verify() -> void:
	var output:=""
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--output-dir="):output=arg.trim_prefix("--output-dir=")
	assert(output.is_absolute_path());DirAccess.make_dir_recursive_absolute(output)
	var fixture:=Fixture.new();root.add_child(fixture)
	var builder:=preload('res://environment/work_vehicle_yard.gd').new();builder.city=fixture;fixture.add_child(builder)
	var model:=Node3D.new();fixture.add_child(model);builder.build_vacuum_truck(model)
	assert(model.get_node("Suction boom pivot/Suction hose drop").global_position.is_equal_approx(Vector3(.79,3.13,4.73)))
	var detached:=Node3D.new();builder.build_vacuum_truck(detached);fixture.add_child(detached)
	assert(detached.get_node("Tank door hinge/Hose reel spindle").global_position.is_equal_approx(Vector3(.30,1.91,4.27)))
	detached.free()
	var door:=model.get_node("Tank door hinge") as Node3D
	assert(door.position==Vector3(0,3.23,3.988))
	assert(door.get_node("Hose reel spindle").global_position.is_equal_approx(Vector3(.30,1.91,4.27)))
	builder.pose_vacuum_service_door(model,1)
	var static_parts:Array[Dictionary]=[];var moving_parts:Array[MeshInstance3D]=[]
	for part:MeshInstance3D in model.find_children("*","MeshInstance3D",true,false):
		if part.layers==0 or part.has_meta("vacuum_bearing"):continue
		# Articulated ram links are checked against the current pose in vacuum_door_hydraulics.gd.
		var owner_node:Node=part;var hydraulic:=false
		while owner_node!=model:
			if owner_node.has_meta("vacuum_hydraulic_part"):hydraulic=true;break
			owner_node=owner_node.get_parent()
		if hydraulic:continue
		if door.is_ancestor_of(part):
			if not String(part.name).begins_with("Door hinge barrel") and not String(part.name).begins_with("Rotary feed union"):
				moving_parts.append(part)
		elif not String(part.name).begins_with("Fixed rear hinge clevis") and not String(part.name).begins_with("Fixed feed to rotary union"):
			static_parts.append({"part":part,"bounds":part.global_transform*part.get_aabb(),"inverse":part.global_transform.affine_inverse()})
	# There must be a real bore, not an opaque disk hiding behind a decorative ring.
	for name in ["Vacuum tank","Vacuum tank inner wall","Tank flange","Door gasket"]:
		var part:=model.get_node(name) as MeshInstance3D
		var faces:=part.mesh.get_faces()
		for offset in [Vector2.ZERO,Vector2(.8,0),Vector2(-.8,0),Vector2(0,.8),Vector2(0,-.8),Vector2(.55,.55),Vector2(-.55,.55),Vector2(.55,-.55),Vector2(-.55,-.55)]:
			var from:=part.to_local(Vector3(offset.x,2.16+offset.y,4.10));var to:=part.to_local(Vector3(offset.x,2.16+offset.y,-1.60))
			for i in range(0,faces.size(),3):assert(Geometry3D.segment_intersects_triangle(from,to,faces[i],faces[i+1],faces[i+2])==null,"Solid disk still blocks the bore: "+name)
	var hits:Array=[]
	for degree in range(1,96):
		builder.pose_vacuum_service_door(model,degree)
		for part in moving_parts:
			var bounds:=part.global_transform*part.get_aabb()
			for fixed in static_parts:
				if not bounds.intersects(fixed.bounds):continue
				if not fixed.has("triangles"):fixed["triangles"]=fixed.part.mesh.generate_triangle_mesh()
				var matrix:Transform3D=fixed.inverse*part.global_transform
				var faces:=part.mesh.get_faces()
				for i in range(0,faces.size(),3):
					for edge in 3:
						var a:=matrix*faces[i+edge];var b:=matrix*faces[i+(edge+1)%3]
						var hit:Dictionary=fixed.triangles.intersect_segment(a,b)
						if not hit.is_empty() and hit.position.distance_to(a)>.002 and hit.position.distance_to(b)>.002:
							hits.append({"degree":degree,"moving":String(part.name),"fixed":String(fixed.part.name),"position":str(fixed.part.to_global(hit.position))})
							break
					if not hits.is_empty():break
				if not hits.is_empty():break
			if not hits.is_empty():break
		if not hits.is_empty():break
	var report:={"sweep_degrees":[1,95],"poses":95,"moving_meshes":moving_parts.size(),"static_meshes":static_parts.size(),"collisions":hits,"boom_park_angle_rad":model.get_node("Suction boom pivot").rotation.y,"scope":"Boom parked clear first; exact moving triangle-edge vs static triangle queries; intentional bearing/rotary joints excluded, not a pressure-vessel certification"}
	var file:=FileAccess.open(output.path_join("report.json"),FileAccess.WRITE);file.store_string(JSON.stringify(report,"\t"));file.close()
	assert(hits.is_empty(),"Rear assembly sweep collision: "+JSON.stringify(hits))
	for degree in [0,45,95]:
		builder.pose_vacuum_service_door(model,degree)
		var document:=GLTFDocument.new();var state:=GLTFState.new()
		var copy:=model.duplicate() as Node3D;fixture.add_child(copy)
		var parts:=copy.find_children("*","MeshInstance3D",true,false);parts.reverse()
		for part:MeshInstance3D in parts:
			if not part.is_visible_in_tree() or part.layers==0:
				for child:Node in part.get_children():
					if child is Node3D:child.reparent(part.get_parent(),true)
				part.free()
		assert(document.append_from_scene(copy,state)==OK);assert(document.write_to_filesystem(state,output.path_join("vacuum-%d.glb"%degree))==OK);copy.free()
	model.free()
	for property in builder.get_property_list():
		var value=builder.get(property.name)
		if value is Node and is_instance_valid(value)and value!=builder and value.get_parent()==null:value.free()
	fixture.free();print("PASS vacuum open tank: true bore and 95 exact rear assembly sweep poses; closed/world reel fit retained");quit()
