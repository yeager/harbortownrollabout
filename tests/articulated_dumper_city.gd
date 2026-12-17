extends SceneTree
## Actual city/player actor and avatars, driven through the new adapter explicitly.
## No public fleet entry or normal input/controller hook is installed by this fixture.
const Vehicle=preload("res://scripts/articulated_dumper_vehicle.gd")
var model_path:=""
var proxies:=""
var output:=""
var capture:=false
var game:Node3D
var vehicle:RefCounted
var maximum_palm_error:=0.0

func _initialize() -> void:
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--model="):model_path=argument.trim_prefix("--model=")
		if argument.begins_with("--proxies="):proxies=argument.trim_prefix("--proxies=")
		if argument.begins_with("--output-dir="):output=argument.trim_prefix("--output-dir=")
		if argument=="--capture":capture=true
	assert(model_path.is_absolute_path() and proxies.is_absolute_path() and output.is_absolute_path())
	verify.call_deferred()

func palms() -> void:
	var wheel:Node3D=vehicle.rig.roles.steering_control
	for shoulder:Node3D in game.road_driver.get_meta("arms"):
		var hand:Node3D=shoulder.get_node("Hand")
		var local:Vector3=wheel.to_local(hand.to_global(game.PALM_GRIP))
		maximum_palm_error=maxf(maximum_palm_error,maxf(absf(absf(local.x)-.19),maxf(absf(local.y),absf(local.z))))
	assert(maximum_palm_error<.0002,"Actual hands must stay on the moving steering rim")

func adjustable_fit() -> void:
	var frame:Node3D=vehicle.rig.roles.front
	for role in ["driver_seat","driver_footrest","driver_footrest_support_0","driver_footrest_support_1","driver_footrest_support_2","driver_footrest_support_3"]:
		for part:MeshInstance3D in vehicle.rig.roles[role].find_children("*","MeshInstance3D",true,false):
			var pose:Transform3D=vehicle.rig.relative_transform(part,frame)
			for vertex:Vector3 in part.mesh.get_faces():
				var point:=pose*vertex
				var covered:=false
				for volume in vehicle.collider.compound:
					if volume.frame!="front":continue
					var offset:Vector3=(point-volume.center).abs()
					if offset.x<=volume.half.x and offset.y<=volume.half.y and offset.z<=volume.half.z:
						covered=true;break
				assert(covered,"Adjusted interior escapes collision proxies: "+role)

func shot(name:String) -> void:
	if not capture:return
	var target:Vector3=vehicle.model.global_position+Vector3.UP*1.8-vehicle.actor.global_basis.z
	game.camera.global_position=target+vehicle.actor.global_basis*Vector3(8,4.2,-11)
	game.camera.look_at(target)
	game.camera.fov=52
	game.camera.make_current()
	for frame in 6:await process_frame
	await RenderingServer.frame_post_draw
	assert(root.get_texture().get_image().save_png(output.path_join(name+".png"))==OK)

