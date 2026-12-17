extends "res://scripts/main.gd"
## Inactive real-geometry experiment; production main remains eager.
const LazyPose=preload("res://tools/experiments/lazy_driving_pose.gd")
var record_pose_references:=false
var pose_references:Dictionary={}
var deferred_pose_count:=0
var realized_pose_count:=0
func _build_driving_legs(figure:Node3D,pose_name:String,right_knee:Vector3,right_ankle:Vector3) ->void:
	var pose:=LazyPose.new();pose.name=pose_name
	var hips:=PackedVector3Array();var boots:Array[Transform3D]=[]
	for leg:Node3D in figure.get_meta("legs"):
		hips.append(leg.position);boots.append((leg.get_child(1) as Node3D).transform)
	pose.set_meta("driving_hips",hips);pose.set_meta("driving_boot_rest",boots)
	pose.set_meta("driving_right_knee",right_knee);pose.set_meta("driving_right_ankle",right_ankle)
	pose.configure(_materialize_driving_pose);figure.add_child(pose)
	deferred_pose_count+=1
	if record_pose_references:
		var reference_parent:=Node3D.new();reference_parent.set_meta("legs",figure.get_meta("legs"))
		super._build_driving_legs(reference_parent,pose_name,right_knee,right_ankle)
		var reference:=reference_parent.get_child(0) as Node3D
		reference_parent.remove_child(reference);reference_parent.free()
		pose_references[pose]=reference
func _materialize_driving_pose(pose:Node3D) ->void:
	var figure:=pose.get_parent() as Node3D
	assert(figure!=null and figure.has_meta("legs"))
	var live_legs:Array=figure.get_meta("legs")
	var hips:PackedVector3Array=pose.get_meta("driving_hips")
	var boot_rest:Array=pose.get_meta("driving_boot_rest")
	assert(live_legs.size()==hips.size() and live_legs.size()==boot_rest.size())
	# Short-lived adapters feed captured rest geometry and current appearance to
	# the exact production builder. No deferred copies remain outside the tree.
	var staging:=Node3D.new();var adapters:Array=[]
	for index in live_legs.size():
		var leg:=Node3D.new();leg.position=hips[index];staging.add_child(leg)
		var cloth:=MeshInstance3D.new();cloth.material_override=live_legs[index].get_child(0).material_override;leg.add_child(cloth)
		var boot:=live_legs[index].get_child(1).duplicate() as Node3D
		boot.transform=boot_rest[index];leg.add_child(boot);adapters.append(leg)
	staging.set_meta("legs",adapters)
	super._build_driving_legs(staging,String(pose.name),pose.get_meta("driving_right_knee"),pose.get_meta("driving_right_ankle"))
	var generated:=staging.get_node(NodePath(pose.name))
	for key in generated.get_meta_list():pose.set_meta(key,generated.get_meta(key))
	for child in generated.get_children():child.reparent(pose,false)
	staging.free();realized_pose_count+=1
func free_pose_references() ->void:
	for reference:Node in pose_references.values():reference.free()
	pose_references.clear()

func build_eager_pose_for_review(figure:Node3D,pose_name:String,knee:Vector3,ankle:Vector3) ->Node3D:
	# Explicit diagnostic oracle; no production call site.
	super._build_driving_legs(figure,pose_name,knee,ankle)
	return figure.get_node(NodePath(pose_name))
