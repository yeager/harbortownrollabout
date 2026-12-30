extends RefCounted
## Fictional tuning values: sound character, not manufacturer specifications.
const MASS := preload("res://vehicles/mass.gd")
const GroundWork := preload("res://environment/ground_work.gd")
const GROUPS := {
	"electric": ["golf_cart","electric_sedan","teslo_sybertrak","shopping_trike","scooter","warehouse_forklift"],
	"sport": ["porsje_917","aventaro","porsje_911_turbo86","track_coupe","rally_coupe","gullwing"],
	"small": ["motocross","trail_buggy","tuk_tuk","harly","classic_moped","police_motorcycle","viarello_huntsman","ride_on_mower","snowmobile"],
	"tractor": ["farm_tractor","combine"],
	"van": ["ambulance","sprintera_kebab","chevray_g20","food_truck_road","ice_cream_van","adrio_matrex","airstrim"],
	"machine": ["articulated_dumper","wheel_loader","bulldozer","asphalt_paver","road_roller","tandem_roller","merloo_p256","street_sweeper","work_vehicle_yard","road_mill","snow_blower"],
}
const ENGINES := {"electric":"electric_drive","sport":"track_coupe_engine","small":"moped_engine","tractor":"tractor_diesel","van":"service_van_diesel","machine":"loader_diesel","truck":"hooklift_truck_recorded_engine","car":"suv_engine"}
const POWER := {"electric":220.0,"sport":320.0,"small":18.0,"tractor":90.0,"van":120.0,"machine":170.0,"truck":350.0,"car":115.0}
const HORNS := {"electric":"electric_sedan","sport":"track_coupe","small":"moped","tractor":"tractor","van":"van","machine":"work_machine","truck":"heavy_truck","car":"suv"}
# Measured source RMS: combustion loops target -17 dBFS, electric -24 dBFS.
const ENGINE_GAIN_DB := {"porsje_917_recorded_engine":5.0,"suv_engine":-.9,"loader_diesel":-2.4,"tractor_diesel":-.1,"electric_drive":14.8,"track_coupe_engine":-3.2,"moped_engine":4.7,"monster_recorded_engine":-4.9}
const MODEL_HORNS := {
	"performance_4x4": "performance_4x4",
	"motocross": "motocross",
	"trail_buggy": "trail_buggy",
	"muscle_coupe": "muscle_coupe",
	"classic_pickup": "classic_pickup",
	"trail_suv": "trail_suv",
	"grand_tourer": "grand_tourer",
	"stainless_coupe": "stainless_coupe",
	"golf_cart": "golf_cart",
	"fait_pinna": "fait_pinna",
	"renaud_tindra": "renaud_tindra",
	"toya_ylva": "toya_ylva",
	"voksmark_glimt": "voksmark_glimt",
	"pejo_tour": "pejo_tour",
	"skova_otta": "skova_otta",
	"volva_sal": "volva_sal",
	"nissla_juni": "nissla_juni",
	"dassa_dunge": "dassa_dunge",
	"citron_brygga": "citron_brygga",
	"articulated_dumper": "articulated_dumper",
	"sandcat": "pickup",
	"a_traktor": "a_traktor",
	"adrio_matrex": "adrio_matrex",
	"airstrim": "adrio_matrex",
	"ambulance": "ambulance",
	"asphalt_paver": "asphalt_paver",
	"aventaro": "aventaro",
	"bargare": "recovery",
	"bentli_continentale": "luxury_car",
	"brandbil": "fire",
	"bucket_truck": "bucket_truck",
	"bulldozer": "bulldozer",
	"chevray_g20": "chevray_g20",
	"city_bus": "city_bus",
	"classic_estate": "classic_estate",
	"classic_fastback": "classic_fastback",
	"combine": "combine",
	"compact_convertible": "compact_convertible",
	"concrete_mixer": "concrete_mixer",
	"concrete_pump": "concrete_pump",
	"cyklist": "bicycle",
	"dam_pickup": "pickup",
	"family_estate": "family_estate",
	"food_truck_road": "food_truck",
	"foord_t": "vintage_car",
	"gullwing": "gullwing",
	"heavy_recovery": "heavy_recovery",
	"hooklift_truck": "hooklift_truck",
	"ice_cream_van": "icecream",
	"ladder_truck": "ladder_truck",
	"merseda_maybar": "merseda_maybar",
	"monster_truck": "monster",
	"multum": "multum",
	"peterbild_379": "peterbild_379",
	"tuk_tuk": "tuk_tuk",
	"harly": "harly",
	"police_motorcycle": "police_motorcycle",
	"doctor_suv": "doctor_suv",
	"police_suv": "police_suv",
	"polisbil": "police",
	"porsje_911_turbo86": "turbo_86",
	"porsje_917": "porsje_917",
	"raggarbil": "raggarbil",
	"rally_coupe": "rally_coupe",
	"refuse_truck": "refuse_truck",
	"ride_on_mower": "mower",
	"road_marker": "road_marker",
	"road_mill": "road_mill",
	"scooter": "scooter",
	"shopping_trike": "shopping_trike",
	"snow_blower": "snow_blower",
	"snowmobile": "snowmobile",
	"sport_sedan": "sport_sedan",
	"street_sweeper": "street_sweeper",
	"taxi": "taxi",
	"teslo_sybertrak": "electric_pickup",
	"timber_truck": "timber_truck",
	"tipper": "tipper",
	"vacuum_truck": "vacuum_truck",
	"viarello_huntsman": "atv",
	"vovlo_434": "vovlo_434",
	"warehouse_forklift": "forklift",
	"wheel_loader": "wheel_loader",
	"willis_jip": "classic_jeep",
}
const MODEL_ENGINES := {
	"performance_4x4": "performance_4x4_v8",
	"motocross": "motocross_single",
	"trail_buggy": "trail_buggy_twin",
	"muscle_coupe": "muscle_coupe_v8",
	"classic_pickup": "classic_pickup_v8",
	"trail_suv": "trail_suv_v6",
	"grand_tourer": "grand_tourer_v12",
	"stainless_coupe": "stainless_coupe_v6",
	"golf_cart": "golf_cart_drive",
	"fait_pinna": "mini_recorded_engine",
	"renaud_tindra": "mini_recorded_engine",
	"toya_ylva": "mini_recorded_engine",
	"voksmark_glimt": "sport_sedan_recorded_engine",
	"pejo_tour": "taxi_recorded_engine",
	"skova_otta": "taxi_recorded_engine",
	"volva_sal": "volvo_police_recorded_engine",
	"nissla_juni": "mini_recorded_engine",
	"dassa_dunge": "bwm_y5_recorded_engine",
	"citron_brygga": "sprintera_recorded_engine",
	"articulated_dumper": "dumper_diesel",
	"sandcat": "service_van_diesel",
	"sport_sedan": "sport_sedan_recorded_engine",
	"food_truck_road": "sprintera_recorded_engine",
	"adrio_matrex": "sprintera_recorded_engine",
	"airstrim": "sprintera_recorded_engine",
	"ice_cream_van": "ice_cream_van_recorded_engine",
	"taxi": "taxi_recorded_engine",
	"porsje_911_turbo86": "porsje_911_recorded_engine",
	"track_coupe": "track_coupe_recorded_engine",
	"bulldozer": "bulldozer_recorded_engine",
	"asphalt_paver": "crawler_excavator_diesel",
	"tandem_roller": "tandem_diesel",
	"road_mill": "crawler_excavator_diesel",
	"viarello_huntsman": "atv_recorded_engine",
	"peterbild_379": "peterbild_recorded_engine",
	"wheel_loader": "wheel_loader_recorded_engine",
	"snow_blower": "wheel_loader_recorded_engine",
	"street_sweeper": "street_sweeper_recorded_engine",
	"farm_tractor": "farm_tractor_recorded_engine",
	"tuk_tuk": "tuk_tuk_single",
	"harly": "harly_twin",
	"police_motorcycle": "police_motorcycle_engine",
	"classic_moped": "pusch_dakotta_recorded_engine",
	"city_bus": "city_bus_engine",
	"classic_estate": "volvo_241_recorded_engine",
	"a_traktor": "volvo_241_recorded_engine",
	"police_suv": "volvo_police_recorded_engine",
	"polisbil": "bmv_patrol_recorded_engine",
	"luxury_suv": "bwm_y5_recorded_engine",
	"traffic_suv_blue": "bwm_y5_recorded_engine",
	"traffic_suv_silver": "bwm_y5_recorded_engine",
	"doctor_suv": "volvo_police_recorded_engine",
	"classic_fastback": "saav_97_recorded_engine",
	"raggarbil": "raggarbil_recorded_engine",
	"chevray_g20": "chevray_g20_recorded_engine",
	"dam_pickup": "chevray_g20_recorded_engine",
	"foord_t": "foord_t_recorded_engine",
	"willis_jip": "willis_jip_recorded_engine",
	"compact_convertible": "mini_recorded_engine",
	"multum": "kadett_recorded_engine",
	"vovlo_434": "kadett_recorded_engine",
	"family_estate": "mini_recorded_engine",
	"teslo_sybertrak": "electric_pickup_drive",
	"shopping_trike": "shopping_trike_drive",
	"scooter": "scooter_drive",
	"porsje_917": "porsje_917_recorded_engine",
	"aventaro": "aventaro_recorded_engine",
	"merseda_maybar": "maybar_recorded_engine",
	"gullwing": "gullwing_recorded_engine",
	"bentli_continentale": "gullwing_recorded_engine",
	"snowmobile": "snowmobile_recorded_engine",
	"ride_on_mower": "mower_recorded_engine",
	"rally_coupe": "rally_coupe_recorded_engine",
	"monster_truck": "monster_recorded_engine",
	"heavy_recovery": "heavy_recovery_recorded_engine",
	"combine": "combine_diesel",
	"warehouse_truck": "warehouse_truck_diesel",
	"warehouse_forklift": "warehouse_forklift_electric",
}
const EXTRA_MASS := {"scooter":75.0,"warehouse_forklift":3900.0,"combine":19500.0,"warehouse_truck":7600.0,"road_roller":12000.0,"tandem_roller":3100.0}
const ROAD_VARIANTS := {37:"road_mill",38:"road_marker",39:"vacuum_truck",40:"snow_blower",41:"timber_truck",42:"concrete_pump",52:"airstrim",58:"bucket_truck"}
const MODEL_POWER_KW := {
	"performance_4x4": 430.0,
	"motocross": 36.0,
	"trail_buggy": 88.0,
	"muscle_coupe": 275.0,
	"classic_pickup": 140.0,
	"trail_suv": 195.0,
	"grand_tourer": 280.0,
	"stainless_coupe": 100.0,
	"golf_cart": 4.8,
	"articulated_dumper":350.0,
	"sandcat": 239.0,
	"porsje_917":433.0,
	"merseda_maybar":450.0,
	"scooter":1.0,
	"warehouse_forklift":35.0,
	"combine":220.0,
	"warehouse_truck":180.0,
	"road_roller":105.0,
	"tandem_roller":28.0,
	"road_mill":430.0,
	"road_marker":180.0,
	"vacuum_truck":250.0,
	"snow_blower":200.0,
	"timber_truck":370.0,
	"concrete_pump":360.0,
	"bucket_truck":220.0,
	"airstrim":120.0,
	"ambulance":150.0,
	"polisbil":150.0,
	"brandbil":260.0,
	"luxury_suv":260.0,
	"taxi":110.0,
	"bargare":150.0,
	"sport_sedan":150.0,
	"classic_estate":85.0,
	"classic_fastback":45.0,
	"electric_sedan":260.0,
	"city_bus":220.0,
	"snowmobile":80.0,
	"police_suv":190.0,
	"track_coupe":380.0,
	"ice_cream_van":75.0,
	"compact_convertible":125.0,
	"classic_moped":2.5,
	"tuk_tuk":7.5,
	"harly":100.0,
	"police_motorcycle":90.0,
	"doctor_suv":173.0,
	"monster_truck":600.0,
	"a_traktor":70.0,
	"raggarbil":140.0,
	"wheel_loader":150.0,
	"farm_tractor":90.0,
	"food_truck_road":115.0,
	"ride_on_mower":14.0,
	"refuse_truck":220.0,
	"shopping_trike":2.0,
	"dam_pickup":185.0,
	"rally_coupe":225.0,
	"multum":75.0,
	"vovlo_434":50.0,
	"family_estate":110.0,
	"fait_pinna": 57.0,
	"renaud_tindra": 61.0,
	"toya_ylva": 83.0,
	"voksmark_glimt": 98.0,
	"pejo_tour": 110.0,
	"skova_otta": 107.0,
	"volva_sal": 141.0,
	"nissla_juni": 93.0,
	"dassa_dunge": 105.0,
	"citron_brygga": 96.0,
	"tipper":310.0,
	"bulldozer":190.0,
	"gullwing":420.0,
	"asphalt_paver":160.0,
	"concrete_mixer":260.0,
	"ladder_truck":350.0,
	"street_sweeper":70.0,
	"foord_t":15.0,
	"aventaro":515.0,
	"porsje_911_turbo86":221.0,
	"willis_jip":45.0,
	"bentli_continentale":467.0,
	"adrio_matrex":120.0,
	"viarello_huntsman":18.0,
	"peterbild_379":425.0,
	"chevray_g20":150.0,
	"teslo_sybertrak":300.0,
	"heavy_recovery":410.0,
	"hooklift_truck":338.0,
	"container_truck_model":338.0,
	"traffic_suv_blue":190.0,
	"traffic_suv_silver":190.0,
}
var streams := {}

