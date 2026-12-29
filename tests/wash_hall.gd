extends SceneTree

var errors := 0

func _initialize():
	run.call_deferred()

func verify(ok: bool, detail: String):
	if not ok:
		printerr(detail)
		errors += 1

func check_roller(mesh: Mesh) -> void:
	# The textile shader culls back faces. UV splits must still meet in space.
	var faces := mesh.get_faces()
	var edges := {}
	var volume := 0.0
	for i in range(0, faces.size(), 3):
		volume += faces[i].dot(faces[i+2].cross(faces[i+1])) / 6.0
		for j in 3:
			var a := faces[i+j]
			var b := faces[i+(j+1)%3]
			var key := [a,b] if a < b else [b,a]
			edges[key] = edges.get(key, 0) + (1 if a < b else -1)
	verify(volume > 0 and edges.values().all(func(n): return n == 0), "Open or reversed wash roller")


func run():
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	game._on_vehicle_selected(3)
	game._start_game()
	game.free_drive = true
	var bay: Vector3 = game.wash_center
	var wash = game.wash_hall
	var rollers := (wash.hall as Node3D).find_children("*roller textile", "MeshInstance3D", true, false)
	verify(rollers.size() == 3, "Expected two side brushes and a crown brush")
	var checked := {}
	for roller: MeshInstance3D in rollers:
		var fabric := roller.material_override as ShaderMaterial
		verify(fabric and fabric.shader == preload("res://environment/wash_textile.gdshader")
				and fabric.get_shader_parameter("weave") == preload("res://art/surfaces/weave.png"),
				"Missing roller textile finish")
		if not checked.has(roller.mesh):
			check_roller(roller.mesh)
			checked[roller.mesh] = true
	var shell := wash.hall.find_child("Hall and guide rails", true, false) as MeshInstance3D
	var coating := shell.get_active_material(0) as StandardMaterial3D
	verify(coating != shell.mesh.surface_get_material(0) and coating.vertex_color_use_as_albedo,
			"The coating must preserve the authored colours without modifying the imported resource")
	verify(coating.normal_enabled and coating.normal_texture != null and coating.roughness_texture != null,
			"Missing panel grain or roughness")
	var windows := wash.hall.find_child("Insulated windows", true, false) as MeshInstance3D
	var glass := windows.get_active_material(0) as ShaderMaterial
	verify(glass != null and glass.shader == preload("res://environment/wash_glass.gdshader"),
			"Missing angle-dependent wash glazing")
	# Both walls need inward and outward faces for single-sided rendering.
	var faces := windows.mesh.get_faces()
	var walls := {}
	for i in range(0, faces.size(), 3):
		var a := windows.to_global(faces[i])
		var b := windows.to_global(faces[i+1])
		var c := windows.to_global(faces[i+2])
		var normal := (c-a).cross(b-a)
		if absf(normal.x) > 1.0:
			walls[Vector2(signf(a.x-bay.x),signf(normal.x))] = true
	verify(walls.size() == 4, "Both glazed walls must be visible from inside and outside")
	var car: Node3D = game.ambulance
	var old := Vector3(-132,-.02,14.8)
	var chart = game.find_child("TownMapChart",true,false)
	var index: int = chart.stops.find(bay)
	verify(index>=0 and game.MAP_NAMES[index]=="Car wash","Missing wash destination")
	verify(bay.distance_to(old)>30 and wash.hall.position.distance_to(bay)<.03,"Wash still in station")
	game.vehicle_dirt[3] = .86
	game.speed = 0
	for p in [old,bay+Vector3.RIGHT*2,bay+Vector3.FORWARD*4.2]:
		game._update_vehicle_dirt(p,p,.25)
	verify(is_equal_approx(game.vehicle_dirt[3],.86),"Cleaned outside the bay")
	var low := INF
	var high := -INF
	for x in [-1.4,0.0,1.4]:
		for i in 441:
			var p := bay+Vector3(x,0,-22+i*.1)
			var height: float = game._surface_height(p.x,p.z)
			low = minf(low,height)
			high = maxf(high,height)
			verify(game._on_foot_clear(p),"Obstruction at "+str(p))
	print("Wash lane ground range ",low," to ",high)
	verify(low>-.03 and high<.01,"Unpaved driveway")
	for s in [-1,1]:
		var origin := Vector2(bay.x+s*13,bay.z+s*21.65)
		var heading: Vector2 = Vector2.LEFT*s
		var route: PackedVector2Array = wash.route(game,origin,heading)
		verify(route[-1].distance_to(Vector2(bay.x,bay.z))<.01,"Route misses wash")
		verify(absf(route[-2].x-bay.x)<.01 and absf(route[-2].y-bay.z)>15,"Route cuts a corner")
	for direction in [1,-1]:
		var start := bay+Vector3(0,-.02,direction*20.8)
		car.position = start
		car.rotation.y = 0.0 if direction==1 else PI
		game.allow_crashes = false
		game.speed = 0
		game.mouse_gas = true
		chart.picked.emit(index)
		verify(game.map_goal==bay,"Wash map selection unavailable")
		for i in 380:
			game._process(1.0/30)
			if (car.position.z-bay.z)*direction < -19.8: break
		game.mouse_gas = false
		print("Drive from ",start," to ",car.position," residual dirt ",game.vehicle_dirt[3])
		verify((car.position.z-bay.z)*direction < -19.8,"Blocked in wash")
		verify(game.map_goal==Vector3.INF,"Map arrival did not clear")
		verify(is_equal_approx(game.vehicle_dirt[3],.86),"Washed while moving")
	# Drive back from the southern crossing, feather the throttle and brake under the arch.
	car.rotation.y = 0
	game.speed = 0
	for frame in 600:
		game.mouse_gas = game.speed<3.0
		game._process(1.0/60)
		if car.position.z<=bay.z+.55: break
	game.mouse_gas = false
	game.mouse_brake = true
	for frame in 90:
		game._process(1.0/60)
		if absf(game.speed)<.04: break
	game.mouse_brake = false
	var stop := car.position
	print("Stopped at ",stop," using the normal controls")
	verify(stop.distance_to(bay)<1.0 and absf(game.speed)<.04,"Could not stop in wash")
	for i in 45: game._process(1.0/60)
	verify(wash.mist.visible and wash.moved and wash.west.position.x> -2.684 and wash.crown.position.y<5.2,"Brushes did not engage")
	verify(game.vehicle_audio.washing_vehicle==3,"Missing spray audio")
	verify(wash.lamps.material_override==wash.occupied,"Green while washing")
	var remaining: float = game.vehicle_dirt[3]
	game.paused = true
	game._process(.05)
	verify(is_equal_approx(game.vehicle_dirt[3],remaining) and not wash.moved,"Washing while paused")
	game.paused = false
	game._process(.05)
	verify(wash.moved,"Failed to restart after pause")
	remaining = game.vehicle_dirt[3]
	game._save_checkpoint()
	var save: Dictionary = game.road_checkpoint.duplicate(true)
	verify(game._valid_checkpoint(save),"Save rejected")
	var malformed := save.duplicate()
	malformed.vehicle_dirt_v1 = NAN
	verify(not game._valid_checkpoint(malformed),"Accepted invalid soil")
	legacy_check(game,save)
	game.mode="menu"
	game._on_vehicle_selected(0)
	game.vehicle_dirt.clear()
	game.road_checkpoint=save
	game._resume_road_checkpoint()
	verify(car.position.distance_to(stop)<.04 and is_equal_approx(game.vehicle_dirt.get(3,-1.0),remaining),"Lost wash progress")
	for i in 240: game._process(1.0/60)
	verify(is_zero_approx(game.vehicle_dirt[3]) and not wash.moved and game.vehicle_audio.washing_vehicle==-1,"Wash did not finish")
	verify(game.wash_jets.all(func(jet): return not jet.emitting),"Spray left active")
	verify(not wash.mist.visible and wash.lamps.material_override==wash.ready,"Red while clear")
	var empty: Array[AABB] = []
	for limit in [Vector3(2,5.25,4),Vector3(4.5,2,6)]:
		wash.fit_vehicle(AABB(Vector3(-limit.x*.5,0,-limit.z*.5),limit))
		verify(wash.too_large and game._road_obstacles(empty).has(game.WashHall.ENVELOPE),"Oversized load has no portal guard")
		car.position = bay+Vector3(0,-.02,14)
		game.vehicle_dirt[3] = .65
		game.mouse_gas = true
		for i in 120: game._process(1.0/30)
		verify(car.position.z-bay.z>7.0 and absf(game.speed)<.5,"Oversized load crossed entrance")
		game.mouse_gas = false
		game.mouse_brake = true
		var stopped := car.position
		for i in 70: game._process(1.0/30)
		verify(car.position.z>stopped.z+.5,"Unable to back out")
		game.mouse_brake = false
		game.speed = 0
	# The bus is wider than the equipment corridor. It must clear the street,
	# stop before the building and still reverse. A long rigid mixer fits.
	for id in [game.BUS,game.MIXER_TRUCK]:
		game.mode = "menu"
		game._on_vehicle_selected(id)
		game._start_game()
		game.free_drive = true
		game.allow_crashes = false
		car.position = bay+Vector3(0,-.02,16.3)
		car.rotation.y = 0
		game.mouse_gas = true
		for i in 420:
			game._process(1.0/30)
			if car.position.z<bay.z-15.0 or (i>90 and is_zero_approx(game.speed)): break
		game.mouse_gas = false
		print("Fleet ",id," guarded ",wash.too_large," position ",car.position," front ",game.front_reach," rear ",game.rear_reach)
		if id == game.BUS:
			for language in ["de","en","es","fi","fr","nb","sv"]:
				TranslationServer.set_locale(language)
				game._refresh_status()
				verify(game.status_label.visible and game.status_label.text==game.tr(wash.TOO_LARGE),"Missing size hint "+language)
				verify(language=="en" or game.status_label.text!=wash.TOO_LARGE,"Untranslated size hint "+language)
			verify(wash.too_large and car.position.z-game.front_reach>bay.z+6.98,"Bus passed the height and width guard")
			verify(car.position.z+game.rear_reach < -game.ROAD_HALF,"Stopped bus blocks street")
			var held := car.position
			game.mouse_brake = true
			for i in 65: game._process(1.0/30)
			game.mouse_brake = false
			verify(car.position.z>held.z+.5,"Bus could not back out")
		else:
			verify(not wash.too_large and car.position.z<bay.z-15,"Long rigid vehicle trapped")
	for id in [game.MIXER_TRUCK,game.RECOVERY,game.HEAVY_RECOVERY]:
		game.mode="menu"
		game._on_vehicle_selected(id)
		game._start_game()
		for side in [1,-1]: long_turn(game,side)
	print("Wash hall checks, failures ",errors)
	game._finish_quit(false,int(errors>0))

