extends GridContainer
## Compact keyboard shortcuts shown at the bottom of the driving view.

var _signature := ""

class MouseButtonIcon extends Control:
	var button := "LMB"

	func _init(which: String) -> void:
		button = which
		custom_minimum_size = Vector2(22, 23)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var outline := StyleBoxFlat.new()
		outline.bg_color = Color("#293c47")
		outline.border_color = Color("#8ab8c5")
		outline.set_border_width_all(1)
		outline.set_corner_radius_all(7)
		draw_style_box(outline, Rect2(1, 1, 20, 21))
		var active := Color("#8fd4e3")
		var inactive := Color("#465e69")
		draw_rect(Rect2(3, 5, 7, 7), active if button == "LMB" else inactive)
		draw_rect(Rect2(12, 5, 7, 7), active if button == "RMB" else inactive)
		draw_line(Vector2(11, 3), Vector2(11, 13), Color("#8ab8c5"), 1)
		draw_line(Vector2(4, 13), Vector2(18, 13), Color("#8ab8c5"), 1)


func set_hints(entries: Array, large_text: bool, column_count: int) -> void:
	var signature := JSON.stringify(entries) + str(large_text) + str(column_count)
	if signature == _signature:
		return
	_signature = signature
	columns = column_count
	add_theme_constant_override("h_separation", 6)
	add_theme_constant_override("v_separation", 4)
	for child in get_children():
		remove_child(child)
		child.queue_free()
	for entry: Dictionary in entries:
		var cell := HBoxContainer.new()
		cell.custom_minimum_size = Vector2(214 if large_text else 190, 36 if large_text else 29)
		cell.add_theme_constant_override("separation", 3)
		cell.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(cell)
		for key: String in entry["keys"]:
			if key == "LMB" or key == "RMB":
				var mouse_icon := MouseButtonIcon.new(key)
				mouse_icon.tooltip_text = key
				cell.add_child(mouse_icon)
				continue
			var cap := PanelContainer.new()
			cap.mouse_filter = Control.MOUSE_FILTER_IGNORE
			var style := StyleBoxFlat.new()
			style.bg_color = Color("#293c47")
			style.border_color = Color("#8ab8c5")
			style.set_border_width_all(1)
			style.set_corner_radius_all(4)
			style.content_margin_left = 3
			style.content_margin_right = 3
			style.content_margin_top = 1
			style.content_margin_bottom = 1
			cap.add_theme_stylebox_override("panel", style)
			cap.custom_minimum_size.x = 18
			var glyph := Label.new()
			glyph.text = key
			glyph.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			glyph.add_theme_font_size_override("font_size", 15 if large_text else 12)
			glyph.add_theme_color_override("font_color", Color("#ecf9fa"))
			cap.add_child(glyph)
			cell.add_child(cap)
		var action := Label.new()
		action.text = entry["action"]
		action.add_theme_font_size_override("font_size", 17 if large_text else 13)
		action.add_theme_color_override("font_color", Color("#f5f1df"))
		action.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		action.clip_text = true
		action.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		cell.add_child(action)
