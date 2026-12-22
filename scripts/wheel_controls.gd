extends RefCounted
## Explicit road-wheel calibration. No force feedback or device-specific driver assumptions.
signal changed
const PATH := "user://wheel-controls.cfg"
const ROLES := ["steering", "throttle", "brake"]
const AXES := 10
var save_failed := false
var configuring := false
var enabled := false
var combined := false
var bindings: Dictionary = {}
var armed := false
var values := Vector3.ZERO
var devices: Array[Dictionary] = []
var raw: Dictionary = {}
var templates: Dictionary = {}
var filtered := false
var replayed_events: Dictionary = {}
var inventory_provider := Callable()
var axis_reader := Callable()

func inventory() -> Array[Dictionary]:
	if inventory_provider.is_valid(): return inventory_provider.call().duplicate(true)
	var result: Array[Dictionary] = []
	for id in Input.get_connected_joypads():
		result.append({"id":id,"guid":Input.get_joy_guid(id),"name":Input.get_joy_name(id)})
	return result

func refresh_devices() -> bool:
	var before: Array = ROLES.map(func(role):return device_for(bindings.get(role,{})))
	var was_armed := armed
	devices = inventory()
	var after: Array = ROLES.map(func(role):return device_for(bindings.get(role,{})))
	var lost := was_armed and before != after
	if before != after: disarm()
	filter_actions()
	changed.emit()
	return lost

func disarm() -> void:
	armed = false
	values = Vector3.ZERO
	# Re-read unchanged physical axes after connection, focus, pause or seat transitions.
	raw.clear()

func device_for(binding: Dictionary) -> int:
	var matches: Array[int] = []
	for device in devices:
		if device.guid == binding.get("guid","") and device.name == binding.get("name",""):
			matches.append(device.id)
	return matches[0] if matches.size()==1 else -1

func owned_devices() -> Array[int]:
	var result: Array[int] = []
	# Remember identified wheel devices even while driving support is off.
	# Their resting pedal axes must never become walking/camera gamepad input.
	for role in ROLES:
		if not bindings.has(role): continue
		var binding: Dictionary=bindings[role]
		for device in devices:
			if device.guid==binding.get("guid","") and device.name==binding.get("name","") and device.id not in result:
				result.append(device.id)
	return result

func owns(id: int) -> bool:
	return id in owned_devices()

func feed(event: InputEvent) -> bool:
	if replayed_events.has(event.get_instance_id()):return true
	if not (event is InputEventJoypadMotion or event is InputEventJoypadButton): return false
	if bindings.is_empty() or not owns(event.device):return false
	if event is InputEventJoypadMotion and event.axis>=0 and event.axis<AXES and is_finite(event.axis_value):
		raw[Vector2i(event.device,event.axis)] = clampf(event.axis_value,-1,1)
		if armed:sample(true)
	return true

static func valid_binding(value: Variant, steering: bool, complete := true) -> bool:
	if not value is Dictionary or value.size()>7: return false
	for key in value:
		if key not in ["guid","name","axis","rest","end","left","deadzone"]:return false
	for key in ["guid","name"]:
		if not value.get(key) is String or value[key].length()>256: return false
	if value.name.is_empty() or not value.get("axis") is int or value.axis<0 or value.axis>=AXES: return false
	for key in ["rest","end","deadzone"]+(["left"] if steering else []):
		if not (value.get(key) is float or value.get(key) is int) or not is_finite(float(value[key])): return false
		if absf(float(value[key]))>1: return false
	if value.deadzone<0 or value.deadzone>.45: return false
	if not complete:return true
	if absf(value.end-value.rest)<.2: return false
	if steering and (absf(value.left-value.rest)<.2 or (value.left-value.rest)*(value.end-value.rest)>=0): return false
	return true

func calibrated() -> bool:
	for role in ROLES:
		if not valid_binding(bindings.get(role),role=="steering"): return false
	var steer: Dictionary=bindings.steering
	var gas: Dictionary=bindings.throttle
	var brake: Dictionary=bindings.brake
	var steering_axis := [steer.guid,steer.name,steer.axis]
	var gas_axis := [gas.guid,gas.name,gas.axis]
	var brake_axis := [brake.guid,brake.name,brake.axis]
	if steering_axis==gas_axis or steering_axis==brake_axis: return false
	if combined:
		return gas_axis==brake_axis and absf(gas.rest-brake.rest)<.001 and (gas.end-gas.rest)*(brake.end-brake.rest)<0
	return gas_axis!=brake_axis

static func normalize(value: float, binding: Dictionary, steering: bool) -> float:
	var delta := value-float(binding.rest)
	var level := 0.0
	if steering:
		if delta*(float(binding.left)-float(binding.rest))>0:
			level = -clampf(delta/(float(binding.left)-float(binding.rest)),0,1)
		else: level=clampf(delta/(float(binding.end)-float(binding.rest)),0,1)
	else: level=clampf(delta/(float(binding.end)-float(binding.rest)),0,1)
	var magnitude := absf(level)
	return signf(level)*maxf(0,(magnitude-float(binding.deadzone))/(1-float(binding.deadzone)))

func sample(allowed: bool) -> Vector3:
	values=Vector3.ZERO
	if not allowed:
		armed=false
		return values
	if not enabled or not calibrated():
		armed=false
		return values
	var levels: Array[float] = []
	for role in ROLES:
		var binding: Dictionary=bindings[role]
		var id := device_for(binding)
		var key := Vector2i(id,binding.axis)
		if id<0:
			armed=false
			return values
		var value: float = raw.get(key, axis_reader.call(id,binding.axis) if axis_reader.is_valid() else Input.get_joy_axis(id,binding.axis))
		if not is_finite(value):
			armed=false
			return values
		levels.append(normalize(value,binding,role=="steering"))
	if not armed:
		if absf(levels[0])>.05 or levels[1]>.02 or levels[2]>.02: return values
		armed=true
	values=Vector3(levels[0],levels[1],levels[2])
	return values

