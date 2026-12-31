extends RefCounted

const FLASH_PERIOD := .8
const OFF_COLOR := Color("#825026")
const ON_COLOR := Color("#ff9f20")

var left: Array[MeshInstance3D] = []
var right: Array[MeshInstance3D] = []
var direction := 0
var visible_direction := 0
var phase := 0.0
var housing := StandardMaterial3D.new()
var amber := StandardMaterial3D.new()

func _init() -> void:
	housing.albedo_color = OFF_COLOR
	housing.roughness = .31
	amber.albedo_color = ON_COLOR
	amber.roughness = .31
	amber.emission_enabled = true
	amber.emission = ON_COLOR
	amber.emission_energy_multiplier = 1.35

func fit_anchors(actor: Node3D, left_points: Array[Vector3], right_points: Array[Vector3], size: Vector3) -> void:
	for point in left_points:
		_add_lamp(actor, point, size, -1)
	for point in right_points:
		_add_lamp(actor, point, size, 1)

# Front and rear offsets in mm (inward, up, outward), followed by
# the body's depth slopes toward the centreline and upward. Measured
# offline against the imported fascias to keep mesh reads out of traffic.
const LENS_FITS := {
	"fait_pinna.glb": [Vector3(0, -32, -24), Vector2(0.277, -0.019), Vector3(-153, -46, -12), Vector2(0.38, 0)],
	"renaud_tindra.glb": [Vector3(40, 28, 41), Vector2(0, 0), Vector3(0, -20, 17), Vector2(0.407, -0.195)],
	"toya_ylva.glb": [Vector3(8, 0, -21), Vector2(0.539, -0.025), Vector3(32, 8, -3), Vector2(0.362, -0.21)],
	"voksmark_glimt.glb": [Vector3(12, 16, -21), Vector2(0.346, -0.023), Vector3(4, 8, -34), Vector2(0.318, -0.634)],
	"pejo_tour.glb": [Vector3(72, 0, 2), Vector2(0.341, -0.022), Vector3(0, -64, 14), Vector2(0.48, -0.009)],
	"skova_otta.glb": [Vector3(16, 0, -19), Vector2(0.391, -0.023), Vector3(0, 8, -40), Vector2(0.368, -0.633)],
	"volva_sal.glb": [Vector3(24, 0, -19), Vector2(0.323, -0.02), Vector3(0, -16, 27), Vector2(0.233, 0.005)],
	"nissla_juni.glb": [Vector3(48, -52, 44), Vector2(0, 0), Vector3(0, 0, -15), Vector2(0.42, -0.135)],
	"dassa_dunge.glb": [Vector3(-36, 40, 4), Vector2(0.371, 0), Vector3(0, 8, -40), Vector2(0.253, -0.634)],
	"citron_brygga.glb": [Vector3(-37, 62, 3), Vector2(0, 0), Vector3(-114.5, -140, -13), Vector2(.383, 0)],
}

