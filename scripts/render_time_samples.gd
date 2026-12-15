extends RefCounted
## Only the render thread writes the arrays. Read them after finish() has
## drained all preceding callbacks, never during the measured interval.

var cpu := PackedFloat64Array()
var gpu := PackedFloat64Array()
var viewport: RID

func begin(target: RID) -> void:
	viewport = target
	RenderingServer.viewport_set_measure_render_time(viewport, true)

func sample() -> void:
	RenderingServer.call_on_render_thread(_read_timers)

func _read_timers() -> void:
	cpu.append(RenderingServer.viewport_get_measured_render_time_cpu(viewport))
	gpu.append(RenderingServer.viewport_get_measured_render_time_gpu(viewport))

func finish(expected: int) -> bool:
	# One synchronous read fences the queue, including the final callback.
	RenderingServer.viewport_get_measured_render_time_cpu(viewport)
	RenderingServer.viewport_set_measure_render_time(viewport, false)
	return cpu.size() == expected and gpu.size() == expected
