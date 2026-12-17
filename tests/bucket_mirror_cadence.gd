extends SceneTree

class Probe extends "res://vehicles/bucket_mirrors.gd":
	var requests := 0

	func _set_visibility(_index: int, _primary: bool, _wide: bool) -> void:
		requests += 1

func _initialize() -> void:
	check.call_deferred()

func check() -> void:
	var probe := Probe.new()
	root.add_child(probe)
	var camera := Camera3D.new()
	root.add_child(camera)
	var screen := MeshInstance3D.new()
	probe.add_child(screen)
	screen.position = Vector3.BACK
	probe.screens.append(screen)
	probe.wide_screens.append(screen)
	probe.feeds.append(SubViewport.new())
	probe.add_child(probe.feeds[0])
	var failures := 0
	for fps in [10, 15, 24, 30, 50, 60, 75, 90, 120, 144, 165]:
		probe.hide_views()
		probe.update_views(camera, 0)
		probe.requests = 0
		for frame in fps * 10:
			probe.update_views(camera, 1.0 / fps)
		print(fps, " fps: ", probe.requests, " updates in ten seconds")
		if probe.requests != mini(15, fps) * 10:
			failures += 1
	probe.hide_views()
	probe.update_views(camera, 0)
	probe.requests = 0
	var elapsed := 0.0
	for cycle in 100:
		for dt in [.011, .023, .009, .057]:
			elapsed += dt
			probe.update_views(camera, dt)
			if probe.requests != floori(elapsed * 15 + .000001):
				failures += 1
	print("Variable frame times: ", probe.requests, " updates in ten seconds")
	probe.hide_views()
	probe.requests = 0
	probe.hide_views()
	if probe.requests != 0:
		failures += 1
	probe.update_views(camera, 0)
	probe.update_views(camera, 2.5)
	probe.update_views(camera, .001)
	if probe.requests != 2:
		failures += 1
	print("Failures: ", failures)
	quit(int(failures != 0))