func fit(actor: Node3D, model: Node3D, bounds: AABB) -> void:
	if model.scene_file_path.ends_with("/bentli_continentale.glb"):
		# The outer corners recede sharply. Seat the front lenses beside the grille.
		for sx in [-1, 1]:
			var front := Vector3(sx * .61, .512, 2.426)
			var side := -1 if actor.to_local(model.to_global(front)).x < 0 else 1
			_add_lamp(model, front, Vector3(.144, .033, .018), side)
			_add_lamp(model, Vector3(sx * .70, .455, -2.483), Vector3(.158, .036, .018), side)
		return
	if model.scene_file_path.ends_with("/foord_t.glb"):
		# Keep the single rear lantern clear. Fit the retrofit pair to the chassis ends.
		for sx in [-1, 1]:
			var front := Vector3(sx * .495, .55, 1.753)
			var side := -1 if actor.to_local(model.to_global(front)).x < 0 else 1
			_add_lamp(model, front, Vector3(.122, .06, .026), side)
			_add_lamp(model, Vector3(sx * .428, .51, -1.533), Vector3(.122, .06, .026), side)
		return
	if model.scene_file_path.ends_with("/aventaro.glb"):
		# Flash the original white guides and keep the red rear optics unobstructed.
		for guide: MeshInstance3D in model.find_children("Continuous headlamp Y light guide*", "MeshInstance3D", true, false):
			var center := guide.to_global(guide.get_aabb().get_center())
			var side := -1 if actor.to_local(center).x < 0 else 1
			use_existing_lens(guide, side, true, ON_COLOR)
		for sx in [-1, 1]:
			var rear := Vector3(sx * .665, .564, -2.418)
			var side := -1 if actor.to_local(model.to_global(rear)).x < 0 else 1
			_add_lamp(model, rear, Vector3(.35, .016, .016), side)
		return
	if model.scene_file_path.ends_with("/articulated_dumper.glb"):
		# The cab turns independently. Rear lamp cases stay on the chassis during tipping.
		var cab := model.find_child("Front_articulation_export", true, false) as Node3D
		var chassis := model.find_child("Rear_frame_export", true, false) as Node3D
		for sx in [-1, 1]:
			var front := Vector3(sx * .865, 1.614, 4.212)
			var side := -1 if actor.to_local(cab.to_global(front)).x < 0 else 1
			_add_lamp(cab, front, Vector3(.14, .038, .016), side)
			_add_lamp(chassis, Vector3(sx * 1.263, 1.53, -6.30), Vector3(.032, .122, .016), side)
		return
	if model.scene_file_path.ends_with("/adrio_matrex.glb"):
		# Use the lower rim of each housing, below the white and red optics.
		# The caravan pair must rotate with the hitch, independent of the cab.
		for pattern: String in ["Headlamp housing*", "Rear LED housing*", "Rear lamp surround*"]:
			var front := pattern == "Headlamp housing*"
			for rim: MeshInstance3D in model.find_children(pattern, "MeshInstance3D", true, false):
				var side := -1 if actor.to_local(rim.global_position).x < 0 else 1
				var box := rim.get_aabb()
				var at := box.get_center()
				at.y = box.position.y + (.032 if front else .022)
				at.z = box.end.z - .006 if front else box.position.z + (.008 if pattern == "Rear LED housing*" else .002)
				_add_lamp(rim, at, Vector3(.158, .031, .024), side)
		return
	if model.scene_file_path.ends_with("/viarello_huntsman.glb"):
		# The front rack extends beyond the headlamps. Fit both lights to its leading bar.
		var front: MeshInstance3D
		for bar: MeshInstance3D in model.find_children("Rack crossbar*", "MeshInstance3D", true, false):
			if front == null or bar.position.z > front.position.z:
				front = bar
		var rail := front.get_aabb()
		for sx in [-1, 1]:
			var at := Vector3(sx * (rail.size.x * .5 - .075), rail.get_center().y, rail.end.z)
			var side := -1 if actor.to_local(front.to_global(at)).x < 0 else 1
			_add_lamp(front, at, Vector3(.078, .028, .014), side)
		for lens: MeshInstance3D in model.find_children("Rear indicator amber lens*", "MeshInstance3D", true, false):
			var side := -1 if actor.to_local(lens.global_position).x < 0 else 1
			use_existing_lens(lens, side, true, ON_COLOR)
		return
	if model.scene_file_path.ends_with("/asphalt_paver.glb"):
		# Keep the hopper's amber glass and the separate red end gate reflectors.
		for marker: MeshInstance3D in model.find_children("Hopper amber corner marker*", "MeshInstance3D", true, false):
			var side := -1 if actor.to_local(marker.global_position).x < 0 else 1
			use_existing_lens(marker, side, false, ON_COLOR)
		var screed := model.find_child("Floating screed", true, false) as MeshInstance3D
		var bounds_local := screed.get_aabb()
		for sx in [-1, 1]:
			var at := Vector3(sx * (bounds_local.size.x * .5 - .32), .035, bounds_local.position.z)
			var side := -1 if actor.to_local(screed.to_global(at)).x < 0 else 1
			_add_lamp(screed, at, Vector3(.162, .064, .022), side)
		return
	if model.scene_file_path.ends_with("/wheel_loader.glb"):
		# The bucket travels independently of the articulated front guards.
		var hinge := model.find_child("Articulation", true, false)
		for guard: MeshInstance3D in hinge.find_children("Curved wheel guard*", "MeshInstance3D", true, false):
			var center := guard.get_aabb().get_center()
			var side := -1 if actor.to_local(guard.to_global(center)).x < 0 else 1
			# Bisect the 47 mm rolled edge at the front of the arch.
			_add_lamp(guard, Vector3(center.x, 1.2244, 2.501), Vector3(.21, .044, .053), side)
		for cluster: MeshInstance3D in model.find_children("Rear combination lamp*", "MeshInstance3D", true, false):
			var side := -1 if actor.to_local(cluster.global_position).x < 0 else 1
			var outboard := signf(cluster.position.x)
			_add_lamp(cluster, Vector3(outboard * .063, 0, cluster.get_aabb().position.z),
					Vector3(.076, .071, .012), side)
		return
	var frame := Node3D.new()
	frame.name = "Turn indicators"
	model.add_child(frame)
	frame.global_transform = actor.global_transform
	if model.find_child("Front flasher -1",true,false):
		var mounts: Array = LENS_FITS.get(model.scene_file_path.get_file(), [])
		for side in [-1,1]:
			for prefix in ["Front flasher ", "Rear flasher "]:
				var marker := model.find_child(prefix+str(side),true,false) as Node3D
				var at := actor.to_local(marker.global_position)
				if mounts.is_empty():
					_add_lamp(frame, at, Vector3(.124,.044,.022), side)
					continue
				var end_sign := signf(at.z)
				var index := 0 if end_sign < 0 else 2
				var offset: Vector3 = mounts[index]
				var slope: Vector2 = mounts[index + 1]
				var inward := -signf(at.x)
				at += offset * Vector3(inward, 1, end_sign) * .001
				_add_lamp(frame, at, Vector3(.120,.040,.018), side)
				var lens := frame.get_child(-1) as MeshInstance3D
				lens.basis = Basis(Vector3(1, 0, slope.x * inward * end_sign),
						Vector3(0, 1, slope.y * end_sign), Vector3.BACK)
		return
	if model.scene_file_path.ends_with("/city_bus.glb"):
		var rear_lens := model.find_child("Amber lens", true, false) as MeshInstance3D
		var front_size := Vector3(.155, .041, .016)
		var flute := BoxMesh.new()
		flute.size = Vector3(.0015, .027, .002)
		var flute_finish := StandardMaterial3D.new()
		flute_finish.albedo_color = Color("#784019")
		flute_finish.roughness = .45
		flute.material = flute_finish
		for side in [-1, 1]:
			# The imported bus faces +Z, opposite the driving actor.
			var front := Vector3(side * 1.015, .892, 5.363)
			var lens := MeshInstance3D.new()
			lens.name = "Bus front indicator lens"
			lens.mesh = rear_lens.mesh
			lens.scale = front_size / lens.mesh.get_aabb().size
			lens.position = actor.to_local(model.to_global(front))
			lens.rotation.y = side * .13
			frame.add_child(lens, true)
			use_existing_lens(lens, -side)
			for column in range(-3, 4):
				var rib := MeshInstance3D.new()
				rib.name = "Front indicator lens flute"
				rib.mesh = flute
				rib.rotation.y = lens.rotation.y
				rib.position = lens.position + Basis(Vector3.UP, rib.rotation.y) * Vector3(column * .018, 0, -.0076)
				frame.add_child(rib)
		for pattern in ["Amber lens*", "Bus side indicator amber lens*"]:
			for lens: MeshInstance3D in model.find_children(pattern, "MeshInstance3D", true, false):
				var side := -1 if model.to_local(lens.global_position).x > 0.0 else 1
				use_existing_lens(lens, side)
		return
	# On these machines the lamp locations need not be near the ends of the vehicle bounds.
	if model.has_node("Hooklift rear hinge") and model.has_node("Container instrument panel"):
		for pattern in ["Front amber indicator*", "Rear indicator lens*"]:
			for lens: MeshInstance3D in model.find_children(pattern, "MeshInstance3D", true, false):
				var center := actor.to_local(lens.to_global(lens.get_aabb().get_center()))
				use_existing_lens(lens, -1 if center.x < 0.0 else 1)
		return
	var model_name := model.scene_file_path.get_file()
	if model_name == "track_coupe.glb":
		# The wing extends past the tail. Fit the apron and smoked housing in model space.
		frame.transform = Transform3D.IDENTITY
		for sx in [-1, 1]:
			var front := Vector3(sx * .690, .490, 2.174)
			var rear := Vector3(sx * .608, .603, -2.346)
			var side := -1 if actor.to_local(model.to_global(front)).x < 0 else 1
			_add_lamp(frame, front, Vector3(.104, .016, .009), side)
			var nose := frame.get_child(-1) as MeshInstance3D
			nose.basis = Basis(Vector3(1, 0, -.463 * sx), Vector3(0, 1, .030), Vector3.BACK)
			_add_lamp(frame, rear, Vector3(.104, .016, .009), side)
			var tail := frame.get_child(-1) as MeshInstance3D
			tail.basis = Basis(Vector3(1, 0, .233 * sx), Vector3(0, 1, -.068), Vector3.BACK)
		return
	if model_name == "sandcat.tscn":
		# The winch and rear steps extend beyond the batched lamp surfaces.
		frame.transform = Transform3D.IDENTITY
		for sign_x in [-1,1]:
			var front := Vector3(sign_x*.7394,.950,2.295)
			var rear := Vector3(sign_x*.7761,1.128,-2.243)
			var side := -1 if actor.to_local(model.to_global(front)).x < 0 else 1
			_add_lamp(frame,front,Vector3(.208,.054,.006),side)
			_add_lamp(frame,rear,Vector3(.096,.049,.008),side)
		return
	if model_name == "chevray_g20.glb":
		for pattern in ["Front indicator lens*", "Tail lamp lens*"]:
			for lens: MeshInstance3D in model.find_children(pattern, "MeshInstance3D", true, false):
				var side := -1 if actor.to_local(lens.global_position).x < 0.0 else 1
				# The original US-style rear cluster flashes red; retain its unlit red lens.
				use_existing_lens(lens, side, false, Color("#ff3030") if pattern.begins_with("Tail") else ON_COLOR)
		return
	var authored_lenses := {
		"merseda_maybar.glb": ["Maybar front indicator lens*", "Maybar rear indicator lens*"],
		"porsje_917.glb": ["917 front indicator*", "917 rear indicator*"],
		"heavy_recovery.glb": ["Heavy front indicator lens*", "Heavy rear indicator lens*"],
		"harly.glb": ["Harly indicator lens*"],
		"motocross.glb": ["Harly indicator lens*"],
		"classic_moped.glb": ["Dakota indicator lens*"],
		"teslo_sybertrak.glb": ["Front side amber marker*", "Rear indicator lens*"],
		"bulldozer.glb": ["Front amber indicator*", "Rear indicator lens*"],
		"ladder_truck.glb": ["Headlamp indicator lens*", "Rear indicator lens*"],
		"snowmobile.glb": ["Snowmobile front indicator lens*", "Snowmobile rear indicator lens*"],
	}
	if authored_lenses.has(model_name):
		for pattern in authored_lenses[model_name]:
			for lens: MeshInstance3D in model.find_children(pattern, "MeshInstance3D", true, false):
				var center := actor.to_local(lens.to_global(lens.get_aabb().get_center()))
				if model_name in ["heavy_recovery.glb", "porsje_917.glb", "merseda_maybar.glb"]:
					use_existing_lens(lens, -1 if center.x < 0.0 else 1, true, ON_COLOR)
				else:
					use_existing_lens(lens, -1 if center.x < 0.0 else 1)
		return
	var taxi_rear := model.find_children("Taxi rear indicator lens*", "MeshInstance3D", true, false)
	var taxi_front := model.find_children("Estate front amber indicator lens*", "MeshInstance3D", true, false)
	if taxi_rear.size() == 2 and taxi_front.size() == 2:
		for lens: MeshInstance3D in taxi_front + taxi_rear:
			var center := actor.to_local(lens.to_global(lens.get_aabb().get_center()))
			use_existing_lens(lens, -1 if center.x < 0.0 else 1, true)
		return
	var panels: Array[AABB] = []
	var existing: Array[MeshInstance3D] = [null, null, null, null]
	var to_actor := actor.global_transform.affine_inverse()
	for part: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
		if not part.mesh or not part.visible:
			continue
		var label := String(part.name).to_lower()
		if label.begins_with("mirror indicator optic"):
			var center := actor.to_local(part.to_global(part.get_aabb().get_center()))
			use_existing_lens(part, -1 if center.x < 0.0 else 1, true)
			continue
		if "wheel" in label or "tyre" in label or "tire" in label or "bucket" in label or "blade" in label or "mirror" in label:
			continue
		var panel := (to_actor * part.global_transform) * part.get_aabb()
		if label.begins_with("side indicator lens"):
			use_existing_lens(part, -1 if panel.get_center().x < bounds.get_center().x else 1)
			continue
		if _is_indicator_lens(label):
			var offset := panel.get_center() - bounds.get_center()
			if absf(offset.x) > bounds.size.x * .13 and absf(offset.z) > bounds.size.z * .2:
				var slot := (2 if offset.x > 0 else 0) + (1 if offset.z > 0 else 0)
				if existing[slot] == null:
					existing[slot] = part
		if panel.size.y >= .035 and panel.size.x >= .035:
			panels.append(panel)
	var width := bounds.size.x
	var height := bounds.size.y
	var size := Vector3(clampf(width * .09, .065, .19), clampf(height * .034, .038, .105), .035)
	for side in [-1, 1]:
		for end in [-1, 1]:
			var slot := (2 if side > 0 else 0) + (1 if end > 0 else 0)
			if existing[slot]:
				if model_name == "classic_fastback.glb" and end > 0:
					use_existing_lens(existing[slot], side, true, ON_COLOR)
					continue
				var centered := String(existing[slot].name).begins_with("Estate front amber indicator lens") \
					or (model_name == "ice_cream_van.glb" and String(existing[slot].name).begins_with("Front amber indicator"))
				use_existing_lens(existing[slot], side, centered)
				continue
			var at := _attachment(panels, bounds, side, end)
			_add_lamp(frame, at, size, side)

