extends SceneTree
## Inspect the actual exported meshes, switching in both directions and closing.

const Gallery := preload("res://scripts/model_gallery.gd")
const Catalog := preload("res://scripts/vehicle_body_catalog.gd")


func _initialize() -> void:
	_check.call_deferred()


func _check() -> void:
	root.size = Vector2i(960, 760)
	root.gui_embed_subwindows = true
	var bodies := preload("res://scripts/local_vehicle_bodies.gd").new()
	bodies.folder = Catalog.ROOT
	var gallery := Gallery.new()
	gallery.present(root, bodies)
	if DisplayServer.get_name() == "headless":
		gallery.size = Vector2i(880, 600)
	await process_frame
	assert(gallery.exclusive and gallery.visible and gallery.view.own_world_3d)
	assert(gallery.selector.item_count == 34)
	assert(gallery.view.size.x > 2 and gallery.view.size.y > 2)
	assert(gallery.picture.get_global_rect().end.y < gallery.get_ok_button().get_global_rect().position.y)
	var previous: Node3D
	for i in gallery.keys.size():
		if i:
			gallery._step(1)
			assert(not is_instance_valid(previous))
		assert(gallery.selector.selected == i)
		assert(not gallery.unavailable.visible, gallery.keys[i])
		assert(gallery.pivot.get_child_count() == 1)
		previous = gallery.pivot.get_child(0)
		var bounds := AABB()
		for part: MeshInstance3D in previous.find_children("*", "MeshInstance3D", true, false):
			var box := (gallery.pivot.global_transform.affine_inverse() * part.global_transform) * part.get_aabb()
			bounds = bounds.merge(box) if bounds.has_surface() else box
		assert(bounds.get_center().length() * gallery.pivot.scale.x < .001)
		assert(is_equal_approx(bounds.size.length() * gallery.pivot.scale.x, 2.0))
		await process_frame
	gallery._step(1)
	assert(gallery.selector.selected == 0)
	gallery._step(-1)
	assert(gallery.selector.selected == gallery.keys.size() - 1)
	var before := gallery.pivot.rotation
	var drag := InputEventMouseMotion.new()
	drag.button_mask = MOUSE_BUTTON_MASK_LEFT
	drag.relative = Vector2(30, 20)
	gallery.picture.gui_input.emit(drag)
	assert(gallery.pivot.rotation != before)
	var size_before := gallery.camera.size
	var wheel := InputEventMouseButton.new()
	wheel.button_index = MOUSE_BUTTON_WHEEL_UP
	wheel.pressed = true
	gallery.picture.gui_input.emit(wheel)
	assert(gallery.camera.size < size_before)
	bodies.folder = ""
	gallery._step(1)
	assert(gallery.unavailable.visible and gallery.pivot.get_child_count() == 0)
	bodies.folder = Catalog.ROOT
	gallery._step(1)
	assert(not gallery.unavailable.visible)
	previous = gallery.pivot.get_child(0)
	gallery.hide()
	await process_frame
	assert(not is_instance_valid(gallery) and not is_instance_valid(previous))
	assert(bodies.selected.is_empty() and not bodies.shell)
	print("Verified all 34 model previews, switching, framing, orbit, zoom and cleanup.")
	quit()
