extends RefCounted
## Only immutable metal trim inside each already-rigged Passaro wheel.
## Tyres retain their runtime dirt materials; calipers stay on the knuckle.
const Batcher = preload("res://scripts/parked_vehicle_batch.gd")
const PREFIXES = ["Alloy wheel", "Wheel hub", "Wheel bolt", "Tire valve stem", "Tire valve cap", "Brake disc"]

static func fit(wheels: Array[Node3D]) -> Vector2i:
	var total := Vector2i.ZERO
	for wheel in wheels:
		if wheel.has_node("Batched park geometry"):
			continue
		var separate: Array[Node3D] = []
		for part: MeshInstance3D in wheel.find_children("*", "MeshInstance3D", true, false):
			if not PREFIXES.any(func(prefix: String) -> bool: return String(part.name).begins_with(prefix)):
				separate.append(part)
		total += Batcher.build(wheel, "", separate, false, true)
	return total
