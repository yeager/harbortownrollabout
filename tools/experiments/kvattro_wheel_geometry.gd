extends RefCounted
## Inactive candidate: immutable metal/rubber valve details within each rigged wheel.
const Batcher = preload("res://scripts/parked_vehicle_batch.gd")
const PREFIXES = ["Wheel bolt", "Wheel hub", "Wheel spoke", "Tyre valve stem", "Tyre valve cap"]
static func fit(wheels:Array[Node3D]) -> Vector2i:
	var total:=Vector2i.ZERO
	for wheel in wheels:
		if wheel.has_node("Kvattro grouped wheel trim"):continue
		var selected:Array[MeshInstance3D]=[]
		for part:MeshInstance3D in wheel.find_children("*","MeshInstance3D",true,false):
			if PREFIXES.any(func(prefix:String)->bool:return String(part.name).begins_with(prefix)):
				selected.append(part)
		assert(not selected.is_empty())
		total+=Batcher.build(wheel,"",[],false,true,selected,"Kvattro grouped wheel trim")
	return total
