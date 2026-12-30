extends RefCounted
## Approximate operating masses in kg, including the rider on two-wheelers.
const KG := {
	"performance_4x4": 2600.0,
	"motocross": 165.0,
	"trail_buggy": 700.0,
	"muscle_coupe": 1700.0,
	"classic_pickup": 1850.0,
	"trail_suv": 2150.0,
	"grand_tourer": 1850.0,
	"stainless_coupe": 1250.0,
	"golf_cart": 415.0,
	"tuk_tuk": 385.0,
	"articulated_dumper":31400.0,
	"fait_pinna": 970.0,
	"renaud_tindra": 995.0,
	"toya_ylva": 1110.0,
	"voksmark_glimt": 1290.0,
	"pejo_tour": 1440.0,
	"skova_otta": 1410.0,
	"volva_sal": 1640.0,
	"nissla_juni": 1360.0,
	"dassa_dunge": 1530.0,
	"citron_brygga": 1620.0,
	"sandcat": 6510,
	"container_truck_model": 12500.0,
	"hooklift_truck":11500.0,
	"porsje_917": 850,
	"merseda_maybar": 2400,
	"heavy_recovery": 28000,
	"chevray_g20": 2250,
	"teslo_sybertrak": 3000,
	"foord_t": 650, "aventaro": 1650, "porsje_911_turbo86": 1335, "willis_jip": 1110, "bentli_continentale": 2245, "adrio_matrex": 3500, "viarello_huntsman": 440, "peterbild_379": 16400,
	"ambulance": 4100, "polisbil": 1820, "brandbil": 16500, "luxury_suv": 2475,
	"taxi": 1740, "bargare": 7200, "sport_sedan": 1250, "classic_estate": 1380,
	"classic_fastback": 970, "electric_sedan": 2160, "city_bus": 13200, "snowmobile": 320,
	"police_suv": 2110, "track_coupe": 1480, "ice_cream_van": 3350,
	"harly": 317,
	"police_motorcycle": 345, "doctor_suv": 2280,
	"compact_convertible": 1370, "classic_moped": 115, "monster_truck": 5400,
	"a_traktor": 1530, "raggarbil": 1930, "wheel_loader": 19800,
	"farm_tractor": 6800, "food_truck_road": 4650, "ride_on_mower": 295,
	"shopping_trike": 185, "refuse_truck": 14200, "traffic_suv_blue": 2450, "traffic_suv_silver": 2450,
	"cyklist": 88, "dam_pickup": 2870, "rally_coupe": 1290, "multum": 1370, "vovlo_434": 1090, "family_estate": 1710, "tipper": 12400, "bulldozer": 18900, "gullwing": 1620, "asphalt_paver": 16800, "concrete_mixer": 14700, "ladder_truck": 24500, "work_vehicle_yard": 27500, "street_sweeper": 2700,
}
# Indices are persistent vehicle IDs; shared procedural scenes have distinct masses.
const ROAD_VARIANT_KG := {38:13200.0,39:16400.0,40:8900.0,41:14000.0,42:31000.0,58:11500.0}

const EXCAVATOR_KG := 92000.0
const TRAM_KG := 42000.0
const LAUNCH_KG := 850.0
const SCOOTER_KG := 75.0
const FERRY_KG := 48000.0
const PATROL_HELICOPTER_KG := 3200.0

static func for_model(path: String) -> float:
	return KG[path.get_file().get_basename()]

static func for_road_vehicle(path: String, index: int) -> float:
	if index==52: return for_model(path)+3100.0
	return ROAD_VARIANT_KG.get(index,for_model(path))

## Larger vehicles have larger engines and brakes. Payload adds inertia only.
static func road_response(empty_kg: float, load_kg := 0.0) -> float:
	return pow(1600.0 / empty_kg, .16) * empty_kg / (empty_kg + load_kg)

## Normal collision impulse, projected onto each vehicle's rolling direction.
static func contact_speeds(player_speed: float, traffic_speed: float, player_axis: Vector3, traffic_axis: Vector3, normal: Vector3, player_mass: float, traffic_mass: float) -> Vector2:
	var a := player_axis.dot(normal)
	var b := traffic_axis.dot(normal)
	var closing := player_speed*a - traffic_speed*b
	if closing <= 0.0: return Vector2(player_speed,traffic_speed)
	var impulse := 1.12 * closing / (1.0/player_mass + 1.0/traffic_mass)
	return Vector2(player_speed - impulse*a/player_mass, maxf(0.0, traffic_speed + impulse*b/traffic_mass))
