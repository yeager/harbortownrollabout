extends Control

signal picked(index: int)

const MAP_BOUNDS := Rect2(-678, -94, 858, 201)
const AERIAL_IMAGE := "res://environment/town-map-aerial.jpg"
var player := Vector2.ZERO
var player_heading := Vector2.ZERO
var player_layer := Control.new()
var navigator
var stops := PackedVector3Array()
var race_course := PackedVector2Array()
var route_preview := PackedVector2Array()
var aerial_texture: Texture2D
var address_goal := Vector2.INF
var patrol_goal := Vector2.INF:
	set(value):
		if patrol_goal == value:
			return
		patrol_goal = value
		_position_pins()
var water_bounds := Rect2()
var water_extension := Rect2()

var touch_dialog: AcceptDialog
var close_finger := -1

func enable_touch_close(dialog: AcceptDialog) -> void:
	touch_dialog = dialog
	dialog.visibility_changed.connect(func(): close_finger = -1)

func _input(event: InputEvent) -> void:
	if not touch_dialog or not touch_dialog.visible or not event is InputEventScreenTouch:
		return
	var close := touch_dialog.get_ok_button()
	var inside_close := close.is_visible_in_tree() and close.get_global_rect().has_point(event.position)
	if event.pressed and not event.canceled and inside_close and close_finger == -1:
		close_finger = event.index
		get_viewport().set_input_as_handled()
	elif not event.pressed and event.index == close_finger:
		close_finger = -1
		get_viewport().set_input_as_handled()
		if inside_close and not event.canceled:
			touch_dialog.hide()

func plot(point: Vector2) -> Vector2:
	var frame := _aerial_rect()
	return frame.position + (point - MAP_BOUNDS.position) * frame.size / MAP_BOUNDS.size

func _aerial_rect() -> Rect2:
	var available := (size - Vector2(44, 44)).max(Vector2.ONE)
	var map_scale := minf(available.x / MAP_BOUNDS.size.x, available.y / MAP_BOUNDS.size.y)
	var dimensions := MAP_BOUNDS.size * map_scale
	return Rect2((size - dimensions) * .5, dimensions)

func pin_number(index: int) -> int:
	return 0 if index == 9 else index+1

func configure(route, landmarks: PackedVector3Array, captions: Array) -> void:
	navigator = route
	stops = landmarks
	if ResourceLoader.exists(AERIAL_IMAGE, "Texture2D"):
		aerial_texture = load(AERIAL_IMAGE)
	custom_minimum_size = Vector2(670, 285)
	for i in stops.size():
		var pin := Button.new()
		pin.toggle_mode = true
		pin.focus_mode = Control.FOCUS_CLICK
		pin.text = str(pin_number(i))
		pin.tooltip_text = tr(captions[i])
		pin.accessibility_name = tr(captions[i])
		pin.custom_minimum_size = Vector2(34,34)
		pin.pressed.connect(func(): picked.emit(i))
		add_child(pin)
	player_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(player_layer)
	player_layer.draw.connect(_draw_player)
	resized.connect(_position_pins)
	_position_pins()

func _position_pins() -> void:
	var placed: Array[Rect2] = []
	if patrol_goal.is_finite():
		placed.append(Rect2(plot(patrol_goal) - Vector2(10,10), Vector2(20,20)))
	for i in stops.size():
		var pin := get_child(i) as Button
		var desired := plot(Vector2(stops[i].x,stops[i].z)) - pin.size*.5
		var candidates := [desired]
		for rect in placed:
			candidates.append(Vector2(rect.position.x - pin.size.x - 3, desired.y))
			candidates.append(Vector2(rect.end.x + 3, desired.y))
			candidates.append(Vector2(desired.x, rect.position.y - pin.size.y - 3))
			candidates.append(Vector2(desired.x, rect.end.y + 3))
		var shortest := INF
		for candidate: Vector2 in candidates:
			var position_on_map := candidate.clamp(Vector2.ZERO, size - pin.size)
			var area := Rect2(position_on_map, pin.size)
			var distance := position_on_map.distance_squared_to(desired)
			if distance < shortest and not placed.any(func(rect: Rect2): return rect.grow(2).intersects(area)):
				shortest = distance
				pin.position = position_on_map
		placed.append(pin.get_rect())
	queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("#192823"))
	if not navigator: return
	if aerial_texture:
		var frame := _aerial_rect()
		draw_texture_rect(aerial_texture, frame, false, Color(.83, .87, .87))
		draw_rect(frame, Color("#6a857e"), false, 1.0)
	else:
		for area in [water_bounds, water_extension]:
			var water := MAP_BOUNDS.intersection(area)
			if water.has_area():
				draw_rect(Rect2(plot(water.position), plot(water.end) - plot(water.position)), Color("#285a6a"))
		for edge: Vector2i in navigator.edges:
			draw_line(plot(navigator.graph.get_point_position(edge.x)), plot(navigator.graph.get_point_position(edge.y)),
				Color("#b6ccbd"), 3, true)
	if not aerial_texture and race_course.size() >= 2:
		var course_points := PackedVector2Array()
		for point in race_course:
			course_points.append(plot(point))
		draw_polyline(course_points,Color("#9a7951"),5.0,true)
	if route_preview.size() >= 2:
		var points := PackedVector2Array()
		for point in route_preview:
			points.append(plot(point))
		draw_polyline(points,Color("#162e2c"),7.0,true)
		draw_polyline(points,Color("#ffd369"),3.5,true)
	for i in stops.size():
		var pin := get_child(i) as Button
		var anchor := plot(Vector2(stops[i].x,stops[i].z))
		if not pin.get_rect().has_point(anchor):
			var tint := Color("#ffd369") if pin.button_pressed else Color("#90ada5")
			draw_line(anchor,pin.get_rect().get_center(),tint,1.5,true)
			draw_circle(anchor,3.0,tint,true,-1,true)
	player_layer.queue_redraw()

func _draw_player() -> void:
	if address_goal.is_finite():
		var point := plot(address_goal)
		var marker := PackedVector2Array([point + Vector2.UP * 10, point + Vector2.RIGHT * 10,
			point + Vector2.DOWN * 10, point + Vector2.LEFT * 10])
		player_layer.draw_colored_polygon(marker, Color("#ffd369"))
		marker.append(marker[0])
		player_layer.draw_polyline(marker, Color("#242831"), 2.0, true)
	if patrol_goal.is_finite():
		var point := plot(patrol_goal)
		player_layer.draw_circle(point,9,Color("#242831"),true,-1,true)
		player_layer.draw_arc(point,6,0,TAU,24,Color("#ff9d46"),3.0,true)
	var position_on_map := plot(player)
	player_layer.draw_circle(position_on_map,8,Color("#242831"),true,-1,true)
	player_layer.draw_circle(position_on_map,5,Color("#ffd369"),true,-1,true)
	var direction := (plot(player+player_heading)-position_on_map).normalized()
	if not direction.is_zero_approx():
		var across := direction.orthogonal()
		var arrow := PackedVector2Array([
			position_on_map+direction*17.0,
			position_on_map+direction*6.0+across*5.0,
			position_on_map+direction*6.0-across*5.0,
		])
		player_layer.draw_colored_polygon(arrow,Color("#ffd369"))
		arrow.append(arrow[0])
		player_layer.draw_polyline(arrow,Color("#242831"),1.5,true)
