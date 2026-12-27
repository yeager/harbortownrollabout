extends Node3D

const FEED_LAYER := 20
const REFRESH_INTERVAL := 1.0 / 15.0
const MIRROR_RANGE := 55.0
const WIDE_ANGLE_SCALE := 1.65
const REFLECTION := preload("res://vehicles/bucket_mirror.gdshader")

var screens: Array[MeshInstance3D] = []
var wide_screens: Array[MeshInstance3D] = []
var cameras: Array[Camera3D] = []
var feeds: Array[SubViewport] = []
var apertures: Array[Rect2] = []
# UPDATE_ONCE resets after drawing. Retain the last active frusta between refreshes.
var traffic_views: Array[Array] = []
var next_frame := 0.0

func fit(model: Node3D) -> void:
	name = "Cab mirror feeds"
	model.add_child(self)
	var cab := model.get_node("Glazed cab")
	for side in [-1, 1]:
		var rack := cab.get_node("Lift mirror assembly %s" % side)
		var primary := rack.get_node("Mirror glass main") as MeshInstance3D
		var wide := rack.get_node("Mirror glass wide") as MeshInstance3D
		var screen := _make_screen(primary)
		var wide_screen := _make_screen(wide)
		var primary_size := (screen.mesh as QuadMesh).size
		var wide_size := (wide_screen.mesh as QuadMesh).size * WIDE_ANGLE_SCALE
		var main_aperture := Rect2(-primary_size*.5,primary_size)
		var lower_center := Vector2(0,wide.position.y-primary.position.y)
		var wide_aperture := Rect2(lower_center-wide_size*.5,wide_size)
		var combined := main_aperture.merge(wide_aperture)
		var viewport := SubViewport.new()
		viewport.name = "Mirror viewport %s" % side
		viewport.size = Vector2i(160, roundi(160.0*combined.size.y/combined.size.x))
		viewport.world_3d = get_world_3d()
		viewport.render_target_update_mode = SubViewport.UPDATE_DISABLED
		viewport.gui_disable_input = true
		add_child(viewport)
		var eye := Camera3D.new()
		eye.set_cull_mask_value(FEED_LAYER, false)
		viewport.add_child(eye)
		eye.make_current()
		_set_feed_region(screen,viewport,main_aperture,combined)
		_set_feed_region(wide_screen,viewport,wide_aperture,combined)
		screens.append(screen)
		wide_screens.append(wide_screen)
		cameras.append(eye)
		feeds.append(viewport)
		apertures.append(combined)

func _make_screen(glass: MeshInstance3D) -> MeshInstance3D:
	var dimensions := glass.get_aabb().size
	var screen := MeshInstance3D.new()
	screen.name = "Mirror reflection"
	var quad := QuadMesh.new()
	quad.size = Vector2(dimensions.x-.006,dimensions.y-.006)
	screen.mesh = quad
	screen.layers = 1 << (FEED_LAYER-1)
	screen.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	screen.position.z = dimensions.z*.5+.001
	screen.hide()
	glass.add_child(screen)
	return screen

func _set_feed_region(screen: MeshInstance3D, viewport: SubViewport, region: Rect2, combined: Rect2) -> void:
	var material := ShaderMaterial.new()
	material.shader = REFLECTION
	material.set_shader_parameter("mirror_feed",viewport.get_texture())
	# Viewport texture coordinates increase downwards, unlike the mirror plane.
	var offset := Vector2(region.position.x-combined.position.x,combined.end.y-region.end.y)
	var start := offset/combined.size
	var size := region.size/combined.size
	material.set_shader_parameter("feed_region",Vector4(start.x,start.y,size.x,size.y))
	screen.material_override = material

func hide_views() -> void:
	if next_frame == 0.0:
		return
	traffic_views.clear()
	next_frame = 0.0
	for index in feeds.size():
		_set_visibility(index,false,false)

func _set_visibility(index: int, primary: bool, wide: bool) -> void:
	screens[index].visible = primary
	wide_screens[index].visible = wide
	feeds[index].render_target_update_mode = SubViewport.UPDATE_ONCE if primary or wide else SubViewport.UPDATE_DISABLED

# Keep a partial reflection until an entire pane clears a frustum plane.
static func _pane_in_view(screen: MeshInstance3D, planes: Array[Plane]) -> bool:
	var pose := screen.global_transform
	var half_size := (screen.mesh as QuadMesh).size * .5
	var horizontal := pose.basis.x * half_size.x
	var vertical := pose.basis.y * half_size.y
	for plane in planes:
		var distance := plane.distance_to(pose.origin)
		if distance > 0 and distance > absf(plane.normal.dot(horizontal)) + absf(plane.normal.dot(vertical)):
			return false
	return true

func update_views(observer: Camera3D, delta: float) -> void:
	# Zero marks an inactive feed. Draw immediately when returning to the cab.
	if next_frame == 0.0:
		next_frame = REFRESH_INTERVAL
	else:
		next_frame -= delta
		if next_frame > 0.0000001:
			return
		# Preserve fractional frame time, but never replay missed frames after a stall.
		if delta >= REFRESH_INTERVAL:
			next_frame = REFRESH_INTERVAL
		else:
			next_frame = REFRESH_INTERVAL + minf(next_frame, 0.0)
	traffic_views.clear()
	var planes := observer.get_frustum()
	for index in screens.size():
		var screen := screens[index]
		var normal := screen.global_basis.z.normalized()
		var center := screen.global_position
		var distance := (observer.global_position-center).dot(normal)
		var main_visible := distance > .02 and _pane_in_view(screen, planes)
		var wide_visible := distance > .02 and _pane_in_view(wide_screens[index], planes)
		if not (main_visible or wide_visible):
			_set_visibility(index,false,false)
			continue
		var eye := cameras[index]
		var virtual_eye := observer.global_position - normal*(distance*2.0)
		eye.look_at_from_position(virtual_eye,virtual_eye+normal,screen.global_basis.y.normalized())
		var center_local := eye.to_local(center)
		var near_plane := distance+.006
		var scale_on_near := near_plane/distance
		var aperture := apertures[index]
		var offset := Vector2(center_local.x,center_local.y)+aperture.get_center()
		eye.set_frustum(aperture.size.y*scale_on_near,offset*scale_on_near,near_plane,MIRROR_RANGE)
		traffic_views.append(eye.get_frustum())
		_set_visibility(index,main_visible,wide_visible)
