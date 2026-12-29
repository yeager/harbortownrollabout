extends RefCounted

const CELL_SIZE := 16.0

static func cells(bounds: AABB, margin: float) -> Rect2i:
	var expanded := bounds if margin == 0.0 else bounds.grow(margin)
	var start := expanded.position
	var finish := expanded.end
	var low := Vector2i(floori(start.x / CELL_SIZE), floori(start.z / CELL_SIZE))
	var high := Vector2i(floori(finish.x / CELL_SIZE), floori(finish.z / CELL_SIZE))
	return Rect2i(low, high - low + Vector2i.ONE)
