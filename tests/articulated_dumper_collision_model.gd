extends SceneTree
const Motion = preload("res://scripts/articulated_dumper_motion.gd")
const Sweep = preload("res://scripts/articulated_dumper_collision.gd")
const Rig = preload("res://scripts/articulated_dumper_rig.gd")
var path := ""
var output := ""

func _initialize() -> void:
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--model="): path = argument.trim_prefix("--model=")
		if argument.begins_with("--output-dir="): output = argument.trim_prefix("--output-dir=")
	assert(path.is_absolute_path() and output.is_absolute_path())
	verify.call_deferred()

func inside(point: Vector3, volume: Dictionary) -> bool:
	var offset: Vector3 = (point - volume.center).abs()
	var half: Vector3 = volume.half
	return offset.x <= half.x and offset.y <= half.y and offset.z <= half.z

func verify() -> void:
	var document := GLTFDocument.new()
	var state := GLTFState.new()
	assert(document.append_from_file(path,state) == OK)
	var model := document.generate_scene(state) as Node3D
	var rig := Rig.new()
	rig.bind(model)
	var volumes := Sweep.closed_model_volumes(model,rig)
	var cached: Array[Dictionary] = []
	var triangle_count := 0
	for part: MeshInstance3D in model.find_children("*","MeshInstance3D",true,false):
		var vertices: PackedVector3Array = part.mesh.get_faces()
		cached.append({"node":part,"vertices":vertices})
		triangle_count += vertices.size()/3
	# Actual moving linkage and wheels must remain inside the union of the two
	# envelopes across every integer steering angle with the bed CLOSED.
	var checked := 0
	for degrees in range(-45,46):
		rig.pose(float(degrees),0.0)
		var inverse_front: Transform3D = rig.relative_transform(rig.roles.front,model).affine_inverse()
		for item in cached:
			var transform: Transform3D = rig.relative_transform(item.node,model)
			for vertex: Vector3 in item.vertices:
				var point := transform*vertex
				assert(inside(point,volumes[1]) or inside(inverse_front*point,volumes[0]),"Closed dumper geometry escapes collision envelopes")
				checked += 1
	rig.pose(0.0,0.0)
	var start := {"rear":Vector2(12,-7),"yaw":.4,"articulation":.0}
	var before: Transform3D = model.transform
	var front: Dictionary = volumes[0]
	var nose: float = front.center.z + front.half.z
	var hinge: Vector2 = start.rear + Motion.forward(start.yaw)*4.321
	var impact: Vector2 = hinge + Motion.forward(start.yaw)*(nose+.6)
	var pole := AABB(Vector3(impact.x-.02,.2,impact.y-.02),Vector3(.04,3,.04))
	var obstacles: Array[AABB] = [pole]
	var hit := Sweep.new().clip(start,12.0,0.0,.25,volumes,obstacles)
	assert(hit.blocked and not hit.initial_overlap and hit.accepted_seconds > 0 and hit.accepted_seconds < .25)
	assert(model.transform == before and rig.steering_degrees == 0)
	for volume in volumes: assert(not Sweep.overlaps(volume,hit.state,pole,0.0))
	var report := {"pass":true,"steering_poses":91,"triangle_vertex_checks":checked,"triangles":triangle_count,
		"volumes":str(volumes),"pole_accepted_seconds":hit.accepted_seconds,
		"scope":"actual closed model envelope containment at integer steering poses and translated/rotated pole sweep; coarse void-filling boxes, not normal gameplay or raised-bed collision proof"}
	DirAccess.make_dir_recursive_absolute(output)
	FileAccess.open(output.path_join("model-collision.json"),FileAccess.WRITE).store_string(JSON.stringify(report,"\t")+"\n")
	print("AX40_MODEL_COLLISION ",JSON.stringify(report))
	model.free()
	quit()
