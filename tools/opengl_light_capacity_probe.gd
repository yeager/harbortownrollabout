extends SceneTree
## Standalone graphical proof of the global OpenGL light limit.
## Run through run_light_capacity_probe.py to avoid loading game assets.
func _initialize():run.call_deferred()
func run():
	assert(DisplayServer.get_name() != "headless", "Requires an actual renderer")
	assert(RenderingServer.get_current_rendering_method() == "gl_compatibility")
	root.size=Vector2i(640,400)
	root.use_occlusion_culling=false
	var scene:=Node3D.new()
	root.add_child(scene)
	var environment:=WorldEnvironment.new()
	environment.environment=Environment.new()
	environment.environment.background_mode=Environment.BG_COLOR
	environment.environment.background_color=Color.BLACK
	environment.environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	environment.environment.ambient_light_energy=0
	scene.add_child(environment)
	var camera:=Camera3D.new()
	camera.projection=Camera3D.PROJECTION_ORTHOGONAL
	camera.size=28
	scene.add_child(camera)
	camera.position=Vector3(0,30,0)
	camera.look_at(Vector3.ZERO,Vector3.FORWARD)
	camera.current=true
	var centers:Array[Vector3]=[]
	for index in 40:
		var at:=Vector3((index%10-4.5)*2.5,0,(index/10-1.5)*2.5)
		centers.append(at)
		var mesh:=MeshInstance3D.new()
		mesh.mesh=BoxMesh.new()
		mesh.mesh.size=Vector3(1.2,.1,1.2)
		mesh.material_override=StandardMaterial3D.new()
		mesh.material_override.roughness=1
		scene.add_child(mesh)
		mesh.position=at-Vector3.UP*.05
		var light:=OmniLight3D.new()
		light.omni_range=1.8
		light.light_energy=3
		light.shadow_enabled=false
		scene.add_child(light)
		light.position=at+Vector3.UP
	for frame in 24:
		await process_frame
		await RenderingServer.frame_post_draw
	var picture:=root.get_texture().get_image()
	var bright:=0
	for at in centers:
		var pixel:=camera.unproject_position(at)
		var color:=picture.get_pixelv(Vector2i(pixel))
		if color.r>.1:bright+=1
	var capacity:int=ProjectSettings.get_setting("rendering/limits/opengl/max_renderable_lights")
	print("Light capacity ",capacity,"; illuminated tiles ",bright," / 40")
	assert(bright==mini(capacity,40))
	quit()
