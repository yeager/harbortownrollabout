extends SceneTree
## Audit the trains that the main scene actually runs, including their latest interiors.

func _initialize() -> void: verify.call_deferred()

func verify() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	await game._start_game()
	game.set_process(false)
	var tram = game.tram
	var shared_backrest: MultiMesh
	var shared_frame: Mesh
	var shared_warning: ShaderMaterial
	assert(tram.stations.size() == 4)
	for station: Node3D in tram.stations:
		var studs := (station.get_node("Raised tactile warning studs") as MultiMeshInstance3D).multimesh
		var dome := studs.mesh as CylinderMesh
		assert(dome.cap_top and not dome.cap_bottom)
		var strip := station.get_node("Tactile strip") as MeshInstance3D
		var warning := strip.material_override as ShaderMaterial
		assert(warning and warning.shader == preload("res://environment/tram_warning.gdshader"))
		assert(warning == station.get_node("Opposite tactile strip").material_override)
		assert(not shared_warning or shared_warning == warning)
		shared_warning = warning
		for surface in ["grit", "grain_normal", "grain_roughness"]:
			assert(warning.get_shader_parameter(surface) is Texture2D)
		assert(studs.instance_count == 504)
		var seat := station.get_node("Bench seat") as MeshInstance3D
		var frame := station.get_node("Bench frame") as MeshInstance3D
		assert(frame.position == seat.position and frame.mesh.get_surface_count() == 1)
		assert(shared_frame == null or shared_frame == frame.mesh)
		shared_frame = frame.mesh
		var finish := frame.mesh.surface_get_material(0) as StandardMaterial3D
		assert(finish.vertex_color_use_as_albedo and finish.normal_enabled and finish.cull_mode == BaseMaterial3D.CULL_BACK)
		assert(finish.roughness_texture and finish.normal_texture)
		var platform := station.get_node("Island platform") as MeshInstance3D
		var top := platform.position.y + platform.get_aabb().end.y
		var feet := Vector2(INF, INF)
		var vertices: PackedVector3Array = frame.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
		for vertex in vertices:
			var point := frame.transform * vertex
			var side := 0 if point.z < 0 else 1
			feet[side] = minf(feet[side], point.y)
			assert(point.x < 3.7865, "Bench support intersects the windscreen")
		assert(absf(feet.x - top) < .0001 and absf(feet.y - top) < .0001)
		var boards := (station.get_node("Bench back slats") as MultiMeshInstance3D).multimesh
		var bolts := (station.get_node("Bench slat fasteners") as MultiMeshInstance3D).multimesh
		assert(boards.instance_count == 3 and bolts.instance_count == 6)
		assert(shared_backrest == null or shared_backrest == boards)
		shared_backrest = boards
		assert(seat.material_override is ShaderMaterial)
		assert(seat.material_override == boards.mesh.surface_get_material(0))
		# The headless dummy renderer returns identity for every MultiMesh transform.
		if DisplayServer.get_name() == "headless":
			continue
		var pitch: float = warning.get_shader_parameter("pitch")
		var first: float = warning.get_shader_parameter("first_stud")
		var bounds := strip.transform * strip.get_aabb()
		for i in studs.instance_count:
			var at := studs.get_instance_transform(i).origin
			assert(absf(at.z - strip.position.z - first - floori(i * .5) * pitch) < .0001)
			assert(absf(absf(at.x - strip.position.x) - .04) < .0001)
			assert(at.y - dome.height * .5 <= bounds.end.y and at.y + dome.height * .5 > bounds.end.y)
			assert(at.x - dome.bottom_radius >= bounds.position.x and at.x + dome.bottom_radius <= bounds.end.x)
			assert(at.z - dome.bottom_radius >= bounds.position.z and at.z + dome.bottom_radius <= bounds.end.z)
		for row in 3:
			var centre := boards.get_instance_transform(row).origin
			assert(centre.is_equal_approx(Vector3(3.72, .962 + .098 * row, 0)))
			for side in 2:
				var stud := bolts.get_instance_transform(2 * row + side).origin
				assert(stud.is_equal_approx(centre + Vector3(-.034, 0, -.9 + 1.8 * side)))
	var windows: RefCounted
	if "--window-instances" in OS.get_cmdline_user_args():
		windows = preload("res://tools/experiments/tram_window_instances.gd").new()
		var count := Vector2i.ZERO
		for car: Node3D in tram.sections + tram.return_sections: count += windows.prepare(car)
		assert(count == Vector2i(336,36))
		windows.select(true)
	var checked := 0
	for returning in [false,true]:
		var cars: Array[Node3D] = tram.return_sections if returning else tram.sections
		var route: Curve3D = tram.return_track if returning else tram.track
		var stops: Array[float] = tram.return_stops if returning else tram.stops
		var callback: Callable = tram.long_return_door_pose if returning else tram.long_main_door_pose
		var motor := cars[1].get_node("DoorMotor") as AudioStreamPlayer3D
		var leaves: Array[Dictionary] = []
		var steps: Array[Dictionary] = []
		var seats := 0
		for car in cars:
			seats += car.find_children("Moquette seat*","MeshInstance3D",false,false).size()
			for leaf: MeshInstance3D in car.find_children("Sliding door leaf*","MeshInstance3D",true,false):
				leaves.append({"node":leaf,"car":car,"rest":leaf.get_meta("closed_position_in_car")})
			for step: MeshInstance3D in car.find_children("Boarding step*","MeshInstance3D",false,false):
				steps.append({"node":step,"car":car})
		assert(leaves.size()==12 and steps.size()==6 and seats==72,"Audit must cover the live full-length train and its current 72-seat interior")
		for stop in stops.size():
			var station: Node3D = tram.stations[tram.MEETING_STATIONS[stop] if returning else stop]
			var deck := station.get_node("Island platform") as MeshInstance3D
			for scenario: Vector2 in [Vector2.ZERO,Vector2(.5,0),Vector2(0,.3)]:
				var at := fposmod(stops[stop]+scenario.x,route.get_baked_length())
				if returning:
					tram.return_distance = at
					preload("res://scripts/tram_articulation.gd").place(route,at,route.get_baked_length(),cars,tram.long_return_joints,tram.long_return_bogies)
				else:
					tram.distance = at
					tram.place_sections()
				callback.call(station,scenario.y,0.0)
				motor.stop()
				callback.call(station,scenario.y,.35)
				assert(motor.playing == (scenario == Vector2.ZERO))
				if motor.playing:
					assert(faces_deck(cars[1], deck, signf(motor.position.x)))
					assert(motor.stream.resource_path == "res://audio/tram_slide_open.wav")
					var chime: AudioStreamPlayer3D = tram.return_door_chime if returning else tram.door_chime
					var playback := motor.get_stream_playback()
					game.vehicle_audio.street_loss_db = 12.0
					tram.update_rolling_sounds(deck.global_position)
					assert(motor.volume_db == -23.0 and chime.volume_db == -22.0)
					game.vehicle_audio.street_loss_db = 0.0
					tram.update_rolling_sounds(deck.global_position, true)
					assert(motor.bus == (&"Traffic and radio" if returning else &"Tram cabin"))
					assert(chime.bus == motor.bus and motor.volume_db == (-11.0 if returning else -16.0))
					tram.update_rolling_sounds(deck.global_position)
					assert(motor.get_stream_playback() == playback and motor.volume_db == -11.0)
					assert(chime.volume_db == -10.0 and chime.bus == &"Traffic and radio")
					motor.stop()
				callback.call(station,scenario.y,1.0)
				assert(not motor.playing)
				var open_count := 0
				for leaf in leaves:
					var actual: Vector3 = leaf.car.to_local(leaf.node.global_position)
					var side := signf(float(leaf.rest.x))
					var expected := scenario==Vector2.ZERO and faces_deck(leaf.car,deck,side)
					var moved := actual.distance_to(leaf.rest)>.001
					assert(moved==expected,"Door state disagrees with station alignment or motion: %s %s" % [station.name,scenario])
					if moved:
						assert((actual.x-leaf.rest.x)*side>.05 and absf(actual.z-leaf.rest.z)>.2)
						open_count+=1
				assert(open_count==(6 if scenario==Vector2.ZERO else 0),"All three platform-side entrances must open only at the stopped alignment")
				for item in steps:
					var side := signf(float(item.node.position.x))
					assert(item.node.visible==(scenario==Vector2.ZERO and faces_deck(item.car,deck,side)),"Step deployed on wrong side or away from the stop")
					if item.node.visible:
						var bounds: AABB = item.node.get_aabb()
						var tip: Vector3 = deck.to_local(item.node.to_global(Vector3(side*bounds.size.x*.5,bounds.end.y,0)))
						var slab := deck.get_aabb()
						var overlap := (tip.x-slab.position.x) if tip.x<slab.get_center().x else (slab.end.x-tip.x)
						assert(overlap>=.02 and overlap<=.04,"Boarding tread must overlap the actual platform lip by 2–4 cm: %s" % overlap)
				callback.call(station,scenario.y,.8)
				assert(motor.playing == (scenario == Vector2.ZERO))
				if motor.playing:
					assert(motor.stream.resource_path == "res://audio/tram_slide_close.wav")
					motor.stop()
				callback.call(station,scenario.y,.4)
				assert(not motor.playing)
				callback.call(station,scenario.y,0.0)
				for leaf in leaves: assert(leaf.car.to_local(leaf.node.global_position).distance_to(leaf.rest)<.0001)
				for item in steps: assert(not item.node.visible)
				checked+=1
			# Retain the old audit's shortened and displaced platform cases,
			# but exercise the actual live consist and its installed callbacks.
			if returning:
				tram.return_distance = stops[stop]
				preload("res://scripts/tram_articulation.gd").place(route,stops[stop],route.get_baked_length(),cars,tram.long_return_joints,tram.long_return_bogies)
			else:
				tram.distance = stops[stop]
				tram.place_sections()
			var original := deck.transform
			for displacement: Vector2 in [Vector2.ZERO,Vector2(0,60),Vector2(2,0)]:
				deck.transform = original
				deck.scale.z *= .42
				deck.position += original.basis*Vector3(displacement.x,0,displacement.y)
				callback.call(station,0.0,1.0)
				var opened := 0
				for leaf in leaves:
					var moved: bool = leaf.car.to_local(leaf.node.global_position).distance_to(leaf.rest)>.001
					assert(moved==faces_deck(leaf.car,deck,signf(float(leaf.rest.x))),"A door opened beyond a shortened or displaced platform")
					if moved: opened+=1
				assert(opened==(2 if displacement==Vector2.ZERO else 0))
				var deployed := 0
				for item in steps:
					if item.node.visible: deployed+=1
				assert(deployed==(1 if displacement==Vector2.ZERO else 0))
				callback.call(station,0.0,0.0)
				checked+=1
			deck.transform = original
			for progress in [0.0,.35,.50,.64,.80,1.0,.8,.5,0.0]:
				callback.call(station,0.0,progress)
				for item in steps:
					var side := signf(float(item.node.position.x))
					var faces := faces_deck(item.car,deck,side)
					if progress==0.0 or not faces:
						assert(not item.node.visible)
						continue
					if not item.node.visible: continue
					var bounds: AABB = item.node.get_aabb()
					var tip: Vector3 = deck.to_local(item.node.to_global(Vector3(side*bounds.size.x*.5,bounds.end.y,0)))
					var slab := deck.get_aabb()
					var overlap := (tip.x-slab.position.x) if tip.x<slab.get_center().x else (slab.end.x-tip.x)
					assert(overlap<=.04,"Partial extension must not penetrate the platform deck")
					if progress==1.0: assert(overlap>=.02 and tip.y>=slab.end.y)
	print("Live 72-seat trains: %d stopped/offset/moving/shortened/displaced platform cases, all 24 leaves, both sides and 12 steps verified." % checked)
	if windows != null:
		windows.select(false)
		print("TRAM_WINDOW_PLATFORM: 336 source parts restored after full platform audit")
	game._finish_quit(false)

func faces_deck(car: Node3D, deck: MeshInstance3D, side: float) -> bool:
	var door: float = car.get_meta("door_center",0.0)
	var bounds := deck.get_aabb()
	if side*car.to_local(deck.global_position).x<=0: return false
	for edge in [-.65,.65]:
		var point := deck.to_local(car.to_global(Vector3(side*1.325,0,door+edge)))
		var gap := maxf(bounds.position.x-point.x,point.x-bounds.end.x)
		if gap<0 or gap>.35 or point.z<bounds.position.z or point.z>bounds.end.z: return false
	return true
