extends SceneTree
const Vehicle=preload("res://scripts/articulated_dumper_vehicle.gd")
var model_path:=""
var proxies:=""
var output:=""

func _initialize() -> void:
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--model="):model_path=argument.trim_prefix("--model=")
		if argument.begins_with("--proxies="):proxies=argument.trim_prefix("--proxies=")
		if argument.begins_with("--output-dir="):output=argument.trim_prefix("--output-dir=")
	assert(model_path.is_absolute_path() and proxies.is_absolute_path() and output.is_absolute_path())
	verify.call_deferred()

func verify() -> void:
	var stage:=Node3D.new();root.add_child(stage)
	stage.rotation.y=.3;stage.position=Vector3(10,2,-5)
	var actor:=Node3D.new();stage.add_child(actor)
	actor.position=Vector3(12,0,-7);actor.rotation.y=.4
	var document:=GLTFDocument.new();var state:=GLTFState.new()
	assert(document.append_from_file(model_path,state)==OK)
	var model:=document.generate_scene(state) as Node3D
	model.rotation.y=PI;actor.add_child(model)
	var vehicle:=Vehicle.new();vehicle.bind(actor,model,proxies,FileAccess.get_sha256(model_path))
	var origin:=actor.global_transform
	var forward:Vector3=-actor.global_basis.z
	var paths:=PackedFloat64Array([0.,0.,0.,0.,0.,0.])
	for frame in 120:
		var result:=vehicle.advance(3.0,0.0,1.0/60,[])
		assert(not result.blocked)
		for index in 6: paths[index]+=result.state.wheel_paths[index]
	assert(actor.global_position.distance_to(origin.origin+forward*6.0)<.003)
	for index in 6:
		assert(absf(paths[index]-6.0)<.00001)
		assert(absf(vehicle.rig.wheel_angles[index]-wrapf(6.0/.951,-PI,PI))<.00001)
	# Right-positive normal controls must produce a negative physical joint angle.
	var turning:=vehicle.advance(2.0,1.0,.2,[])
	assert(turning.state.articulation<0 and vehicle.rig.steering_degrees<0)
	assert((model.global_position-actor.global_position).length()<.00001)
	# Raised-bed lock leaves all six wheel angles, actor and rig unchanged.
	vehicle.rig.pose(vehicle.rig.steering_degrees,25)
	var before:=actor.global_transform
	var wheels:PackedFloat64Array=vehicle.rig.wheel_angles.duplicate()
	var locked:=vehicle.advance(3.0,1.0,.1,[])
	assert(locked.blocked and locked.reason=="bed_raised")
	assert(actor.global_transform==before and vehicle.rig.wheel_angles==wheels and vehicle.rig.tip_degrees==25)
	vehicle.rig.pose(vehicle.rig.steering_degrees,0)
	# External recovery/teleport must be acknowledged; no stale position is applied.
	actor.global_position+=Vector3(4,0,-3)
	vehicle.synchronize_from_actor()
	var recovered:=actor.global_position
	vehicle.advance(0.0,0.0,0.0,[])
	assert(actor.global_position==recovered)
	# Start-overlap rejection commits no body, steering or wheel motion.
	before=actor.global_transform;wheels=vehicle.rig.wheel_angles.duplicate()
	var center:=model.to_global(Vector3(0,2.1,3.8))
	var blocked:=vehicle.advance(4.0,1.0,.1,[AABB(center-Vector3(.1,.1,.1),Vector3(.2,.2,.2))])
	assert(blocked.blocked and blocked.reason=="initial_overlap")
	assert(actor.global_transform==before and vehicle.rig.wheel_angles==wheels)
	var report:={"pass":true,"straight_frames":120,"distance_m":6.0,"wheel_paths":str(paths),
		"scope":"actual actor/model adapter under translated/yawed parent, wheel commit, steering sign, tip lock and resynchronization; not normal city selection/input/terrain"}
	DirAccess.make_dir_recursive_absolute(output)
	FileAccess.open(output.path_join("vehicle.json"),FileAccess.WRITE).store_string(JSON.stringify(report,"\t")+"\n")
	print("AX40_VEHICLE ",JSON.stringify(report))
	stage.free();quit()