func legacy_check(game,save: Dictionary):
	var old := save.duplicate()
	old.erase("vehicle_dirt_v1")
	verify(game._valid_checkpoint(old),"Rejected existing checkpoint format")

func long_turn(game,side: int) -> void:
	var wash = game.wash_hall
	var bay := Vector2(game.wash_center.x,game.wash_center.z)
	var start := bay+Vector2(15,21.65)*side
	var car: Node3D = game.ambulance
	car.position = Vector3(start.x,-.02,start.y)
	car.rotation.y = side*PI*.5
	game.free_drive = true
	game.allow_crashes = false
	game.gentle_driving = true
	game.speed = 0
	game.steering = 0
	var trace: PackedVector2Array = wash.route(game,start,Vector2.LEFT*side)
	var radius := absf(trace[-2].y-start.y)
	var wheelbase: float = game.VEHICLE_WHEELBASES[game.vehicle_index]
	var lock := atan(wheelbase/radius)/deg_to_rad(33)
	print("Turn ",game.vehicle_index," side ",side," radius ",radius," steering ",lock," final straight ",absf(trace[-2].y-bay.y))
	verify(lock<=1.0 and radius>=game._road_route_left_turn_radius()-.001,"Turn exceeds steering lock")
	verify(absf(trace[-2].y-bay.y)>7.0+game.front_reach,"Portal before alignment")
	game.map_goal = game.wash_center
	var aligned := false
	var max_error := 0.0
	for tick in 650:
		var pos := Vector2(car.position.x,car.position.z)
		var heading := Vector2(-car.basis.z.x,-car.basis.z.z)
		var approach := (pos.x-bay.x)*side
		var distance := (pos.y-bay.y)*side
		# Anticipate the steering ramp at both ends of the marked curve.
		var advance: float = game.speed*.22
		var angle := acos(clampf(heading.dot(Vector2.LEFT*side),-1,1))
		game.mouse_gas = game.speed < 2.15
		game.mouse_steering = lock if approach<radius+advance and angle<PI*.5-advance/radius else 0.0
		if distance < 21.55:
			var live: PackedVector2Array = wash.route(game,pos,heading,true)
			if live.size()>1 and (live[1].y-pos.y)*side > .1:
				verify(false,"Route sent the truck back onto the street")
				break
		if distance<=7.0+game.front_reach and not aligned:
			aligned=true
			print("At portal ",car.position," heading ",heading)
			verify(absf(heading.x)<.09 and absf(approach)+game.player_half_size.x+game.front_reach*absf(heading.x)<wash.DOOR,"Truck crossed portal at an angle")
		if approach<radius:
			var center := bay+Vector2(radius,21.65-radius)*side
			var err := absf(pos.distance_to(center)-radius) if distance>21.65-radius else absf(approach)
			max_error=maxf(max_error,err)
		if distance<.15: break
		game._process(1.0/30)
	game.mouse_gas = false
	game.mouse_steering = 0
	print("Turn result ",car.position," maximum cross track ",max_error)
	verify(aligned and max_error<.48 and absf(car.position.z-bay.y)<.2,"Truck did not follow turn into hall")
