extends Node3D
## An untimed horn hunt followed by a procession on the tram's existing road lanes.

const TITLE := "Evening parade"
const SEARCH := "Honk at the three marked tram stops."
const READY := "All three stops heard you! Choose the lead vehicle in the phone."
const FIRE := "Lead with the fire engine"
const ICE := "Lead with the ice cream van"
const STOP := "End the parade"
const DONE := "The evening parade is over. Thanks for joining!"
const STATIONS := [0, 1, 2]
const HORN_RADIUS := 13.0
const PARADE_LENGTH := 100.0
const COLORS := [Color("#ffb03d"), Color("#ff64ae"), Color("#69eec8"), Color("#8ab8ff")]

var hunting := false
var heard: Array[int] = []
var signs: Array[Label3D] = []
var cars: Array[Dictionary] = []
var arms: Array[Dictionary] = []
var dancers: Array[Dictionary] = []
var beams: Array[SpotLight3D] = []
var lamps: Array[StandardMaterial3D] = []
var previous_offset := 0.0
var distance := 0.0
var phase := 0.0
var previous_ear: Node3D
var ear_pose: Transform3D

func playing() -> bool:
	return not cars.is_empty()

func begin(city: Node3D) -> void:
	hunting = true
	refresh_signs(city)
	city.phone.receive("Honk at Västra torget, Lindparken and Verkstadstorget.")

func honk(city: Node3D, at: Vector3) -> void:
	if not hunting or heard.size() == STATIONS.size():
		return
	for index: int in STATIONS:
		if index in heard:
			continue
		var station: Vector2 = city.tram.STATION_CENTRES[index]
		if Vector2(at.x, at.z).distance_to(station) <= HORN_RADIUS:
			heard.append(index)
			refresh_signs(city)
			if heard.size() == STATIONS.size():
				city.phone.receive(READY)
			city._refresh_dispatch()
			city._refresh_status()
			return

func refresh_signs(city: Node3D) -> void:
	if signs.is_empty():
		for index: int in STATIONS:
			var station: Vector2 = city.tram.STATION_CENTRES[index]
			var label := Label3D.new()
			label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
			label.font_size = 60
			label.pixel_size = .012
			label.outline_size = 12
			label.modulate = Color("#ffce77")
			label.position = Vector3(station.x, 3.7, station.y)
			label.visibility_range_end = 145.0
			add_child(label)
			signs.append(label)
	for index in signs.size():
		signs[index].text = city.tr("Honk here") + " · " + city.tr(city.tram.STATION_NAMES[STATIONS[index]])
		signs[index].visible = hunting and not playing() and STATIONS[index] not in heard

func start(city: Node3D, lead: int) -> bool:
	if not hunting or heard.size() != STATIONS.size() or playing():
		return false
	var tram: Node3D = city.tram
	var length: float = tram.street_axis.get_baked_length()
	var preferred: float = tram.street_axis.get_closest_offset(Vector3(-213, 0, tram.SOUTH))
	var occupied: Array[AABB] = tram.car_bounds()
	occupied.append_array(tram._street_users(city._visible_parked_bounds()))
	for traffic: Dictionary in city.traffic_data:
		occupied.append(city._traffic_bounds(traffic))
	var start_offset := -1.0
	for attempt in 30:
		var candidate := fposmod(preferred + attempt * 19.0, length)
		var room := true
		for index in 3:
			var pose: Transform3D = tram._carriageway_pose(candidate - 11.0 * index, 1)
			var body := pose * AABB(Vector3(-1.3, -.35, -4.4), Vector3(2.6, 4.5, 8.8))
			if occupied.any(func(other: AABB) -> bool: return other.intersects(body)):
				room = false
				break
		if room:
			start_offset = candidate
			break
	if start_offset < 0:
		return false
	var other: int = city.ICE_CREAM if lead == 2 else 2
	var scenes: Array[String] = [city.VEHICLE_SCENES_ALL[lead], city.VEHICLE_SCENES_ALL[other],
		"res://vehicles/traffic_suv_blue.glb"]
	var first_beam: int = city.traffic_headlights.size()
	var first_lens: int = city.traffic_running_lenses.size()
	for index in scenes.size():
		var offset := fposmod(start_offset - index * 11.0, length)
		var pose: Transform3D = tram._carriageway_pose(offset, 1)
		var actor: Node3D = city._spawn_traffic(scenes[index], pose.origin.x, pose.origin.z, 1, 5.4)
		actor.name = "Parade vehicle %d" % (index + 1)
		actor.transform = pose
		var entry: Dictionary = city.traffic_data.pop_back()
		entry.offset = offset
		entry.speed = 0.0
		tram.road_cars.append(entry)
		cars.append(entry)
		_decorate(city, actor, entry.model, index)
	for index in range(first_beam, city.traffic_headlights.size()):
		beams.append(city.traffic_headlights[index])
	for index in range(first_lens, city.traffic_running_lenses.size()):
		lamps.append(city.traffic_running_lenses[index])
	for car: Node3D in tram.sections + tram.return_sections:
		for group: Node3D in car.find_children("SeatedPassengers", "Node3D", true, false):
			for passenger: Node3D in group.get_children():
				dancers.append({"node": passenger, "rest": passenger.rotation})
				var limbs: Array = passenger.get_meta("arms", [])
				for index in limbs.size():
					var arm: Node3D = limbs[index]
					arms.append({"node": arm, "rest": arm.rotation, "side": index * 2 - 1})
	distance = 0.0
	phase = 0.0
	previous_offset = start_offset
	# The tracking camera is about 13 m from the lead vehicle.
	city.vehicle_audio.prepare_traffic_motors(cars)
	for entry in cars:
		entry.motor_player.unit_size = 13.0
	previous_ear = city.listener.get_parent_node_3d()
	ear_pose = city.listener.transform
	city.listener.reparent(city.camera, false)
	city.listener.transform = Transform3D.IDENTITY
	city.listener.make_current()
	refresh_signs(city)
	return true

