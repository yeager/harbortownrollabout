extends RefCounted
## Site activities have stable string IDs, separate from the 66 road vehicles.
## Append entries here; never append site actors to the road-vehicle arrays.
var fresh_excavator_start := false

const ENTRIES := [
	{"id":"combine", "name":"Combine harvester", "thumbnail":"res://vehicles/menu_sites/combine.png", "start":"_start_combine"},
	{"id":"mobile_crane", "name":"Mobile crane", "thumbnail":"res://vehicles/menu_sites/mobile_crane.png", "start":"_start_crane"},
	{"id":"warehouse_forklift", "name":"Warehouse forklift", "thumbnail":"res://vehicles/menu_sites/warehouse_forklift.png", "start":"_start_forklift"},
	{"id":"ice_resurfacer", "name":"Ice resurfacer", "thumbnail":"res://vehicles/menu_sites/ice_resurfacer.png", "start":"_start_rink"},
	{"id":"road_grader", "name":"Road grader", "thumbnail":"res://vehicles/menu_sites/road_grader.png", "start":"_start_grader"},
	{"id":"telescopic_handler", "name":"Telescopic handler", "thumbnail":"res://vehicles/menu_sites/telescopic_handler.png", "start":"_start_handler"},
	{"id":"forestry_harvester", "name":"Forestry harvester", "thumbnail":"res://vehicles/menu_sites/forestry_harvester.png", "start":"_start_forestry"},
	{"id":"round_baler", "name":"Tractor with round baler", "thumbnail":"res://vehicles/menu_sites/round_baler.png", "start":"_start_baler"},
	{"id":"tree_spade", "name":"Tree spade truck", "thumbnail":"res://vehicles/menu_sites/tree_spade.png", "start":"_start_tree_spade"},
	{"id":"watering_tanker", "name":"Watering tanker truck", "thumbnail":"res://vehicles/menu_sites/watering_tanker.png", "start":"_start_tanker"},
	{"id":"wood_chipper", "name":"Mobile wood chipper", "thumbnail":"res://vehicles/menu_sites/wood_chipper.png", "start":"_start_wood_chipper"},
	{"id":"snow_groomer", "name":"Snow groomer", "thumbnail":"res://vehicles/menu_sites/snow_groomer.png", "start":"_start_snow_groomer"},
	{"id":"road_rail", "name":"Road-rail maintenance truck", "thumbnail":"res://vehicles/menu_sites/road_rail.png", "start":"_start_road_rail"},
	{"id":"track_tamper", "name":"Track tamping machine", "thumbnail":"res://vehicles/menu_sites/track_tamper.png", "start":"_start_track_tamper"},
	{"id":"amphibious_rescue", "name":"Amphibious rescue vehicle", "thumbnail":"res://vehicles/menu_sites/amphibious_rescue.png", "start":"_start_amphibious_rescue"},
	{"id":"rescue_hovercraft", "name":"Rescue hovercraft", "thumbnail":"res://vehicles/menu_sites/rescue_hovercraft.png", "start":"_start_rescue_hovercraft"},
]

const WORK_VEHICLE_SITE_IDS := ["tree_spade", "watering_tanker", "wood_chipper", "road_rail"]

static func gallery_category(key: String) -> String:
	return "Work vehicles" if key in WORK_VEHICLE_SITE_IDS else "Specialist machines"

func select_excavator(game) -> void:
	if game.mode != "menu": return
	game._select_gallery_activity(0)
	game._mark_selected_vehicle(game.LEGACY_ROAD_COUNT)
	game.start_in_excavator = true
	fresh_excavator_start = true
	game._refresh_ui()

func prepare_excavator(game) -> void:
	if not fresh_excavator_start: return
	fresh_excavator_start = false
	var home: Dictionary = game.excavator.get_meta("workplace_home")
	game.excavator.transform = home.pose
	game.cab_turntable.rotation.y = home.slew
	game.boom_joint.rotation.x = home.arm.x
	game.stick_joint.rotation.x = home.arm.y
	game.bucket_joint.rotation.x = home.arm.z
	game._update_stick_hoses()
	for lift in game.boom_lifts: lift.update_pose()
	game.stick_cylinder.update_pose()
	game.bucket_cylinder.update_pose()
	game.replace_building_bound(game.excavator_wall,game._crawler_bounds())

