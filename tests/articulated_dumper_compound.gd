extends SceneTree
const Motion = preload("res://scripts/articulated_dumper_motion.gd")
const Sweep = preload("res://scripts/articulated_dumper_collision.gd")
const Rig = preload("res://scripts/articulated_dumper_rig.gd")
var path := ""
var output := ""
var proxies := ""
var grids := {}
const CELL := .5

func _initialize() -> void:
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--model="): path = argument.trim_prefix("--model=")
		if argument.begins_with("--proxies="): proxies = argument.trim_prefix("--proxies=")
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
	var coarse := Sweep.closed_model_volumes(model,rig)
	var collider := Sweep.new()
	collider.configure_compound(proxies,FileAccess.get_sha256(path))
	var volumes: Array[Dictionary] = collider.compound
	build_grid(volumes)
	var cached: Array[Dictionary] = []
	var triangle_count := 0
	for part: MeshInstance3D in model.find_children("*","MeshInstance3D",true,false):
		var faces: PackedVector3Array = part.mesh.get_faces()
		var unique := {}
		for vertex in faces: unique[vertex] = true
		var vertices := PackedVector3Array(unique.keys())
		cached.append({"node":part,"vertices":vertices,"front":rig.roles.front.is_ancestor_of(part),"wheel":is_wheel_part(part,rig)})
		triangle_count += faces.size()/3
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
				assert(indexed_inside(inverse_front*point if item.front else point,"front" if item.front else "rear",volumes),"Closed dumper geometry escapes compound proxies: " + item.node.name)
				checked += 1
	for steering in [-45.0,0.0,45.0]:
		rig.pose(steering,0.0)
		var inverse_front: Transform3D = rig.relative_transform(rig.roles.front,model).affine_inverse()
		for rotation in 8:
			var paths := PackedFloat64Array()
			for wheel in 6: paths.append(PI/4.0*rig.tire_radius)
			rig.roll_wheels(paths)
			for item in cached:
				if not item.wheel: continue
				var transform: Transform3D = rig.relative_transform(item.node,model)
				for vertex: Vector3 in item.vertices:
					var point := transform*vertex
					assert(indexed_inside(inverse_front*point if item.front else point,"front" if item.front else "rear",volumes),"Rolled wheel escapes compound envelope")
					checked += 1
	rig.pose(0.0,0.0)
	var start := {"rear":Vector2(12,-7),"yaw":.4,"articulation":.0}
	var before: Transform3D = model.transform
	var front: Dictionary = coarse[0]
	var nose: float = front.center.z + front.half.z
	var hinge: Vector2 = start.rear + Motion.forward(start.yaw)*4.321
	var impact: Vector2 = hinge + Motion.forward(start.yaw)*(nose+.6)
	var pole := AABB(Vector3(impact.x-.02,.2,impact.y-.02),Vector3(.04,3,.04))
	var obstacles: Array[AABB] = [pole]
	var hit := collider.clip_compound(start,12.0,0.0,.25,obstacles)
	assert(hit.blocked and not hit.initial_overlap and hit.accepted_seconds > 0 and hit.accepted_seconds < .25)
	assert(model.transform == before and rig.steering_degrees == 0)
	for volume in volumes: assert(not Sweep.overlaps(volume,hit.state,pole,0.0))
	# Real empty spaces that the original two boxes incorrectly filled.
	var parked := {"rear":Vector2(0,-4.321),"yaw":0.0,"articulation":0.0}
	var gaps: Array[AABB] = [AABB(Vector3(-.2,2.9,3.8),Vector3(.4,.4,.4)), AABB(Vector3(-.1,.15,-6.85),Vector3(.2,.3,.3))]
	for obstacle in gaps:
		var old := Sweep.new().clip(parked,1.0,0.0,.25,coarse,[obstacle])
		assert(old.initial_overlap)
		var fine := collider.clip_compound(parked,1.0,0.0,.25,[obstacle])
		assert(not fine.blocked and not fine.initial_overlap,"Fine volumes must preserve actual empty spaces")
	var far: Array[AABB] = []
	for index in 100: far.append(AABB(Vector3(100+index,0,100),Vector3.ONE))
	var rejected := collider.clip_compound(parked,3.0,.2,.1,far)
	assert(not rejected.blocked and rejected.candidate_obstacles == 0 and rejected.queries == 0)
	# Candidate filtering must keep original obstacle IDs and the same stop.
	far.append(pole)
	var mapped := collider.clip_compound(start,12.0,0.0,.25,far)
	assert(mapped.blocked and mapped.obstacle == 100 and mapped.state.rear == hit.state.rear)
	var collision_cases := [
		{"speed":4.0,"target":.7,"box":AABB(Vector3(-.02,.2,4.9),Vector3(.04,3,.04))},
		{"speed":-4.0,"target":-.6,"box":AABB(Vector3(-.02,.2,-7.5),Vector3(.04,3,.04))},
		{"speed":0.0,"target":.7,"box":AABB(Vector3(1.74,.5,1.9),Vector3(.02,.5,.1))}]
	for test_case in collision_cases:
		var one: Array[AABB] = [test_case.box]
		var raw := Sweep.new().clip(parked,test_case.speed,test_case.target,.25,volumes,one)
		var filtered := collider.clip_compound(parked,test_case.speed,test_case.target,.25,one)
		assert(raw.blocked and not raw.initial_overlap,"Fixture must exercise an actual compound impact")
		assert(filtered.blocked and filtered.state.rear == raw.state.rear and filtered.state.articulation == raw.state.articulation,"Broadphase must preserve front/rear/stationary-slew collisions")
		assert(filtered.state.maximum_tandem_lateral_speed > 0)
	var report := {"pass":true,"steering_poses":91,"unique_vertex_pose_checks":checked,"wheel_pose_cases":24,"triangles":triangle_count,
		"proxy_count":volumes.size(),"clearance_gap_cases":gaps.size(),"pole_accepted_seconds":hit.accepted_seconds,"far_broad_queries":rejected.broadphase_queries,"far_narrow_queries":rejected.queries,"broadphase_collision_cases":collision_cases.size(),
		"scope":"actual closed model unique-vertex containment at integer steering poses, translated/rotated pole sweep and two real empty-space cases; compound OBB approximation, not normal gameplay or raised-bed proof"}
	DirAccess.make_dir_recursive_absolute(output)
	FileAccess.open(output.path_join("compound-collision.json"),FileAccess.WRITE).store_string(JSON.stringify(report,"\t")+"\n")
	print("AX40_COMPOUND_COLLISION ",JSON.stringify(report))
	model.free()
	quit()


func build_grid(volumes: Array[Dictionary]) -> void:
	grids = {"front":{},"rear":{}}
	for index in volumes.size():
		var volume: Dictionary = volumes[index]
		var low: Vector3 = (volume.center-volume.half)/CELL
		var high: Vector3 = (volume.center+volume.half)/CELL
		var grid: Dictionary = grids[volume.frame]
		for x in range(floori(low.x),floori(high.x)+1):
			for y in range(floori(low.y),floori(high.y)+1):
				for z in range(floori(low.z),floori(high.z)+1):
					var key := Vector3i(x,y,z)
					if not grid.has(key): grid[key] = []
					grid[key].append(index)

func indexed_inside(point: Vector3, frame: String, volumes: Array[Dictionary]) -> bool:
	var key := Vector3i(floori(point.x/CELL),floori(point.y/CELL),floori(point.z/CELL))
	for index: int in grids[frame].get(key,[]):
		if inside(point,volumes[index]): return true
	return false


func is_wheel_part(part: Node3D, rig: RefCounted) -> bool:
	for role: String in rig.WHEEL_ROLES:
		if rig.roles[role].is_ancestor_of(part): return true
	return false