func _decorate(city: Node3D, actor: Node3D, model: Node3D, palette_offset: int) -> void:
	var bounds: AABB = city._model_bounds(actor, model)
	var bulb := SphereMesh.new()
	bulb.radius = .077
	bulb.height = .154
	bulb.radial_segments = 12
	bulb.rings = 6
	var materials: Array[StandardMaterial3D] = []
	for color: Color in COLORS:
		var material := StandardMaterial3D.new()
		material.albedo_color = color
		material.emission_enabled = true
		material.emission = color
		material.emission_energy_multiplier = 2.4
		materials.append(material)
	var height := lerpf(bounds.position.y, bounds.end.y, .62)
	for side in [-1, 1]:
		var edge := bounds.position.x + .08 if side < 0 else bounds.end.x - .08
		var previous := Vector3.ZERO
		for index in 15:
			var light := MeshInstance3D.new()
			light.name = "Parade garland bulb %d %d" % [side, index]
			light.mesh = bulb
			light.material_override = materials[(palette_offset + index) % materials.size()]
			light.position = Vector3(edge, height - .21 * sin(PI * (index % 7) / 7.0),
				lerpf(bounds.position.z, bounds.end.z, lerpf(.17, .88, index / 14.0)))
			actor.add_child(light)
			if index > 0:
				var midpoint := (previous + light.position) * .5
				var cable: MeshInstance3D = city._make_box("Garland cord",
					Vector3(.024, .024, previous.distance_to(light.position)), midpoint,
					Color("#283330"), false, actor)
				cable.look_at(actor.to_global(light.position))
			previous = light.position
		var glow := OmniLight3D.new()
		glow.light_color = COLORS[(palette_offset + (side + 1)) % COLORS.size()]
		glow.light_energy = .95
		glow.omni_range = 5.0
		glow.position = Vector3(edge, height, 0)
		actor.add_child(glow)

func advance(city: Node3D, delta: float) -> void:
	if not playing():
		return
	phase += delta
	var offset := float(cars[0].offset)
	var length: float = city.tram.street_axis.get_baked_length()
	distance += fposmod(offset - previous_offset, length)
	previous_offset = offset
	for index in dancers.size():
		var dancer := dancers[index]
		var rider: Node3D = dancer.node
		rider.rotation.z = dancer.rest.z + .05 * sin(phase * 5.0 + index)
	for index in arms.size():
		var item := arms[index]
		var arm: Node3D = item.node
		var rest: Vector3 = item.rest
		arm.rotation = rest + Vector3(.35 + .34 * sin(phase * 5.0 + index / 2.0), 0, .13 * item.side)
	if distance >= PARADE_LENGTH:
		finish(city)

func frame_camera(camera: Camera3D) -> void:
	var lead: Node3D = cars[0].actor
	# The road lane is six metres from the rail axis. Keep the camera over
	# that corridor so walls and trees along the outer sidewalk stay behind it.
	camera.global_position = lead.to_global(Vector3(-6.0, 5.5, -10.0))
	camera.look_at(lead.to_global(Vector3(.0, 1.2, 4.0)))

func finish(city: Node3D) -> void:
	cleanup(city)
	city._update_daylight(0.0)
	city.phone.receive(DONE)
	city.message = city.tr(DONE)
	city.message_timer = 5.0
	city._refresh_ui()

func cleanup(city: Node3D) -> void:
	if is_instance_valid(previous_ear) and city.listener.get_parent() == city.camera:
		city.listener.reparent(previous_ear, false)
		city.listener.transform = ear_pose
		city.listener.make_current()
	previous_ear = null
	for item in arms:
		item.node.rotation = item.rest
	arms.clear()
	for dancer in dancers:
		dancer.node.rotation = dancer.rest
	dancers.clear()
	for car in cars:
		city.tram.road_cars.erase(car)
		car.actor.hide()
		car.actor.queue_free()
	cars.clear()
	for beam in beams:
		city.traffic_headlights.erase(beam)
	beams.clear()
	for lamp in lamps:
		city.traffic_running_lenses.erase(lamp)
	lamps.clear()

func reset(city: Node3D) -> void:
	cleanup(city)
	hunting = false
	heard.clear()
	for sign_label in signs:
		sign_label.hide()
