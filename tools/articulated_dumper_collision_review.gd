extends SceneTree
const Rig = preload("res://scripts/articulated_dumper_rig.gd")
const Sweep = preload("res://scripts/articulated_dumper_collision.gd")
var model_path := ""
var proxies := ""
var output := ""

func _initialize() -> void:
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--model="): model_path=argument.trim_prefix("--model=")
		if argument.begins_with("--proxies="): proxies=argument.trim_prefix("--proxies=")
		if argument.begins_with("--output-dir="): output=argument.trim_prefix("--output-dir=")
	assert(model_path.is_absolute_path() and proxies.is_absolute_path() and output.is_absolute_path())
	assert(DisplayServer.get_name() != "headless")
	capture.call_deferred()

func wire(volumes: Array[Dictionary], frame: String) -> MeshInstance3D:
	var lines := ImmediateMesh.new()
	var material := StandardMaterial3D.new()
	material.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	material.albedo_color=Color(.1,1,.6) if frame=="front" else Color(.3,.7,1)
	material.no_depth_test=true
	lines.surface_begin(Mesh.PRIMITIVE_LINES,material)
	for volume in volumes:
		if volume.frame != frame: continue
		var box: AABB = AABB(volume.center-volume.half,volume.half*2)
		for index in 8:
			for bit in [1,2,4]:
				if index & bit: continue
				lines.surface_add_vertex(box.get_endpoint(index))
				lines.surface_add_vertex(box.get_endpoint(index | bit))
	lines.surface_end()
	var node := MeshInstance3D.new();node.mesh=lines
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return node

func capture() -> void:
	DirAccess.make_dir_recursive_absolute(output)
	root.size=Vector2i(1280,900)
	var stage:=Node3D.new();root.add_child(stage)
	var document:=GLTFDocument.new();var state:=GLTFState.new()
	assert(document.append_from_file(model_path,state)==OK)
	var model:=document.generate_scene(state) as Node3D;stage.add_child(model)
	var rig:=Rig.new();rig.bind(model)
	var volumes:=Sweep.load_compound(proxies,FileAccess.get_sha256(model_path))
	var overlays:Array[MeshInstance3D]=[wire(volumes,"front"),wire(volumes,"rear")]
	rig.roles.front.add_child(overlays[0]);model.add_child(overlays[1])
	var sun:=DirectionalLight3D.new();sun.rotation_degrees=Vector3(-42,-35,0);sun.light_energy=1.2;stage.add_child(sun)
	var environment:=WorldEnvironment.new();environment.environment=Environment.new()
	environment.environment.background_mode=Environment.BG_COLOR
	environment.environment.background_color=Color(.13,.17,.20)
	environment.environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	environment.environment.ambient_light_color=Color(.8,.85,1)
	environment.environment.ambient_light_energy=.7;stage.add_child(environment)
	var camera:=Camera3D.new();stage.add_child(camera);camera.current=true
	var views:Array[Dictionary]=[
		{"name":"whole","eye":Vector3(7,4.7,8),"target":Vector3(0,1.8,-1),"fov":46.0,"steering":0.0},
		{"name":"front-low","eye":Vector3(5,1.6,6),"target":Vector3(0,1.3,2.4),"fov":55.0,"steering":0.0},
		{"name":"rear-low","eye":Vector3(5,1.2,-9),"target":Vector3(0,.9,-5.7),"fov":55.0,"steering":0.0},
		{"name":"joint","eye":Vector3(4,2.5,-.4),"target":Vector3(0,1.5,-.5),"fov":55.0,"steering":45.0}]
	for view in views:
		rig.pose(view.steering,0)
		camera.position=view.eye;camera.look_at(view.target);camera.fov=view.fov
		for overlay in [false,true]:
			for node in overlays:node.visible=overlay
			for frame in 5:await process_frame
			await RenderingServer.frame_post_draw
			var name:String=view.name+("-proxies" if overlay else "-model")+".png"
			assert(root.get_texture().get_image().save_png(output.path_join(name))==OK)
	FileAccess.open(output.path_join("views.json"),FileAccess.WRITE).store_string(JSON.stringify(views,"\t")+"\n")
	print("AX40_COMPOUND_VIEWS ",output," views=8; wire overlays intentionally x-ray; no floor")
	stage.free();quit()