func entry(key: String) -> Dictionary:
	for item in ENTRIES:
		if item.id == key: return item
	return {}

func active(game) -> String:
	if game.rescue_hovercraft_job.driving: return "rescue_hovercraft"
	if game.amphibious_rescue_job.driving: return "amphibious_rescue"
	if game.track_tamper_job.driving: return "track_tamper"
	if game.road_rail_job.driving: return "road_rail"
	if game.snow_groomer_job.driving: return "snow_groomer"
	if game.wood_chipper_job.driving: return "wood_chipper"
	if game.tanker_job.driving: return "watering_tanker"
	if game.tree_spade_job.driving: return "tree_spade"
	if game.baler_job.driving: return "round_baler"
	if game.forestry_harvester_job.driving: return "forestry_harvester"
	if game.telehandler_job.driving: return "telescopic_handler"
	if game.road_grader_job.driving: return "road_grader"
	if game.hockey_rink.driving: return "ice_resurfacer"
	if game.harvest_landmark.driving: return "combine"
	if game.mobile_crane.working: return "mobile_crane"
	if game.warehouse.forklift_job: return "warehouse_forklift"
	return ""

func select(game, key: String) -> void:
	if game.mode != "menu" or entry(key).is_empty(): return
	game._select_gallery_activity(0)
	game.selected_activity = key
	game.start_in_excavator = false
	game._mark_selected_vehicle(game.LEGACY_ROAD_COUNT+game.EXTRA_GALLERY_NAMES.size()+index(key))
	game._refresh_ui()

func index(key: String) -> int:
	for number in ENTRIES.size():
		if ENTRIES[number].id == key: return number
	return -1

func start(game, key: String) -> bool:
	var item := entry(key)
	if item.is_empty(): return false
	# The selected road vehicle remains in its own parking bay. It is not a
	# proxy for the site machine and must never appear on an avenue first.
	game.parked_cars[game.vehicle_index].show()
	game.ambulance.hide()
	game.walker.show()
	game.walking_velocity = Vector3.ZERO
	game.free_drive = true
	game._release_mouse_pedals()
	game._require_centered_sticks()
	var started: bool = call(item.start, game)
	game._sync_machine_listener()
	return started

func _start_combine(game) -> bool:
	var farm = game.harvest_landmark
	game.walker.global_position = farm.combine.to_global(farm.CAB_LADDER_FOOT)
	game.walker.position.y = game._foot_height(game.walker.position.x,game.walker.position.z)
	farm.board()
	return farm.driving

func _start_crane(game) -> bool:
	var crane = game.mobile_crane
	game.walker.global_position = crane.to_global(crane.CONSOLE)
	crane.action()
	return crane.working

func _start_forklift(game) -> bool:
	var warehouse = game.warehouse
	game.walker.global_position = warehouse.to_global(warehouse.JOB_CONSOLE)
	# A live delivery keeps its reservation. Waiting happens at the real
	# console, rather than teleporting the delivery truck back into the yard.
	warehouse.job_action()
	return warehouse.forklift_job

func _start_rink(game) -> bool:
	var rink = game.hockey_rink
	game.walker.global_position = rink.machine.find_child("Boarding point", true, false).global_position
	return rink.board()

func _start_grader(game) -> bool:
	var grader = game.road_grader_job
	game.walker.global_position = grader.boarding.global_position
	return grader.board()

func _start_rescue_hovercraft(game) -> bool:
	var job = game.rescue_hovercraft_job
	game.walker.global_position = job.boarding.global_position
	return job.board()

func _start_amphibious_rescue(game) -> bool:
	var job = game.amphibious_rescue_job
	game.walker.global_position = job.boarding.global_position
	return job.board()

func _start_track_tamper(game) -> bool:
	var job = game.track_tamper_job
	game.walker.global_position = job.boarding.global_position
	return job.board()

func _start_road_rail(game) -> bool:
	var job = game.road_rail_job
	game.walker.global_position = job.boarding.global_position
	return job.board()

func _start_snow_groomer(game) -> bool:
	var job = game.snow_groomer_job
	game.walker.global_position = job.boarding.global_position
	return job.board()