var road_profile_id := -1
var road_profile: Dictionary
var tipper_lift: AudioStreamPlayer3D
var tipper_gravel: AudioStreamPlayer3D
var recovery_tool: AudioStreamPlayer3D
var recovery_contact: AudioStreamPlayer3D
var recovery_contact_owner := -1
var aerial_lift: AudioStreamPlayer3D
var bus_doors: Array[AudioStreamPlayer3D] = []
var bus_ramp: AudioStreamPlayer3D
var ramp_deployed := false
var passenger_step: AudioStreamPlayer3D
var last_bus_step := -1
const BUS_STEPS := [
	preload("res://audio/shoe_pavement_2.wav"),
	preload("res://audio/shoe_indoor_3.wav"),
	preload("res://audio/shoe_indoor_1.wav"),
]
var bus_bell: AudioStreamPlayer
var hook_arm: AudioStreamPlayer3D
var hook_contact: AudioStreamPlayer3D
var wiper_slide: AudioStreamPlayer
var wiper_flex: AudioStreamPlayer
var wiper_vehicle := -1
var wiper_return := false
var fork_lift: AudioStreamPlayer3D
var pallet_contact: AudioStreamPlayer3D
var fork_height := 0.0
var fork_active := false
var combine_header: AudioStreamPlayer3D
var grain_delivery: AudioStreamPlayer3D
var fire_hose: AudioStreamPlayer3D
var vacuum_cycle: AudioStreamPlayer3D
var brush_audio: AudioStreamPlayer3D
var patrol_brush_audio: AudioStreamPlayer3D
var leaf_rustle: AudioStreamPlayer3D
var paver_feed: AudioStreamPlayer3D
var asphalt_cut: AudioStreamPlayer3D
var stripe_spray: AudioStreamPlayer3D
var mower_cut: AudioStreamPlayer3D
var mowing_left := 0.0
var mowing_contact_pending := false
const DECK_CENTER := Vector3(0, 0, -1.04)
var plough: AudioStreamPlayer3D
var plough_vehicle := -1
var plough_left := 0.0
var plough_contact_pending := false
var snow_discharge: AudioStreamPlayer3D
var road_brake: AudioStreamPlayer
var rider_wind: AudioStreamPlayer
var road_roll: AudioStreamPlayer
var rail_contact: AudioStreamPlayer
var crossing_centers: Array[Vector3] = []
var rail_positions := {}
var hitch_sound: AudioStreamPlayer3D
var hitch_id := 0
var hitch_angle := 0.0
var trial_signal: AudioStreamPlayer
var suspension: AudioStreamPlayer
var service_tool: AudioStreamPlayer3D
var wash_sources: Array[AudioStreamPlayer3D] = []
var washing_vehicle := -1
var charger: AudioStreamPlayer3D
var disconnect_click: AudioStreamPlayer3D
const REVERSE_DB := -9.0
var street_loss_db := 0.0
var walking_aids: Array[Dictionary] = []
var rail_cooldown := 0.0
var last_rail := INF
var grass_roll: AudioStreamPlayer
var gravel_roll: AudioStreamPlayer
var terrain_share := Vector2.ZERO
var terrain_timer := 0.0
var road_snow: AudioStreamPlayer
var road_spray: AudioStreamPlayer
var track_roll: AudioStreamPlayer
var electric_alert: AudioStreamPlayer3D
var mixer_drum: AudioStreamPlayer3D
var steering_pump: AudioStreamPlayer3D
var last_joint_angle := NAN
var boom_hydraulics: AudioStreamPlayer3D
var concrete_flow: AudioStreamPlayer3D
var boom_pose := Vector2.ZERO
var boom_trim := Vector4.ZERO
var timber_pump: AudioStreamPlayer3D
var timber_contact: AudioStreamPlayer3D
var timber_pose := Vector4.ZERO
var timber_active := false
var timber_holding := false
var cab_door: AudioStreamPlayer
var cab_vehicle_id := -1
var ev_power: AudioStreamPlayer
var starter: AudioStreamPlayer
var shutdown: AudioStreamPlayer3D
var indicator_click: AudioStreamPlayer
var beam_stalk: AudioStreamPlayer
var air_brake_armed := false
const AIR_BRAKE_MODELS := [
	"brandbil", "city_bus", "refuse_truck", "tipper", "concrete_mixer", "ladder_truck",
	"peterbild_379", "hooklift_truck", "heavy_recovery", "vacuum_truck", "timber_truck",
	"concrete_pump", "bucket_truck", "road_marker",
]
const TRACKED_MODELS := ["snowmobile", "bulldozer", "road_mill", "asphalt_paver"]
const TRUCK_SERVICE_BRAKE := "res://audio/truck_service_brake.wav"

func _stop_wheel_contacts(city: Node3D) -> void:
	if rail_contact and rail_contact.playing:
		rail_contact.stop()
	rail_cooldown = 0.0
	if city.street_puddles.player.playing:
		city.street_puddles.player.stop()
	city.street_puddles.cooldown = 0.0

func _sync_road_profile(city: Node3D, road_id: int) -> void:
	if road_id == road_profile_id:
		return
	_stop_road_brake()
	if road_profile_id != -1:
		_stop_wheel_contacts(city)
	road_profile = profile(city.VEHICLE_SCENES_ALL[road_id], road_id)
	road_profile_id = road_id
	terrain_timer = 0.0

func road_brake_sound(city: Node3D, braking: bool, previous_speed: float, deceleration: float) -> void:
	_sync_road_profile(city, city.vehicle_index)
	if road_profile.variant in TRACKED_MODELS:
		return
	if road_profile.variant in AIR_BRAKE_MODELS:
		if braking:
			air_brake_armed = air_brake_armed or (previous_speed > 1.8 and deceleration > .9)
			if previous_speed >= 8.0 and deceleration > 2.7:
				_brake_player(city)
				var scrub := loop(TRUCK_SERVICE_BRAKE)
				if road_brake.stream != scrub:
					road_brake.stream = scrub
				road_brake.pitch_scale = clampf(.82 + previous_speed * .013, .92, 1.19)
				road_brake.volume_db = lerpf(-27.0, -19.0, clampf((deceleration - 2.7) / 9.6, 0.0, 1.0))
				if not road_brake.playing:
					road_brake.play()
			elif is_instance_valid(road_brake) and road_brake.stream == streams.get(TRUCK_SERVICE_BRAKE):
				road_brake.stop()
		elif air_brake_armed:
			air_brake_armed = false
			_brake_player(city)
			road_brake.stream = preload("res://audio/refuse_air_brake_release.wav") \
				if road_profile.variant == "refuse_truck" else preload("res://audio/air_brake_release.wav")
			road_brake.pitch_scale = clampf(1.13 - float(road_profile.mass) / 160000.0, .85, 1.1)
			road_brake.volume_db = -10.0
			road_brake.play()
		return
	if not braking or previous_speed < .65 or deceleration <= .48:
		if is_instance_valid(road_brake) and road_brake.playing:
			road_brake.stop()
		return
	_brake_player(city)
	var disc := loop("res://audio/disc_brake.wav")
	if road_brake.stream != disc:
		road_brake.stream = disc
	road_brake.pitch_scale = clampf(lerpf(.72, 1.16, previous_speed / 24.0) * float(road_profile.base_pitch), .68, 1.35)
	road_brake.volume_db = lerpf(-24.0, -11.0, clampf(deceleration / 9.6, 0.0, 1.0))
	if not road_brake.playing:
		road_brake.play()

func _brake_player(city: Node3D) -> void:
	if not is_instance_valid(road_brake):
		road_brake = AudioStreamPlayer.new()
		road_brake.name = "Service brakes"
		road_brake.bus = &"Traffic and radio"
		city.add_child(road_brake)

func _stop_road_brake() -> void:
	air_brake_armed = false
	if is_instance_valid(road_brake):
		road_brake.stop()

var street_sweeper_profile := profile("street_sweeper")
var scooter_profile := profile("scooter")
var combine_profile := profile("combine")
var mixer_profile := profile("concrete_mixer")
var loader_profile := profile("wheel_loader")
var roller_profile := profile("road_roller")
var tandem_profile := profile("tandem_roller")
var rollers_moving := false
var milling_truck_profile := profile("tipper")
var milling_crew_moving := false
var milling_reverse: AudioStreamPlayer3D
var recovery_profile := profile("bargare")
var warehouse_truck_profile := profile("warehouse_truck")
var warehouse_forklift_profile := profile("warehouse_forklift")

static func profile(path: String, vehicle_id := -1) -> Dictionary:
	var name: String = ROAD_VARIANTS.get(vehicle_id,path.get_file().get_basename())
	var mass: float = MASS.KG.get(name,EXTRA_MASS.get(name,1600.0))
	if vehicle_id>=0: mass=MASS.for_road_vehicle(path,vehicle_id)
	var kind := "truck" if mass>=6000 else "car"
	for group: String in GROUPS:
		if name in GROUPS[group]: kind=group;break
	var horn: String = MODEL_HORNS.get(name, HORNS[kind])
	var power: float = MODEL_POWER_KW.get(name,POWER[kind])
	var pitch := clampf(pow(1600.0/mass,.075),.70,1.30)
	if name == "harly": pitch = .80
	var engine_name: String = MODEL_ENGINES.get(name,ENGINES[kind])
	return {"kind":kind,"variant":name,"mass":mass,"power_kw":power,"engine":"res://audio/"+engine_name+".wav","engine_gain_db":ENGINE_GAIN_DB.get(engine_name,0.0),"horn":"res://audio/horn_"+horn+".wav","base_pitch":pitch,"motorized":name!="cyklist"}

func loop(path: String) -> AudioStreamWAV:
	if not streams.has(path):
		var trace_load := "--log-audio-loads" in OS.get_cmdline_user_args()
		var load_started := Time.get_ticks_usec() if trace_load else 0
		var stream := preload("res://scripts/audio_loop.gd").create(load(path))
		if trace_load:
			print("Audio first load | ", path, " | ", (Time.get_ticks_usec() - load_started) / 1000.0, " ms")
		streams[path]=stream
	return streams[path]

# Fictional automatic shift points for the five-speed racing profile.
const PORSJE_917_GEAR_LIMITS_KMH := [80.0, 135.0, 190.0, 250.0, 320.0]

# Relative gear mesh pitch for older manuals and the racing gearbox.
const REVERSE_RATIOS := {
	"classic_estate": .90, "classic_fastback": 1.02, "gullwing": .96,
	"willis_jip": .82, "rally_coupe": 1.08, "porsje_911_turbo86": 1.04, "porsje_917": 1.14,
}
var reverse_gear: AudioStreamPlayer
var racing_gear := -1
var racing_shift: AudioStreamPlayer

static func _racing_gear_at(kmh: float, previous := -1) -> int:
	# Leave a small speed band between upshift and downshift.
	var gear := maxi(0, previous)
	while gear < PORSJE_917_GEAR_LIMITS_KMH.size() - 1 and kmh > PORSJE_917_GEAR_LIMITS_KMH[gear]:
		gear += 1
	while gear > 0 and kmh < PORSJE_917_GEAR_LIMITS_KMH[gear - 1] - 6.0:
		gear -= 1
	return gear

static func porsje_917_rev_fraction(speed: float, gear := -1) -> float:
	var kmh := absf(speed) * 3.6
	return minf(1.0, kmh / PORSJE_917_GEAR_LIMITS_KMH[_racing_gear_at(kmh, gear)])

func _reset_racing_gear() -> void:
	racing_gear = -1
	if racing_shift and racing_shift.playing:
		racing_shift.stop()

func _update_racing_gear(city: Node3D) -> void:
	var next := _racing_gear_at(city.speed * 3.6, racing_gear)
	if racing_gear >= 0 and next != racing_gear:
		if not racing_shift:
			racing_shift = AudioStreamPlayer.new()
			racing_shift.name = "Gear selector"
			racing_shift.bus = &"Engines"
			racing_shift.stream = preload("res://audio/racing_shift.wav")
			city.add_child(racing_shift)
		racing_shift.pitch_scale = 1.06 if next > racing_gear else .89
		racing_shift.volume_db = -9.0 if city._road_driver_view() else -14.0
		racing_shift.play()
	racing_gear = next

static func pitch(profile_data: Dictionary, speed: float, load_kg := 0.0, gear := -1) -> float:
	if profile_data.variant=="porsje_917":
		return .85+2.7*porsje_917_rev_fraction(speed, gear)
	var work := clampf(absf(speed)/maxf(5.0,sqrt(profile_data.power_kw)*1.5),0,1)
	var burden := clampf(load_kg/profile_data.mass,0,1)
	return profile_data.base_pitch*(.8+work*(.7-burden*.12))

func prepare_driver_audio(city: Node3D) -> void:
	var player: Node3D = city.ambulance
	player.set_meta("motor_player", _make_player(player))
	road_roll = _make_road_contact_player(city, "Tyre roll", "res://audio/tire_roll.wav")
	road_spray = _make_road_contact_player(city, "Tyre spray", "res://audio/tire_water_spray.wav")

func set_wash(city: Node3D, active: bool) -> void:
	if not active:
		if washing_vehicle != -1:
			for source in wash_sources:
				source.stop()
			washing_vehicle = -1
		return
	if washing_vehicle == city.vehicle_index:
		return
	if wash_sources.is_empty():
		# Use the centre nozzle of each three-jet column.
		for index in [1, 4]:
			var source := AudioStreamPlayer3D.new()
			source.bus = &"Traffic and radio"
			source.stream = loop("res://audio/car_wash.wav")
			source.unit_size = 4.0
			source.max_distance = 22.0
			source.max_db = -12.0
			source.volume_db = -15.0
			city.add_child(source)
			source.global_position = city.wash_jets[index].global_position
			wash_sources.append(source)
	washing_vehicle = city.vehicle_index
	wash_sources[0].play()
	wash_sources[1].play(1.37)

func play_service(city: Node3D, tyres: bool) -> void:
	if not service_tool:
		service_tool = AudioStreamPlayer3D.new()
		service_tool.unit_size = 6.0
		service_tool.max_distance = 26.0
		service_tool.max_db = -6.0
		service_tool.bus = &"Traffic and radio"
		city.add_child(service_tool)
	service_tool.global_position = city.ambulance.to_global(Vector3(0, 1, 0))
	if tyres and not city.player_wheels.is_empty():
		service_tool.global_position = city.player_wheels[0].global_position
	service_tool.stream = load("res://audio/impact_wrench.wav" if tyres else "res://audio/paint_gun.wav")
	service_tool.volume_db = -7.0 if tyres else -13.0
	service_tool.play()

