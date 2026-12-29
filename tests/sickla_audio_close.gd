extends SceneTree
## Launch as the standalone district, start an engine, then exit with Escape.
var playback: WeakRef

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var district := preload("res://environment/sickla_udde.tscn").instantiate()
	root.add_child(district)
	current_scene = district
	var cart := "--cart" in OS.get_cmdline_user_args()
	if cart:
		district.show_cart()
	else:
		district.show_carrier()
	await physics_frame
	var throttle := InputEventKey.new()
	throttle.keycode = KEY_W
	throttle.pressed = true
	Input.parse_input_event(throttle)
	for i in 12:
		await physics_frame
	var motor: AudioStreamPlayer = district.cart.motor if cart else district.carrier_drive.motor
	assert(motor.playing)
	playback = weakref(motor.get_stream_playback())
	Engine.time_scale = 0
	var escape := InputEventKey.new()
	escape.keycode = KEY_ESCAPE
	escape.pressed = true
	root.push_input(escape)
	assert(not motor.playing)
	print("Stopped running engine on standalone Escape")
	assert(not district.is_physics_processing())
	create_timer(3.0,true,false,true).timeout.connect(quit.bind(1))

func _finalize() -> void:
	assert(playback and playback.get_ref() == null)
	print("Released playback before shutdown")
