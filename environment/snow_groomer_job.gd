extends Node3D
## Groom a compact snow training field with a tracked piste machine.

const Coverage := preload("res://environment/snow_groomer_coverage.gd")
const Model := preload("res://environment/snow_groomer_model.gd")
const SITE := Vector3(-375,.12,90)
const HOME := Vector3(0,0,6)
const HULL := AABB(Vector3(-2.3,0,-3.8),Vector3(4.6,3.8,8.2))
const TITLE := "Groom the snow training field."
const RECEIPT := "The snow field is groomed!"
const VEHICLE := "Snow groomer"

var city: Node3D
var machine: Node3D
var boarding: Node3D
var operator: Node3D
var blade: Node3D
var tiller: Node3D
var rotor: Node3D
var controls: Array[Node3D] = []
var wheels: Array[Node3D] = []
var tracks: Array[MultiMeshInstance3D] = []
var coverage := Coverage.new()
var finish: ShaderMaterial
var mask: ImageTexture
var driving := false
var cab_view := false
var completed := false
var tiller_down := false
var blade_down := false
var key_q := false
var key_e := false
var speed := 0.0
var turn := 0.0
var posed_control := Vector2(INF,INF)
var left_distance := 0.0
var right_distance := 0.0
var uploaded := -1
var machine_bound := -1
var nearby_bounds: Array[int] = []
var engine_audio: AudioStreamPlayer3D
var tiller_audio: AudioStreamPlayer3D

func build(town: Node3D) -> void:
	city = town
	name = "SnowGroomerJob"
	position = SITE
	city.add_child(self)
	var ground: MeshInstance3D = city._make_driving_surface("Snow training field",Vector3(34,.25,22),Vector3(0,-.125,0),Color("#dce8ee"),true,self)
	ground.material_override = city._noise_material(Color("#cbdce5"),Color("#edf3f5"),3,.88)
	city.ground_finishes.append(ground.material_override)
	var plane := PlaneMesh.new()
	plane.size = Vector2(34,22)
	var overlay := MeshInstance3D.new()
	overlay.mesh = plane
	overlay.position.y = .012
	overlay.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(overlay)
	finish = ShaderMaterial.new()
	var shader := Shader.new()
	shader.code = """
shader_type spatial;
uniform sampler2D progress : filter_nearest;
void fragment() {
	vec2 metres = (UV - vec2(.5)) * vec2(34.0,22.0);
	vec2 mask_uv = metres / vec2(22.0,12.0) + vec2(.5);
	float inside = step(0.0,mask_uv.x) * step(mask_uv.x,1.0) * step(0.0,mask_uv.y) * step(mask_uv.y,1.0);
	vec2 sample_value = texture(progress,clamp(mask_uv,vec2(0.0),vec2(1.0))).rg;
	float p = sample_value.r * inside;
	float drift = sin(metres.x * 2.7 + sin(metres.y * 1.8)) * sin(metres.y * 3.1);
	float angle = sample_value.g * 3.14159265;
	vec2 across = vec2(cos(angle),sin(angle));
	float stripe = dot(metres,across);
	float rib = cos(stripe * 26.0);
	float aa = 1.0 - smoothstep(0.06,0.22,fwidth(stripe));
	vec3 powder = vec3(.51,.62,.69) + drift * .022;
	vec3 groomed = vec3(.43,.55,.63) + rib * .045 * aa;
	ALBEDO = mix(powder,groomed,p);
	ROUGHNESS = .90;
}
"""
	finish.shader = shader
	overlay.material_override = finish
	mask = ImageTexture.create_from_image(coverage.image())
	finish.set_shader_parameter("progress",mask)
	machine = Node3D.new()
	add_child(machine)
	machine.position = HOME
	var parts: Dictionary = Model.new().build(machine,city.work_vehicle_yard)
	boarding = parts.boarding
	blade = parts.blade
	tiller = parts.tiller
	rotor = parts.rotor
	controls.assign([parts.control_left,parts.control_right])
	wheels.assign(parts.wheels)
	tracks.assign(parts.tracks)
	var seat: Node3D = parts.seat
	operator = city._add_seated_occupant(machine,VEHICLE,machine.to_local(seat.global_position)+Vector3.UP*.68,true)
	city._add_gripping_hands(operator)
	for arm: Node3D in operator.get_meta("arms"):
		arm.rotation = Vector3.ZERO
	_pose_controls()
	operator.hide()
	machine_bound = city.building_bounds.size()
	city.building_bounds.append(machine.global_transform * HULL)
	var envelope := AABB(SITE+Vector3(-19,-2,-13),Vector3(38,8,26))
	for index in machine_bound:
		if envelope.intersects(city.building_bounds[index]): nearby_bounds.append(index)
	engine_audio = AudioStreamPlayer3D.new()
	var diesel := preload("res://audio/wheel_loader_recorded_engine.wav").duplicate() as AudioStreamWAV
	diesel.loop_mode = AudioStreamWAV.LOOP_FORWARD
	engine_audio.stream = diesel
	engine_audio.volume_db = -18
	machine.add_child(engine_audio)
	tiller_audio = AudioStreamPlayer3D.new()
	tiller_audio.stream = preload("res://audio/wood_chipper_cutting.wav").duplicate()
	var cutting := tiller_audio.stream as AudioStreamWAV
	cutting.loop_mode = AudioStreamWAV.LOOP_FORWARD
	tiller_audio.pitch_scale = .65
	tiller_audio.volume_db = -21
	machine.add_child(tiller_audio)
	set_tools(false,false)