func signal_braking_zone(city: Node3D) -> void:
	if not trial_signal:
		trial_signal = AudioStreamPlayer.new()
		trial_signal.name = "Braking zone"
		trial_signal.bus = &"Traffic and radio"
		trial_signal.stream = preload("res://audio/trial_gate.wav")
		trial_signal.volume_db = -12.0
		city.add_child(trial_signal)
	trial_signal.play()

func stop_trial_signal() -> void:
	if trial_signal and trial_signal.playing:
		trial_signal.stop()

func touchdown(city: Node3D, vertical_speed: float) -> void:
	if vertical_speed < .5 or city.paused or city.mode != "playing":
		return
	if not suspension:
		suspension = AudioStreamPlayer.new()
		suspension.name = "Suspension landing"
		suspension.bus = &"Engines"
		suspension.stream = preload("res://audio/suspension_landing.wav")
		city.add_child(suspension)
	var id: int = city.vehicle_index
	var mass: float = profile(city.VEHICLE_SCENES_ALL[id], id).mass
	var weight := smoothstep(0.0, 1.0, sqrt(mass / 12000.0))
	var force := smoothstep(.5, 4.5, vertical_speed)
	suspension.pitch_scale = 1.28 - .54 * weight
	suspension.volume_db = -24.0 + 10.0 * force + 4.0 * weight
	suspension.play()

func _engine_enabled(city: Node3D) -> bool:
	# The sound switch controls the siren on emergency vehicles.
	return city.sound_on or not city._siren_path(city.vehicle_index).is_empty()

func update(city: Node3D, delta: float) -> void:
	var playing: bool = city.mode=="playing" and not city.paused
	if cab_vehicle_id != -1 and (not playing or cab_vehicle_id != city.vehicle_index):
		_stop_cab_sounds()
	if shutdown and shutdown.playing and not _engine_enabled(city):
		shutdown.stop()
	if city.mobile_crane.working and (not playing or not city._forklift_controls_available()):
		city.mobile_crane.stop_sounds()
	if not playing:
		if leaf_rustle and leaf_rustle.playing:
			leaf_rustle.stop()
		stop_trial_signal()
	if not playing and suspension and suspension.playing:
		suspension.stop()
	if not playing and service_tool and service_tool.playing:
		service_tool.stop()
	var player := city.ambulance as Node3D
	var emitter: AudioStreamPlayer3D = player.get_meta("motor_player")
	var vehicle_id: int = city.vehicle_index
	_sync_road_profile(city, vehicle_id)
	var driving: bool = playing and not city.evening_parade.playing() and player.visible and not city.walker.visible and not city.boating \
		and city.tram_mode == 0 and not city.operating_excavator
	if washing_vehicle != -1 and (not driving or washing_vehicle != vehicle_id):
		set_wash(city, false)
	var enabled: bool = driving and _engine_enabled(city)
	if not driving:
		if not playing or not city.scooter.visible:
			_stop_wheel_contacts(city)
		_stop_road_brake()
		_stop_switches()
	var contact_speed: float = city.road_contact_speed if driving else 0.0
	if enabled and vehicle_id == city.PORSJE_917 and city.speed >= 0.0:
		_update_racing_gear(city)
	elif racing_gear >= 0:
		_reset_racing_gear()
	_update_reverse_gear(city, enabled, contact_speed, delta)
	_update_wipers(city, driving)
	_update_hitch(city, driving, delta)
	_update_charger(city, driving, delta)
	_update_rider_wind(city, contact_speed, delta)
	_update_road_roll(city, contact_speed, delta)
	_update_bus_audio(city, driving and vehicle_id == city.BUS)
	_update_aerial_lift(city, enabled, vehicle_id, delta)
	_update_recovery_tool(city, enabled, vehicle_id, delta)
	_update_hooklift(city, enabled and vehicle_id in [city.HOOKLIFT_TRUCK, city.CONTAINER_TRUCK], delta)
	_update_concrete(city, enabled, delta)
	_update_timber(city, enabled and vehicle_id == city.TIMBER_TRUCK, delta)
	_update_joint_audio(city, driving and vehicle_id == city.DUMPER and city._dumper_controls(), delta)
	_update_tipper(city, enabled and vehicle_id in [city.TIPPER, city.DUMPER], delta)
	_update_fire_hose(city, playing and vehicle_id == 2)
	_update_vacuum_cycle(city, enabled and vehicle_id == city.VACUUM_TRUCK)
	_update_roadwork(city, enabled, contact_speed, delta)
	if mowing_left > 0.0:
		_update_mower(city, driving and vehicle_id == city.MOWER, delta)
	if plough_left > 0.0:
		_update_plough(city, driving and vehicle_id == plough_vehicle, delta)
	_update_snow_discharge(city, enabled and vehicle_id == city.SNOW_BLOWER, contact_speed, delta)
	var excavating: bool = playing and city.operating_excavator
	var tracked: bool = road_profile.variant in TRACKED_MODELS
	var track_speed: float = city.crawler_contact_speed if excavating else contact_speed if tracked else 0.0
	var track_snow: float = city.road_contact_snow
	if excavating:
		track_snow = 0.0 if city.ground_work.cleared_at(city.excavator.global_position) else city.weather.snow
	_update_track_roll(city, track_speed, track_snow, not excavating and road_profile.variant == "snowmobile", delta)
	_update_electric_alert(city, player, contact_speed)
	var throttle: float = city.road_engine_load
	var climb_load: float = minf(city.road_engine_grade * 4.0, .45) * throttle
	var payload: float = city._vehicle_payload() if enabled else 0.0
	if starter and starter.playing and (not enabled or contact_speed > 1.0):
		starter.stop()
	_drive(emitter, road_profile, city.speed, payload, enabled, delta, false, throttle + climb_load, true)
	var loss := 0.0
	if city.tram_mode == 1 and city.tram_passenger.initialized:
		loss = city.weather.RAIN_SHELTER_DB * city.tram.passenger_weather_cover(city.tram_passenger.car_index, city.listener.position)
	elif city.tram_mode == 2 or city.boating or city.harvest_landmark.driving or city.mobile_crane.working:
		loss = 8.0 if city._inside_operator_cab() else 0.0
	elif city.shops.customer_is_indoors():
		loss = 12.0
	elif city.walker.visible:
		loss = city.shopping_center.street_attenuation_db(city.walker.global_position)
	elif city._inside_road_cab():
		loss = 8.0
	var previous_loss := street_loss_db
	street_loss_db = move_toward(street_loss_db, loss, 48.0 * delta) if playing else loss
	if previous_loss != street_loss_db:
		city.field_fountain.spray_audio.volume_db = -11.0 - street_loss_db
		city._sync_traffic_siren_volume()
		_adjust_traffic_cues(city.traffic_data, previous_loss - street_loss_db)
		_adjust_traffic_cues(city.tram.road_cars, previous_loss - street_loss_db)
	_special_motor(city.scooter,scooter_profile,playing and city.scooter.visible,delta,true)
	_special_motor(city.harvest_landmark.combine, combine_profile, playing and city.harvest_landmark.driving,
		delta, true, float(city.harvest_landmark.reaping))
	_update_harvest_audio(city.harvest_landmark, playing, delta)
	var listener_position: Vector3 = city.listener.global_position
	_update_walking_aids(listener_position, playing)
	_update_rollers(city.paving, listener_position, playing, delta)
	var crew: Vector2 = city.milling_crew_speed if playing and delta > 0.0 else Vector2.ZERO
	if crew != Vector2.ZERO or milling_crew_moving:
		milling_crew_moving = crew != Vector2.ZERO
		var tipper: Node3D = city.work_vehicle_yard.mill_truck
		var roller: Node3D = city.work_vehicle_yard.mill_roller
		_machine_motor(tipper, milling_truck_profile, crew.x > 0 and _motor_in_range(tipper, listener_position), delta, crew.x)
		_machine_motor(roller, roller_profile, crew.y > 0 and _motor_in_range(roller, listener_position), delta, crew.y)
		# Travel increases on both passes. Only the return pass is in reverse.
		var reversing: bool = crew.y > .02 and city.work_vehicle_yard.mill_roller_travel > city.work_vehicle_yard.MILL_ROLLER_PASS
		if reversing and not is_instance_valid(milling_reverse):
			milling_reverse = city._make_reverse_warning(roller, Vector3(0, 1.1, -2.1))
		site_warning(city, milling_reverse, reversing)
	if is_instance_valid(city.crash_tow_truck):
		_special_motor(city.crash_tow_truck, recovery_profile, playing and delta > 0.0, delta)
	if is_instance_valid(city.warehouse):
		var truck: Node3D = city.warehouse.truck
		var forklift: Node3D = city.warehouse.loader
		var forklift_driver: bool = city.warehouse.forklift_job
		_special_motor(truck, warehouse_truck_profile, playing and _motor_in_range(truck, listener_position), delta)
		var audible := playing and (forklift_driver or _motor_in_range(forklift, listener_position))
		_special_motor(forklift, warehouse_forklift_profile, audible, delta, forklift_driver)
		_update_forks(city.warehouse, audible, delta)
	if is_instance_valid(city.street_sweeper):
		var sweeper: Node3D = city.street_sweeper.vehicle
		var nearby := playing and _motor_in_range(sweeper, listener_position)
		_special_motor(sweeper, street_sweeper_profile, nearby, delta)
		_update_patrol_brush(city.street_sweeper, nearby and sweeper.is_visible_in_tree())
	city.street_puddles.traffic(city, listener_position, playing, delta, street_loss_db)
	var surface := Vector2(city.weather.wet, city.weather.snow)
	_update_traffic_motors(city.traffic_data, playing, delta, listener_position, surface, city.ground_work)
	_update_traffic_motors(city.tram.road_cars, playing, delta, listener_position, surface, city.ground_work)

func wheelchair_travel(item: Dictionary, distance: float, yaw: float, delta: float) -> void:
	# Rear wheels roll in opposite directions during a pivot.
	var wheels: Array[Node3D] = item.chair.wheels
	var left := absf(distance + yaw * wheels[0].position.x)
	var right := absf(distance + yaw * wheels[2].position.x)
	item.roll_speed = (left + right) * .5 / delta if delta > 0 else 0.0

func _update_walking_aids(listener: Vector3, playing: bool) -> void:
	for item in walking_aids:
		# Consume measured wheel travel once. A conversation skips the movement tick.
		var speed: float = item.get("roll_speed", 0.0)
		item.roll_speed = 0.0
		var sound := item.get("roll_audio") as AudioStreamPlayer3D
		var actor: Node3D = item.actor
		if not playing or speed < .06 or not actor.is_visible_in_tree() or actor.global_position.distance_squared_to(listener) > 100.0:
			if sound and sound.playing:
				sound.stop()
			continue
		var stroller := item.has("stroller")
		var chair := item.has("chair")
		if not sound:
			sound = AudioStreamPlayer3D.new()
			var kind := "wheelchair" if chair else "stroller" if stroller else "rollator"
			sound.name = kind.capitalize() + " wheels"
			sound.stream = loop("res://audio/%s_roll.wav" % kind)
			sound.bus = &"Traffic and radio"
			sound.unit_size = 1.8
			sound.max_distance = 10.0
			actor.add_child(sound)
			item.roll_audio = sound
		var center := Vector3.ZERO
		var wheels: Array[Node3D] = item.chair.wheels if chair else item.wheels
		for wheel in wheels:
			center += wheel.global_position
		sound.global_position = center / wheels.size()
		var ratio := speed / (1.12 if chair else .97 if stroller else .61)
		sound.pitch_scale = clampf(ratio, .55, 1.65)
		sound.volume_db = -21.0 + linear_to_db(minf(ratio, 1.25)) - street_loss_db
		if not sound.playing:
			sound.play()

const MOTOR_RANGE := 42.0
const MOTOR_OFFSET := Vector3.UP

func _motor_in_range(actor: Node3D, listener_position: Vector3) -> bool:
	return is_instance_valid(actor) and actor.to_global(MOTOR_OFFSET).distance_squared_to(listener_position) < MOTOR_RANGE * MOTOR_RANGE

func prepare_traffic_motors(vehicles: Array[Dictionary]) -> void:
	for item in vehicles:
		var data := _traffic_motor_profile(item)
		if data.motorized and not is_instance_valid(item.get("motor_player")):
			_create_traffic_motor(item, data)

func _create_traffic_motor(item: Dictionary, data: Dictionary) -> AudioStreamPlayer3D:
	var motor := _make_player(item.actor)
	motor.doppler_tracking = AudioStreamPlayer3D.DOPPLER_TRACKING_IDLE_STEP
	motor.stream = loop(data.engine)
	item.motor_player = motor
	return motor

func _traffic_motor_profile(item: Dictionary) -> Dictionary:
	if not item.has("motor_profile"):
		item.motor_profile = profile(item.model.scene_file_path)
	return item.motor_profile

func _update_bicycle_brake(item: Dictionary, nearby: bool, pace: float, delta: float) -> void:
	var brake := item.get("bike_brake") as AudioStreamPlayer3D
	if not nearby:
		item.erase("bike_peak")
		item.erase("bike_low")
		if brake and brake.playing:
			brake.stop()
		return
	# Require fresh acceleration after a chirp, even if braking lasts several seconds.
	if item.has("bike_low"):
		item.bike_low = minf(item.bike_low, pace)
		if pace < item.bike_low + 1.0:
			return
		item.erase("bike_low")
	var peak: float = item.get("bike_peak", pace)
	item.bike_peak = maxf(peak - 1.5 * delta, pace)
	if peak < 1.8 or item.bike_peak - pace < .55:
		return
	item.erase("bike_peak")
	item.bike_low = pace
	if not brake:
		brake = AudioStreamPlayer3D.new()
		brake.name = "Bicycle brake"
		brake.stream = preload("res://audio/bicycle_brake.wav")
		brake.bus = &"Traffic and radio"
		brake.position.y = .45
		brake.max_distance = 13.0
		item.actor.add_child(brake)
		item.bike_brake = brake
	brake.pitch_scale = lerpf(.83, 1.05, smoothstep(1.8, 5.0, peak))
	brake.volume_db = -15.0 - street_loss_db
	brake.play()

