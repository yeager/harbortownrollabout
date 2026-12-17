extends "res://tools/city_render_attribution.gd"
## Frozen-frame counter attribution, not an FPS/timing benchmark or a quality setting.
var output_dir := ""
var results: Array = []

func run() -> void:
	assert(DisplayServer.get_name() != "headless")
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--output-dir="):output_dir=arg.trim_prefix("--output-dir=")
	assert(output_dir.is_absolute_path());DirAccess.make_dir_recursive_absolute(output_dir)
	seed(74);game=preload("res://main.tscn").instantiate();game.traffic_occupant_random.seed=74;root.add_child(game)
	while not is_instance_valid(game.start_button):await process_frame
	await game._start_game();game.set_process(false);game.set_physics_process(false);game.ui.hide();game.radio_enabled=false;game._sync_radio();game.mission_marker.hide()
	for label:Label3D in game.find_children("*","Label3D",true,false):label.hide()
	game.time_mode=1 if "--night" in OS.get_cmdline_user_args() else 0;game._update_daylight(0)
	root.mode=Window.MODE_WINDOWED
	for frame in 4:await process_frame
	root.size=Vector2i(1280,800)
	for frame in 4:await process_frame
	paused=true;Engine.time_scale=0;game.camera.make_current();game.camera.fov=52;game.camera.near=.04
	var boat:Node3D=game.south_moored_vessels[0].boat
	game.camera.global_position=boat.to_global(Vector3(3,3.5,10));game.camera.look_at(boat.to_global(Vector3(0,1,5.5)))
	var metadata:Dictionary={"scope":"Read-only scene/counter diagnosis; no production defaults, FPS or additive timing claims",
		"renderer":RenderingServer.get_current_rendering_method(),"engine":Engine.get_version_info().string,
		"night":"--night" in OS.get_cmdline_user_args(),"camera":str(game.camera.global_transform),
		"far":game.camera.far,"long_view":game.long_view_distance,"parked_distance_limit":game.limit_parked_vehicle_view,
		"parked_view_range":game.parked_vehicle_view_range,"parked_shadow_limit":game.limit_parked_vehicle_shadows,
		"parked_lod_records":game.parked_geometry_lod.records.size(),"occluders":[]}
	for node:OccluderInstance3D in game.find_children("*","OccluderInstance3D",true,false):
		metadata.occluders.append({"path":str(game.get_path_to(node)),"visible_in_tree":node.is_visible_in_tree(),
			"shape":node.occluder.get_class() if node.occluder else "none","transform":str(node.global_transform)})
	await _capture("before-visibility-refresh")
	_refresh_visibility()
	await _capture("after-visibility-refresh")
	var first:Dictionary={}
	for part:GeometryInstance3D in game.find_children("*","GeometryInstance3D",true,false):first[part]=[part.visible,part.layers,part.cast_shadow]
	_refresh_visibility()
	for part in first:assert([part.visible,part.layers,part.cast_shadow]==first[part],"Repeated visibility refresh must be idempotent at this pose")
	await _capture("repeat-visibility-refresh")
	var gate:Dictionary=await preload("res://tools/render_subject_preflight.gd").inspect(self,game.camera,boat,output_dir.path_join("subject-preflight"))
	metadata["subject_preflight"]=gate;assert(gate.accepted)
	metadata["building_occlusion_requested"]=game.building_occlusion_requested
	metadata["viewport_occlusion_enabled"]=root.use_occlusion_culling
	var owners:Dictionary={game.ambulance:"player",game.tram:"tram/infrastructure"};var parked_names:Dictionary={}
	for index in game.parked_cars.size():
		owners[game.parked_cars[index]]="parked";parked_names[game.parked_cars[index]]="parked/%02d-%s"%[index,game.VEHICLE_NAMES_ALL[index]]
	for entry:Dictionary in game.traffic_data:owners[entry.actor]="traffic"
	for entry:Dictionary in game.walker_data:owners[entry.actor]="people"
	for entry in [[game.tram.sections,"tram/main-train"],[game.tram.return_sections,"tram/return-train"]]:
		for section:Node3D in entry[0]:
			var top:Node=section
			while top.get_parent()!=game.tram:top=top.get_parent();assert(top!=null)
			owners[top]=entry[1]
	for station:Node3D in game.tram.stations:owners[station]="tram/stations"
	var inventory:Dictionary={};var roots:Dictionary={};var planes:Array[Plane]=game.camera.get_frustum()
	for part:GeometryInstance3D in game.find_children("*","GeometryInstance3D",true,false):
		if not part.is_visible_in_tree() or part.layers==0:continue
		var category:=classify(part,owners);var key:=owner_key(part,category,parked_names)
		var surfaces:int=part.mesh.get_surface_count() if part is MeshInstance3D and part.mesh else 1
		var bounds:AABB=part.global_transform*part.get_aabb()
		var possible:bool=game._traffic_in_view(planes,bounds.get_center(),bounds.size.length()*.5)
		if not groups.has(category):groups[category]=[];inventory[category]={"geometry_nodes":0,"mesh_surfaces":0,"frustum_candidate_surfaces":0}
		groups[category].append(part);original_layers[part]=part.layers
		inventory[category].geometry_nodes+=1;inventory[category].mesh_surfaces+=surfaces
		if possible:inventory[category].frustum_candidate_surfaces+=surfaces
		if not roots.has(key):roots[key]={"category":category,"geometry_nodes":0,"mesh_surfaces":0,"frustum_candidate_surfaces":0}
		roots[key].geometry_nodes+=1;roots[key].mesh_surfaces+=surfaces
		if possible:roots[key].frustum_candidate_surfaces+=surfaces
	if "--parked-individual" in OS.get_cmdline_user_args():
		# Rank conservative surface candidates, then measure the six largest
		# separately. This ranking is not a raster visibility or timing claim.
		var candidates:Array=[]
		for key:String in roots:
			if roots[key].category=="parked" and roots[key].frustum_candidate_surfaces>0:
				candidates.append(key)
		candidates.sort_custom(func(a,b):
			var av:int=roots[a].frustum_candidate_surfaces
			var bv:int=roots[b].frustum_candidate_surfaces
			return a<b if av==bv else av>bv)
		candidates.resize(mini(6,candidates.size()))
		assert(not candidates.is_empty())
		var parked_parts:Array=groups.get("parked",[])
		groups.clear()
		for key:String in candidates:groups[key]=[]
		for part:GeometryInstance3D in parked_parts:
			var key:=owner_key(part,"parked",parked_names)
			if groups.has(key):groups[key].append(part)
		for key:String in groups:assert(not groups[key].is_empty())
		metadata["individual_parked_candidates"]=candidates
		metadata["scope"]="Six highest conservative parked surface candidates, measured separately; not whole-fleet ranking or FPS"
	metadata["inventory"]=inventory;metadata["source_root_candidates"]=roots
	var file:=FileAccess.open(output_dir.path_join("metadata.json"),FileAccess.WRITE);file.store_string(JSON.stringify(metadata,"\t"));file.close()
	var labels:Array=groups.keys()
	if "--reverse-groups" in OS.get_cmdline_user_args():labels.reverse()
	for label:String in labels:
		for block in 4:
			select_group(label,block in [1,2])
			await _capture("%s-block%d"%[label.replace("/","-"),block],label,block)
		select_group(label,false)
	for part in original_layers:assert(part.layers==original_layers[part])
	await _capture("all-groups-restored")
	_write_results()
	Engine.time_scale=1;paused=false;game._finish_quit(false)

