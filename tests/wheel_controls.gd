extends SceneTree
const Wheel=preload("res://scripts/wheel_controls.gd")
var devices: Array[Dictionary]=[{"id":1,"guid":"wheel-guid","name":"Synthetic wheel"},{"id":2,"guid":"pedal-guid","name":"Synthetic pedals"},{"id":3,"guid":"pad-guid","name":"Synthetic gamepad"}]
func cfg(guid: String,name: String,axis: int,rest: float,end: float,left: float=0.0) -> Dictionary:
	return {"guid":guid,"name":name,"axis":axis,"rest":rest,"end":end,"left":left,"deadzone":.05}
func event(module,device: int,axis: int,value: float) -> void:
	var input:=InputEventJoypadMotion.new()
	input.device=device
	input.axis=axis
	input.axis_value=value
	module.feed(input)
func neutral(module,wheel_id:=1) -> void:
	event(module,wheel_id,0,0)
	event(module,2,1,1)
	event(module,2,2,-1)
func _initialize() -> void: call_deferred("probe")
func probe() -> void:
	var module:=Wheel.new()
	module.inventory_provider=func():return devices
	module.bindings={"steering":cfg("wheel-guid","Synthetic wheel",0,0,1,-1),"throttle":cfg("pedal-guid","Synthetic pedals",1,1,-1),"brake":cfg("pedal-guid","Synthetic pedals",2,-1,1)}
	module.enabled=true
	assert(module.calibrated())
	var inverted:=cfg("a","b",0,.2,-.8,1)
	assert(Wheel.normalize(1,inverted,true)==-1 and Wheel.normalize(-.8,inverted,true)==1)
	assert(Wheel.normalize(.21,inverted,true)==0)
	for step in 101:
		var value: float=-1+step*.02
		var gas:=cfg("a","b",0,0,1)
		var brake:=cfg("a","b",0,0,-1)
		assert(Wheel.normalize(value,gas,false)*Wheel.normalize(value,brake,false)==0)
	var invalid:=inverted.duplicate()
	invalid.axis=10
	assert(not Wheel.valid_binding(invalid,true))
	invalid.axis=0
	invalid.rest=NAN
	assert(not Wheel.valid_binding(invalid,true))
	module.refresh_devices()
	assert(module.owned_devices()==[1,2])
	assert(module.sample(true)==Vector3.ZERO and not module.armed)
	neutral(module)
	assert(module.sample(true)==Vector3.ZERO and module.armed)
	event(module,2,1,-1)
	assert(module.sample(true).y==1)
	event(module,2,2,1)
	assert(module.sample(true).z==1)
	module.disarm()
	neutral(module)
	module.sample(true)
	# Physical axes need not emit events when unchanged across pause/focus loss.
	var physical := {Vector2i(1,0):0.0,Vector2i(2,1):-1.0,Vector2i(2,2):-1.0}
	module.axis_reader=func(id,axis):return physical[Vector2i(id,axis)]
	module.disarm()
	assert(module.sample(true)==Vector3.ZERO and not module.armed,"Held physical gas rearmed after pause")
	physical[Vector2i(2,1)]=1.0
	event(module,2,1,1.0)
	assert(module.sample(true)==Vector3.ZERO and module.armed,"Unchanged centred steering/released brake required extra events")
	module.axis_reader=Callable()
	var held:=InputEventJoypadButton.new()
	held.device=3
	held.button_index=JOY_BUTTON_LEFT_SHOULDER
	held.pressed=true
	Input.parse_input_event(held)
	Input.flush_buffered_events()
	assert(Input.is_action_pressed("pad_left_shoulder"))
	devices.append({"id":4,"guid":"extra","name":"Other gamepad"})
	assert(not module.refresh_devices() and module.armed,"Other hotplug must not disarm the wheel")
	assert(Input.is_action_pressed("pad_left_shoulder"),"Action filtering released another held gamepad")
	held=held.duplicate()
	held.pressed=false
	Input.parse_input_event(held)
	Input.flush_buffered_events()
	devices.remove_at(0)
	assert(module.refresh_devices() and not module.armed and module.values==Vector3.ZERO)
	devices.append({"id":5,"guid":"wheel-guid","name":"Synthetic wheel"})
	module.refresh_devices()
	event(module,5,0,0)
	event(module,2,1,-1)
	event(module,2,2,-1)
	assert(module.sample(true)==Vector3.ZERO and not module.armed,"Reconnect with held throttle accelerated")
	event(module,2,1,1)
	assert(module.sample(true)==Vector3.ZERO and module.armed)
	assert(module.save_settings())
	var loaded:=Wheel.new()
	assert(loaded.load_settings() and loaded.enabled and loaded.bindings==module.bindings)
	assert(not loaded.armed,"Saved devices must not restore armed state")
	var config:=ConfigFile.new()
	config.load(Wheel.PATH)
	config.set_value("wheel","bindings",{"steering":{"axis":0}})
	config.save(Wheel.PATH)
	assert(not loaded.load_settings() and not loaded.enabled and loaded.values==Vector3.ZERO)
	for action in ["pad_left","pad_accelerate","ui_accept"]:
		for input in InputMap.action_get_events(action):
			if input is InputEventJoypadMotion or input is InputEventJoypadButton:
				assert(input.device not in [1,2,5,-1],"Wheel leaked into generic actions")
	devices.append({"id":7,"guid":"wheel-guid","name":"Synthetic wheel"})
	assert(module.refresh_devices() and not module.all_connected(),"Ambiguous identical devices must not be guessed")
	module.set_enabled(false)
	assert(module.owns(5),"Off must still isolate known wheel axes")
	var previous:=module.bindings.duplicate(true)
	module.clear_settings()
	assert(InputMap.action_get_events("pad_left").any(func(input):return input.device==-1))
	module.bindings=previous
	module.combined=true
	module.bindings.brake=cfg("pedal-guid","Synthetic pedals",1,1,-1)
	assert(not module.calibrated(),"Combined pedal endpoints must be opposed")
	module.bindings.throttle=cfg("pedal-guid","Synthetic pedals",1,0,1)
	module.bindings.brake=cfg("pedal-guid","Synthetic pedals",1,0,-1)
	assert(module.calibrated())
	module.combined=false
	assert(not module.calibrated(),"Independent pedals must not silently share an axis")
	print("WHEEL_CONTROLS_PASS normalization,inversion,combined,malformed,persistence,hotplug,reordered_ids,rearm,action_filter")
	module.restore_actions()
	quit()