func _update_chain(item: Dictionary, playing: bool, listener_position: Vector3, delta: float) -> void:
	var actor: Node3D = item.actor
	var chain := item.get("chain_sound") as AudioStreamPlayer3D
	var pace := absf(item.speed)
	var distance_sq := actor.global_position.distance_squared_to(listener_position)
	var audible := playing and actor.is_visible_in_tree()
	_update_bicycle_brake(item, audible and distance_sq < 13.0 * 13.0, pace, delta)
	if not audible or pace < .35 or distance_sq >= 16.0 * 16.0:
		if chain and chain.playing:
			chain.stop()
		return
	if not chain:
		chain = AudioStreamPlayer3D.new()
		chain.name = "Bicycle chain"
		chain.stream = loop("res://audio/bicycle_chain.wav")
		chain.bus = &"Traffic and radio"
		chain.max_distance = 16.0
		chain.position.y = .46
		actor.add_child(chain)
		item.chain_sound = chain
	# Each second of the recording represents one complete crank revolution.
	chain.pitch_scale = pace / item.pedals.METRES_PER_TURN
	chain.volume_db = -25.0 + 7.0 * smoothstep(.35, 2.7, pace) - street_loss_db
	if not chain.playing:
		chain.play(item.pedals.angle / TAU)

func _passing_tyres(item: Dictionary, audible: bool, listener: Vector3, surface: Vector2, ground: GroundWork) -> void:
	var actor: Node3D = item.actor
	var pace := absf(item.speed)
	var wet := 0.0
	var snow := 0.0
	if audible and pace >= 1.0 and actor.global_position.distance_squared_to(listener) < 196.0:
		snow = surface.y
		var cleared := 0.0
		if snow > .01 and ground.has_ploughed and not item.wheels.is_empty():
			for wheel: Node3D in item.wheels:
				if ground.cleared_at(wheel.global_position):
					cleared += 1.0
			cleared /= item.wheels.size()
		wet = surface.x * (1.0 - smoothstep(.01, .22, snow) * (1.0 - cleared))
		snow *= 1.0 - cleared
	if wet > .03 or item.has("tyre_spray"):
		_passing_layer(item, "tyre_spray", wet, pace)
	if snow > .03 or item.has("tyre_snow"):
		_passing_layer(item, "tyre_snow", snow, pace)

func _passing_layer(item: Dictionary, key: String, coverage: float, pace: float) -> void:
	var source := item.get(key) as AudioStreamPlayer3D
	if coverage <= .03:
		if source and source.playing:
			source.stop()
		return
	var actor: Node3D = item.actor
	var winter := key == "tyre_snow"
	if not source:
		source = AudioStreamPlayer3D.new()
		source.name = "Passing snow tyres" if winter else "Passing tyre spray"
		source.stream = loop("res://audio/tire_snow.wav" if winter else "res://audio/tire_water_spray.wav")
		source.bus = &"Traffic and radio"
		source.max_distance = 14.0
		source.unit_size = 3.0
		actor.add_child(source)
		item[key] = source
	var speed_mix := smoothstep(1.0, 10.0, pace)
	var weight := clampf(log(float(item.motor_profile.mass) / 1400.0) * 2.0, -6.0, 3.0)
	source.volume_db = lerpf(-35.0, -16.0, speed_mix) + weight + linear_to_db(coverage) - street_loss_db
	source.pitch_scale = (.73 if winter else .8) + .35 * speed_mix - weight * .02
	if not source.playing:
		# Offset identical cars without consuming the gameplay random sequence.
		source.play(fposmod(actor.global_position.x + actor.global_position.z, source.stream.get_length()))

# Horns keep their individual outdoor levels. Brakes get an absolute gain on
# each trigger, so only adjust a brake that is already sounding at the door.
func _adjust_traffic_cues(vehicles: Array[Dictionary], change_db: float) -> void:
	for item in vehicles:
		var horn := item.get("horn") as AudioStreamPlayer3D
		if horn:
			if not item.has("outdoor_horn_db"):
				item.outdoor_horn_db = horn.volume_db
			horn.volume_db = item.outdoor_horn_db - street_loss_db
		var brake := item.get("stop_sound") as AudioStreamPlayer3D
		if not brake:
			brake = item.get("bike_brake") as AudioStreamPlayer3D
		if brake and brake.playing:
			brake.volume_db += change_db

func _traffic_stop(item: Dictionary, nearby: bool) -> void:
	var brake := item.get("stop_sound") as AudioStreamPlayer3D
	if not nearby:
		item.erase("stop_armed")
		if brake and brake.playing:
			brake.stop()
		return
	var pace := absf(item.speed)
	if pace >= 2.8:
		item.stop_armed = true
		return
	if pace > .25 or not item.erase("stop_armed"):
		return
	var data := _traffic_motor_profile(item)
	var pneumatic: bool = data.variant in AIR_BRAKE_MODELS
	if not brake:
		brake = AudioStreamPlayer3D.new()
		brake.name = "Traffic brakes"
		brake.bus = &"Traffic and radio"
		brake.stream = preload("res://audio/air_brake_release.wav") if pneumatic else preload("res://audio/traffic_stop.wav")
		brake.position.y = .45
		brake.unit_size = 3.0
		brake.max_distance = 18.0
		brake.pitch_scale = clampf(data.base_pitch, .86, 1.14)
		item.actor.add_child(brake)
		item.stop_sound = brake
	brake.volume_db = (-12.0 if pneumatic else -7.0) - street_loss_db
	brake.play()

func _update_traffic_motors(vehicles: Array[Dictionary], playing: bool, delta: float, listener_position: Vector3,
		surface: Vector2, ground: GroundWork) -> void:
	var active_surface := surface.x > .03 or surface.y > .03
	for item in vehicles:
		if item.get("pedals"):
			_update_chain(item, playing, listener_position, delta)
			continue
		var data: Variant = item.get("motor_profile")
		if data != null and not data.motorized:
			continue
		var actor: Node3D = item.actor
		var motor: AudioStreamPlayer3D = item.get("motor_player")
		var audible := playing and _motor_in_range(actor, listener_position) and actor.is_visible_in_tree()
		if audible or item.has("stop_armed") or item.has("stop_sound"):
			_traffic_stop(item, audible and actor.global_position.distance_squared_to(listener_position) < 18.0 * 18.0)
		if (not audible or not active_surface) and (item.has("tyre_spray") or item.has("tyre_snow")):
			_passing_tyres(item, false, listener_position, surface, ground)
		if not audible:
			if is_instance_valid(motor) and motor.playing:
				motor.stop()
			continue
		if data == null:
			data = _traffic_motor_profile(item)
			if not data.motorized:
				continue
		if not is_instance_valid(motor):
			motor = _create_traffic_motor(item, data)
		if active_surface:
			_passing_tyres(item, true, listener_position, surface, ground)
		if not motor.playing:
			motor.set_meta("motor_previous_speed", item.speed)
		_drive(motor, data, item.speed, 0.0, true, delta, true, 0.0, true)

func _play_ev_power(city: Node3D, variant: String, exiting: bool) -> void:
	if not ev_power:
		ev_power = AudioStreamPlayer.new()
		ev_power.name = "Electric drive contactors"
		ev_power.bus = &"Traffic and radio"
		city.add_child(ev_power)
	ev_power.stream = preload("res://audio/ev_off.wav") if exiting else preload("res://audio/ev_ready.wav")
	ev_power.pitch_scale = .86 if variant == "teslo_sybertrak" else 1.0
	ev_power.volume_db = -16.0 if exiting else -14.0
	ev_power.play()

func _combustion_clip(kind: String, exiting: bool) -> AudioStreamWAV:
	match kind:
		"small":
			return preload("res://audio/shutdown_small.wav") if exiting else preload("res://audio/starter_small.wav")
		"truck", "machine", "van", "tractor":
			return preload("res://audio/shutdown_diesel.wav") if exiting else preload("res://audio/starter_diesel.wav")
		_:
			return preload("res://audio/shutdown_car.wav") if exiting else preload("res://audio/starter_car.wav")

func _stop_combustion(city: Node3D, data: Dictionary, vehicle: Node3D) -> void:
	if not _engine_enabled(city) or city.paused or city.mode != "playing" or data.kind == "electric" or not data.motorized:
		return
	if not shutdown:
		shutdown = AudioStreamPlayer3D.new()
		shutdown.name = "Engine shutdown"
		shutdown.bus = &"Engines"
		shutdown.unit_size = 3.0
		shutdown.max_distance = 16.0
		shutdown.max_db = -12.0
		shutdown.volume_db = -15.0
		city.add_child(shutdown)
	shutdown.global_position = vehicle.to_global(MOTOR_OFFSET)
	shutdown.stream = _combustion_clip(data.kind, true)
	shutdown.pitch_scale = clampf(data.base_pitch, .86, 1.18)
	shutdown.play()

func _start_combustion(city: Node3D, data: Dictionary) -> void:
	if not _engine_enabled(city) or city.paused or city.mode != "playing" or data.kind == "electric" or not data.motorized:
		return
	if not starter:
		starter = AudioStreamPlayer.new()
		starter.name = "Starter motor"
		starter.bus = &"Engines"
		city.add_child(starter)
	starter.stream = _combustion_clip(data.kind, false)
	starter.pitch_scale = clampf(data.base_pitch, .86, 1.18)
	starter.volume_db = -13.0
	starter.play()

func _stop_cab_sounds() -> void:
	cab_vehicle_id = -1
	if cab_door and cab_door.playing:
		cab_door.stop()
	if starter and starter.playing:
		starter.stop()
	if shutdown and shutdown.playing:
		shutdown.stop()
	if ev_power and ev_power.playing:
		ev_power.stop()

func play_cab_door(city: Node3D, exiting: bool) -> void:
	_stop_cab_sounds()
	if city.paused or city.mode != "playing":
		return
	cab_vehicle_id = city.vehicle_index
	var data := profile(city.VEHICLE_SCENES_ALL[city.vehicle_index], city.vehicle_index)
	if exiting:
		_stop_combustion(city, data, city.ambulance)
	else:
		_start_combustion(city, data)
	if city.vehicle_index in [city.BUS, city.SNOWMOBILE, city.PUCH_DAKOTA, city.MOWER,
			city.PAVER, city.ROAD_MILL, city.WILLIS_JIP, city.HUNTSMAN, city.POLICE_MOTORCYCLE, city.HARLY, city.TUK_TUK, city.MOTOCROSS, city.TRAIL_BUGGY]:
		return
	if not is_instance_valid(cab_door):
		cab_door = AudioStreamPlayer.new()
		cab_door.name = "Cab door"
		cab_door.bus = &"Traffic and radio"
		city.add_child(cab_door)
	cab_door.stream = preload("res://audio/door_truck.wav") if data.mass >= 3500 else preload("res://audio/door_car.wav")
	cab_door.volume_db = -10.0 if exiting else -13.0
	cab_door.pitch_scale = clampf(data.base_pitch, .93, 1.07)
	cab_door.play()
	if data.variant in ["electric_sedan", "teslo_sybertrak"]:
		_play_ev_power(city, data.variant, exiting)

func _stop_switches() -> void:
	if is_instance_valid(indicator_click) and indicator_click.playing:
		indicator_click.stop()
	if is_instance_valid(beam_stalk) and beam_stalk.playing:
		beam_stalk.stop()

func play_beam_stalk(city: Node3D) -> void:
	if not is_instance_valid(beam_stalk):
		beam_stalk = AudioStreamPlayer.new()
		beam_stalk.name = "High beam stalk"
		beam_stalk.stream = preload("res://audio/beam_stalk.wav")
		beam_stalk.bus = &"Traffic and radio"
		beam_stalk.volume_db = -7.0
		city.add_child(beam_stalk)
	beam_stalk.play()

func play_indicator_click(city: Node3D, lit: bool) -> void:
	if not is_instance_valid(indicator_click):
		indicator_click = AudioStreamPlayer.new()
		indicator_click.name = "Indicator relay"
		indicator_click.bus = &"Traffic and radio"
		city.add_child(indicator_click)
	var data := profile(city.VEHICLE_SCENES_ALL[city.vehicle_index], city.vehicle_index)
	indicator_click.stream = preload("res://audio/indicator_relay_on.wav") if lit else preload("res://audio/indicator_relay_off.wav")
	indicator_click.pitch_scale = clampf(float(data.base_pitch), .8, 1.15)
	indicator_click.volume_db = -10.0 if data.kind == "electric" else -7.0
	indicator_click.play()

func _update_reverse_gear(city: Node3D, enabled: bool, pace: float, delta: float) -> void:
	if not enabled or city.speed >= 0.0 or pace < .12 or not REVERSE_RATIOS.has(road_profile.variant):
		if reverse_gear and reverse_gear.playing:
			reverse_gear.stop()
		return
	if not reverse_gear:
		reverse_gear = _make_road_contact_player(city, "Reverse gear", "res://audio/reverse_gear.wav")
		reverse_gear.bus = &"Engines"
	var ratio: float = REVERSE_RATIOS[road_profile.variant]
	var tone := ratio * clampf(.43 + pace * .18, .45, 1.96)
	var gain := lerpf(-43.0, -26.0, smoothstep(.12, 4.5, pace))
	_set_road_contact_sound(reverse_gear, tone, gain + (3.0 if city._road_driver_view() else 0.0), delta)

