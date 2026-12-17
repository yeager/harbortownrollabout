extends SceneTree

func _initialize() -> void:
	verify.call_deferred()

func verify() -> void:
	root.size = Vector2i(960,600)
	root.content_scale_size = Vector2i(1280,800)
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	var camera := Camera3D.new()
	root.add_child(camera)
	camera.make_current()
	var target := Vector3(2,.5,-10)
	var part := MeshInstance3D.new()
	part.name = "Projected target"
	var box := BoxMesh.new()
	box.size = Vector3(1,.8,1)
	part.mesh = box
	part.position = target
	root.add_child(part)
	await process_frame
	var logical := camera.unproject_position(target)
	var rect := root.get_visible_rect()
	for size in [Vector2i(960,600),Vector2i(640,400)]:
		var physical := (logical-rect.position)*Vector2(size)/rect.size
		var inventory := preload("res://tools/source_pixel_inventory.gd").inspect(root,camera,physical,size)
		assert(inventory.hits.size() == 1)
		assert(inventory.hits[0].path == "Projected target")
		assert(absf(inventory.hits[0].distance-target.length()*.95) < .001)
	print("PASS: scaled screenshots project through the same actual source triangle at two image resolutions")
	quit()
