extends SceneTree
## Address the actual LED elements, never the clear cover or other white trim.
func _initialize() -> void:verify.call_deferred()
func verify() -> void:
	var game=load('res://main.tscn').instantiate();root.add_child(game)
	game.mode='menu';game._on_vehicle_selected(game.DOCTOR_CAR);await game._start_game();game.set_process(false)
	var model:Node3D=game.vehicle_model
	var shell := model.find_child("Static_Fluorescent_yellow_lacquer", true, false) as MeshInstance3D
	var paint := shell.get_active_material(0) as ShaderMaterial
	assert(paint and paint.shader == preload("res://environment/refuse_body_enamel.gdshader"))
	assert(paint.get_shader_parameter("wear_height") == Vector2(.36, .86))
	assert(paint.get_shader_parameter("fine_normal") and paint.get_shader_parameter("finish_grain"))
	for label in ["Static_Teal_reflective_sheeting", "Static_Orange_red_safety_film"]:
		var marking := model.find_child(label, true, false) as MeshInstance3D
		assert(marking.get_active_material(0) == marking.mesh.surface_get_material(0))
	var emitters:=model.find_children('Headlamp LED optical centre*','MeshInstance3D',true,false)
	var covers:=model.find_children('Clear curved headlamp lens*','MeshInstance3D',true,false)
	assert(emitters.size()==6 and covers.size()==2 and game.headlights.size()==2)
	for cover:MeshInstance3D in covers:
		var expected:Vector3=game.ambulance.to_local(cover.to_global(cover.get_aabb().get_center()))+Vector3.FORWARD*.035
		assert(game.headlights.any(func(beam):return beam.position.distance_to(expected)<.001))
		var glass:=cover.get_active_material(0) as StandardMaterial3D
		assert(glass.transparency in [BaseMaterial3D.TRANSPARENCY_ALPHA,BaseMaterial3D.TRANSPARENCY_ALPHA_DEPTH_PRE_PASS])
		assert(glass.albedo_color.a<.2 and not glass.emission_enabled)
		print('Doctor clear-cover blend mode=',glass.transparency,' alpha=',glass.albedo_color.a)
	var untouched:Array=[]
	for part:MeshInstance3D in model.find_children('*','MeshInstance3D',true,false):
		if emitters.has(part):continue
		for surface in part.mesh.get_surface_count():untouched.append([part,surface,part.get_active_material(surface)])
	game.time_mode=1;game._update_daylight(0)
	for emitter:MeshInstance3D in emitters:assert(emitter.get_active_material(0).emission_energy_multiplier>2.9)
	var originals:=emitters.map(func(emitter):return emitter.get_active_material(0))
	game.player_high_beams.show()
	for emitter:MeshInstance3D in emitters:assert(emitter.get_active_material(0).emission_energy_multiplier==4)
	for entry in untouched:assert(entry[0].get_active_material(entry[1])==entry[2],'High beams modified unrelated trim or clear glass')
	game.player_high_beams.hide()
	for index in emitters.size():assert(emitters[index].get_active_material(0)==originals[index])
	game.time_mode=0;game._update_daylight(0)
	for emitter:MeshInstance3D in emitters:assert(emitter.get_active_material(0).emission_energy_multiplier<.001)
	print('PASS doctor lamps: six independent emitters, two clear covers/real dipped origins, night/day response, high-beam restore and unchanged non-optical trim')
	game._finish_quit(false)