func _update_electric_alert(city: Node3D, vehicle: Node3D, pace: float) -> void:
	var reversing: bool = city.speed < 0.0
	var gain := 0.0
	if road_profile.variant in ["electric_sedan", "teslo_sybertrak", "golf_cart"]:
		gain = smoothstep(.08, .55, pace)
		if not reversing:
			gain *= 1.0 - smoothstep(5.5, 8.3, pace)
	if gain <= .001:
		if is_instance_valid(electric_alert) and electric_alert.playing:
			electric_alert.stop()
		return
	if not is_instance_valid(electric_alert):
		electric_alert = AudioStreamPlayer3D.new()
		electric_alert.name = "Electric pedestrian sound"
		electric_alert.bus = &"Traffic and radio"
		electric_alert.unit_size = 3.0
		electric_alert.max_distance = 18.0
		vehicle.add_child(electric_alert)
	var stream := loop("res://audio/electric_reverse_alert.wav" if reversing else "res://audio/electric_low_speed_alert.wav")
	if electric_alert.stream != stream:
		electric_alert.stream = stream
	electric_alert.position = Vector3(0, .45, city.rear_reach if reversing else -city.front_reach)
	var pickup_tone := .86 if road_profile.variant == "teslo_sybertrak" else 1.0
	electric_alert.pitch_scale = pickup_tone * lerpf(.9, 1.23, smoothstep(0.0, 7.0, pace))
	electric_alert.volume_db = -14.0 + linear_to_db(gain)
	if not electric_alert.playing:
		electric_alert.play()

func has_road_tyres(path: String, vehicle_id: int) -> bool:
	var variant: String = ROAD_VARIANTS.get(vehicle_id, path.get_file().get_basename())
	return variant not in TRACKED_MODELS

func shutter(door: Node3D, moving: bool, raising: bool) -> void:
	var drive := door.get_node_or_null("RollerDrive") as AudioStreamPlayer3D
	if not moving:
		if drive:
			drive.stop()
		return
	if not drive:
		drive = AudioStreamPlayer3D.new()
		drive.name = "RollerDrive"
		drive.bus = &"Traffic and radio"
		drive.stream = loop("res://audio/workshop_shutter.wav")
		drive.volume_db = -17.0
		drive.max_distance = 23.0
		door.add_child(drive)
	drive.pitch_scale = 1.04 if raising else .93
	if not drive.playing:
		drive.play()


func _update_charger(city: Node3D, driving: bool, delta: float) -> void:
	var at_station: bool = driving and city._electric_charge_active()
	var connected: bool = at_station and city.parked_at_target > 0.0 and city.ev_charge_cable.visible
	if disconnect_click and disconnect_click.playing and (connected or not at_station):
		disconnect_click.stop()
	if not connected:
		if charger and charger.playing:
			charger.stop()
			if at_station and city.parked_at_target <= 0.0:
				if not disconnect_click:
					disconnect_click = AudioStreamPlayer3D.new()
					disconnect_click.name = "Charge plug release"
					disconnect_click.stream = preload("res://audio/ev_disconnect.wav")
					disconnect_click.volume_db = -13.0
					disconnect_click.max_distance = charger.max_distance
					disconnect_click.bus = charger.bus
					city.ev_charge_socket.add_child(disconnect_click)
				disconnect_click.play()
		return
	if not charger:
		charger = AudioStreamPlayer3D.new()
		charger.name = "Charging contactor"
		charger.stream = load("res://audio/ev_charge.wav")
		charger.volume_db = -12.0
		charger.max_distance = 15.0
		charger.bus = &"Traffic and radio"
		city.ev_charge_socket.add_child(charger)
	if not charger.playing:
		charger.play(maxf(0.0, city.parked_at_target - delta))

func _update_hitch(city: Node3D, driving: bool, delta: float) -> void:
	var joint: Node3D = city.semitrailer.hitch if city.semitrailer else null
	var id := joint.get_instance_id() if joint else 0
	if id != hitch_id and is_instance_valid(hitch_sound):
		hitch_sound.stop()
		hitch_sound.queue_free()
		hitch_sound = null
	var angle := joint.rotation.y if joint else 0.0
	var rate := absf(angle - hitch_angle) / delta if driving and id == hitch_id and delta > 0 else 0.0
	hitch_id = id if driving else 0
	hitch_angle = angle
	if rate < .02:
		if is_instance_valid(hitch_sound) and hitch_sound.playing:
			hitch_sound.stop()
		return
	if not is_instance_valid(hitch_sound):
		hitch_sound = AudioStreamPlayer3D.new()
		hitch_sound.bus = &"Engines"
		hitch_sound.stream = loop("res://audio/hitch_flex.wav")
		joint.add_child(hitch_sound)
	var strength := smoothstep(.02, .38, rate)
	hitch_sound.volume_db = -23.0 + strength * 9.0
	hitch_sound.pitch_scale = (.78 if city.vehicle_index == city.PETERBILD else 1.05) + strength * .12
	if not hitch_sound.playing:
		hitch_sound.play()


func cross_rails(city: Node3D, previous: Transform3D, delta: float, previous_hitch := Transform3D.IDENTITY) -> bool:
	rail_cooldown = maxf(0.0, rail_cooldown - delta)
	if delta <= 0.0 or city.player_wheels.is_empty() or absf(city.ambulance.global_position.y) > .4:
		return false
	if _wheel_rail_contact(city, previous, city.ambulance.global_transform, city.player_wheels, delta):
		return true
	if city.semitrailer and previous_hitch != Transform3D.IDENTITY:
		return _wheel_rail_contact(city, previous_hitch, city.semitrailer.hitch.global_transform, city.semitrailer.wheels, delta)
	return false


func _wheel_rail_contact(city: Node3D, previous: Transform3D, current: Transform3D, wheels: Array[Node3D], delta: float) -> bool:
	var distance := current.origin.distance_to(previous.origin)
	if distance < .45 * delta or distance > 12.0:
		return false
	if crossing_centers.is_empty():
		crossing_centers = city.tram.crossing_centers()
	for center in crossing_centers:
		if current.origin.distance_squared_to(center) > 24.0 * 24.0:
			continue
		var axis := Vector3.RIGHT if is_zero_approx(center.z) else Vector3.BACK
		if not rail_positions.has(center):
			# The inner track shifts around platforms. Use the actual track curves.
			var positions := PackedFloat32Array()
			for track: Curve3D in [city.tram.track, city.tram.return_track]:
				var middle := track.get_closest_point(center).dot(axis)
				for side in [-.741, .741]:
					positions.append(middle + side)
			rail_positions[center] = positions
		var inverse := current.affine_inverse()
		var lateral := axis.cross(Vector3.UP)
		for wheel: Node3D in wheels:
			if wheel.has_meta("equipment_wheel"):
				continue
			var end := wheel.global_position
			var start := previous * (inverse * end)
			var a := start.dot(axis)
			var b := end.dot(axis)
			for rail: float in rail_positions[center]:
				if rail_cooldown > 0.0 and last_rail == rail:
					continue
				if (a < rail) == (b < rail):
					continue
				var hit := start.lerp(end, inverse_lerp(a, b, rail))
				if absf((hit-center).dot(lateral)) > city.tram.CROSSING_ROAD_WIDTH * .5:
					continue
				if not is_instance_valid(rail_contact):
					rail_contact = AudioStreamPlayer.new()
					rail_contact.name = "Tyres over tram rails"
					rail_contact.bus = &"Traffic and radio"
					rail_contact.max_polyphony = 4
					rail_contact.stream = load("res://audio/tire_rail.wav")
					city.add_child(rail_contact)
				var strength := smoothstep(.45, 16.0, absf(b-a)/delta)
				rail_contact.volume_db = -26.0 + 14.0 * strength - 5.0 * city.road_contact_snow
				rail_contact.pitch_scale = .86 + .24 * strength
				rail_contact.play()
				# Treat the two tyres of a nearly square axle as one impact.
				rail_cooldown = .028
				last_rail = rail
				return true
	return false

func _terrain_share(city: Node3D) -> Vector2:
	var share := Vector2.ZERO
	for wheel: Node3D in city.player_wheels:
		var at := wheel.global_position
		at.y = city._surface_height(at.x, at.z)
		if city._gravel_at_surface(at):
			share.y += 1.0
		elif city._grass_underfoot(at):
			share.x += 1.0
	return share / maxf(1, city.player_wheels.size())

func _update_rider_wind(city: Node3D, pace: float, delta: float) -> void:
	if pace <= 2.0 or not city._open_road_vehicle() or city.harvest_landmark.driving:
		if rider_wind and rider_wind.playing:
			rider_wind.stop()
		return
	if not rider_wind:
		rider_wind = _make_road_contact_player(city, "Rider airflow", "res://audio/rider_wind.wav")
	var load_factor := smoothstep(2.0, 27.0, pace)
	var gain := maxf(-62.0, -18.0 + linear_to_db(load_factor))
	_set_road_contact_sound(rider_wind, lerpf(.78, 1.14, load_factor), gain, delta)

func _update_road_roll(city: Node3D, pace: float, delta: float) -> void:
	if pace < .55 or road_profile.variant in TRACKED_MODELS:
		terrain_timer = 0.0
		if is_instance_valid(grass_roll) and grass_roll.playing:
			grass_roll.stop()
		if is_instance_valid(gravel_roll) and gravel_roll.playing:
			gravel_roll.stop()
		if is_instance_valid(road_roll) and road_roll.playing:
			road_roll.stop()
		if is_instance_valid(road_spray) and road_spray.playing:
			road_spray.stop()
		if is_instance_valid(road_snow) and road_snow.playing:
			road_snow.stop()
		return
	var snow: float = city.road_contact_snow
	var wetness := clampf(float(city.weather.wet) * (1.0 - snow), 0.0, 1.0)
	var speed_mix := smoothstep(.55, 21.0, pace)
	var weighted := clampf(log(float(road_profile.mass) / 1400.0) * 1.5, -4.0, 4.0)
	var pitch_scale := lerpf(.76, 1.3, speed_mix) - .07 * snow - weighted * .025
	var gain := lerpf(-37.0, -13.0, speed_mix) + weighted - 6.0 * snow
	# Sample wheel positions at most ten times per second while moving.
	terrain_timer -= delta
	if terrain_timer <= 0.0:
		terrain_share = _terrain_share(city)
		terrain_timer = .1
	var exposed := terrain_share * (1.0 - snow)
	_set_road_contact_sound(road_roll, pitch_scale, gain - 10.0 * (exposed.x + exposed.y), delta)
	if exposed.x > .02:
		if not is_instance_valid(grass_roll):
			grass_roll = _make_road_contact_player(city, "Tyres on grass", "res://audio/tire_grass.wav")
		_set_road_contact_sound(grass_roll, pitch_scale, gain + linear_to_db(exposed.x), delta)
	elif is_instance_valid(grass_roll) and grass_roll.playing:
		grass_roll.stop()
	if exposed.y > .02:
		if not is_instance_valid(gravel_roll):
			gravel_roll = _make_road_contact_player(city, "Tyres on gravel", "res://audio/tire_gravel.wav")
		_set_road_contact_sound(gravel_roll, pitch_scale, gain + 3.0 + linear_to_db(exposed.y), delta)
	elif is_instance_valid(gravel_roll) and gravel_roll.playing:
		gravel_roll.stop()
	if snow > .02:
		if not is_instance_valid(road_snow):
			road_snow = _make_road_contact_player(city, "Tyre snow", "res://audio/tire_snow.wav")
		_set_road_contact_sound(road_snow, pitch_scale, gain + 4.0 + linear_to_db(snow), delta)
	elif is_instance_valid(road_snow) and road_snow.playing:
		road_snow.stop()
	if wetness > .02:
		_set_road_contact_sound(road_spray, pitch_scale, gain + linear_to_db(wetness), delta)
	elif road_spray.playing:
		road_spray.stop()

func _update_track_roll(city: Node3D, pace: float, snow: float, snowmobile: bool, delta: float) -> void:
	if pace < .35:
		if is_instance_valid(track_roll) and track_roll.playing:
			track_roll.stop()
		return
	var path := "res://audio/snowmobile_track_roll.wav" if snowmobile else "res://audio/crawler_track_roll.wav"
	if not is_instance_valid(track_roll):
		track_roll = _make_road_contact_player(city, "Track roll", path)
	var stream := loop(path)
	if track_roll.stream != stream:
		track_roll.stop()
		track_roll.stream = stream
	var speed_mix := smoothstep(.35, 18.0 if snowmobile else 4.5, pace)
	var gain := lerpf(-34.0, -13.0, speed_mix) - (2.0 if snowmobile else 6.0) * snow
	_set_road_contact_sound(track_roll, lerpf(.65, 1.35, speed_mix) - .08 * snow, gain, delta)

func ring_bus_bell(city: Node3D) -> void:
	if city.paused or city.mode != "playing" or city.vehicle_index != city.BUS:
		return
	if not is_instance_valid(bus_bell):
		bus_bell = AudioStreamPlayer.new()
		bus_bell.stream = load("res://audio/bus_stop_bell.wav")
		bus_bell.bus = &"Traffic and radio"
		bus_bell.volume_db = -17.0
		city.add_child(bus_bell)
	bus_bell.play()

func _update_bus_ramp(city: Node3D, driving_bus: bool) -> void:
	if not driving_bus:
		if not city.paused:
			ramp_deployed = false
		if bus_ramp and bus_ramp.playing:
			bus_ramp.stop()
		return
	if city.bus_door_time <= 0.0 and not ramp_deployed:
		return
	var ramp := city.vehicle_model.get_node_or_null("Bus boarding ramp") as Node3D
	if not ramp or ramp.visible == ramp_deployed:
		return
	ramp_deployed = ramp.visible
	if not bus_ramp:
		bus_ramp = AudioStreamPlayer3D.new()
		bus_ramp.name = "Boarding ramp contact"
		bus_ramp.bus = &"Traffic and radio"
		bus_ramp.unit_size = 5.0
		bus_ramp.max_distance = 22.0
		bus_ramp.max_db = -11.0
		bus_ramp.volume_db = -14.0
		city.add_child(bus_ramp)
	bus_ramp.global_position = ramp.to_global(Vector3(signf(ramp.position.x) * 1.2775, .011, 0)) if ramp_deployed else ramp.global_position
	bus_ramp.stream = preload("res://audio/bus_ramp_land.wav") if ramp_deployed else preload("res://audio/bus_ramp_lock.wav")
	bus_ramp.play()

