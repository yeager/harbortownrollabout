extends Node
## Disabling one blocker rebuilds asynchronously. Bypass the viewport while
## inside a shell so stale occlusion results cannot hide the outside world.
const SolidCore := preload("res://scripts/solid_core_occluder.gd")

var cores: Array[Node] = []
var requested_enabled := false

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
		for item in cores:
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
