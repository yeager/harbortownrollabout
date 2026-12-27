extends SceneTree
## Inspect assembled site vehicles before mission-specific poses and drivers.

# Supply the yard's material factory without starting the city or its UI.
class Studio extends Node3D:
	func _material(color: Color, roughness := .82) -> StandardMaterial3D:
		var finish := StandardMaterial3D.new()
		finish.albedo_color = color
		finish.roughness = roughness
		return finish

const KEYS := ["telehandler", "forestry_harvester", "round_baler", "tree_spade",
	"watering_tanker", "wood_chipper", "snow_groomer", "road_rail", "track_tamper",
	"amphibious_rescue", "rescue_hovercraft"]

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var output := OS.get_environment("SITE_VIEW_OUT")
	if not output.is_absolute_path() or DisplayServer.get_name() == "headless":
		printerr("Choose an absolute SITE_VIEW_OUT directory and a graphical renderer.")
		quit(1)
		return
	DirAccess.make_dir_recursive_absolute(output)
	var yard := preload("res://environment/work_vehicle_yard.gd").new()
	yard.city = Studio.new()
	root.add_child(yard)
	var camera := Camera3D.new()
	root.add_child(camera)
	camera.environment = Environment.new()
	camera.environment.background_mode = Environment.BG_COLOR
	camera.environment.background_color = Color("#dce3e8")
	camera.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	camera.environment.ambient_light_color = Color.WHITE
	camera.environment.ambient_light_energy = .58
	var sun := DirectionalLight3D.new()
	root.add_child(sun)
	sun.rotation_degrees = Vector3(-46,-32,0)
	sun.light_energy = .84
	sun.shadow_enabled = true
	for key in KEYS:
		var model := Node3D.new()
		yard.add_child(model)
		var builder = load("res://environment/%s_model.gd" % key).new()
		builder.build(model, yard)
		await process_frame
		var bounds := AABB()
		for part: VisualInstance3D in model.find_children("*", "VisualInstance3D", true, false):
			if part.is_visible_in_tree():
				bounds = bounds.merge(part.global_transform * part.get_aabb())
		print(key, " ", bounds)
		var center := bounds.get_center()
		camera.set_orthogonal(bounds.size.length() * .90, .1, 120)
		var index := 0
		for direction: Vector3 in [Vector3(1,.46,-1.45),Vector3(-1,.35,.62)]:
			camera.position = center + direction.normalized() * 40
			camera.look_at(center)
			for frame in 3:
				await RenderingServer.frame_post_draw
			var path := output.path_join("%s-%d.png" % [key,index])
			if root.get_texture().get_image().save_png(path) != OK:
				quit(1)
				return
			index += 1
		model.free()
	yard.city.free()
	quit()