func _update_passenger_steps(city: Node3D, driving_bus: bool) -> void:
	if not driving_bus or not ramp_deployed or city.bus_door_time <= city.BUS_DOOR_SWING_TIME:
		if not city.paused:
			last_bus_step = -1
		if passenger_step and passenger_step.playing:
			passenger_step.stop()
		return
	# Three footfalls across the ramp during the fully open part of the cycle.
	var elapsed: float = city.BUS_DOOR_CYCLE - city.bus_door_time - city.BUS_DOOR_SWING_TIME
	var step := floori((elapsed - .26) / .4)
	if step < 0 or step >= BUS_STEPS.size() or step == last_bus_step:
		return
	last_bus_step = step
	var ramp := city.vehicle_model.get_node("Bus boarding ramp") as Node3D
	var index := step if city.bus_leg % 2 == 1 else BUS_STEPS.size() - 1 - step
	if not passenger_step:
		passenger_step = AudioStreamPlayer3D.new()
		passenger_step.name = "Bus passenger footsteps"
		passenger_step.bus = &"Traffic and radio"
		passenger_step.unit_size = 5.0
		passenger_step.max_distance = 15.0
		passenger_step.max_db = -12.0
		passenger_step.volume_db = -15.0
		city.add_child(passenger_step)
	var offset: float = [1.39, .66, -.12][index]
	passenger_step.global_position = ramp.to_global(Vector3(signf(ramp.position.x) * offset, .025, 0))
	passenger_step.stream = BUS_STEPS[index]
	passenger_step.play()

func _update_bus_audio(city: Node3D, driving_bus: bool) -> void:
	_update_bus_ramp(city, driving_bus)
	if driving_bus or last_bus_step >= 0:
		_update_passenger_steps(city, driving_bus)
	if not driving_bus and is_instance_valid(bus_bell) and bus_bell.playing:
		bus_bell.stop()
	var remaining: float = city.bus_door_time if driving_bus else 0.0
	var opening: float = city.BUS_DOOR_CYCLE - remaining
	var swing: float = city.BUS_DOOR_SWING_TIME
	var pairs: int = city.bus_door_hinges.size() >> 1 if driving_bus else 0
	if remaining <= 0.0 or (opening >= swing and remaining > swing):
		pairs = 0
	for i in range(pairs, bus_doors.size()):
		if bus_doors[i].playing:
			bus_doors[i].stop()
	if pairs == 0:
		return
	var closing := remaining <= swing
	var clip := preload("res://audio/bus_door_close.wav") if closing else preload("res://audio/bus_door_open.wav")
	for i in pairs:
		if i == bus_doors.size():
			var source := AudioStreamPlayer3D.new()
			source.bus = &"Traffic and radio"
			source.volume_db = -18.0
			source.unit_size = 5.0
			source.max_distance = 28.0
			source.max_db = -14.0
			city.add_child(source)
			bus_doors.append(source)
		var door := bus_doors[i]
		var first: Node3D = city.bus_door_hinges[i * 2]
		var second: Node3D = city.bus_door_hinges[i * 2 + 1]
		# The drive sits above the meeting point of the two leaves.
		door.global_position = first.global_position.lerp(second.global_position, .5) + first.global_basis.y * 2.385
		if door.stream != clip or not door.playing:
			door.stream = clip
			door.play(swing - remaining if closing else opening)

func _update_aerial_lift(city: Node3D, enabled: bool, vehicle_id: int, delta: float) -> void:
	var ladder: bool = vehicle_id == city.LADDER_TRUCK
	if enabled and (ladder or vehicle_id == city.BUCKET_TRUCK):
		var job = city.pancake_rescue if ladder else city.bucket_jobs
		var raising: bool = job.stage == job.Stage.RAISING
		if raising or job.stage == job.Stage.LOWERING:
			if not is_instance_valid(aerial_lift):
				aerial_lift = _equipment_source(city, "Aerial lift", "res://audio/excavator_hydraulics.wav")
			var progress: float = job.progress if ladder else job.elapsed / 3.2
			var motion := sin(PI * clampf(progress, 0.0, 1.0))
			var pitch_scale := (.86 if ladder else 1.02) + .09 * motion
			if not raising:
				pitch_scale *= .81
			var origin: Vector3 = job.movable_ladder.global_position if ladder else job.lift_cylinder_center()
			_play_equipment_source(aerial_lift, origin, pitch_scale, -20.0 + 6.0 * motion, delta)
			return
	if is_instance_valid(aerial_lift) and aerial_lift.playing:
		aerial_lift.stop()

func play_recovery_contact(city: Node3D, at: Vector3, locked: bool, heavy := false) -> void:
	var owner_id: int = city.HEAVY_RECOVERY if heavy else city.RECOVERY
	if not city.sound_on or city.paused or city.mode != "playing" or city.vehicle_index != owner_id:
		return
	if not recovery_contact:
		recovery_contact = AudioStreamPlayer3D.new()
		recovery_contact.name = "Winch cable and deck lock"
		recovery_contact.bus = &"Engines"
		recovery_contact.unit_size = 7.0
		recovery_contact.max_distance = 36.0
		recovery_contact.max_db = -7.0
		city.add_child(recovery_contact)
	recovery_contact_owner = owner_id
	recovery_contact.global_position = at
	recovery_contact.stream = preload("res://audio/flatbed_lock.wav") if locked else preload("res://audio/winch_tension.wav")
	recovery_contact.volume_db = -11.0 if locked else -14.0
	recovery_contact.pitch_scale = 1.0
	if heavy:
		recovery_contact.stream = preload("res://audio/hook_contact.wav") if locked else preload("res://audio/cargo_latch.wav")
		recovery_contact.pitch_scale = .81 if locked else .9
	recovery_contact.play()

func _update_recovery_tool(city: Node3D, enabled: bool, vehicle_id: int, delta: float) -> void:
	if recovery_contact and recovery_contact.playing and (not enabled or vehicle_id != recovery_contact_owner):
		recovery_contact.stop()
	var winching := false
	var active := false
	var heavy: bool = vehicle_id == city.HEAVY_RECOVERY
	if enabled and heavy and city.heavy_recovery.elapsed > 0.0:
		var progress: float = city.heavy_recovery.elapsed / 3.6
		var unloading: bool = city.heavy_recovery.loaded()
		winching = not unloading and progress >= .40 and progress < .65
		# The supports retract after the axle has been lowered.
		active = not unloading or progress < .55 or progress >= .85
	elif enabled and vehicle_id == city.RECOVERY and city.recovery_pull_elapsed > 0.0:
		active = true
		winching = city.recovery_pull_elapsed >= .38 and city.recovery_pull_elapsed < 2.65
	if not active or (heavy and not is_instance_valid(city.heavy_recovery.lift)):
		if is_instance_valid(recovery_tool) and recovery_tool.playing:
			recovery_tool.stop()
		return
	var path := "res://audio/recovery_winch.wav" if winching else "res://audio/excavator_hydraulics.wav"
	if not is_instance_valid(recovery_tool):
		recovery_tool = _equipment_source(city, "Recovery equipment", path)
	var sample := loop(path)
	if recovery_tool.stream != sample:
		recovery_tool.stream = sample
	var origin: Vector3
	if heavy:
		origin = city.heavy_recovery.lift.global_position
	elif winching:
		# The cable's local -Z points toward the hook, +Z ends at the drum.
		origin = city.recovery_cable.to_global(Vector3.BACK * .5)
	else:
		origin = city._recovery_deck().global_position
	_play_equipment_source(recovery_tool, origin, .78 if heavy else 1.04, -13.0 if winching else -16.0, delta)

func _update_hooklift(city: Node3D, enabled: bool, delta: float) -> void:
	var moving := false
	var loaded := false
	var lifting := false
	if enabled and city.vehicle_index == city.CONTAINER_TRUCK:
		var job = city.container_jobs
		lifting = job.stage == job.Stage.LOADING
		var start: float = job.transfer_begins()
		var end: float = job.transfer_ends()
		loaded = job.elapsed >= start and job.elapsed < end
		# The arm extends before pickup and folds back after setting the load down.
		var arm_start: float = job.ALIGN_TIME if lifting else start
		var arm_end: float = end if lifting else job.TOTAL_TIME
		moving = job.moving() and not job.waiting_for_clearance and job.elapsed >= arm_start and job.elapsed < arm_end
	elif enabled:
		moving = city.hooklift_jobs.working and not city.hooklift_jobs.waiting_for_clearance
		if moving:
			loaded = city.hooklift_jobs.hook_engaged()
			lifting = city.hooklift_jobs.stage == 0
	if not moving:
		if is_instance_valid(hook_arm) and hook_arm.playing:
			hook_arm.stop()
		if not enabled and is_instance_valid(hook_contact) and hook_contact.playing:
			hook_contact.stop()
		return
	if not is_instance_valid(hook_arm):
		hook_arm = _equipment_source(city, "Hook arm", "res://audio/excavator_hydraulics.wav")
	var pitch_scale := .89 if lifting else .76
	var joint: Node3D
	if city.vehicle_index == city.CONTAINER_TRUCK:
		joint = city.vehicle_model.get_node("Hooklift rear hinge/Hooklift arm hinge")
	else:
		joint = city.hooklift_jobs.rig.joint
	_play_equipment_source(hook_arm, joint.global_position, pitch_scale if loaded else 1.1, -12.0 if loaded else -18.0, delta)

func play_hook_contact(city: Node3D, pickup: bool, at: Vector3, transport_lock := false) -> void:
	if not city.sound_on or city.paused or (city.vehicle_index != city.HOOKLIFT_TRUCK and city.vehicle_index != city.CONTAINER_TRUCK):
		return
	if not is_instance_valid(hook_contact):
		hook_contact = AudioStreamPlayer3D.new()
		hook_contact.unit_size = 7.0
		hook_contact.max_distance = 36.0
		hook_contact.max_db = -6.0
		hook_contact.name = "Steel lifting bar"
		hook_contact.bus = &"Engines"
		hook_contact.volume_db = -9.0
		city.add_child(hook_contact)
	hook_contact.global_position = at
	hook_contact.stream = preload("res://audio/cargo_latch.wav") if transport_lock else preload("res://audio/hook_contact.wav")
	hook_contact.pitch_scale = 1.0 if pickup else .82
	hook_contact.play()

func _update_concrete(city: Node3D, enabled: bool, delta: float) -> void:
	var boom = city.pump_boom
	var pose := Vector2(boom.progress, boom.slew) if boom else Vector2.ZERO
	var trim: Vector4 = boom.trim if boom else Vector4.ZERO
	var travel := pose.distance_to(boom_pose) + trim.distance_to(boom_trim)
	boom_pose = pose
	boom_trim = trim
	var deployed: bool = enabled and city.vehicle_index == city.PUMP_TRUCK and boom != null and boom.blocks_driving()
	if deployed and delta > 0 and travel > .00001:
		if not is_instance_valid(boom_hydraulics):
			boom_hydraulics = _equipment_source(city, "Boom hydraulics", "res://audio/excavator_hydraulics.wav")
		var motion := clampf(travel / delta, 0.0, 1.0)
		_play_equipment_source(boom_hydraulics, boom.cylinder.global_position, .79 + .4 * motion, -19 + 6 * motion, delta)
	elif is_instance_valid(boom_hydraulics) and boom_hydraulics.playing:
		boom_hydraulics.stop()
	var mixing: bool = enabled and city.vehicle_index == city.MIXER_TRUCK
	var mixer = city.vehicle_model.get_child(0) if mixing else null
	var stream: Node3D
	var loading: bool = mixing and city.concrete_plant.concrete_stream.visible
	var unloading: bool = mixing and city.concrete_unload_elapsed >= 1.0 and mixer.falling_concrete.visible
	if loading:
		stream = city.concrete_plant.concrete_stream
	elif unloading:
		stream = mixer.falling_concrete
	elif deployed and boom.active and city.construction_site.pump_stream.visible:
		stream = city.construction_site.pump_stream
	if mixing:
		if not is_instance_valid(mixer_drum):
			mixer_drum = _equipment_source(city, "Mixer drum", "res://audio/mixer_drum.wav")
		var gain := -18.0 if loading or city.mission_index == 1 else -26.0
		_play_equipment_source(mixer_drum, mixer.drum.global_position, 1.28 if unloading else .84, gain, delta)
	elif is_instance_valid(mixer_drum) and mixer_drum.playing:
		mixer_drum.stop()
	if stream:
		if not is_instance_valid(concrete_flow):
			concrete_flow = _equipment_source(city, "Concrete delivery", "res://audio/concrete_flow.wav")
		_play_equipment_source(concrete_flow, stream.global_position, .83 if loading else 1.0, -16.0 if mixing else -13.0, delta)
	elif is_instance_valid(concrete_flow) and concrete_flow.playing:
		concrete_flow.stop()

func _prepare_timber_contact(city: Node3D) -> void:
	if not is_instance_valid(timber_contact):
		timber_contact = AudioStreamPlayer3D.new()
		timber_contact.name = "Log contact"
		timber_contact.bus = &"Engines"
		timber_contact.unit_size = 7.0
		timber_contact.max_distance = 36.0
		timber_contact.max_db = -7.0
		city.add_child(timber_contact)

func play_timber_delivery(city: Node3D, at: Vector3) -> void:
	if not city.sound_on or city.paused or city.mode != "playing":
		return
	_prepare_timber_contact(city)
	timber_contact.global_position = at
	timber_contact.stream = preload("res://audio/log_unload.wav")
	timber_contact.volume_db = -11.0
	timber_contact.play()

func _update_timber(city: Node3D, enabled: bool, delta: float) -> void:
	var crane = city.timber_crane
	if not enabled or not crane or not crane.active:
		if timber_active:
			timber_pump.stop()
			timber_active = false
		# Delivery happens with the crane stowed.
		if not enabled and timber_contact and timber_contact.playing:
			timber_contact.stop()
		return
	if not is_instance_valid(timber_pump):
		timber_pump = _equipment_source(city, "Timber crane", "res://audio/excavator_hydraulics.wav")
		_prepare_timber_contact(city)
	var pose := Vector4(crane.slew.rotation.y, crane.boom.rotation.x, crane.knuckle.rotation.x, crane.opening)
	if timber_active and delta > 0.0:
		var motion := clampf(pose.distance_to(timber_pose) / delta, 0.0, 1.0)
		if motion > .001:
			_play_equipment_source(timber_pump, crane.ram.global_position, .8 + .23 * motion, -20 + 6 * motion, delta)
		elif timber_pump.playing:
			timber_pump.stop()
		if timber_holding != crane.holding:
			timber_contact.global_position = crane.stock.global_position
			timber_contact.stream = preload("res://audio/log_grip.wav") if crane.holding else preload("res://audio/log_settle.wav")
			timber_contact.volume_db = -14 if crane.holding else -10
			timber_contact.play()
	timber_active = true
	timber_pose = pose
	timber_holding = crane.holding

