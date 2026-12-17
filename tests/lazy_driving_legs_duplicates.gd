extends SceneTree
const Proof=preload("res://tests/helpers/driving_pose_equivalence.gd")
func _initialize() ->void:run.call_deferred()
func run() ->void:
	seed(74)
	var game=load("res://tools/diagnostics/lazy_driving_legs_game.gd").new();game.traffic_occupant_random.seed=74;root.add_child(game)
	await game._start_game();game.set_process(false);game.set_physics_process(false)
	var checks:=0;var parts:=0
	var holder:=Node3D.new();holder.hide();root.add_child(holder)
	for figure:Node3D in [game.walker,game.skipper,game.road_driver,game.harvest_landmark.operator]:
		var label:="DuplicateReview%d"%figure.get_instance_id()
		var knee:=Vector3(.16,.74,-.38);var ankle:=Vector3(.15,.43,-.51)
		game._build_driving_legs(figure,label+"LazyTractorLegs",knee,ankle)
		var original:Node3D=figure.get_node(label+"LazyTractorLegs")
		var reference:Node3D=game.build_eager_pose_for_review(figure,label+"EagerTractorLegs",knee,ankle)
		for cycle in 3:
			var copy:=figure.duplicate() as Node3D;holder.add_child(copy)
			copy.position+=Vector3(cycle,2,-3);copy.rotation.y+=.4
			var pose:Node3D=copy.get_node(label+"LazyTractorLegs")
			var eager:Node3D=copy.get_node(label+"EagerTractorLegs")
			assert(not pose.realized and pose.get_child_count()==0 and not original.realized)
			var count:int=game.realized_pose_count
			pose.show()
			assert(pose.realized and not original.realized and original.get_child_count()==0)
			assert(game.realized_pose_count==count+1)
			parts+=Proof.compare_pose(pose,eager);checks+=1
			var id:int=pose.get_node("Right boot").get_instance_id()
			pose.hide();pose.show();assert(pose.get_node("Right boot").get_instance_id()==id)
			var built_copy:=pose.duplicate() as Node3D;copy.add_child(built_copy)
			built_copy.hide();built_copy.show()
			assert(built_copy.realized and game.realized_pose_count==count+1)
			parts+=Proof.compare_pose(built_copy,eager);checks+=1
			copy.free()
		original.free();reference.free()
	assert(checks==24)
	holder.free()
	print("LAZY_DRIVING_LEGS_DUPLICATES_OK ",JSON.stringify({"pose_comparisons":checks,"mesh_parts":parts,"roles":4,"allocation_cycles":3,"scope":"real figure copies, dormant/original isolation and realized reuse; not rendered/memory/FPS proof"}))
	game._finish_quit(false)
