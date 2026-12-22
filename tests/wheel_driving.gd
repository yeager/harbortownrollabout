extends SceneTree
const Core=preload("res://scripts/wheel_controls.gd")
var devices: Array[Dictionary]=[{"id":1,"guid":"wheel","name":"Synthetic wheel"},{"id":2,"guid":"pedals","name":"Synthetic pedals"},{"id":3,"guid":"pad","name":"Other gamepad"}]
func cfg(guid: String,name: String,axis: int,rest: float,end: float,left:=0.0) -> Dictionary:
	return {"guid":guid,"name":name,"axis":axis,"rest":rest,"end":end,"left":left,"deadzone":.05}
func axis(id: int,which: int,value: float) -> void:
	var input:=InputEventJoypadMotion.new()
	input.device=id
	input.axis=which
	input.axis_value=value
	Input.parse_input_event(input)
	Input.flush_buffered_events()
func key(code: Key,pressed: bool) -> void:
	var input:=InputEventKey.new()
	input.keycode=code
	input.physical_keycode=code
	input.pressed=pressed
	Input.parse_input_event(input)
	Input.flush_buffered_events()
func button(id: int,which: int,pressed: bool) -> void:
	var input:=InputEventJoypadButton.new()
	input.device=id
	input.button_index=which
	input.pressed=pressed
	Input.parse_input_event(input)
	Input.flush_buffered_events()
func neutral() -> void:
	axis(1,0,0)
	axis(2,1,1)
	axis(2,2,-1)
func frames(game,count: int) -> void:
	for frame in count:game._process(1.0/60)
func _initialize() -> void:call_deferred("probe")
func probe() -> void:
	seed(74)
	var game=load("res://main.tscn").instantiate()
	root.add_child(game)
	await game._start_game()
	game.set_process(false)
	game.ambulance.position=Vector3(28,game._surface_height(28,2.35),2.35)
	game.ambulance.rotation.y=-PI/2
	game.speed=0
	game.release_pedal_keys=false
	game.release_left_stick=false
	var wheel=game.wheel_controls
	wheel.inventory_provider=func():return devices
	wheel.bindings={"steering":cfg("wheel","Synthetic wheel",0,0,1,-1),"throttle":cfg("pedals","Synthetic pedals",1,1,-1),"brake":cfg("pedals","Synthetic pedals",2,-1,1)}
	wheel.enabled="--without-wheel-mapping" not in OS.get_cmdline_user_args()
	wheel.refresh_devices()
	game.get_viewport().gui_release_focus()
	neutral()
	frames(game,1)
	if wheel.enabled:assert(wheel.armed)
	axis(2,1,-1)
	frames(game,30)
	assert(game.speed>.5,"Normal game._process did not consume wheel throttle")
	assert(game.active_gamepad==-1,"Wheel became the camera/gamepad device")
	assert(Input.get_action_strength("pad_forward")==0 and game._gamepad_look()==Vector2.ZERO,"Pedals leaked into walking/camera actions")
	axis(1,0,.8)
	frames(game,15)
	assert(game.steering>.4,"Wheel steering was not applied")
	key(KEY_A,true)
	frames(game,45)
	print("KEYBOARD_STEERING key=",Input.is_key_pressed(KEY_A)," steering=",game.steering)
	assert(game.steering<-.5,"Keyboard steering fallback failed")
	key(KEY_A,false)
	axis(1,0,0)
	game.get_viewport().gui_release_focus()
	var prior_lights: bool=game.lights_on
	button(3,JOY_BUTTON_LEFT_SHOULDER,true)
	assert(game.lights_on!=prior_lights,"Real gamepad shortcut was not observed")
	var held_lights: bool=game.lights_on
	var pending:=InputEventKey.new()
	pending.keycode=KEY_W
	pending.physical_keycode=KEY_W
	pending.pressed=true
	Input.parse_input_event(pending)
	devices.append({"id":4,"guid":"extra","name":"Additional gamepad"})
	Input.joy_connection_changed.emit(4,true)
	assert(wheel.armed and game.lights_on==held_lights,"Rebinding repeated a gamepad shortcut")
	assert(game.active_gamepad==-1 and Input.is_key_pressed(KEY_W),"Rebinding swallowed unrelated buffered keyboard input")
	key(KEY_W,false)
	assert(Input.is_action_pressed("pad_left_shoulder"),"Hotplug released another held gamepad")
	button(3,JOY_BUTTON_LEFT_SHOULDER,false)
	assert(not Input.is_action_pressed("pad_left_shoulder"),"Replayed gamepad action stuck after release")
	button(3,JOY_BUTTON_LEFT_SHOULDER,true)
	button(3,JOY_BUTTON_LEFT_SHOULDER,false)
	assert(game.lights_on==prior_lights)
	axis(2,2,1)
	frames(game,120)
	assert(absf(game.speed)<.001 and game.brake_held,"Brake must beat accelerator and hold at zero")
	axis(2,1,1)
	axis(2,2,-1)
	axis(2,2,1)
	frames(game,30)
	assert(game.speed<-.1,"Release and press brake again must allow child-friendly reverse")
	axis(2,2,-1)
	game.speed=0
	var physical := {Vector2i(1,0):0.0,Vector2i(2,1):-1.0,Vector2i(2,2):-1.0}
	wheel.axis_reader=func(id,axis):return physical[Vector2i(id,axis)]
	game._notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
	assert(game.paused and not wheel.armed and wheel.values==Vector3.ZERO)
	game._toggle_pause()
	axis(2,1,-1)
	frames(game,10)
	assert(game.speed==0 and not wheel.armed,"Held throttle resumed without fresh neutral controls")
	physical[Vector2i(2,1)]=1.0
	axis(2,1,1) # Steering and brake remain physically neutral without emitting events.
	frames(game,1)
	assert(wheel.armed and game.speed==0,"Unchanged neutral axes prevented focus rearming")
	wheel.axis_reader=Callable()
	axis(2,1,-1)
	frames(game,5)
	assert(game.speed>0)
	devices.remove_at(0)
	Input.joy_connection_changed.emit(1,false)
	assert(game.paused and not wheel.armed and wheel.values==Vector3.ZERO,"Disconnect did not pause and clear wheel input")
	game._toggle_pause()
	game.speed=0
	key(KEY_W,true)
	frames(game,15)
	key(KEY_W,false)
	assert(game.speed>0,"Disconnected wheel blocked keyboard fallback")
	axis(3,0,.7)
	assert(game.active_gamepad==3 and game._gamepad_steering()>0,"Other gamepad stopped working")
	axis(3,0,0)
	wheel.set_enabled(false)
	assert(wheel.owns(2),"Off must not reinterpret a known pedal device as a gamepad")
	wheel.clear_settings()
	assert(InputMap.action_get_events("pad_left").any(func(input):return input.device==-1))
	print("WHEEL_DRIVING_PASS real_process,throttle,steering,brake_priority,reverse,pause,hotplug,keyboard,gamepad,action_isolation")
	game._finish_quit(false)
