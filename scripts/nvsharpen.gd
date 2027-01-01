extends RefCounted
## NVIDIA Image Scaling SDK 1.0.3, SDR sharpening only. The HUD is on layer 1.

var host: Node
var surface: ColorRect

# SDR slider mapping from NVIDIA's NIS_Config.h. See nvsharpen.gdshader for licence.
static func tuning(percent: int) -> Vector4:
	var slider := clampf(percent / 100.0, 0.0, 1.0) - .5
	var low := slider * (1.25 if slider >= 0.0 else 1.0)
	var high := slider * (1.25 if slider >= 0.0 else 1.75)
	return Vector4(maxf(0.0, .4 + low * 1.2), 1.6 + high * 1.8,
			maxf(.1, .14 + low * .32), .5 + low * .6)

func apply(percent: int, hdr: bool) -> void:
	if percent <= 0 or hdr or not is_instance_valid(host):
		if is_instance_valid(surface):
			surface.hide()
		return
	if not is_instance_valid(surface):
		var layer := CanvasLayer.new()
		layer.name = "NVSharpen"
		layer.layer = 0
		host.add_child(layer)
		surface = ColorRect.new()
		surface.name = "SceneOnly"
		surface.mouse_filter = Control.MOUSE_FILTER_IGNORE
		layer.add_child(surface)
		surface.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		var effect := ShaderMaterial.new()
		effect.shader = preload("res://environment/nvsharpen.gdshader")
		surface.material = effect
	surface.material.set_shader_parameter("tuning", tuning(percent))
	surface.show()
