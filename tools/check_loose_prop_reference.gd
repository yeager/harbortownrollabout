extends SceneTree
## Optional offline check. Pass the directory from bake_loose_prop_reference.py after --.

const Props := preload("res://scripts/loose_props.gd")
const FPS := 60.0

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() != 1 or not args[0].is_absolute_path():
		printerr("Pass the absolute path to the Physika reference directory.")
		quit(2)
		return
	for distance in ["0.5", "1.7", "2.5", "3.2"]:
		if not _check_take(args[0].path_join(distance), float(distance)):
			printerr("Loose prop reference failed at ", distance, " m")
			quit(1)
			return
	quit()

func _check_take(folder: String, distance: float) -> bool:
	var heights := FileAccess.open(folder.path_join("heights.csv"), FileAccess.READ)
	var doc := GLTFDocument.new()
	var state := GLTFState.new()
	if not heights or doc.append_from_file(folder.path_join("reference.glb"), state) != OK:
		return false
	# At the default 30 Hz import rate, odd-numbered contact frames are interpolated.
	var stage := doc.generate_scene(state, FPS)
	if not stage:
		return false
	root.add_child(stage)
	var valid := _compare(stage, heights, distance)
	stage.free()
	return valid

func _compare(stage: Node, heights: FileAccess, distance: float) -> bool:
	var players := stage.find_children("*", "AnimationPlayer", true, false)
	var body := stage.find_child("Bin_*", true, false) as Node3D
	if not body or players.size() != 1:
		return false
	var player := players[0] as AnimationPlayer
	if not player.has_animation("Physika"):
		return false
	player.play("Physika")
	heights.get_csv_line()
	var duration := .42 + .12 * distance
	var total := 0.0
	var peak := 0.0
	var samples := 0
	for frame in 61:
		var row := heights.get_csv_line()
		if row.size() != 2 or row[0] != str(frame) or not row[1].is_valid_float():
			return false
		var time := frame / FPS
		player.seek(time, true)
		var lift := float(row[1])
		if not is_finite(lift) or absf(body.global_position.y - .5 - lift) > .0001:
			return false
		if time <= duration:
			var error := absf(Props.bounce_height(time, duration) - lift)
			total += error
			peak = maxf(peak, error)
			samples += 1
	print("%.1f m, 61 poses checked, active mean %.2f mm, max %.2f mm" % [
		distance, 1000 * total / samples, 1000 * peak])
	return peak < .01 and total / samples < .003
