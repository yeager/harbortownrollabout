extends SceneTree

func _initialize() -> void:
	verify.call_deferred()

func verify() -> void:
	var home := Node3D.new()
	root.add_child(home)
	home.transform = Transform3D(Basis(Vector3.UP,.73),Vector3(-36,2,-66))
	var camera := Camera3D.new()
	root.add_child(camera)
	camera.make_current()
	var item := preload("res://scripts/solid_core_occluder.gd").new()
	item.core_bounds = AABB(Vector3(-7,-.13,-5),Vector3(14,8.4,10))
	home.add_child(item)
	assert(not item.is_processing(),"Static blockers must not each poll the camera")
	var guard := preload("res://scripts/solid_core_camera_guard.gd").new()
	root.add_child(guard)
	guard.cores.append(item)
	guard.requested_enabled = true
	for position in [Vector3.ZERO,Vector3(7.5,2,0),Vector3(0,8.8,0)]:
		camera.global_position = home.to_global(position)
		guard.refresh()
		assert(not root.use_occlusion_culling,"Inside/near shell must bypass viewport coverage")
		assert(item.visible,"Camera movement must not rebuild individual blockers")
	camera.global_position = home.to_global(Vector3(10,2,0))
	guard.refresh()
	assert(root.use_occlusion_culling)
	item.set_enabled(false)
	assert(not item.visible)
	item.set_enabled(true)
	assert(item.visible)
	camera.near = 2
	guard.refresh()
	assert(not root.use_occlusion_culling,"Large near plane needs additional clearance")
	camera.near = .05
	camera.global_position = home.to_global(Vector3(12,2,0))
	guard.refresh()
	assert(root.use_occlusion_culling,"Restore requested setting outside")
	guard.requested_enabled = false
	guard.refresh()
	assert(not root.use_occlusion_culling,"Preserve explicit user disable")
	guard.requested_enabled = true
	camera.global_position = home.to_global(Vector3.ZERO)
	item.set_enabled(false)
	guard.refresh()
	assert(root.use_occlusion_culling,"Disabled candidate should not alter original occlusion")
	item.set_enabled(true)
	guard.refresh()
	assert(not root.use_occlusion_culling)
	print("PASS: rotated solid shell, inside, outside, clipping clearance and explicit opt-out, viewport bypass and requested-setting restoration")
	quit()
