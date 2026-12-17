extends SceneTree
func _initialize() -> void:
	create_timer(240,true,false,true).timeout.connect(func():quit(1))
	run.call_deferred()
func area(bounds:AABB) -> Rect2:
	return Rect2(bounds.position.x,bounds.position.z,bounds.size.x,bounds.size.z)
func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	await game._start_game()
	game.set_process(false)
	game.set_physics_process(false)
	var park = game.park_greenway
	var reservations:Array[AABB] = []
	reservations.append_array(game.building_bounds)
	for bounds:AABB in game.roadside_solids:
		if not park.obstacles.has(bounds): reservations.append(bounds)
	for trunk:Vector3 in game.trunks:
		reservations.append(AABB(Vector3(trunk.x-trunk.y-.25,-2,trunk.z-trunk.y-.25),Vector3((trunk.y+.25)*2,8,(trunk.y+.25)*2)))
	for obstacle:AABB in park.obstacles:
		for reserved:AABB in reservations:
			assert(not area(obstacle).intersects(area(reserved)),"New park obstacle conflicts with existing object: "+str(obstacle)+" vs "+str(reserved))
	for paving in park.surfaces:
		var bounds:AABB = paving.global_transform*paving.get_aabb()
		assert(game._scooter_on_walkway(bounds.get_center()),"Park floor not classified as pedestrian paving")
	var chart = game.find_child("TownMapChart",true,false)
	var destinations:Array[Vector3]=[]
	for point:Vector3 in chart.stops: destinations.append(point)
	for point:Vector2 in game.STAR_SITES.values():destinations.append(Vector3(point.x,0,point.y))
	for stop in destinations:
		for obstacle:AABB in park.obstacles:
			assert(not Rect2(stop.x-2,stop.z-2,4,4).intersects(area(obstacle)),"Park blocks destination")
	game._change_seat()
	game.phone.handset.hide()
	game.walker.position=Vector3(2,.065,72)
	game.walker.rotation.y=0
	game.walking_velocity=Vector3.ZERO
	Input.action_press("ui_up")
	var highest := .065
	for step in 330:
		game._walk(1.0/60)
		highest=maxf(highest,game.walker.position.y)
	Input.action_release("ui_up")
	assert(game.walker.position.z<65,"Walker stuck at balance beam: "+str(game.walker.position))
	assert(absf(highest-.305)<.01,"Walker does not step onto timber: "+str(highest))
	print("PARK_ACCESS_OK: ",destinations.size()," destinations, ",park.obstacles.size()," obstacles; walked to ",game.walker.position," highest=",highest)
	game._finish_quit(false)