func _refresh_visibility() -> void:
	# Match the live frame's existing selection rules without changing graphics choices.
	game._update_street_light_render_distance(.11)
	game.parked_geometry_lod.update(game.camera.global_position)
	if game.limit_parked_vehicle_view:game._update_parked_render_distance()
	if game.limit_parked_vehicle_shadows:game._update_parked_shadow_distance()
	game._update_traffic_render_distance()
	if is_instance_valid(game.solid_core_camera_guard):game.solid_core_camera_guard.refresh()

func _capture(label:String,category:="",block:=-1) -> void:
	for frame in 16:await process_frame;await RenderingServer.frame_post_draw
	var samples:Array=[]
	for frame in 4:
		await process_frame;await RenderingServer.frame_post_draw
		samples.append({"draw_calls":RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME),
			"primitives":RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)})
	assert(root.size==Vector2i(1280,800))
	assert(root.get_texture().get_image().save_jpg(output_dir.path_join(label+".jpg"),.92)==OK)
	results.append({"label":label,"category":category,"block":block,"removed":block in [1,2],"samples":samples,
		"traffic_culled":game.culled_traffic_models.size(),"parked_culled":game.culled_parked_layers.size(),
		"parked_shadows_suppressed":game.suppressed_parked_shadows.size(),"street_lights_culled":game.culled_street_lights.size(),
		"viewport_occlusion":root.use_occlusion_culling})
	_write_results();print("HARBOR_COUNTERS ",label," ",samples)

func _write_results() -> void:
	var file:=FileAccess.open(output_dir.path_join("counters.json"),FileAccess.WRITE);file.store_string(JSON.stringify(results,"\t"));file.close()
