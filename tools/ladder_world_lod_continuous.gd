extends RefCounted
## One new ladder/camera pose per rendered frame, replayed in all three modes.
const Pool := preload("res://tools/ladder_world_lod_pool.gd")
const Frames := 32
static func pose(game: Node3D, frame: int, camera_start: Transform3D) -> float:
	var t:=float(frame)/float(Frames-1)
	var amount:=1.0-absf(2.0*t-1.0)
	game.pancake_rescue._pose_ladder(amount)
	var target: Vector3=game.pancake_rescue.ROOF.lerp(game.ambulance.position,.33)
	var offset:=camera_start.origin-target
	offset=offset.rotated(Vector3.UP,.12*sin(TAU*t))*(1.0+.4*pow(sin(PI*t),2))
	game.camera.position=target+offset
	game.camera.look_at(target)
	return amount

static func capture(game: Node3D, groups: Array, folder: String, viewport: Window) -> void:
	var camera_start: Transform3D=game.camera.transform
	var ladder_start: Transform3D=game.pancake_rescue.movable_ladder.transform
	var basket_start: Transform3D=game.pancake_rescue.level_basket.transform
	var time_mode: int=game.time_mode
	var lights_on: bool=game.lights_on
	var light_phase: float=game.light_phase
	var pool:=Pool.new(groups)
	var identities:=pool.identities()
	var records:=[]
	for night in [false,true]:
		game.time_mode=1 if night else 0;game._update_daylight(0)
		game.lights_on=night;game.light_phase=.6;game._update_emergency_lights()
		for stage in 3:
			pose(game,0,camera_start)
			pool.update(game.camera,viewport)
			pool.show_candidate(stage==1)
			for warm in 8:
				await game.get_tree().process_frame
				await RenderingServer.frame_post_draw
			for frame in Frames:
				var amount:=pose(game,frame,camera_start)
				pool.update(game.camera,viewport)
				pool.show_candidate(stage==1)
				assert(pool.identities()==identities)
				await game.get_tree().process_frame
				await RenderingServer.frame_post_draw
				var label:="continuous-%s-%02d"%["night" if night else "day",frame]
				var filename:="%s-pass-%d.png"%[label,stage]
				assert(viewport.get_texture().get_image().save_png(folder.path_join(filename))==OK)
				records.append({"label":label,"night":night,"frame":frame,"amount":amount,"stage":stage,"image":filename,"draws":viewport.get_render_info(Viewport.RENDER_INFO_TYPE_VISIBLE,Viewport.RENDER_INFO_DRAW_CALLS_IN_FRAME),"shadow_draws":viewport.get_render_info(Viewport.RENDER_INFO_TYPE_SHADOW,Viewport.RENDER_INFO_DRAW_CALLS_IN_FRAME),"primitives":RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME),"actor":str(game.ambulance.global_transform),"camera":str(game.camera.global_transform),"ladder":str(game.pancake_rescue.movable_ladder.global_transform),"choices":pool.choices.duplicate(true)})
	pool.dispose()
	game.pancake_rescue._pose_ladder(1.0)
	assert(game.pancake_rescue.movable_ladder.transform==ladder_start and game.pancake_rescue.level_basket.transform==basket_start)
	game.camera.transform=camera_start
	game.time_mode=time_mode;game._update_daylight(0)
	game.lights_on=lights_on;game.light_phase=light_phase;game._update_emergency_lights()
	var file:=FileAccess.open(folder.path_join("continuous-metadata.json"),FileAccess.WRITE)
	file.store_string(JSON.stringify({"frames_per_pass":Frames,"records":records,"pool_groups":pool.allocated_groups,"pool_ids":identities,"normal_viewport_lod":viewport.mesh_lod_threshold,"note":"Continuous pose/camera capture, not FPS evidence; image readback every frame."},"  "));file.close()
