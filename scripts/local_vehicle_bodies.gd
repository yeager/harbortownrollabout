extends RefCounted

# Optional, fitted local shells. Save IDs, wheel pivots and controls stay on the host.
const BODIES := {
	0: ["", "medkl"], 2: ["fire", "redg9", "redx9", ""], 3: ["x5", ""],
	6: ["e30", ""], 8: ["", "orange"], 12: ["patrol", ""],
	17: ["", "monsterst"], 21: ["", "gtpy", "rtea"], 27: ["", "rallyec"],
	30: ["wagon", ""], 36: ["fireiq", ""], 84: ["red", ""],
}
var folder := OS.get_environment("HARBORTOWN_VEHICLE_BODIES") if OS.has_feature("editor") else ""
# Lateral centre, height and half extents of the rear glass in body coordinates.
const LENSES := {
	"wagon": Vector4(.575,.58,.175,.038),
	"x5": Vector4(.546,.598,.212,.04), "e30": Vector4(.60,.43,.185,.049),
	"fire": Vector4(.69,.113,.107,.022), "fireiq": Vector4(.747,.189,.064,.061),
	"red": Vector4(.585,.49,.234,.088), "patrol": Vector4(.68,.535,.096,.051),
	"monsterst": Vector4(.74,.608,.034,.054), "medkl": Vector4(.75,.386,.052,.059),
	"orange": Vector4(.64,.403,.206,.066), "redg9": Vector4(.65,.25,.056,.073),
	"gtpy": Vector4(.63,.47,.088,.034), "rtea": Vector4(.22,.215,.081,.055),
	"rallyec": Vector4(.75,.49,.055,.061), "redx9": Vector4(.634,.171,.12,.015),
}
# Horizontal and vertical centres of the two front indicators.
const FRONT := {
	"wagon": Vector2(.70,.40),
	"x5": Vector2(.728,.46), "e30": Vector2(.63,.22), "fire": Vector2(.72,.23),
	"fireiq": Vector2(.716,.19), "red": Vector2(.738,.33), "patrol": Vector2(.71,.406),
	"monsterst": Vector2(.72,.595), "medkl": Vector2(.68,.329), "orange": Vector2(.76,.38),
	"redg9": Vector2(.666,.4), "gtpy": Vector2(.684,.56), "rtea": Vector2(.492,.67),
	"rallyec": Vector2(.76,.415), "redx9": Vector2(.696,.207),
}
var seat_adjustment := 0.0
var selected := {}
var shell: Node3D
var stock: Array[Dictionary] = []
var finish: ShaderMaterial
var lens_finishes: Array[ShaderMaterial] = []
var last_lamps := Vector4(-1,-1,-1,-1)


func configure(tile: Button, id: int) -> void:
	if folder.is_empty() or not BODIES.has(id):
		return
	var choices: Array[String] = []
	var pictures: Array[Texture2D] = []
	for key: String in BODIES[id]:
		var picture := tile.icon
		if not key.is_empty():
			var base := folder.path_join(key)
			if not FileAccess.file_exists(base+".glb") or not FileAccess.file_exists(base+".png"):
				continue
			var image := Image.load_from_file(base+".png")
			if not image or image.is_empty():
				continue
			picture = ImageTexture.create_from_image(image)
		choices.append(key)
		pictures.append(picture)
	if choices.size() < 2:
		return
	var cycle := Button.new()
	cycle.name = "Body"
	cycle.size = Vector2(49,32)
	cycle.add_theme_font_size_override("font_size",12)
	tile.add_child(cycle)
	selected[id] = choices[0]
	tile.icon = pictures[0]
	cycle.text = "1/%d ↻" % choices.size()
	cycle.pressed.connect(func():
		if tile.disabled:
			return
		var i := (choices.find(selected[id])+1) % choices.size()
		selected[id] = choices[i]
		tile.icon = pictures[i]
		cycle.text = "%d/%d ↻" % [i+1,choices.size()]
		tile.pressed.emit()
	)


