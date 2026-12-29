extends Node
## Disabling one blocker rebuilds asynchronously. Bypass the viewport while
## inside a shell so stale occlusion results cannot hide the outside world.
const SolidCore := preload("res://scripts/solid_core_occluder.gd")

var cores: Array[Node] = []
var requested_enabled := false

# Rebuilt with the static city list. The local test still decides clearance
# for rotated walls, large near planes and cameras close to a shell.
var standard_bounds: Array[AABB] = []

func prepare_static_bounds() -> void:
	standard_bounds.clear()
	for item in cores:
		var core := item as SolidCore
		var home := core.get_parent() as Node3D
		standard_bounds.append((home.global_transform * core.core_bounds.grow(1.0)).grow(.01))

func _ready() -> void:
	process_priority = 200
	process_mode = Node.PROCESS_MODE_ALWAYS

func refresh() -> void:
	refresh_viewport(get_viewport())

func refresh_viewport(viewport: Viewport) -> void:
	var camera := viewport.get_camera_3d()
	var inside := false
	if requested_enabled and camera != null:
		var eye := camera.global_position
		var clearance := maxf(1.0, camera.near * 2.0)
		var prepared := clearance == 1.0 and standard_bounds.size() == cores.size()
		for i in cores.size():
			if prepared and not standard_bounds[i].has_point(eye):
				continue
			var item := cores[i]
			if not is_instance_valid(item):
				continue
			var core := item as SolidCore
			if not core.coverage_enabled:
				continue
			var home := core.get_parent() as Node3D
			var bounds: AABB = core.core_bounds
			if bounds.grow(clearance).has_point(home.to_local(eye)):
				inside = true
				break
	var wanted := requested_enabled and not inside
	if viewport.use_occlusion_culling != wanted:
		viewport.use_occlusion_culling = wanted

func _process(_delta: float) -> void:
	refresh()