func _update_joint_audio(city: Node3D, active: bool, delta: float) -> void:
	# Measure actual articulation so a held wheel or blocked joint stays quiet.
	var angle: float = city.dumper_vehicle.rig.steering_degrees if active else NAN
	var travel := angle - last_joint_angle
	last_joint_angle = angle
	if is_nan(travel) or absf(travel) < .001 or delta <= 0.0:
		if is_instance_valid(steering_pump) and steering_pump.playing:
			steering_pump.stop()
		return
	if not is_instance_valid(steering_pump):
		steering_pump = _equipment_source(city, "Steering pump", "res://audio/excavator_hydraulics.wav")
	var mounts: Dictionary = city.dumper_vehicle.rig.roles
	var center: Vector3 = (mounts["steering_-1"].global_position + mounts["steering_1"].global_position
		+ mounts["steering_target_-1"].global_position + mounts["steering_target_1"].global_position) * .25
	var flow := minf(1.0, deg_to_rad(absf(travel)) / (delta * city.dumper_vehicle.Motion.MAX_STEER_RATE))
	_play_equipment_source(steering_pump, center, 1.08 + .24 * flow, -29 + 10 * flow, delta)

func _update_tipper(city: Node3D, enabled: bool, delta: float) -> void:
	var dumper: bool = enabled and city.vehicle_index == city.DUMPER
	if dumper and is_instance_valid(tipper_lift) and tipper_lift.playing:
		tipper_lift.stop()
	if dumper and city._dumper_controls() and city.dumper_vehicle.tipping and city.tipper_falling_gravel.emitting:
		var opening := smoothstep(39.0, 60.0, city.dumper_vehicle.rig.tip_degrees)
		_play_gravel_flow(city, sin(PI * opening), delta)
		return
	if not enabled or dumper or city.tipper_tip_elapsed <= 0.0:
		if is_instance_valid(tipper_lift) and tipper_lift.playing:
			tipper_lift.stop()
		if is_instance_valid(tipper_gravel) and tipper_gravel.playing:
			tipper_gravel.stop()
		return
	if not is_instance_valid(tipper_lift):
		tipper_lift = _equipment_source(city, "Bed lift", "res://audio/excavator_hydraulics.wav")
		_prepare_gravel_flow(city)
	# The bed follows a sine arc. Its signed speed passes through zero at the crest.
	var phase := clampf(city.tipper_tip_elapsed / city.TIPPER_CYCLE, 0.0, 1.0)
	var rate := cos(PI * phase)
	var pitch_scale := .72 + absf(rate) * (.34 if rate > 0 else .12)
	var gain := -25.0 + absf(rate) * (11.0 if rate > 0 else 7.0)
	var end_stage: Node3D = city.tipper_ram_stages.back()
	var center: Vector3 = city.tipper_ram.global_position.lerp(end_stage.global_position, .5)
	_play_equipment_source(tipper_lift, center, pitch_scale, gain, delta)
	# A resumed load can already be on the ground when the bed rises again.
	if city.tipper_falling_gravel.emitting:
		var flow: float = sin(PI * city.tipper_discharged)
		_play_gravel_flow(city, flow, delta)
	elif is_instance_valid(tipper_gravel) and tipper_gravel.playing:
		tipper_gravel.stop()

func _equipment_source(city: Node3D, label: String, path: String) -> AudioStreamPlayer3D:
	var source := AudioStreamPlayer3D.new()
	source.name = label
	source.stream = loop(path)
	source.unit_size = 7.0
	source.max_db = -7.0
	source.max_distance = 36.0
	source.bus = &"Engines"
	city.add_child(source)
	return source

func _prepare_gravel_flow(city: Node3D) -> void:
	if not is_instance_valid(tipper_gravel):
		tipper_gravel = _equipment_source(city, "Gravel discharge", "res://audio/grit_spreader.wav")

func _play_gravel_flow(city: Node3D, flow: float, delta: float) -> void:
	_prepare_gravel_flow(city)
	_play_equipment_source(tipper_gravel, city.tipper_falling_gravel.global_position, .75 + .12 * flow, -15.0 + 6.0 * flow, delta)

func _play_equipment_source(source: AudioStreamPlayer3D, at: Vector3, pitch: float, gain: float, delta: float) -> void:
	source.global_position = at
	var blend := 1.0 - exp(-delta * 10.0) if source.playing else 1.0
	source.pitch_scale = lerpf(source.pitch_scale, pitch, blend)
	source.volume_db = lerpf(source.volume_db, gain, blend)
	if not source.playing:
		source.play()

func _update_wipers(city: Node3D, driving: bool) -> void:
	var phase: float = city.wiper_phase
	if not driving or (city.wiper_pivots.is_empty() and city.shopper_wiper_parts.is_empty()) \
			or (is_zero_approx(phase) and maxf(city.weather.intensity.x, city.weather.intensity.y) < .06):
		if wiper_vehicle >= 0:
			wiper_slide.stop()
			wiper_flex.stop()
			wiper_vehicle = -1
		return
	if not is_instance_valid(wiper_slide):
		wiper_slide = _make_road_contact_player(city, "Wiper slide", "res://audio/wiper_slide.wav")
		wiper_flex = AudioStreamPlayer.new()
		wiper_flex.name = "Wiper reversal"
		wiper_flex.bus = wiper_slide.bus
		wiper_flex.stream = load("res://audio/wiper_flex.wav")
		city.add_child(wiper_flex)
	# The blades follow 1 - cos(phase), so their speed peaks mid-stroke.
	var rate := lerpf(2.0, 5.4, maxf(city.weather.intensity.x, city.weather.intensity.y))
	var pace := absf(sin(phase)) * rate / 5.4
	var gain := -21.0 if city._road_driver_view() else -32.0
	wiper_slide.volume_db = gain + linear_to_db(.04 + .96 * pace)
	wiper_slide.pitch_scale = .73 + .41 * pace
	if not wiper_slide.playing:
		wiper_slide.play()
	var returning := phase >= PI
	if wiper_vehicle == city.vehicle_index and returning != wiper_return:
		wiper_flex.volume_db = gain - 3.0
		wiper_flex.pitch_scale = 1.04 if returning else .89
		wiper_flex.play()
	wiper_vehicle = city.vehicle_index
	wiper_return = returning

func _update_forks(warehouse: Node3D, audible: bool, delta: float) -> void:
	var height: float = warehouse.carriage.position.y
	var travel := height - fork_height if fork_active else 0.0
	fork_height = height
	fork_active = audible
	if not audible and is_instance_valid(pallet_contact):
		pallet_contact.stop()
	if not audible or absf(travel) < .00001 or delta <= 0.0:
		if is_instance_valid(fork_lift) and fork_lift.playing:
			fork_lift.stop()
		return
	if not is_instance_valid(fork_lift):
		fork_lift = AudioStreamPlayer3D.new()
		fork_lift.name = "Fork hydraulics"
		fork_lift.bus = &"Engines"
		fork_lift.unit_size = 4.0
		fork_lift.max_db = -10.0
		fork_lift.max_distance = MOTOR_RANGE
		warehouse.carriage.add_child(fork_lift)
	var sound := loop("res://audio/fork_raise.wav" if travel > 0 else "res://audio/fork_lower.wav")
	if fork_lift.stream != sound:
		fork_lift.stream = sound
	var pace := smoothstep(0.0, .75, absf(travel)/delta)
	fork_lift.pitch_scale = .81 + .22 * pace
	fork_lift.volume_db = -24.0 + 9.0 * pace - street_loss_db
	if not fork_lift.playing:
		fork_lift.play()

func play_pallet_contact(warehouse: Node3D, pickup: bool) -> void:
	if not is_instance_valid(pallet_contact):
		pallet_contact = AudioStreamPlayer3D.new()
		pallet_contact.name = "Fork pallet contact"
		pallet_contact.bus = &"Traffic and radio"
		pallet_contact.unit_size = 4.0
		pallet_contact.max_distance = 28.0
		pallet_contact.max_db = -5.0
		pallet_contact.stream = load("res://audio/pallet_contact.wav")
		warehouse.add_child(pallet_contact)
	pallet_contact.position = warehouse.loader.position + Vector3(0, warehouse.carriage.position.y, warehouse.FORK_OFFSET)
	pallet_contact.pitch_scale = 1.12 if pickup else .86
	pallet_contact.volume_db = -12.0 if pickup else -8.0
	pallet_contact.play()

func _update_harvest_audio(farm: Node3D, playing: bool, delta: float) -> void:
	if not playing and is_instance_valid(grain_delivery):
		grain_delivery.stop()
	if not playing or not farm.driving or not farm.reaping:
		if is_instance_valid(combine_header) and combine_header.playing:
			combine_header.stop()
		return
	if not is_instance_valid(combine_header):
		combine_header = AudioStreamPlayer3D.new()
		combine_header.name = "Cutter bar"
		combine_header.bus = &"Engines"
		combine_header.unit_size = 6.0
		combine_header.max_db = -10.0
		combine_header.stream = loop("res://audio/combine_header.wav")
		farm.reel_pivot.add_child(combine_header)
	var pace := smoothstep(.05, 3.4, farm.drive_speed)
	var weight := 1.0 - exp(-delta * 12.0) if combine_header.playing else 1.0
	combine_header.pitch_scale = lerpf(combine_header.pitch_scale, .78 + .32 * pace, weight)
	combine_header.volume_db = -23.0 + 8.0 * pace
	if not combine_header.playing:
		combine_header.play()

func play_grain_delivery(farm: Node3D) -> void:
	if not is_instance_valid(grain_delivery):
		grain_delivery = AudioStreamPlayer3D.new()
		grain_delivery.name = "Barley intake"
		grain_delivery.bus = &"Traffic and radio"
		grain_delivery.unit_size = 7.0
		grain_delivery.volume_db = -10.0
		grain_delivery.max_db = -7.0
		grain_delivery.max_distance = 36.0
		grain_delivery.stream = load("res://audio/barley_grate.wav")
		grain_delivery.position = farm.DELIVERY
		farm.add_child(grain_delivery)
	grain_delivery.play()

func _update_fire_hose(city: Node3D, enabled: bool) -> void:
	if not enabled or not city.practice_hose.visible or not city.practice_spray.emitting:
		if is_instance_valid(fire_hose) and fire_hose.playing:
			fire_hose.stop()
		return
	if not is_instance_valid(fire_hose):
		fire_hose = AudioStreamPlayer3D.new()
		fire_hose.name = "Fire hose jet"
		fire_hose.bus = &"Traffic and radio"
		fire_hose.unit_size = 8.0
		fire_hose.max_distance = 42.0
		fire_hose.volume_db = -10.0
		fire_hose.max_db = -6.0
		fire_hose.stream = load("res://audio/fire_hose.wav")
		city.practice_spray.add_child(fire_hose)
	if not fire_hose.playing and city.hose_seconds < fire_hose.stream.get_length():
		fire_hose.play(city.hose_seconds)

func _update_vacuum_cycle(city: Node3D, enabled: bool) -> void:
	if not enabled or city.vacuum_elapsed <= 0.0:
		if is_instance_valid(vacuum_cycle) and vacuum_cycle.playing:
			vacuum_cycle.stop()
		return
	if not is_instance_valid(vacuum_cycle):
		vacuum_cycle = AudioStreamPlayer3D.new()
		vacuum_cycle.unit_size = 7.0
		vacuum_cycle.max_db = -7.0
		vacuum_cycle.max_distance = 36.0
		vacuum_cycle.name = "Drain hose and pump"
		vacuum_cycle.bus = &"Engines"
		vacuum_cycle.volume_db = -10.0
		vacuum_cycle.stream = load("res://audio/vacuum_cycle.wav")
		city.add_child(vacuum_cycle)
	vacuum_cycle.global_position = city.vacuum_hose.global_position
	# Resume at the current hose position after pausing or enabling sound.
	if not vacuum_cycle.playing and city.vacuum_elapsed < vacuum_cycle.stream.get_length():
		vacuum_cycle.play(city.vacuum_elapsed)

func sweep_leaf(city: Node3D, point: Vector3, pile: bool) -> void:
	if city.mode != "playing" or city.paused or city.listener.global_position.distance_squared_to(point) > 225.0:
		return
	if not leaf_rustle:
		leaf_rustle = AudioStreamPlayer3D.new()
		leaf_rustle.name = "Leaves under brushes"
		leaf_rustle.stream = preload("res://audio/leaf_sweep.wav")
		leaf_rustle.bus = &"Traffic and radio"
		leaf_rustle.unit_size = 3.0
		leaf_rustle.max_distance = 15.0
		city.add_child(leaf_rustle)
	leaf_rustle.global_position = point
	leaf_rustle.volume_db = (-10.0 if pile else -18.0) - street_loss_db
	leaf_rustle.pitch_scale = (1.0 if pile else 1.32) + .08 * sin(point.x + point.z)
	leaf_rustle.play()

func _update_patrol_brush(sweeper: Node3D, audible: bool) -> void:
	var brush: Node3D = sweeper.brushes[0]
	var angle := brush.rotation.y
	var previous: float = brush.get_meta("last_brush_angle", angle)
	brush.set_meta("last_brush_angle", angle)
	if audible and not is_equal_approx(previous, angle):
		if not is_instance_valid(patrol_brush_audio):
			patrol_brush_audio = _make_player(sweeper.vehicle)
			patrol_brush_audio.name = "Patrol brushes"
			patrol_brush_audio.stream = loop("res://audio/sweeper_brush.wav")
			patrol_brush_audio.pitch_scale = .91
		patrol_brush_audio.global_position = _tool_center(sweeper.brushes)
		patrol_brush_audio.volume_db = -18.0 - street_loss_db
		if not patrol_brush_audio.playing:
			patrol_brush_audio.play()
	elif is_instance_valid(patrol_brush_audio) and patrol_brush_audio.playing:
		patrol_brush_audio.stop()

