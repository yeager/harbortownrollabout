extends RefCounted
## Static peripheral VRS; UI and central 3D detail retain full shading density.

var textures := {}

static func offer_choice(renderer: String, attachment: bool, rasterization_map: bool) -> bool:
	return renderer in ["forward_plus", "mobile"] and (attachment or rasterization_map)

static func can_choose(renderer: String) -> bool:
	if renderer not in ["forward_plus", "mobile"]: return false
	var device := RenderingServer.get_rendering_device()
	if device == null or not ClassDB.class_has_integer_constant("RenderingDevice", "SUPPORTS_ATTACHMENT_VRS"):
		return false
	var attachment: int = ClassDB.class_get_integer_constant("RenderingDevice", "SUPPORTS_ATTACHMENT_VRS")
	return offer_choice(renderer, device.has_feature(attachment),
		device.has_feature(RenderingDevice.SUPPORTS_RASTERIZATION_RATE_MAP))

static func capture(window: Window) -> Dictionary:
	return {"mode": window.vrs_mode, "texture": window.vrs_texture, "update": window.vrs_update_mode}

static func density_image(level: int) -> Image:
	assert(level in [1, 2])
	# Small immutable maps, generated once per selected level, never per frame.
	var result := Image.create_empty(128, 72, false, Image.FORMAT_RGB8)
	var margin := Vector2(.125, .125) if level == 1 else Vector2(.25, .20)
	for y in result.get_height():
		for x in result.get_width():
			var position := Vector2((x + .5) / result.get_width(), (y + .5) / result.get_height())
			var central := position.x >= margin.x and position.x <= 1.0 - margin.x \
				and position.y >= margin.y and position.y <= 1.0 - margin.y
			# Godot's documented palette: black = 1x1, 85/85/0 = 2x2.
			result.set_pixel(x, y, Color.BLACK if central else Color8(85, 85, 0))
	return result

func apply(window: Window, setting: int, baseline: Dictionary, available: bool) -> void:
	if setting == -1:
		if window.vrs_mode != baseline.mode: window.vrs_mode = baseline.mode
		if window.vrs_texture != baseline.texture: window.vrs_texture = baseline.texture
		if window.vrs_update_mode != baseline.update: window.vrs_update_mode = baseline.update
		return
	if setting == 0 or not available:
		if window.vrs_mode != Viewport.VRS_DISABLED: window.vrs_mode = Viewport.VRS_DISABLED
		if window.vrs_texture != null: window.vrs_texture = null
		return
	assert(setting in [1, 2])
	if not textures.has(setting):
		textures[setting] = ImageTexture.create_from_image(density_image(setting))
	var texture: Texture2D = textures[setting]
	if window.vrs_mode != Viewport.VRS_TEXTURE or window.vrs_texture != texture:
		window.vrs_texture = texture
		window.vrs_mode = Viewport.VRS_TEXTURE
		window.vrs_update_mode = Viewport.VRS_UPDATE_ONCE
