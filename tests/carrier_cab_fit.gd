extends SceneTree
## Verify fitted shared seats/controls with both player body sizes in all four cabs.
func _initialize() -> void:verify.call_deferred()
func verify() -> void:
	var game=load('res://main.tscn').instantiate();root.add_child(game)
	for index in [game.ROAD_MARKER,game.VACUUM_TRUCK,game.TIMBER_TRUCK,game.PUMP_TRUCK]:
		game.mode='menu';game._on_vehicle_selected(index);await game._start_game();game.set_process(false)
		var model:Node3D=game.vehicle_model
		var inverse:=model.global_transform.affine_inverse()
		var cushion:=model.get_node('Lift cab seat -1/Seat fabric cushion') as MeshInstance3D
		var seat_box:=inverse*cushion.global_transform*cushion.get_aabb()
		assert(absf(seat_box.end.y-1.26)<.001,'Keep the tested seating datum')
		assert(cushion.get_active_material(0).detail_enabled,'Seat centre must retain its woven finish')
		var cab:=model.get_node('Glazed cab')
		var liner:=cab.get_node('Cab fabric headliner') as MeshInstance3D
		var ceiling:float=(inverse*liner.global_transform*liner.get_aabb()).position.y
		var floor:=cab.get_node('Cab floor') as MeshInstance3D
		var floor_top:float=(inverse*floor.global_transform*floor.get_aabb()).end.y
		assert(model.has_meta('lift_speed_pointer') and model.has_meta('lift_rev_pointer'))
		var speed_pointer:=model.get_meta('lift_speed_pointer') as Node3D
		var rev_pointer:=model.get_meta('lift_rev_pointer') as Node3D
		var readout:=model.get_meta('lift_speed_readout') as Label3D
		assert(speed_pointer.get_child(0).layers==1 and rev_pointer.get_child(0).layers==1,'Pointers must stay outside static trim')
		game.road_engine_load=0;game._update_road_speed_needles(0)
		assert(is_equal_approx(speed_pointer.rotation.z,2.2) and readout.text=='0')
		var idle:=rev_pointer.rotation.z;game.road_engine_load=1;game._update_road_speed_needles(0)
		assert(rev_pointer.rotation.z<idle)
		game._update_road_speed_needles(60.0/3.6)
		assert(is_zero_approx(speed_pointer.rotation.z) and readout.text=='60')
		game._update_road_speed_needles(-20.0/3.6);assert(readout.text=='20')
		for alma in [false,true]:
			game.play_as_alma=alma;game._apply_player_appearance();game._refresh_ui()
			var driver:Node3D=game.road_driver
			var hip:Vector3=model.to_local(driver.global_position)+Vector3.UP*.66*driver.scale.y
			assert(absf(hip.y-(seat_box.end.y-.012))<.001 and absf(hip.x-seat_box.get_center().x)<.001)
			var face:=driver.get_node('Face') as MeshInstance3D
			var hair:=driver.get_node('Hair') as MeshInstance3D
			var head: AABB=(inverse*face.global_transform*face.get_aabb()).merge(inverse*hair.global_transform*hair.get_aabb())
			assert(ceiling-head.end.y>.10,'Headroom below the actual headliner')
			var wheel:Node3D=game.cabin_wheel
			assert(wheel.basis.z.y<0,'Top of rim must lean toward windshield')
			for shoulder:Node3D in driver.get_meta('arms'):
				var hand:=shoulder.get_node('Hand') as Node3D
				var grip:=wheel.to_local(hand.to_global(game.PALM_GRIP))
				assert(absf(grip.length()-game.grip_radius)<.003 and absf(grip.y)<.003)
			var legs:=driver.get_node('Alma work truck legs' if alma else 'Axel work truck legs')
			var shoes:=legs.find_children('*boot*','MeshInstance3D',true,false)
			assert(shoes.size()==2)
			for shoe:MeshInstance3D in shoes:
				var bounds:=inverse*shoe.global_transform*shoe.get_aabb()
				assert(absf(bounds.position.y-floor_top-.002)<.003,'Soles must rest at the floor')
			print('PASS carrier fit ',index,' Alma=',alma,' headroom_mm=',roundi((ceiling-head.end.y)*1000))
	game._finish_quit(false)