func _tool_center(parts: Array) -> Vector3:
	var center := Vector3.ZERO
	for part: Node3D in parts:
		center += part.global_position
	return center / parts.size()

func _update_roadwork(city: Node3D, enabled: bool, speed: float, delta: float) -> void:
	var load_factor := smoothstep(0.0, 4.0, speed)
	if enabled and city.vehicle_index == city.SWEEPER and speed > .01 and not city.player_sweeper_brushes.is_empty():
		if not is_instance_valid(brush_audio):
			brush_audio = _equipment_source(city, "Gutter brushes", "res://audio/sweeper_brush.wav")
		_play_equipment_source(brush_audio, _tool_center(city.player_sweeper_brushes), .78 + .45 * load_factor, -21.0 + 6.0 * load_factor, delta)
	elif is_instance_valid(brush_audio) and brush_audio.playing:
		brush_audio.stop()
	if enabled and city.vehicle_index == city.PAVER and city.paver_feed_rate > .01 and delta > 0.0 and not city.paver_augers.is_empty():
		if not is_instance_valid(paver_feed):
			paver_feed = _equipment_source(city, "Asphalt conveyor", "res://audio/paver_feed.wav")
		var feed := smoothstep(0.0, 3.0, city.paver_feed_rate)
		_play_equipment_source(paver_feed, _tool_center(city.paver_augers), .76 + .58 * feed, -21.0 + 6.0 * feed, delta)
	elif is_instance_valid(paver_feed) and paver_feed.playing:
		paver_feed.stop()
	if enabled and city.vehicle_index == city.ROAD_MILL and is_instance_valid(city.mill_drum) and is_instance_valid(city.mill_discharge) and not city.mill_discharge.is_stopped():
		if not is_instance_valid(asphalt_cut):
			asphalt_cut = _equipment_source(city, "Asphalt cutter", "res://audio/asphalt_cut.wav")
		_play_equipment_source(asphalt_cut, city.mill_drum.global_position, 1.0, -17.0 + 5.0 * load_factor, delta)
	elif is_instance_valid(asphalt_cut) and asphalt_cut.playing:
		asphalt_cut.stop()
	var sprayer: Node3D
	if enabled and city.vehicle_index == city.ROAD_MARKER:
		if is_instance_valid(city.crosswalk_bar) and city.crosswalk_bar.visible:
			sprayer = city.crosswalk_bar
		elif is_instance_valid(city.road_marker_spray) and city.road_marker_spray.visible:
			sprayer = city.road_marker_spray
	if sprayer:
		if not is_instance_valid(stripe_spray):
			stripe_spray = _equipment_source(city, "Stripe spray", "res://audio/stripe_spray.wav")
		_play_equipment_source(stripe_spray, sprayer.global_position, .96 + .08 * load_factor, -19.0 + 4.0 * load_factor, delta)
	elif is_instance_valid(stripe_spray) and stripe_spray.playing:
		stripe_spray.stop()

func mower_contact(city: Node3D) -> void:
	# The mowing mask extends under roads. Check the physical surface too.
	var edge: Vector3 = city.ambulance.to_global(DECK_CENTER)
	edge.y = city._surface_height(edge.x, edge.z)
	if city._grass_underfoot(edge):
		mowing_contact_pending = true
		mowing_left = clampf(.34 / maxf(.1, absf(city.speed)), .13, .45)

func _update_mower(city: Node3D, driving: bool, delta: float) -> void:
	# A fresh contact occurred at the end of this simulation step.
	if not mowing_contact_pending:
		mowing_left -= delta
	mowing_contact_pending = false
	if not driving or absf(city.speed) < .05 or city.weather.snow >= .12 or mowing_left <= 0.0:
		mowing_left = 0.0
		if is_instance_valid(mower_cut):
			mower_cut.stop()
		return
	if not is_instance_valid(mower_cut):
		mower_cut = _equipment_source(city, "Grass clippings", "res://audio/mower_cut.wav")
	var load_factor := smoothstep(.05, 3.2, absf(city.speed))
	var gain := -23 + 8 * load_factor + linear_to_db(minf(1, mowing_left / .09))
	_play_equipment_source(mower_cut, city.ambulance.to_global(DECK_CENTER), 1.04 - .09 * load_factor, gain, delta)

func plough_contact(city: Node3D) -> void:
	# Bridge one quarter-metre snow texel, with a short tail at walking speed.
	plough_contact_pending = true
	plough_left = clampf(.3 / maxf(.1, city.speed), .09, .32)
	plough_vehicle = city.vehicle_index

func _update_plough(city: Node3D, driving: bool, delta: float) -> void:
	# A fresh contact occurred at the end of this simulation step.
	if not plough_contact_pending:
		plough_left -= delta
	plough_contact_pending = false
	if not driving or city.speed <= .12 or city.weather.snow < .12 or plough_left <= 0.0:
		plough_left = 0.0
		if is_instance_valid(plough):
			plough.stop()
		return
	if not is_instance_valid(plough):
		plough = _equipment_source(city, "Snow blade", "res://audio/plough.wav")
	var edge: Vector3 = city.vehicle_model.to_global((city.blade_left + city.blade_right) * .5)
	var pace := smoothstep(.12, 6.0, city.speed)
	var pitch := .72 if plough_vehicle == city.BULLDOZER else .92
	_play_equipment_source(plough, edge, pitch + .26 * pace, -24 + 9 * pace + 4 * city.weather.snow, delta)

func _update_snow_discharge(city: Node3D, enabled: bool, speed: float, delta: float) -> void:
	if enabled and is_instance_valid(city.blower_discharge) and city.blower_discharge.emitting:
		if not is_instance_valid(snow_discharge):
			snow_discharge = _equipment_source(city, "Snow discharge", "res://audio/snow_discharge.wav")
		var load_factor := smoothstep(0.0, 6.0, speed)
		_play_equipment_source(snow_discharge, city.blower_discharge.global_position, .93 + .14 * load_factor, -17.0 + 6.0 * load_factor, delta)
	elif is_instance_valid(snow_discharge) and snow_discharge.playing:
		# Bridge brief gaps between adjacent cells in the snow mask.
		snow_discharge.volume_db -= delta * 110.0
		if not enabled or snow_discharge.volume_db <= -48.0:
			snow_discharge.stop()

func _make_road_contact_player(city: Node3D, label: String, path: String) -> AudioStreamPlayer:
	var player := AudioStreamPlayer.new()
	player.name = label
	player.bus = &"Traffic and radio"
	player.stream = loop(path)
	city.add_child(player)
	return player

func _set_road_contact_sound(player: AudioStreamPlayer, pitch_scale: float, gain: float, delta: float) -> void:
	var blend := 1.0 - exp(-delta * 10.0) if player.playing else 1.0
	player.pitch_scale = lerpf(player.pitch_scale, pitch_scale, blend)
	player.volume_db = lerpf(player.volume_db, gain, blend)
	if not player.playing:
		player.play()

func stop_driver_motor(actor: Node3D) -> void:
	_stop_switches()
	if reverse_gear:
		reverse_gear.stop()
	_reset_racing_gear()
	if not actor.has_meta("motor_player"):
		return
	var emitter: AudioStreamPlayer3D = actor.get_meta("motor_player")
	emitter.stop()
	emitter.set_meta("motor_previous_speed", 0.0)

func _make_player(actor: Node3D) -> AudioStreamPlayer3D:
	var player := AudioStreamPlayer3D.new()
	player.name="Vehicle motor"
	player.bus=&"Engines"
	player.position=MOTOR_OFFSET
	player.unit_size=3.0
	player.max_distance=MOTOR_RANGE
	actor.add_child(player)
	return player

func _drive(player: AudioStreamPlayer3D, data: Dictionary, speed: float, load_kg: float, enabled: bool, delta: float, traffic: bool, engine_load := 0.0, road_vehicle := false) -> void:
	var racing_idle: bool = not traffic and data.variant == "porsje_917"
	var monster_exhaust: bool = not traffic and data.variant == "monster_truck"
	var pace := absf(speed)
	var combustion_idle: bool = road_vehicle and data.kind != "electric"
	if not enabled or not data.motorized or (pace < .03 and not combustion_idle and not racing_idle and not monster_exhaust):
		if player.playing:
			player.stop()
		player.set_meta("motor_previous_speed",speed)
		return
	var attenuation := AudioStreamPlayer3D.ATTENUATION_INVERSE_DISTANCE if traffic or racing_idle else AudioStreamPlayer3D.ATTENUATION_DISABLED
	if player.attenuation_model != attenuation:
		player.attenuation_model = attenuation
	var stream := loop(data.engine)
	var switching_stream := player.stream != stream
	if switching_stream:
		player.stream = stream
		if racing_idle:
			player.pitch_scale = pitch(data, speed, load_kg)
	var start_loss := 0.0
	if road_vehicle and not traffic and starter and starter.playing:
		var progress := starter.get_playback_position() / starter.stream.get_length()
		start_loss = 18.0 * (1.0 - smoothstep(.45, .90, progress))
	if monster_exhaust:
		if not player.playing:
			player.pitch_scale = .68
			player.play()
		var road_rpm := clampf(pace / 18.0, 0.0, 1.0)
		var revs := .68 + 1.65 * road_rpm + .48 * engine_load
		player.pitch_scale = move_toward(player.pitch_scale, revs, delta * (2.8 if engine_load > 0.0 else 1.6))
		player.volume_db = -17.0 - start_loss + clampf(pace / 12.0, 0.0, 1.0) * 5.0 + float(data.engine_gain_db) + 2.0 * engine_load
		return
	var previous: float = player.get_meta("motor_previous_speed",speed)
	var acceleration := clampf((pace-absf(previous))/maxf(delta,.001),0,3.0)
	player.set_meta("motor_previous_speed",speed)
	var player_road := road_vehicle and not traffic
	var target := pitch(data, speed, load_kg, racing_gear if player_road else -1)+acceleration*.035
	if player_road and not racing_idle:
		target *= 1.0 + .09 * (engine_load - 1.0)
	if data.variant == "combine":
		target += .12 * engine_load
	player.pitch_scale = target if not player.playing and not racing_idle else lerpf(player.pitch_scale, target, 1.0 - exp(-delta * 7.0))
	var burden := clampf(load_kg/data.mass,0,1)
	var gain := (-24.0 - street_loss_db if traffic else -17.0 - start_loss) + clampf(pace / 12.0, 0, 1) * 5.0 + burden * 2.0 + float(data.engine_gain_db)
	if racing_idle:
		var rolling := clampf(pace / 5.0, 0.0, 1.0)
		gain -= 5.0 * (1.0 - rolling)
		gain += rolling * lerpf(-5.0, 2.0, engine_load)
		if player.playing and not switching_stream:
			gain = lerpf(player.volume_db, gain, 1.0 - exp(-delta * 9.0))
	if data.variant == "combine":
		gain += 4.0 * engine_load
	elif road_vehicle and not racing_idle:
		if player_road:
			gain += (1.8 if data.kind == "electric" else 4.0) * (engine_load - 1.0)
		if combustion_idle:
			gain -= (7.0 if traffic else 5.0) * (1.0 - smoothstep(0.0, 3.0, pace))
		if player.playing and not switching_stream:
			gain = lerpf(player.volume_db, gain, 1.0 - exp(-delta * 9.0))
	player.volume_db = gain
	if not player.playing: player.play()

func _special_motor(actor: Node3D, data: Dictionary, enabled: bool, delta: float,
		local_driver := false, engine_load := 0.0) -> void:
	if not is_instance_valid(actor): return
	var position := actor.global_position
	var previous: Vector3 = actor.get_meta("motor_previous_position", position)
	var pace := position.distance_to(previous) / maxf(delta, .001)
	actor.set_meta("motor_previous_position", position)
	_machine_motor(actor, data, enabled, delta, pace, local_driver, engine_load)

func _update_rollers(site, listener: Vector3, playing: bool, delta: float) -> void:
	var speeds: Vector2 = site.roller_speeds if playing and delta > 0.0 else Vector2.ZERO
	if speeds == Vector2.ZERO and not rollers_moving:
		return
	rollers_moving = speeds != Vector2.ZERO
	_machine_motor(site.large, roller_profile, speeds.x > 0 and _motor_in_range(site.large, listener), delta, speeds.x)
	_machine_motor(site.small, tandem_profile, speeds.y > 0 and _motor_in_range(site.small, listener), delta, speeds.y)

func in_earshot(city: Node3D, source: AudioStreamPlayer3D) -> bool:
	return source.global_position.distance_squared_to(city.listener.global_position) < source.max_distance ** 2

func site_warning(city: Node3D, source: AudioStreamPlayer3D, reversing: bool) -> void:
	if not is_instance_valid(source):
		return
	var audible := reversing and in_earshot(city, source)
	if audible:
		source.volume_db = REVERSE_DB - street_loss_db
	city._set_reverse_warning(source, audible)

func site_motor(city: Node3D, actor: Node3D, data: Dictionary, travel: float, delta: float) -> void:
	var pace := absf(travel) / delta if delta > 0 else 0.0
	if pace < .03 and not actor.has_meta("special_motor_player"):
		return
	var audible := pace >= .03 and _motor_in_range(actor, city.listener.global_position)
	_machine_motor(actor, data, audible, delta, pace)

func _machine_motor(actor: Node3D, data: Dictionary, enabled: bool, delta: float, pace: float,
		local_driver := false, engine_load := 0.0) -> void:
	var audible := enabled and actor.is_visible_in_tree()
	var motor: AudioStreamPlayer3D = actor.get_meta("special_motor_player") if actor.has_meta("special_motor_player") else null
	if not is_instance_valid(motor):
		if not audible or pace < .03 or not data.motorized:
			return
		motor = _make_player(actor)
		actor.set_meta("special_motor_player", motor)
	_drive(motor, data, pace, 0.0, audible, delta, not local_driver, engine_load)