func _start_wood_chipper(game) -> bool:
	var job = game.wood_chipper_job
	game.walker.global_position = job.boarding.global_position
	return job.board()

func _start_tanker(game) -> bool:
	var job = game.tanker_job
	game.walker.global_position = job.boarding.global_position
	return job.board()

func _start_tree_spade(game) -> bool:
	var job = game.tree_spade_job
	game.walker.global_position = job.boarding.global_position
	return job.board()

func _start_baler(game) -> bool:
	var job = game.baler_job
	game.walker.global_position = job.boarding.global_position
	return job.board()

func _start_forestry(game) -> bool:
	var job = game.forestry_harvester_job
	game.walker.global_position = job.boarding.global_position
	return job.board()

func _start_handler(game) -> bool:
	var handler = game.telehandler_job
	game.walker.global_position = handler.boarding.global_position
	return handler.board()

func leave(game) -> void:
	if game.rescue_hovercraft_job.driving: game.rescue_hovercraft_job.leave(true)
	if game.amphibious_rescue_job.driving: game.amphibious_rescue_job.leave(true)
	if game.track_tamper_job.driving: game.track_tamper_job.leave(true)
	if game.road_rail_job.driving: game.road_rail_job.leave(true)
	if game.snow_groomer_job.driving: game.snow_groomer_job.leave(true)
	if game.wood_chipper_job.driving: game.wood_chipper_job.leave(true)
	if game.tanker_job.driving: game.tanker_job.leave(true)
	if game.tree_spade_job.driving: game.tree_spade_job.leave(true)
	if game.baler_job.driving: game.baler_job.leave(true)
	if game.forestry_harvester_job.driving: game.forestry_harvester_job.leave(true)
	if game.telehandler_job.driving: game.telehandler_job.leave(true)
	if game.road_grader_job.driving: game.road_grader_job.leave(true)
	if game.hockey_rink.driving: game.hockey_rink.leave(true)
	if game.harvest_landmark.driving: game.harvest_landmark.leave(true)
	if game.mobile_crane.working: game.mobile_crane.leave()
	if game.warehouse.forklift_job: game.warehouse.leave_forklift_job()

func checkpoint(game) -> Dictionary:
	var key := active(game)
	if key.is_empty(): return {}
	var saved := {"version":1,"id":key}
	if key == "mobile_crane":
		saved["swing"] = game.mobile_crane.swing
		saved["height"] = game.mobile_crane.hook_height
		saved["attached"] = game.mobile_crane.attached
		saved["cab_view"] = game.mobile_crane.cab_view
	return saved

func checkpoint_entry(saved: Variant) -> Dictionary:
	if not saved is Dictionary or not saved.get("version") is int or saved.version != 1 or not saved.get("id") is String: return {}
	return entry(saved.id)

func restore(game, saved: Variant) -> void:
	var item := checkpoint_entry(saved)
	if item.is_empty(): return
	var key: String = item.id
	if key == "mobile_crane":
		for field in ["swing","height"]:
			if not saved.get(field) is float and not saved.get(field) is int: return
			if not is_finite(float(saved[field])): return
		if not saved.get("attached") is bool or not saved.get("cab_view") is bool: return
		if absf(float(saved.swing)) > 1.13 or float(saved.height) < game.mobile_crane.CRADLE_HEIGHT or float(saved.height) > 6.6: return
		if game.mobile_crane.delivered or (saved.attached and float(saved.height)<2.5 and absf(absf(float(saved.swing))-.96)>.055): return
		game.walker.show()
		game.ambulance.hide()
		game.walker.global_position = game.mobile_crane.to_global(game.mobile_crane.CONSOLE)
		game.mobile_crane.working = true
		game.mobile_crane.swing = float(saved.swing)
		game.mobile_crane.hook_height = float(saved.height)
		game.mobile_crane.attached = saved.attached
		game.mobile_crane.cab_view = saved.cab_view
		game.mobile_crane._pose()
	if active(game) == key:
		game.selected_activity = key
		game._mark_selected_vehicle(game.LEGACY_ROAD_COUNT+game.EXTRA_GALLERY_NAMES.size()+index(key))
		game._sync_machine_listener()
