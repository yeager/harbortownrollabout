extends SceneTree
## Same-input original production builder versus first-use real geometry.
func _initialize() ->void:run.call_deferred()
func run() ->void:
	var game=load("res://tools/diagnostics/lazy_driving_legs_game.gd").new();game.record_pose_references=true;root.add_child(game)
	await game._start_game();game.set_process(false);game.set_physics_process(false)
	assert(game.deferred_pose_count>20 and game.pose_references.size()==game.deferred_pose_count)
	var initially_realized:int=game.realized_pose_count;var checked:=0;var parts:=0;var retired:=0
	for pose in game.pose_references:
		if not is_instance_valid(pose):
			retired+=1
			continue
		var old_visible:bool=pose.visible;var old_transform:Transform3D=pose.transform
		pose.show()
		assert(pose.realized and pose.has_node("Right boot") and pose.transform==old_transform)
		parts+=preload("res://tests/helpers/driving_pose_equivalence.gd").compare_pose(pose,game.pose_references[pose]);checked+=1
		var identity:int=pose.get_node("Right boot").get_instance_id()
		pose.hide();pose.show();assert(pose.get_node("Right boot").get_instance_id()==identity)
		pose.visible=old_visible
	assert(checked+retired==game.deferred_pose_count)
	print("LAZY_DRIVING_LEGS_EQUIVALENCE ",JSON.stringify({"poses":checked,"mesh_parts":parts,"initially_realized":initially_realized,"retired_during_startup":retired,"scope":"same initial construction inputs, exact local transforms/base arrays/material identity; not all vehicle transitions or performance"}))
	game.free_pose_references();game._finish_quit(false)