func verify() -> void:
	DirAccess.make_dir_recursive_absolute(output)
	game=load("res://main.tscn").instantiate()
	root.add_child(game)
	await game._start_game()
	game.set_process(false);game.set_physics_process(false)
	game.process_mode=Node.PROCESS_MODE_DISABLED
	game.mode="benchmark";game.paused=true;game.ui.hide()
	game.weather.season=2;game.weather.snow=0;game.weather.wet=0
	game.time_mode=0;game.day_phase=.25;game._update_daylight(0)
	if capture:root.size=Vector2i(1280,900)
	var actor:Node3D=game.ambulance
	game.vehicle_model.hide()
	actor.global_transform=Transform3D(Basis(Vector3.UP,-PI/2),Vector3(-119,game._surface_height(-119,109),109))
	var document:=GLTFDocument.new();var state:=GLTFState.new()
	assert(document.append_from_file(model_path,state)==OK)
	var model:=document.generate_scene(state) as Node3D
	model.rotation.y=PI;actor.add_child(model)
	vehicle=Vehicle.new();vehicle.bind(actor,model,proxies,FileAccess.get_sha256(model_path))
	var driver_parent:Node=game.road_driver.get_parent()
	var driver_pose:Transform3D=game.road_driver.transform
	game.road_driver.get_node("Jacket/WeatherClothing").hide()
	vehicle.attach_driver(game,game.road_driver,false)
	game.road_driver.show();palms();adjustable_fit()
	var area:=Rect2(-135,99,80,22)
	var obstacles:Array[AABB]=game._road_obstacles(game._visible_parked_bounds(),null,area)
	for item in game.traffic_data:obstacles.append(game._traffic_bounds(item))
	for index:int in game._trunk_slots_in_area(area):
		var trunk:Vector3=game.trunks[index]
		obstacles.append(AABB(Vector3(trunk.x-trunk.y,-1,trunk.z-trunk.y),Vector3(trunk.y*2,15,trunk.y*2)))
	for neighbour in game.walker_data:
		if neighbour.get("traffic_route",false) and neighbour.actor.is_visible_in_tree():
			obstacles.append(AABB(neighbour.actor.global_position-Vector3(.28,1,.28),Vector3(.56,3,.56)))
	var initial:Vector3=actor.global_position
	for frame in 180:
		var result:Dictionary=vehicle.advance(2.0,0.0,1.0/60,obstacles)
		if result.blocked:print("AX40_CITY_BLOCK ",JSON.stringify({"frame":frame,"reason":result.reason,"obstacle":str(obstacles[result.obstacle]) if result.get("obstacle",-1)>=0 else "none"}))
		assert(not result.blocked,"Practice lane must be clear for the full model")
		palms()
	assert(actor.global_position.distance_to(initial+Vector3.RIGHT*6)<.01)
	await shot("axel-moving")
	# Visible synthetic post in the real practice lane, added only to this fixture.
	var pole:=AABB(Vector3(-106,.1,108.94),Vector3(.08,3.2,.12))
	var post:=MeshInstance3D.new();var mesh:=BoxMesh.new();mesh.size=pole.size
	post.mesh=mesh;post.position=pole.get_center();game.add_child(post)
	obstacles.append(pole)
	var stopped:=false
	for frame in 180:
		var result:Dictionary=vehicle.advance(4.0,0.0,1.0/60,obstacles)
		palms()
		if result.blocked:
			assert(not result.initial_overlap and result.reason=="obstacle" and result.suggested_speed==0)
			stopped=true;break
	assert(stopped,"Front body must stop at the actual lane post")
	var stopped_at:Vector3=actor.global_position
	await shot("axel-stopped")
	for frame in 180:
		var result:Dictionary=vehicle.advance(-2.0,0.0,1.0/60,obstacles)
		assert(not result.blocked,"Backing away from contact must remain possible")
		palms()
	assert(actor.global_position.distance_to(stopped_at-Vector3.RIGHT*6)<.01)
	vehicle.detach_driver()
	assert(game.road_driver.get_parent()==driver_parent and game.road_driver.transform.is_equal_approx(driver_pose))
	game.play_as_alma=true;game._apply_player_appearance()
	game.road_driver.get_node("Jacket/WeatherClothing").hide()
	vehicle.attach_driver(game,game.road_driver,true);game.road_driver.show();adjustable_fit()
	for frame in 45:
		var result:Dictionary=vehicle.advance(1.0,.6,1.0/60,obstacles)
		assert(not result.blocked);palms()
	assert(vehicle.rig.steering_degrees<0)
	await shot("alma-turning")
	vehicle.detach_driver()
	assert(game.road_driver.get_parent()==driver_parent)
	var report:={"pass":true,"straight_frames":180,"reverse_frames":180,"alma_turn_frames":45,"city_obstacle_snapshot_count":obstacles.size(),"stopped_at":str(stopped_at),"maximum_palm_error_m":maximum_palm_error,"scope":"actual city player actor and Axel/Alma, adapter called explicitly; frozen world snapshot and flat practice lane, not public fleet selection, normal input, moving traffic or terrain/bridge proof"}
	FileAccess.open(output.path_join("city.json"),FileAccess.WRITE).store_string(JSON.stringify(report,"\t")+"\n")
	print("AX40_CITY ",JSON.stringify(report))
	model.free()
	assert(is_instance_valid(game.road_driver),"Avatar must survive vehicle replacement")
	game._finish_quit(false)
