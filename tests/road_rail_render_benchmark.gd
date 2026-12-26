extends SceneTree
## Compare the authored track batches against identical individual meshes.
## Run with a graphical renderer. Pass an absolute output directory after --.

func _initialize() -> void: run.call_deferred()

func run() -> void:
	var args := OS.get_cmdline_user_args()
	var output := args[0] if not args.is_empty() else "user://"
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	while not is_instance_valid(game.start_button): await process_frame
	game.set_process(false)
	for layer: CanvasLayer in game.find_children("*","CanvasLayer",true,false): layer.hide()
	for control: Control in game.find_children("*","Control",true,false): control.hide()
	var job = game.road_rail_job
	var batches: Array[Node3D] = []
	for child in job.get_children():
		if child.name.begins_with("Fixed finish batch"): batches.append(child)
	assert(not batches.is_empty())
	var individual := Node3D.new()
	job.add_child(individual)
	var yard: Node3D = game.work_vehicle_yard
	for index in 27:
		yard._box(individual,"Track sleeper",Vector3(.22,.055,2.4),Vector3(-10.4+index*.8,.012,0),Color("#625344"))
	for side in [-1,1]:
		yard._box(individual,"Rail foot",Vector3(22,.045,.18),Vector3(0,.045,side*.7175),Color("#645a50"))
		yard._box(individual,"Rail head",Vector3(22,.055,.075),Vector3(0,.09,side*.7175),Color("#a3a9a7"))
	var cam := Camera3D.new()
	root.add_child(cam)
	cam.current = true
	cam.global_position = job.to_global(Vector3(13,15,16))
	cam.look_at(job.to_global(Vector3(0,0,0)))
	for batch in batches: batch.hide()
	for frame in 12: await RenderingServer.frame_post_draw
	print("RAIL_INDIVIDUAL_DRAWS ",root.get_render_info(Viewport.RENDER_INFO_TYPE_VISIBLE,Viewport.RENDER_INFO_DRAW_CALLS_IN_FRAME))
	root.get_texture().get_image().save_png(output.path_join("rail-individual.png"))
	individual.hide()
	for batch in batches: batch.show()
	for frame in 12: await RenderingServer.frame_post_draw
	print("RAIL_BATCH_DRAWS ",root.get_render_info(Viewport.RENDER_INFO_TYPE_VISIBLE,Viewport.RENDER_INFO_DRAW_CALLS_IN_FRAME))
	root.get_texture().get_image().save_png(output.path_join("rail-batch.png"))
	quit()
