extends SceneTree
## Diagnostic geometry-removal controls; never applies a player graphics setting.
## Costs overlap through culling/shadows and must not be added as independent totals.
var game:Node
var groups:Dictionary={}
var original_layers:Dictionary={}

func _initialize() -> void:run.call_deferred()

func classify(part:GeometryInstance3D,owners:Dictionary) -> String:
	if part is Label3D:return 'labels'
	var cursor:Node=part;var asset:=false
	while cursor!=game and cursor!=null:
		if owners.has(cursor):return owners[cursor]
		if cursor.scene_file_path.begins_with('res://environment/') and cursor.scene_file_path.ends_with('.glb'):asset=true
		cursor=cursor.get_parent()
	return 'world_assets' if asset else 'world_procedural'

func select_group(label:String,removed:bool) -> void:
	for part in groups[label]:
		assert(is_instance_valid(part),'Attribution requires a stable held scene')
		part.layers=0 if removed else original_layers[part]

func owner_key(part:Node,category:String,parked_names:Dictionary) -> String:
	var top:Node=part
	while top.get_parent()!=game and top.get_parent()!=null:
		if parked_names.has(top):return parked_names[top]
		top=top.get_parent()
	if parked_names.has(top):return parked_names[top]
	var script:=top.get_script() as Script
	if script!=null:return category+'/'+script.resource_path
	var label:=String(top.name)
	while not label.is_empty() and label.right(1).is_valid_int():label=label.left(-1)
	return category+'/'+label.strip_edges()

