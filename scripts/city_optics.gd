extends RefCounted
## The canal and southern basin share a plane, so one reflected view serves both.

const WATER_LAYER := 18
const LEVEL := -.99
const PUPILS := Vector3(0, .0139, -.1073)
const CANAL := Rect2(55, -93, 32, 198)
const BASIN := Rect2(48, 81, 7, 24)
const SHORE := Rect2(48, -93, 39, 198)
var mirror: SubViewport
var reflected: Camera3D
var focus: CameraAttributesPractical
var elapsed := 0.0
var reflecting := false

func apply_air(env: Environment, sun: DirectionalLight3D, quality, night: float) -> void:
	var haze: bool = quality.values.get("haze", -1) == 1
	var shafts: bool = quality.supports("sun_shafts") and quality.values.get("sun_shafts", -1) == 1
	env.fog_enabled = haze
	if haze:
		env.fog_mode = Environment.FOG_MODE_DEPTH
		env.fog_depth_begin = 20.0
		env.fog_depth_end = 178.0
		env.fog_depth_curve = 1.35
		env.fog_density = .33
		env.fog_light_color = Color("#adcbeb").lerp(Color("#27395b"), night)
		env.fog_light_energy = lerpf(.84, .19, night)
		env.fog_sky_affect = .08
	env.volumetric_fog_enabled = shafts and sun.shadow_enabled and night < .95
	if env.volumetric_fog_enabled:
		env.volumetric_fog_length = minf(60.0, sun.directional_shadow_max_distance)
		env.volumetric_fog_density = .006 * (1.0 - smoothstep(.5, .95, night))
		env.volumetric_fog_albedo = Color("#e0ebf4")
		env.volumetric_fog_anisotropy = .65
		env.volumetric_fog_sky_affect = .12
		sun.light_volumetric_fog_energy = 3.2

func portrait_enabled(quality) -> bool:
	return quality.values.get("portrait_focus", -1) == 1 and quality.supports("portrait_focus")

func update(city, delta: float) -> void:
	var camera: Camera3D = city.camera
	var quality = city.graphics_quality
	var playing: bool = city.mode == "playing"
	var portrait: bool = playing and portrait_enabled(quality) and city.walking_velocity.length_squared() < .56 \
		and city.tram_mode == 0 and not city.boating and city.walker.is_visible_in_tree() and not city.cabin_first_person
	if portrait:
		var face: Node3D = city.walker.get_node("Face")
		var eyes := face.to_global(PUPILS)
		var depth := -camera.to_local(eyes).z
		var towards := eyes.direction_to(camera.global_position)
		portrait = depth > .25 and depth < 6.0 and camera.is_position_in_frustum(eyes) \
			and towards.dot(-face.global_basis.z.normalized()) > .35
		if portrait:
			if not focus:
				focus = CameraAttributesPractical.new()
				focus.dof_blur_far_enabled = true
				focus.dof_blur_far_transition = 3.0
			focus.dof_blur_far_distance = depth + .16
			focus.dof_blur_amount = lerpf(.25, .085, smoothstep(1.0, 5.0, depth))
			if camera.attributes != focus:
				camera.attributes = focus
	if not portrait and focus and camera.attributes == focus:
		camera.attributes = null

	var pos := camera.global_position
	if not playing or quality.values.get("planar_water", -1) != 1 or pos.y <= LEVEL \
			or not SHORE.grow(48.0).has_point(Vector2(pos.x, pos.z)) or not _water_in_view(camera, city.flat_bridge_decks):
		if reflecting:
			city.water_finish.set_shader_parameter("use_planar", false)
			reflecting = false
		return
	elapsed += delta
	if reflecting and elapsed < 1.0 / 20.0 and delta > 0.0:
		return
	elapsed = 0.0
	if not mirror:
		mirror = SubViewport.new()
		mirror.name = "CanalReflection"
		mirror.render_target_update_mode = SubViewport.UPDATE_DISABLED
		mirror.gui_disable_input = true
		mirror.positional_shadow_atlas_size = 0
		mirror.mesh_lod_threshold = 4.0
		city.add_child(mirror)
		reflected = Camera3D.new()
		reflected.cull_mask = 1
		mirror.add_child(reflected)
		city.water_finish.set_shader_parameter("planar_color", mirror.get_texture())
	var size := camera.get_viewport().get_visible_rect().size
	var target := Vector2i((size * minf(.5, 480.0 / size.x)).round())
	if mirror.size != target:
		mirror.size = target
	reflected.fov = camera.fov
	reflected.keep_aspect = camera.keep_aspect
	reflected.near = camera.near
	reflected.far = minf(camera.far, 110.0)
	var view := camera.global_transform
	view.origin.y = 2.0 * LEVEL - pos.y
	# Reflect the view across the water, then invert local up to retain handedness.
	view.basis = Basis.from_scale(Vector3(1,-1,1)) * view.basis * Basis.from_scale(Vector3(1,-1,1))
	reflected.global_transform = view
	var projection := reflected.get_camera_projection() * Projection(view.affine_inverse())
	city.water_finish.set_shader_parameter("water_projection", projection)
	city.water_finish.set_shader_parameter("use_planar", true)
	mirror.render_target_update_mode = SubViewport.UPDATE_ONCE
	reflecting = true

