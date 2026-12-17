extends RefCounted
## Explicit fixed fittings of the milling job's support truck only.
## Wheels, driver, TipBed, TipRam, glazing and optical lenses stay separate.
const Batcher := preload("res://scripts/parked_vehicle_batch.gd")
const LABEL := "Milling support fixed fittings"
const PREFIXES := [
	"Cab ","Chassis ","Dashboard upper pad","Door handle","Door window bonded seal","Door window surround",
	"Exhaust ","Fox and hills cab mural","Front axle","Front bumper","Front chassis","Front leaf spring",
	"Fuel ","Grille bar","Leaf spring axle clamp","Lower air intake","Lower bumper","Lower intake louvre",
	"Mirror bracket","Mirror housing","Mudflap ","Mudguard ","Perforated exhaust heat shield","Radiator lower shield",
	"Ram chassis crossmember","Ram lower clevis plate","Ram lower pivot pin","Rear cab ","Rear crossmember",
	"Rear combination housing","Rear side reflector housing","Rear side reflector screw","Rear tandem mudguard",
	"Rear wheel rubber mudflap","Recessed grille","Recessed tow cover","Roof bar foot","Roof cable gland ",
	"Roof spotlight bar","Roof spotlight cable","Roof spotlight housing","Roof spotlight mount","Roof spotlight rim",
	"Side underrun guard","Silver door stripe","Steering tie rod","Step grip","Tipper headlamp housing",
	"Tipper headlamp retaining rims","Tipper hydraulic hose crimp","Tipper hydraulic valve block",
	"Tipper hydraulic valve mounting bolt","Tipper pressure valve hex","Tipping hinge pin retainer","Windscreen bonded seal"
]
static func selected(part:MeshInstance3D,model:Node3D) -> bool:
	var imported := model.get_node_or_null("Harbor Town tipper")
	# Nested mechanisms and runtime occupants are deliberately outside this scope.
	return imported!=null and part.get_parent()==imported and PREFIXES.any(func(prefix:String)->bool:return String(part.name).begins_with(prefix))

static func fit(model:Node3D) -> Vector2i:
	if model.has_node(LABEL):return Vector2i.ZERO
	var separate:Array[Node3D]=[]
	for part:MeshInstance3D in model.find_children("*","MeshInstance3D",true,false):
		if not selected(part,model):separate.append(part)
	var count := Batcher.build(model,"",separate,false,true)
	if count.x>0:model.get_node("Batched park geometry").name=LABEL
	return count
