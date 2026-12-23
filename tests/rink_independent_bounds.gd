extends SceneTree

func _initialize() -> void:
	probe.call_deferred()

func probe() -> void:
	var game=load("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	game._start_game()
	game._change_seat()
	var rink=game.hockey_rink
	rink.set_process(false)
	var inverse:Transform3D=rink.global_transform.affine_inverse()
	print("RINK_GEOMETRY home=",rink.machine.position," home_allowed=",rink.pose_allowed(rink.machine.transform,0,false))
	for index in rink.visuals.obstacle_bounds:
		var local:AABB=inverse*game.building_bounds[index]
		print("REGISTERED_OBSTACLE slot=",index," local=",local)
	for side in ["East","West"]:
		var goal:Node3D=rink.visuals.model.find_child(side+" goal",true,false)
		print("GOAL_ACTUAL ",side," pose=",goal.transform," expected_owner_space=",game._model_bounds(rink,goal))
	for gate in rink.visuals.gates:
		print("GATE_ACTUAL ",gate.name," expected_owner_space=",game._model_bounds(rink,gate))
	game.walker.global_position=rink.machine.find_child("Boarding point",true,false).global_position
	game._change_seat()
	var start:Vector3=rink.machine.position
	Input.action_press("ui_up")
	for frame in 360:
		game._process(1./60.)
		rink._process(1./60.)
	Input.action_release("ui_up")
	print("ACTUAL_GATE_ENTRY travelled=",start.distance_to(rink.machine.position)," pose=",rink.machine.position," coverage=",rink.coverage.covered_count)
	game._finish_quit(false)
