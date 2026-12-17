extends RefCounted
## Immutable imported body fittings only; retain source nodes and native LOD indices.
## Prototype caller is opt-in until actual city image/timing gates are reviewed.
const Batcher=preload("res://scripts/parked_vehicle_batch.gd")
const PREFIXES=[
	"Cab shell","Cab dashboard","Windshield gasket","Sun visor","Front bumper",
	"Grille recess","Grille horizontal surround","Grille end surround","Grille louvre support","Radiator louvre",
	"Ladder chassis","Compactor body","Rear hopper floor","Hopper cheek","Hopper floor rivet","Hopper panel rivet",
	"Cab door shut line","Door window gasket","Door handle recess","Door pull",
	"Mirror mounting foot","Mirror arm","Mirror carrier","Main mirror shell","Wide angle mirror shell",
	"Cab step","Step grip rib","Step support","Cab grab rail mount","Cab grab rail",
	"Front lamp carrier","Front lamp bezel","Front wheel arch trim",
	"Rear mudguard","Mudguard support","Mud flap carrier","Rear rubber mud flap","Mud flap retaining strip","Mud flap fastener",
	"Sideguard chassis bracket","Sideguard upright","Sideguard rail","Sideguard end cap","Sideguard mounting bolt",
	"Footboard perimeter rail","Footboard end rail","Footboard open-grid web","Footboard open-grid crossbar","Footboard brace",
	"Rear grab handle mounting shoe","Rear grab handle shoe bolt","Rear grab handle mount","Rear grab handle grip collar","Rear grab handle grip","Rear grab handle",
	"Rear lamp mounting plate","Rear lamp gasket","Rear lamp retaining screw",
	"Side reflector mount","Side reflector prism","Reflector retaining screw","Rear reflector mounting base","Rear reflector lens prism",
	"Side marker housing","Reflective tape","Registration plate bracket","Rear plate lamp housing",
	"Rear camera mounting plate","Rear camera mount screw","Rear camera weather housing","Rear camera visor","Rear camera cable gland"
]
static func selected(part:MeshInstance3D,model:Node3D) -> bool:
	var cursor:Node=part
	while cursor!=model:
		if String(cursor.name)=="LoadingCombPivot":return false
		cursor=cursor.get_parent()
	return PREFIXES.any(func(prefix:String) -> bool:return String(part.name).begins_with(prefix))

static func fit(model:Node3D) -> Vector2i:
	if model.has_node("Batched park geometry"):return Vector2i.ZERO
	var separate:Array[Node3D]=[]
	for part:MeshInstance3D in model.find_children("*","MeshInstance3D",true,false):
		if not selected(part,model):separate.append(part)
	return Batcher.build(model,"",separate,false,true)
