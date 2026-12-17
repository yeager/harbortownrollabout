extends SceneTree
## Infrastructure contract only; real driver geometry integration remains separate.
var builds:=0
func populate(pose:Node3D) ->void:
	builds+=1
	assert(pose.realized and pose.get_child_count()==0)
	for title in ["Right boot","Pedal-side trouser leg"]:
		var child:=Node3D.new();child.name=title;child.position=pose.get_meta("ankle");pose.add_child(child)
func _initialize() ->void:run.call_deferred()
func run() ->void:
	var parent:=Node3D.new();root.add_child(parent);parent.hide()
	var original=preload("res://tools/experiments/lazy_driving_pose.gd").new()
	original.name="Authored pose";original.position=Vector3(1,2,3)
	original.set_meta("ankle",Vector3(.15,.5,-.4));original.configure(populate);parent.add_child(original)
	var deferred=original.duplicate();deferred.name="Duplicated dormant pose";parent.add_child(deferred)
	assert(builds==0 and original.get_child_count()==0 and deferred.get_child_count()==0)
	deferred.show()
	assert(builds==1 and deferred.has_node("Right boot") and not original.has_node("Right boot"))
	assert(deferred.position==Vector3(1,2,3) and deferred.get_node("Right boot").position==deferred.get_meta("ankle"))
	original.show();assert(builds==2 and original.has_node("Right boot"))
	var boot_id:=original.get_node("Right boot").get_instance_id()
	parent.show();original.hide();original.show();original.materialize()
	assert(builds==2 and original.get_node("Right boot").get_instance_id()==boot_id)
	var realized=original.duplicate();parent.add_child(realized);realized.hide();realized.show()
	assert(realized.has_node("Right boot") and builds==2)
	var destination:=Node3D.new();root.add_child(destination);destination.hide()
	deferred.reparent(destination,false);destination.show()
	assert(builds==2 and deferred.has_node("Pedal-side trouser leg"))
	var hidden=preload("res://tools/experiments/lazy_driving_pose.gd").new();hidden.configure(populate);hidden.set_meta("ankle",Vector3.ZERO);parent.add_child(hidden)
	hidden.materialize();assert(builds==3 and not hidden.visible and hidden.has_node("Right boot"))
	parent.free();destination.free()
	print("LAZY_DRIVING_POSE_CONTRACT_OK: hidden-parent synchronous build, dormant/realized duplication, idempotence, reparenting, hidden explicit materialization")
	quit()