func run() -> void:
	var output:='';var samples:=128;var detailed:=false;var tram_detail:=false;var limit:=4
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with('--output-dir='):output=arg.trim_prefix('--output-dir=')
		if arg.begins_with('--samples='):samples=arg.trim_prefix('--samples=').to_int()
		if arg=='--detail':detailed=true
		if arg=='--tram-detail':tram_detail=true
		if arg.begins_with('--limit='):limit=arg.trim_prefix('--limit=').to_int()
	assert(output.is_absolute_path() and samples>=64 and limit>0 and DisplayServer.get_name()!='headless')
	assert(not (detailed and tram_detail),'Choose owner ranking or tram partition, not both')
	var directory_error:=DirAccess.make_dir_recursive_absolute(output);assert(directory_error==OK)
	seed(74);game=load('res://main.tscn').instantiate();game.traffic_occupant_random.seed=74;root.add_child(game)
	game._on_vehicle_selected(game.BUCKET_TRUCK);await game._start_game()
	game.set_process(false);game.set_physics_process(false);game.ui.hide()
	game.time_mode=0;game._update_daylight(0)
	for light:Light3D in game.headlights:light.hide()
	root.mode=Window.MODE_WINDOWED
	for frame in 4:await process_frame
	root.size=Vector2i(1280,800);root.grab_focus()
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED);Engine.max_fps=0
	game.camera.global_position=game.ambulance.to_global(Vector3(-45,10,-45))
	game.camera.look_at(game.ambulance.to_global(Vector3(0,1.8,-1)));game.camera.fov=42
	# Match the representation selection that a live frame makes at this camera.
	game.parked_geometry_lod.update(game.camera.global_position)
	game._update_parked_render_distance();game._update_parked_shadow_distance()
	# Drain startup's deferred mesh/label replacements before retaining nodes.
	paused=true
	for frame in 64:await process_frame;await RenderingServer.frame_post_draw
	assert(root.size==Vector2i(1280,800),'Attribution requires the requested viewport size')
	var owners:Dictionary={game.ambulance:'player'};var parked_names:Dictionary={}
	for index in game.parked_cars.size():
		var car:Node3D=game.parked_cars[index];owners[car]='parked'
		parked_names[car]='parked/%02d-%s'%[index,game.VEHICLE_NAMES_ALL[index]]
	for record in game.traffic_data:owners[record.actor]='traffic'
	for record in game.walker_data:owners[record.actor]='people'
	var inventory:Dictionary={}
	for part:GeometryInstance3D in game.find_children('*','GeometryInstance3D',true,false):
		if not part.is_visible_in_tree() or part.layers==0:continue
		var label:=classify(part,owners)
		if not groups.has(label):groups[label]=[];inventory[label]={'geometry_nodes':0,'mesh_surfaces':0}
		groups[label].append(part);original_layers[part]=part.layers
		inventory[label]['geometry_nodes']+=1
		if part is MeshInstance3D and part.mesh:inventory[label]['mesh_surfaces']+=part.mesh.get_surface_count()
	var detail_inventory:Dictionary={}
	if detailed:
		var candidates:Dictionary={};var frustum:Array[Plane]=game.camera.get_frustum()
		for category in ['world_procedural','parked']:
			for part:GeometryInstance3D in groups.get(category,[]):
				var label:=owner_key(part,category,parked_names)
				if not candidates.has(label):
					candidates[label]=[];detail_inventory[label]={'category':category,'geometry_nodes':0,'mesh_surfaces':0,'frustum_surfaces':0}
				candidates[label].append(part);detail_inventory[label]['geometry_nodes']+=1
				var surfaces:int=part.mesh.get_surface_count() if part is MeshInstance3D and part.mesh else 1
				detail_inventory[label]['mesh_surfaces']+=surfaces
				var bounds:AABB=part.global_transform*part.get_aabb()
				if game._traffic_in_view(frustum,bounds.get_center(),bounds.size.length()*.5):detail_inventory[label]['frustum_surfaces']+=surfaces
		groups={};inventory={}
		for category in ['world_procedural','parked']:
			var labels:Array=detail_inventory.keys().filter(func(label):return detail_inventory[label]['category']==category)
			labels.sort_custom(func(a,b):return detail_inventory[a]['frustum_surfaces']>detail_inventory[b]['frustum_surfaces'])
			for label in labels.slice(0,limit):groups[label]=candidates[label];inventory[label]=detail_inventory[label]
	if tram_detail:
		# Partition the already-inventoried tram root; do not rank unrelated city
		# owners or treat the whole tram root as train panels alone.
		var roots:Dictionary={}
		for entry in [[game.tram.sections,'tram/main-train'],[game.tram.return_sections,'tram/return-train']]:
			assert(not entry[0].is_empty())
			for section:Node3D in entry[0]:
				var top:Node=section
				while top.get_parent()!=game.tram:
					top=top.get_parent()
					assert(top!=null)
				roots[top]=entry[1]
		for station:Node3D in game.tram.stations:roots[station]='tram/stations'
		groups={};inventory={}
		var covered:Dictionary={}
		for part:GeometryInstance3D in game.tram.find_children('*','GeometryInstance3D',true,false):
			if part is Label3D or not original_layers.has(part):continue
			var top:Node=part
			while top.get_parent()!=game.tram:top=top.get_parent()
			var label:String=roots.get(top,'tram/other-infrastructure')
			assert(not covered.has(part));covered[part]=true
			if not groups.has(label):groups[label]=[];inventory[label]={'geometry_nodes':0,'mesh_surfaces':0}
			groups[label].append(part);inventory[label]['geometry_nodes']+=1
			if part is MeshInstance3D and part.mesh:inventory[label]['mesh_surfaces']+=part.mesh.get_surface_count()
		assert(groups.has('tram/main-train') and groups.has('tram/return-train') and groups.has('tram/stations') and groups.has('tram/other-infrastructure'))
	if '--reverse-groups' in OS.get_cmdline_user_args():
		var ordered:Dictionary={};var labels:Array=groups.keys();labels.reverse()
		for label in labels:ordered[label]=groups[label]
		groups=ordered
	var metadata:={
		'engine':Engine.get_version_info().string,'gpu':RenderingServer.get_video_adapter_name(),
		'renderer':RenderingServer.get_current_rendering_method(),'viewport':str(root.size),
		'camera_position':str(game.camera.global_position),'forced_day':true,
		'parked_lod_records':game.parked_geometry_lod.records.size(),
		'parked_distance_limit':game.limit_parked_vehicle_view,'parked_shadow_limit':game.limit_parked_vehicle_shadows,
		'adaptive_graphics':game.graphics_quality.adaptive_enabled(),'detailed':detailed,'tram_partition':tram_detail,
		'group_order':groups.keys(),
		'candidate_inventory':detail_inventory,
		'inventory':inventory,'samples_per_block':samples,'warmups_per_block':32,
		'scope':'Geometry-removal attribution; changes visibility and shadow occlusion. Not additive costs or a production quality reduction.'}
	var report:=FileAccess.open(output.path_join('metadata.json'),FileAccess.WRITE);assert(report!=null)
	report.store_string(JSON.stringify(metadata,'\t'));report.close()
	RenderingServer.viewport_set_measure_render_time(root.get_viewport_rid(),true)
	var csv:=FileAccess.open(output.path_join('frames.csv'),FileAccess.WRITE);assert(csv!=null)
	csv.store_csv_line(PackedStringArray(['group','block','removed','sample','frame_ms','render_cpu_ms','render_gpu_ms','draw_calls','primitives','focused']))
	var group_index:=0
	for label:String in groups:
		for block in 4:
			var removed:=block in [1,2];select_group(label,removed)
			for frame in samples+32:
				var started:=Time.get_ticks_usec()
				await process_frame;await RenderingServer.frame_post_draw
				if frame<32:continue
				csv.store_csv_line(PackedStringArray([label,str(block),str(int(removed)),str(frame-32),str((Time.get_ticks_usec()-started)/1000.0),str(RenderingServer.viewport_get_measured_render_time_cpu(root.get_viewport_rid())),str(RenderingServer.viewport_get_measured_render_time_gpu(root.get_viewport_rid())),str(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)),str(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)),str(int(DisplayServer.window_is_focused()))]))
			csv.flush()
			var captured:=root.get_texture().get_image();assert(captured.get_size()==Vector2i(1280,800))
			var saved:=captured.save_jpg(output.path_join('%02d-%d.jpg'%[group_index,block]),.9);assert(saved==OK)
			print('CITY_ATTRIBUTION ',label,' ',block,' removed=',removed)
		select_group(label,false)
		group_index+=1
	csv.close();paused=false
	for part:GeometryInstance3D in original_layers:assert(part.layers==original_layers[part])
	for frame in 3:await process_frame;await RenderingServer.frame_post_draw
	game._finish_quit(false)
