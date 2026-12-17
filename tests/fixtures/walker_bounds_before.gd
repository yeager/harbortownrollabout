# Frozen pre-cache bounds function, 2026-12-16; differential oracle only.
extends RefCounted
var parked_cars:Array[Node3D]=[]
var parked_footprints:Array[Rect2]=[]
func _walker_parked_bounds() -> Array[Rect2]:
	var bounds: Array[Rect2] = []
	for i in parked_cars.size():
		var pose := parked_cars[i].global_transform
		if pose.basis.y.x != 0.0 or pose.basis.y.z != 0.0:
			bounds.append(Rect2())
			continue
		var local := parked_footprints[i].grow(.4)
		var world := pose * AABB(Vector3(local.position.x, 0, local.position.y), Vector3(local.size.x, 0, local.size.y))
		bounds.append(Rect2(world.position.x, world.position.z, world.size.x, world.size.z).grow(.01))
	return bounds
