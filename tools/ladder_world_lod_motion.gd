extends RefCounted
## Controlled motion snapshots using one pool across all sampled poses and lighting.
const Pool := preload("res://tools/ladder_world_lod_pool.gd")
static func capture(game: Node3D, groups: Array, folder: String, viewport: Window) -> void:
	var camera_pose: Transform3D=game.camera.transform
	var ladder_pose: Transform3D=game.pancake_rescue.movable_ladder.transform
	var basket_pose: Transform3D=game.pancake_rescue.level_basket.transform
	var time_mode: int=game.time_mode
	var lights_on: bool=game.lights_on
	var light_phase: float=game.light_phase
	var pool:=Pool.new(groups)
	var identities:=pool.identities()
	var records:=[]
	for night in [false,true]:
		game.time_mode=1 if night else 0
		game._update_daylight(0)
		game.lights_on=night
		game.light_phase=.6
		game._update_emergency_lights()
		for step in 9:
			var amount: float=float(8-step if night else step)/8.0
			game.pancake_rescue._pose_ladder(amount)
			pool.update(game.camera,viewport)
			assert(pool.identities()==identities)
			var label:="motion-%s-%02d"%["night" if night else "day",step]
			var choices: Array=pool.choices.duplicate(true)
			var state:=[]
			for stage in 3:
				pool.show_candidate(stage==1)
				var writes_before:=pool.matrix_writes
				for frame in 8:
					pool.update(game.camera,viewport)
					assert(pool.matrix_writes==writes_before,"Unchanged poses must not rewrite instance matrices")
					await game.get_tree().process_frame
					await RenderingServer.frame_post_draw
				var filename:="%s-pass-%d.png"%[label,stage]
				assert(viewport.get_texture().get_image().save_png(folder.path_join(filename))==OK)
				state.append({"stage":stage,"image":filename,"draws":viewport.get_render_info(Viewport.RENDER_INFO_TYPE_VISIBLE,Viewport.RENDER_INFO_DRAW_CALLS_IN_FRAME),"shadow_draws":viewport.get_render_info(Viewport.RENDER_INFO_TYPE_SHADOW,Viewport.RENDER_INFO_DRAW_CALLS_IN_FRAME),"primitives":RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME),"actor":str(game.ambulance.global_transform),"camera":str(game.camera.global_transform)})
			records.append({"label":label,"night":night,"amount":amount,"choices":choices,"state":state,"pool_ids":identities,"matrix_writes_total":pool.matrix_writes})
	pool.dispose()
	game.pancake_rescue._pose_ladder(1.0)
	assert(game.pancake_rescue.movable_ladder.transform==ladder_pose and game.pancake_rescue.level_basket.transform==basket_pose)
	game.camera.transform=camera_pose
	game.time_mode=time_mode;game._update_daylight(0)
	game.lights_on=lights_on;game.light_phase=light_phase;game._update_emergency_lights()
	var file:=FileAccess.open(folder.path_join("motion-metadata.json"),FileAccess.WRITE)
	file.store_string(JSON.stringify({"pool_groups":pool.allocated_groups,"pool_ids":identities,"records":records,"unchanged_matrix_writes":0,"normal_viewport_lod":viewport.mesh_lod_threshold,"note":"18 sampled poses with persistent resources and repeated per-rendered-frame update calls; not all-frame paired animation or FPS evidence."},"  "));file.close()
