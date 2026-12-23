extends SceneTree
func _initialize():run.call_deferred()
func run():
	var model=load("res://environment/hockey_rink.glb").instantiate()
	root.add_child(model)
	for side in ["East","West"]:
		var goal:Node3D=model.find_child(side+" goal",true,false)
		var storage:Node3D=model.find_child(side+" goal storage",true,false)
		print("GOAL_FRAME ",side," before=",goal.transform," storage=",storage.transform)
		goal.position=storage.position
		var first:=true
		var bounds:AABB
		for part:MeshInstance3D in goal.find_children("*","MeshInstance3D",true,false):
			var box:AABB=part.global_transform*part.get_aabb()
			bounds=box if first else bounds.merge(box)
			first=false
		print("GOAL_TIGHT ",side," actual_after_storage=",bounds)
	for label in ["Service gate A","Service gate B","Skater gate"]:
		var gate:Node3D=model.find_child(label,true,false)
		var first:=true
		var bounds:AABB
		for part:MeshInstance3D in gate.find_children("*","MeshInstance3D",true,false):
			var box:AABB=part.global_transform*part.get_aabb()
			bounds=box if first else bounds.merge(box)
			first=false
		print("GATE_TIGHT ",label," actual=",bounds)
	model.queue_free()
	await process_frame
	quit()