func set_tools(blade_active: bool, tiller_active: bool) -> void:
	blade_down = blade_active
	tiller_down = tiller_active
	if is_instance_valid(blade): blade.rotation.x = -.20 if blade_down else .08
	if is_instance_valid(tiller): tiller.rotation.x = .20 if tiller_down else -.08

func toggle_blade() -> void: set_tools(not blade_down,tiller_down)
func toggle_tiller() -> void: set_tools(blade_down,not tiller_down)

func can_board() -> bool:
	return not driving and is_instance_valid(machine) and city.walker.visible and not city.scooter.visible \
		and city.walker.global_position.distance_to(boarding.global_position) < 1.8

func board() -> bool:
	if not can_board(): return false
	driving = true
	speed = 0
	turn = 0
	operator.show()
	engine_audio.play()
	city.walker.hide()
	city.walking_velocity = Vector3.ZERO
	city._release_mouse_pedals()
	city._require_centered_sticks()
	city.release_pedal_keys = city._keyboard_pedal_pressed()
	city.phone.receive(TITLE)
	return true

func leave(recovery := false) -> bool:
	if not driving or (absf(speed) > .2 and not recovery): return false
	var landing := Vector3.INF
	for offset in [Vector3(-3,0,-1),Vector3(3,0,-1),Vector3(-3,0,2)]:
		var point := machine.to_global(offset)
		point.y = city._foot_height(point.x,point.z)
		if city._on_foot_clear(point): landing = point; break
	if not landing.is_finite() and recovery:
		var point := to_global(Vector3(-15,0,9))
		point.y = city._foot_height(point.x,point.z)
		if city._on_foot_clear(point): landing = point
	if not landing.is_finite(): return false
	driving = false
	cab_view = false
	speed = 0
	operator.hide()
	engine_audio.stop()
	tiller_audio.stop()
	city.walker.global_position = landing
	city.walker.show()
	city.walking_velocity = Vector3.ZERO
	city._release_mouse_pedals()
	city._require_centered_sticks()
	return true

func driver_eye() -> Vector3:
	return machine.to_local(operator.global_position)+Vector3(0,.55,-.10)

func pose_allowed(pose: Transform3D) -> bool:
	var footprint := pose * HULL
	if footprint.position.x < -16.8 or footprint.end.x > 16.8 or footprint.position.z < -10.8 or footprint.end.z > 10.8: return false
	var bounds: AABB = (global_transform * pose) * HULL
	for index in nearby_bounds:
		if bounds.intersects(city.building_bounds[index]): return false
	return true

func _edge(side: float) -> Vector2:
	var point := to_local(machine.to_global(Vector3(side,0,3.45)))
	return Vector2(point.x,point.z)

