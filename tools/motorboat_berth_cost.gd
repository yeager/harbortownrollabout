extends SceneTree
## Paused berth comparison. Pass -- --seats for original versus upholstered benches.
## Default compares current materials with backface culling on opaque fittings.
## --reverse swaps the block order. --images writes pairs under user://.

const AIMS := [Vector3(0,.74,1.91), Vector3(0,.60,.4), Vector3(0,.74,.84)]
const EYES := [Vector3(.32,1.44,4.35), Vector3(5,4,7), Vector3(-1.85,1.88,2.1)]

class Change:
	var part: MeshInstance3D
	var surface: int
	var before: Material
	var after: Material

	func _init(node: MeshInstance3D, index: int, a: Material, b: Material) -> void:
		part = node
		surface = index
		before = a
		after = b

func _initialize() -> void:
	run.call_deferred()

func variants(boat: Node3D, seats: bool) -> Array[Change]:
	var changes: Array[Change] = []
	var copies: Dictionary[Material, Material] = {}
	var hull := boat.find_child("Open V hull", true, false)
	for part: MeshInstance3D in hull.get_parent().find_children("*", "MeshInstance3D", true, false):
		if part == hull or part.material_override:
			continue
		for index in part.mesh.get_surface_count():
			var source := part.get_active_material(index)
			if seats:
				if source is ShaderMaterial and source.shader == preload("res://environment/motorboat_backrest.gdshader"):
					changes.append(Change.new(part, index, null, source))
				continue
			if not source is StandardMaterial3D or source.cull_mode != BaseMaterial3D.CULL_DISABLED:
				continue
			if source.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED:
				continue
			if not copies.has(source):
				var replacement := source.duplicate() as StandardMaterial3D
				replacement.cull_mode = BaseMaterial3D.CULL_BACK
				copies[source] = replacement
			changes.append(Change.new(part, index, part.get_surface_override_material(index), copies[source]))
	return changes

func run() -> void:
	if DisplayServer.get_name() == "headless":
		printerr("A graphical renderer is required")
		quit(1)
		return
	var args := OS.get_cmdline_user_args()
	var seats := args.has("--seats")
	var images := args.has("--images")
	var reverse := args.has("--reverse")
	root.disable_3d = true
	seed(74)
	var game = preload("res://main.tscn").instantiate()
	game.process_mode = Node.PROCESS_MODE_DISABLED
	root.add_child(game)
	current_scene = game
	await game._start_game()
	game.ui.hide()
	var boat: Node3D = game.launch
	var changes := variants(boat, seats)
	var label := "seats" if seats else "culling"
	print("Berth ", label, " surfaces ", changes.size())
	if changes.is_empty() or (seats and changes.size() != 2):
		printerr("Missing comparison surfaces")
		quit(1)
		return
	var camera: Camera3D = game.camera
	root.disable_3d = false
	camera.far = 80.0
	camera.fov = 40
	for view in 6:
		game.time_mode = 0 if view < 3 else 2
		game._update_daylight(0.0)
		var k := view % 3
		camera.look_at_from_position(boat.to_global(EYES[k]), boat.to_global(AIMS[k]))
		for frame in 14:
			await RenderingServer.frame_post_draw
		var sequence := [0,1] if images else [0,1,1,0,1,0,0,1]
		for index: int in sequence:
			var state := 1 - index if reverse else index
			for change in changes:
				change.part.set_surface_override_material(change.surface, change.after if state else change.before)
			for frame in 4:
				await RenderingServer.frame_post_draw
			if images:
				var path := "user://%s-%d-%d.png" % [label, view, state]
				if root.get_texture().get_image().save_png(path) != OK:
					printerr("Could not save ", path)
					quit(1)
					return
				print(ProjectSettings.globalize_path(path))
				continue
			var start := Time.get_ticks_usec()
			for frame in 12:
				await RenderingServer.frame_post_draw
			var mean_ms := (Time.get_ticks_usec() - start) / 12000.0
			var draws := RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)
			print("LOAD ", view, " ", state, " ", draws, " ", mean_ms)
	game._finish_quit(false)
