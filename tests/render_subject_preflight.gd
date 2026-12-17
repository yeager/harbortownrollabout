extends SceneTree
const Gate = preload("res://tools/render_subject_preflight.gd")
func _initialize() -> void: run.call_deferred()
func run() -> void:
	assert(DisplayServer.get_name() != "headless")
	var output := ""
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--output-dir="): output=arg.trim_prefix("--output-dir=")
	assert(output.is_absolute_path());DirAccess.make_dir_recursive_absolute(output)
	root.mode=Window.MODE_WINDOWED
	for frame in 4:await process_frame
	root.size = Vector2i(1280, 800)
	for frame in 4:await process_frame
	var world := Node3D.new();root.add_child(world)
	var camera := Camera3D.new();world.add_child(camera)
	camera.position=Vector3(0, 2, 8);camera.look_at(Vector3(0, 1, 0));camera.current=true
	var background := MeshInstance3D.new();world.add_child(background)
	var background_box := BoxMesh.new();background_box.size=Vector3(20,12,.5);background.mesh=background_box;background.position=Vector3(0,3,-4)
	var background_shader := Shader.new();background_shader.code="shader_type spatial;render_mode unshaded;void fragment(){ALBEDO=vec3(1,0,1);}"
	var background_finish := ShaderMaterial.new();background_finish.shader=background_shader;background.material_override=background_finish
	var target := Node3D.new();world.add_child(target)
	var mesh := MeshInstance3D.new();target.add_child(mesh)
	var box := BoxMesh.new();box.size=Vector3(4,2,2);mesh.mesh=box;mesh.position.y=1
	var finish := StandardMaterial3D.new();finish.albedo_color=Color.GREEN;mesh.material_override=finish
	for frame in 4:await process_frame;await RenderingServer.frame_post_draw
	var cases: Array=[]
	var clear:Dictionary=await Gate.inspect(self,camera,target,output.path_join("clear"));assert(clear.accepted and clear.image_size==[1280,800]);cases.append(clear)
	assert(mesh.material_override==finish)
	var blocker := MeshInstance3D.new();world.add_child(blocker);blocker.mesh=box
	blocker.position=Vector3(0,1.6,5);blocker.scale=Vector3(2,2,1)
	for frame in 3:await process_frame;await RenderingServer.frame_post_draw
	var hidden:Dictionary=await Gate.inspect(self,camera,target,output.path_join("hidden"));assert(not hidden.accepted and hidden.pixel_fraction<.025);cases.append(hidden)
	blocker.hide()
	# Visible silhouette alone must not approve a camera inside a collision volume.
	var body := StaticBody3D.new();world.add_child(body)
	var shape := CollisionShape3D.new();body.add_child(shape)
	var volume := BoxShape3D.new();volume.size=Vector3(2,2,2);shape.shape=volume;body.position=camera.position
	for frame in 4:await physics_frame
	var inside:Dictionary=await Gate.inspect(self,camera,target,output.path_join("inside"));assert(not inside.accepted and not inside.colliders.is_empty() and inside.pixel_fraction>=.025);cases.append(inside)
	body.queue_free();await physics_frame;await process_frame
	camera.look_at(Vector3(0,2,16))
	var behind:Dictionary=await Gate.inspect(self,camera,target,output.path_join("behind"));assert(not behind.accepted);cases.append(behind)
	var f:=FileAccess.open(output.path_join("results.json"),FileAccess.WRITE);f.store_string(JSON.stringify(cases,"\t"));f.close()
	print("PASS render subject preflight: clear, occluded, camera inside collider, target behind camera, unrelated magenta background; overrides restored")
	world.queue_free();for frame in 3:await process_frame;await RenderingServer.frame_post_draw
	quit()
