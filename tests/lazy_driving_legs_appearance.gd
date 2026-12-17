extends SceneTree
const Proof=preload("res://tests/helpers/driving_pose_equivalence.gd")
func _initialize() ->void:run.call_deferred()
func run() ->void:
	var game=load("res://tools/diagnostics/lazy_driving_legs_game.gd").new();root.add_child(game)
	await game._start_game();game.set_process(false);game.set_physics_process(false)
	var checked:=0;var parts:=0
	for alma in [true,false,true]:
		var pairs:Array=[]
		for figure:Node3D in [game.walker,game.skipper,game.road_driver,game.harvest_landmark.operator]:
			var label:="Appearance%d_%d"%[checked,figure.get_instance_id()]
			var knee:=Vector3(.16,.74,-.38);var ankle:=Vector3(.15,.43,-.51)
			game._build_driving_legs(figure,label+"LazyTractorLegs",knee,ankle)
			var lazy:Node3D=figure.get_node(label+"LazyTractorLegs")
			var eager:Node3D=game.build_eager_pose_for_review(figure,label+"EagerTractorLegs",knee,ankle)
			assert(not lazy.realized and lazy.get_child_count()==0)
			pairs.append([figure,lazy,eager])
		game.play_as_alma=alma;game._apply_player_appearance()
		# Source shoe matrices now differ from the captured seated rest pose.
		for step in 24:game._animate_steps(game.walker,.055,1.0/60.0)
		for pair in pairs:
			var figure:Node3D=pair[0];var lazy:Node3D=pair[1];var eager:Node3D=pair[2]
			var parent_visible:=figure.visible;figure.hide()
			lazy.show();assert(lazy.realized and lazy.has_node("Right boot"))
			parts+=Proof.compare_pose(lazy,eager);checked+=1
			var count:int=game.realized_pose_count
			lazy.hide();lazy.show();assert(game.realized_pose_count==count)
			figure.visible=parent_visible
			lazy.free();eager.free()
	assert(checked==12)
	print("LAZY_DRIVING_LEGS_APPEARANCE_OK ",JSON.stringify({"pose_pairs":checked,"mesh_parts":parts,"appearance_sequence":["Alma","Axel","Alma"],"roles":4,"walking_steps_between_creation_and_show":24,"scope":"local geometry/material identity and hidden-parent synchronous queries; no rendered or cost proof"}))
	game._finish_quit(false)