func set_enabled(value: bool) -> void:
	enabled=value
	disarm()
	filter_actions()
	save_settings()
	changed.emit()

func save_settings() -> bool:
	var config:=ConfigFile.new()
	config.set_value("wheel","version",1)
	config.set_value("wheel","enabled",enabled)
	config.set_value("wheel","combined",combined)
	config.set_value("wheel","bindings",bindings)
	save_failed=config.save(PATH)!=OK
	return not save_failed

func load_settings() -> bool:
	enabled=false
	combined=false
	bindings.clear()
	disarm()
	var config:=ConfigFile.new()
	if config.load(PATH)!=OK: return false
	var saved: Variant=config.get_value("wheel","bindings",{})
	if config.get_value("wheel","version",0)!=1 or not saved is Dictionary or saved.size()>3: return false
	if not config.has_section_key("wheel","enabled") or not config.has_section_key("wheel","combined"): return false
	if not config.get_value("wheel","enabled") is bool or not config.get_value("wheel","combined") is bool: return false
	for role in saved:
		if role not in ROLES or not valid_binding(saved[role],role=="steering",false): return false
	bindings=saved.duplicate(true)
	combined=config.get_value("wheel","combined")
	enabled=config.get_value("wheel","enabled") and calibrated()
	return true

func filter_actions() -> void:
	if templates.is_empty():
		for action in InputMap.get_actions():
			var events: Array[InputEvent] = []
			for event in InputMap.action_get_events(action):
				if event is InputEventJoypadMotion or event is InputEventJoypadButton: events.append(event.duplicate())
			if not events.is_empty(): templates[action]=events
	var excluded := owned_devices()
	if excluded.is_empty() and not filtered: return
	for action in templates:
		for event in InputMap.action_get_events(action):
			if event is InputEventJoypadMotion or event is InputEventJoypadButton: InputMap.action_erase_event(action,event)
		for template: InputEvent in templates[action]:
			if excluded.is_empty():
				InputMap.action_add_event(action,template.duplicate())
			elif template.device>=0:
				if template.device not in excluded: InputMap.action_add_event(action,template.duplicate())
			else:
				for device in devices:
					if device.id in excluded: continue
					var event: InputEvent=template.duplicate()
					event.device=device.id
					InputMap.action_add_event(action,event)

	filtered=not excluded.is_empty()
	_replay_held_inputs()

func restore_actions() -> void:
	if not filtered: return
	for action in templates:
		for event in InputMap.action_get_events(action):
			if event is InputEventJoypadMotion or event is InputEventJoypadButton: InputMap.action_erase_event(action,event)
		for template in templates[action]: InputMap.action_add_event(action,template.duplicate())
	filtered=false
	_replay_held_inputs()

func set_configuring(value: bool) -> void:
	configuring=value
	disarm()
	filter_actions()
	changed.emit()

func binding_changed() -> void:
	disarm()
	filter_actions()
	save_settings()
	changed.emit()

func all_connected() -> bool:
	for role in ROLES:
		if not bindings.has(role) or device_for(bindings[role])<0: return false
	return true

func clear_settings() -> void:
	enabled=false
	combined=false
	bindings.clear()
	binding_changed()

func _replay_held_inputs() -> void:
	# InputMap.action_erase_event releases the entire action, including other
	# controllers. Restore their physical states through real input events;
	# action_press would remain latched after the eventual physical release.
	# Main/window input handlers consume these events without repeating shortcuts.
	var events: Dictionary={}
	for action in templates:
		for template in InputMap.action_get_events(action):
			if template is InputEventKey:
				var held := Input.is_physical_key_pressed(template.physical_keycode) if template.physical_keycode else Input.is_key_pressed(template.keycode)
				if not held:continue
				if template.ctrl_pressed and not Input.is_key_pressed(KEY_CTRL):continue
				if template.alt_pressed and not Input.is_key_pressed(KEY_ALT):continue
				if template.shift_pressed and not Input.is_key_pressed(KEY_SHIFT):continue
				if template.meta_pressed and not Input.is_key_pressed(KEY_META):continue
				var key: InputEventKey=template.duplicate()
				key.pressed=true
				key.echo=true
				events["key:%s:%s"%[key.keycode,key.physical_keycode]]=key
			elif template is InputEventJoypadButton or template is InputEventJoypadMotion:
				for device in devices:
					if owns(device.id) or (template.device>=0 and template.device!=device.id):continue
					if template is InputEventJoypadButton:
						if not Input.is_joy_button_pressed(device.id,template.button_index):continue
						var button: InputEventJoypadButton=template.duplicate()
						button.device=device.id
						button.pressed=true
						events["button:%s:%s"%[device.id,button.button_index]]=button
					else:
						var value := Input.get_joy_axis(device.id,template.axis)
						if value==0:continue
						var motion: InputEventJoypadMotion=template.duplicate()
						motion.device=device.id
						motion.axis_value=value
						events["axis:%s:%s"%[device.id,motion.axis]]=motion
	# Only our exact event objects are suppressed. Real buffered input must
	# remain usable if a hotplug arrives while the player presses a key.
	for event in events.values():replayed_events[event.get_instance_id()]=true
	for event in events.values():Input.parse_input_event(event)
	Input.flush_buffered_events()
	replayed_events.clear()
