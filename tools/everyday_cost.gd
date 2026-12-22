extends SceneTree
func _initialize(): run.call_deferred()
func run() -> void:
	seed(634)
	var game = load("res://main.tscn").instantiate()
	game.traffic_occupant_random.seed = 634
	root.add_child(game)
	game.set_process(false)
	game._on_vehicle_selected(game.HARLY)
	game._start_game()
	var items: Array = game.traffic_data + game.tram.road_cars
	var elapsed := []
	var surfaces := 0
	var tri := 0
	for car in items:
		for mesh: MeshInstance3D in car.actor.find_children("*","MeshInstance3D",true,false):
			if mesh.is_visible_in_tree() and mesh.mesh:
				surfaces += mesh.mesh.get_surface_count()
				tri += mesh.mesh.get_faces().size()/3
	for frame in 720:
		var start := Time.get_ticks_usec()
		game._process(1.0/60)
		if frame>=120: elapsed.append(Time.get_ticks_usec()-start)
	elapsed.sort()
	print("Actors ",items.size()," surfaces ",surfaces," triangles ",tri," full loop median us ",elapsed[300]," p95 ",elapsed[570])
	report_lods(game)
	game._finish_quit(false)

# Count the maximum and minimum index buffers of each imported surface.
# Rendered LOD choices depend on distance and camera settings.
func report_lods(game) -> void:
	for id in game.EVERYDAY:
		var path: String = game.VEHICLE_SCENES_ALL[id]
		var car = load(path).instantiate()
		var high := 0
		var low := 0
		var surfaces := 0
		for node in car.find_children("*","MeshInstance3D",true,false):
			for i in node.mesh.get_surface_count():
				surfaces += 1
				var d = RenderingServer.mesh_get_surface(node.mesh.get_rid(),i)
				assert(d.has("index_count"))
				var count = d.index_count
				high += count/3
				for lod in d.get("lods",[]):
					count = min(count,lod.index_data.size()/(2 if d.vertex_count < 65536 else 4))
				low += count/3
		print(path," ",surfaces," ",high," ",low)
		car.free()
