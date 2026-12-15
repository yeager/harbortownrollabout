extends OccluderInstance3D
## Static coverage; the shared camera guard handles entry/near-plane safety.
var core_bounds := AABB()
var coverage_enabled := true

func set_enabled(enabled: bool) -> void:
	coverage_enabled = enabled
	if visible != enabled:
		visible = enabled