func _deck_shadow(camera: Camera3D, decks: Array) -> Rect2:
	if camera.projection != Camera3D.PROJECTION_PERSPECTIVE:
		return Rect2()
	var eye := camera.get_camera_transform().origin
	for deck: MeshInstance3D in decks:
		if not deck.is_visible_in_tree() or not (camera.cull_mask & deck.layers):
			continue
		var box := deck.get_aabb()
		var top := deck.global_position + box.end
		var start := deck.global_position + box.position
		var span := Rect2(start.x, start.z, box.size.x, box.size.z).grow(-.15)
		var origin := Vector2(eye.x, eye.z)
		if not span.has_point(origin) or eye.y <= top.y:
			continue
		# Keep the entire near plane above the opaque asphalt.
		if eye.y - top.y <= eye.distance_to(camera.project_position(Vector2.ZERO, camera.near)):
			continue
		# Project the inset top onto the highest water level. Lower ripples
		# cast a larger footprint because the eye is inside the span.
		var scale := (eye.y - LEVEL) / (eye.y - top.y)
		return Rect2(origin + (span.position - origin) * scale, span.size * scale)
	return Rect2()

func _water_in_view(camera: Camera3D, decks: Array = []) -> bool:
	# Only the southern basin extends west of the canal.
	var planes := camera.get_frustum()
	var shadow := _deck_shadow(camera, decks)
	return _surface_in_view(planes, CANAL, shadow) or _surface_in_view(planes, BASIN, shadow)

func _surface_in_view(planes: Array[Plane], bounds: Rect2, shadow := Rect2()) -> bool:
	var water := AABB(Vector3(bounds.position.x, LEVEL - .12, bounds.position.y), Vector3(bounds.size.x, .12, bounds.size.y))
	# All planes must admit a common stretch of the canal. For each one,
	# use the most favourable X and Y so the interval can only overestimate it.
	var low := bounds.position.y
	var high := bounds.end.y
	for plane in planes:
		var corner := water.get_support(-plane.normal)
		var distance := plane.distance_to(corner)
		if distance > 0.0:
			return false
		var slope := plane.normal.z
		if slope > .00001:
			high = minf(high, corner.z + (.001 - distance) / slope)
		elif slope < -.00001:
			low = maxf(low, corner.z + (.001 - distance) / slope)
		if low > high:
			return false
	# Cull only when the deck covers the entire remaining water strip.
	return not shadow.encloses(Rect2(bounds.position.x, low, bounds.size.x, high - low))