func _is_indicator_lens(label: String) -> bool:
	for name in ["blinkersglas", "corner indicator", "front amber marker", "front amber indicator",
			"rear indicator lens", "turn signal", "cab amber signal"]:
		if name in label:
			return true
	return false

func use_existing_lens(lens: MeshInstance3D, side: int, center_overlay := false, flash_color := Color.TRANSPARENT) -> void:
	var lit := MeshInstance3D.new()
	lit.name = "Amber flash"
	lit.mesh = lens.mesh
	lit.material_override = amber
	if flash_color.a > 0.0:
		var custom_flash := amber.duplicate() as StandardMaterial3D
		custom_flash.albedo_color = flash_color
		custom_flash.emission = flash_color
		lit.material_override = custom_flash
	lit.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	lit.scale = Vector3.ONE * 1.005
	if center_overlay:
		lit.position = lens.get_aabb().get_center() * (Vector3.ONE - lit.scale)
	if flash_color.a == 0.0 and not String(lens.name).begins_with("Taxi rear indicator lens"):
		lens.material_override = housing
	lens.add_child(lit)
	_track(lit, side)

func _attachment(panels: Array[AABB], bounds: AABB, side: int, end: int) -> Vector3:
	var best := INF
	var center := bounds.get_center()
	var ideal_x := center.x + side * bounds.size.x * .36
	var ideal_y := bounds.position.y + clampf(bounds.size.y * .38, .47, 1.3)
	var at := Vector3(ideal_x, ideal_y, bounds.position.z if end < 0 else bounds.end.z)
	for panel in panels:
		var face := panel.position.z if end < 0 else panel.end.z
		if (face - center.z) * end < bounds.size.z * .21:
			continue
		# Small parts still make useful anchors on narrow bikes and mowers.
		var x := clampf(ideal_x, panel.position.x, panel.end.x)
		var y := clampf(ideal_y, panel.position.y + .02, maxf(panel.position.y + .02, panel.end.y - .02))
		var score := absf(x - ideal_x) + absf(y - ideal_y) * .8
		score += absf(face - (bounds.position.z if end < 0 else bounds.end.z)) * .22
		if score < best and (x - center.x) * side >= bounds.size.x * .09:
			best = score
			at = Vector3(x, y, face)
	at.z += end * .006
	return at