func advance(keys: Vector2, delta: float) -> void:
	if not driving or not is_finite(delta) or delta <= 0: return
	var available: bool = city._forklift_controls_available()
	var q := available and Input.is_key_pressed(KEY_Q)
	var e := available and Input.is_key_pressed(KEY_E)
	if q and not key_q: toggle_blade()
	if e and not key_e: toggle_tiller()
	key_q = q
	key_e = e
	var input := keys.clamp(Vector2(-1,-1),Vector2.ONE) if available else Vector2.ZERO
	speed = move_toward(speed,-input.y*3.0,delta*3.5)
	turn = move_toward(turn,input.x,delta*1.8)
	var left := (speed+turn*1.5)*delta
	var right := (speed-turn*1.5)*delta
	var steps := maxi(1,ceili(maxf(absf(left),absf(right))/.10))
	var actual_left := 0.0
	var actual_right := 0.0
	for step in steps:
		var l := left/steps
		var r := right/steps
		var travel := (l+r)*.5
		var pose := machine.transform
		pose.basis = Basis(Vector3.UP,machine.rotation.y+(r-l)/3.0)
		pose.origin += -pose.basis.z*travel
		if not pose_allowed(pose): speed = 0; break
		var a := Vector2.ZERO
		var b := Vector2.ZERO
		if tiller_down and travel > 0:
			a = _edge(-1.85)
			b = _edge(1.85)
		machine.transform = pose
		actual_left += l
		actual_right += r
		if tiller_down and travel > 0: coverage.stamp(a,b,_edge(-1.85),_edge(1.85))
	left_distance += actual_left
	right_distance += actual_right
	if actual_left != 0 or actual_right != 0:
		Model.pose_tracks(tracks,left_distance,right_distance)
		for index in wheels.size():
			var distance := actual_left if index < 5 else actual_right
			wheels[index].rotate_object_local(Vector3.RIGHT,-distance/float(wheels[index].get_meta("radius",.48)))
		rotor.rotate_object_local(Vector3.RIGHT,(actual_left+actual_right)*4)
		city.replace_building_bound(machine_bound,machine.global_transform * HULL)
	_pose_controls()
	if tiller_down and speed > .1:
		if not tiller_audio.playing: tiller_audio.play()
	else: tiller_audio.stop()
	if uploaded != coverage.revision:
		mask.update(coverage.image())
		uploaded = coverage.revision
	if coverage.fraction() >= Coverage.GOAL and not completed:
		completed = true
		city._reward_delivery(30)
		city.phone.record_delivery(RECEIPT,VEHICLE)
		city.phone.receive(RECEIPT)
		city._save_checkpoint()
		city._refresh_ui()

func _pose_controls() -> void:
	var pose := Vector2(speed,turn)
	if pose == posed_control: return
	posed_control = pose
	for index in controls.size():
		controls[index].rotation.x = (speed + (turn if index == 0 else -turn)) * .10
	for arm: Node3D in operator.get_meta("arms"):
		var side := machine.to_local(arm.global_position).x
		var control := controls[0] if side < 0 else controls[1]
		var grip: Node3D = control.get_meta("grip_target")
		city._fit_driver_arm(arm,grip.global_position,Vector3.UP*.060)

func hint() -> String:
	if completed: return tr(RECEIPT)
	var controls := tr("LB Blade · A Tiller") if city._shows_controller_hints() else tr("Q Blade · E Tiller")
	return tr(TITLE)+" %d%% · " % floori(coverage.fraction()*100)+controls

func checkpoint() -> Dictionary:
	return {"version":1,"position":machine.position,"heading":machine.rotation.y,"coverage":coverage.checkpoint(),
		"driving":driving,"cab_view":cab_view,"blade":blade_down,"tiller":tiller_down}

func reset() -> void:
	if driving and not leave(true): return
	machine.transform = Transform3D(Basis.IDENTITY,HOME)
	coverage = Coverage.new()
	completed = false
	speed = 0
	turn = 0
	left_distance = 0
	right_distance = 0
	posed_control = Vector2(INF,INF)
	_pose_controls()
	key_q = false
	key_e = false
	Model.pose_tracks(tracks,0,0)
	set_tools(false,false)
	mask.update(coverage.image())
	uploaded = coverage.revision
	city.replace_building_bound(machine_bound,machine.global_transform * HULL)

func restore(saved: Variant, resume_driver := true) -> bool:
	if saved == null: reset(); return false
	if not saved is Dictionary or saved.get("version") != 1: return false
	if not saved.get("position") is Vector3 or not saved.position.is_finite(): return false
	if not saved.get("heading") is float or not is_finite(saved.heading): return false
	for flag in ["driving","cab_view","blade","tiller"]:
		if not saved.get(flag) is bool: return false
	var checked := Coverage.new()
	if not checked.restore(saved.get("coverage")): return false
	var pose := Transform3D(Basis(Vector3.UP,saved.heading),saved.position)
	if not pose_allowed(pose): return false
	reset()
	machine.transform = pose
	coverage = checked
	completed = coverage.fraction() >= Coverage.GOAL
	set_tools(saved.blade,saved.tiller)
	mask.update(coverage.image())
	uploaded = coverage.revision
	city.replace_building_bound(machine_bound,machine.global_transform * HULL)
	if resume_driver and saved.driving and city.walker.visible and not city.scooter.visible:
		driving = true
		cab_view = saved.cab_view
		operator.show()
		engine_audio.play()
		city.walker.hide()
	return true