func fit(game) -> void:
	stock.clear()
	lens_finishes.clear()
	shell = null
	finish = null
	var key: String = selected.get(game.vehicle_index,"")
	if key.is_empty():
		return
	var body := _load_shell(key)
	if not body:
		return
	var parts := body.find_children("*","MeshInstance3D",true,false)
	if parts.is_empty():
		body.free()
		return
	var mesh := parts[0] as MeshInstance3D
	var mat := mesh.get_active_material(0) as StandardMaterial3D
	if not mat or not mat.albedo_texture:
		body.free()
		return
	var model: Node3D = game.vehicle_model
	for part: GeometryInstance3D in model.find_children("*","GeometryInstance3D",true,false):
		if game.player_wheels.any(func(w): return w.is_ancestor_of(part)):
			continue
		stock.append({"piece":part,"layers":part.layers,"shadow":part.cast_shadow})
	seat_adjustment = {"wagon": -.13, "rallyec": -.14, "red": -.255, "x5": -.13, "e30": -.065, "orange": -.058, "patrol": -.055}.get(key,0.0)
	shell = body
	model.add_child(shell)
	shell.rotation.y = PI
	shell.name = "Local coachwork"
	shell.hide()
	finish = ShaderMaterial.new()
	finish.shader = preload("res://scripts/local_vehicle_lamps.gdshader")
	finish.set_shader_parameter("paint",mat.albedo_texture)
	finish.set_shader_parameter("surface",mat.roughness_texture)
	finish.set_shader_parameter("detail",mat.normal_texture)
	var bounds := mesh.get_aabb()
	finish.set_shader_parameter("rear_glass",LENSES[key])
	finish.set_shader_parameter("rear_offset",-.115 if key=="medkl" else 0.0)
	finish.set_shader_parameter("rear_depth",{"gtpy":.78,"rtea":.66,"medkl":.83}.get(key,.895))
	finish.set_shader_parameter("span",bounds.size)
	finish.set_shader_parameter("origin",bounds.position)
	finish.set_shader_parameter("front_glass",FRONT[key])
	finish.set_shader_parameter("beacon",{
		"medkl": Vector3(.46,.858,.18), "fire": Vector3(.49,.836,.26),
		"fireiq": Vector3(.53,.69,.32), "patrol": Vector3(.38,.982,.46),
		"redg9": Vector3(.665,.88,.25), "redx9": Vector3(.59,.83,.26),
		"gtpy": Vector3(.55,.965,.8),
	}.get(key,Vector3.ZERO))
	finish.set_shader_parameter("amber_beacon",key in ["redx9","gtpy"])
	mesh.set_surface_override_material(0,finish)
	# The corrected coupe and fastback have raised, separately coloured lenses.
	# Share the body coordinates so the same lamp mask reaches the outer glass.
	for panel: MeshInstance3D in parts:
		if panel.name != &"Rear light clusters":
			continue
		for surface in panel.mesh.get_surface_count():
			var glass := panel.get_active_material(surface) as StandardMaterial3D
			if not glass or glass.albedo_color.r < .10:
				continue
			var lens := finish.duplicate() as ShaderMaterial
			lens.set_shader_parameter("tint",glass.albedo_color)
			panel.set_surface_override_material(surface,lens)
			lens_finishes.append(lens)
	last_lamps = Vector4(-1,-1,-1,-1)
	update(game)


func update(game) -> void:
	if not is_instance_valid(shell):
		return
	var exterior: bool = not game.cockpit_view
	if game.driven_fire_locker and game.driven_fire_locker.lift > .001:
		exterior = false
	if game.vehicle_index == game.FARM_TRACTOR and game.weather.season == 4:
		exterior = false
	if shell.visible != exterior:
		shell.visible = exterior
		for entry in stock:
			entry.piece.layers = 0 if exterior else entry.layers
			entry.piece.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF if exterior else entry.shadow
	if not exterior:
		return
	var beacon := 0.0
	if game.lights_on:
		beacon = 2.0 if game.calm_mode or game.steady_player_lights else (1.0 if int(game.light_phase*2.0)%2 else -1.0)
	var lamps := Vector4(game.player_brake_lens.emission_energy_multiplier if game.player_brake_lens else 0.0,
			game.reverse_lens.emission_energy_multiplier if game.reverse_lens else 0.0,
			game.driven_turn_signals.visible_direction,beacon)
	if lamps != last_lamps:
		finish.set_shader_parameter("lamps",lamps)
		for lens in lens_finishes:
			lens.set_shader_parameter("lamps",lamps)
		last_lamps = lamps


func fit_aircraft(aircraft: Node3D, main: Node3D, tail: Node3D, medical: bool) -> void:
	var body := _load_shell("medical" if medical else "helicopter")
	if not body:
		return
	for part: GeometryInstance3D in aircraft.find_children("*", "GeometryInstance3D", true, false):
		if part == main or part == tail or main.is_ancestor_of(part) or tail.is_ancestor_of(part):
			continue
		if medical and part.name in ["Rotor mast", "Fan hub", "Fenestron gearbox support", "Fenestron gearbox cover"]:
			continue
		if medical and part.name.begins_with("Skid ") and part is MeshInstance3D:
			# Move the rear clamps and braces under the shorter cabin together.
			if (part.name.begins_with("Skid clamp") or part.name.begins_with("Skid saddle") or part.name.begins_with("Skid cross")) \
					and (part.transform * part.get_aabb()).get_center().z < -.85:
				part.position.z += .91
		if medical and (part.name.begins_with("Skid ") or part.name.begins_with("Black tubular skid") \
				or part.name.begins_with("Chamfered polymer skid pad") or part.name.begins_with("Landing lamp ") \
				or part.name.begins_with("Belly beacon ") or part.name.contains("fenestron shroud")):
			continue
		if part.name.begins_with("Landing lamp lens"):
			continue
		part.hide()
	aircraft.add_child(body)
	body.name = "Local medical fuselage" if medical else "Local patrol fuselage"


func fit_combine(model: Node3D) -> void:
	var body := _load_shell("combine")
	if not body:
		return
	for part: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
		if part.name in ["Leaf panel", "Upper side cover", "Service door seams", "Service latches"]:
			part.hide()
	model.add_child(body)
	body.name = "Local combine panels"


func _load_shell(key: String) -> Node3D:
	if folder.is_empty() or not FileAccess.file_exists(folder.path_join("%s.glb" % key)):
		return null
	var doc := GLTFDocument.new()
	var state := GLTFState.new()
	if doc.append_from_file(folder.path_join("%s.glb" % key), state) != OK:
		return null
	var body := doc.generate_scene(state) as Node3D
	if not body:
		return null
	if body.find_children("*", "MeshInstance3D", true, false).is_empty():
		body.free()
		return null
	return body