func _add_lamp(frame: Node3D, at: Vector3, size: Vector3, side: int) -> void:
	var lens := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh.material = housing
	lens.mesh = mesh
	lens.name = "Left indicator lens" if side < 0 else "Right indicator lens"
	lens.position = at
	frame.add_child(lens, true)
	var lit := MeshInstance3D.new()
	var glow := BoxMesh.new()
	glow.size = size + Vector3.ONE * .003
	glow.material = amber
	lit.mesh = glow
	lit.name = "Amber flash"
	lens.add_child(lit)
	_track(lit, side)

func _track(lit: MeshInstance3D, side: int) -> void:
	lit.visible = side == visible_direction
	if side < 0:
		left.append(lit)
	else:
		right.append(lit)

func advance(turn: float, delta: float, steady: bool) -> void:
	var next := int(signf(turn)) if absf(turn) >= .12 else 0
	if next != direction:
		phase = 0.0
		direction = next
	phase = fposmod(phase + delta, FLASH_PERIOD)
	var next_visible := direction if steady or phase < FLASH_PERIOD * .5 else 0
	if next_visible == visible_direction:
		return
	visible_direction = next_visible
	for lamp in left:
		lamp.visible = visible_direction < 0
	for lamp in right:
		lamp.visible = visible_direction > 0
