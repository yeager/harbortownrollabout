extends RefCounted
## Outdoor layers follow each figure's jacket, including on a moving boat or in a cab.

enum Outfit { LIGHT, SCARF, RAIN, WINTER, SLUSH }

const SCARF_TILE := preload("res://art/surfaces/scarf_striped_wool.png")

var current := -1
var garments: Array[Node3D] = []
var hat_mesh: ArrayMesh
var scarf_mesh: ArrayMesh
var rain_mesh: ArrayMesh
var rain_collar: ArrayMesh
var fabrics: Dictionary = {}

func _init() -> void:
	# Successive rows describe the cross section (height, half-width, half-depth).
	hat_mesh = _sew([
		Vector3(.077,.117,.146), Vector3(.083,.123,.149), Vector3(.113,.124,.150),
		Vector3(.117,.120,.148), Vector3(.125,.122,.147), Vector3(.157,.112,.130),
		Vector3(.184,.087,.102), Vector3(.201,.052,.062), Vector3(.211,.003,.003)
	], true)
	scarf_mesh = _sew([
		Vector3(-.199,.108,.100), Vector3(-.192,.116,.104),
		Vector3(-.178,.106,.094), Vector3(-.169,.114,.103),
		Vector3(-.151,.108,.101), Vector3(-.139,.088,.081)
	], false, .009)
	rain_mesh = _sew([
		Vector3(.066,.161,.192), Vector3(.070,.162,.194),
		Vector3(.102,.123,.148), Vector3(.143,.117,.141),
		Vector3(.174,.091,.109), Vector3(.193,.049,.063), Vector3(.199,.003,.003)
	], false, .028)
	rain_collar = _sew([
		Vector3(-.212,.133,.121), Vector3(-.198,.130,.117),
		Vector3(-.143,.109,.107), Vector3(-.141,.103,.099)
	], false, -.019)

func add_person(torso: MeshInstance3D, shirt: Color) -> void:
	var layers := Node3D.new()
	layers.name = "WeatherClothing"
	# The clothing meshes use the face centre as their tailoring origin.
	layers.position = Vector3(0,.505,-.003)
	torso.add_child(layers)
	_piece(layers, "Scarf", scarf_mesh)
	_piece(layers, "Knit cap", hat_mesh)
	_piece(layers, "Rain hat", rain_mesh)
	_piece(layers, "Storm collar", rain_collar)
	set_colours(layers, shirt)
	var summer_cap := torso.get_parent().find_child("SummerCap", true, false) as MeshInstance3D
	if summer_cap:
		for surface in summer_cap.mesh.get_surface_count():
			var original := summer_cap.mesh.surface_get_material(surface) as StandardMaterial3D
			if original and original.resource_name == "Raspberry cotton":
				summer_cap.set_surface_override_material(surface, _fabric(original.albedo_color, .88, "denim_fabric_04"))
		layers.set_meta("summer_cap", summer_cap)
	garments.append(layers)
	_dress(layers, current)

func set_colours(layers: Node3D, shirt: Color) -> void:
	var wool := _fabric(shirt.darkened(.35), .96, "wool_boucle")
	var scarf := _fabric(shirt.darkened(.18), .96, "striped_scarf")
	var shell := _fabric(shirt.lerp(Color("#ddb460"), .5), .45, "denim_fabric_04")
	shell.uv2_scale = Vector3.ONE * 10.0
	layers.get_node("Scarf").material_override = scarf
	layers.get_node("Knit cap").material_override = wool
	for piece in ["Rain hat", "Storm collar"]:
		layers.get_node(piece).material_override = shell

func update(season: int, intensity: Vector2) -> void:
	var next := Outfit.LIGHT
	if intensity.y >= .16 or season == 4:
		next = Outfit.WINTER
	if intensity.x >= .22:
		next = Outfit.SLUSH if next == Outfit.WINTER else Outfit.RAIN
	elif next == Outfit.LIGHT and season in [1,3]:
		next = Outfit.SCARF
	if current == next:
		return
	current = next
	for index in range(garments.size() - 1, -1, -1):
		if is_instance_valid(garments[index]):
			_dress(garments[index], current)
		else:
			garments.remove_at(index)

func set_helmet(layers: Node3D, wearing: bool) -> void:
	if layers.get_meta("wearing_helmet", false) == wearing:
		return
	layers.set_meta("wearing_helmet", wearing)
	_dress(layers, current)

func _dress(layers: Node3D, outfit: int) -> void:
	var wearing_helmet: bool = layers.get_meta("wearing_helmet", false)
	if layers.has_meta("summer_cap"):
		layers.get_meta("summer_cap").visible = not wearing_helmet and outfit not in [Outfit.WINTER, Outfit.RAIN, Outfit.SLUSH]
	layers.get_node("Scarf").visible = outfit in [Outfit.SCARF, Outfit.WINTER, Outfit.SLUSH]
	layers.get_node("Knit cap").visible = not wearing_helmet and outfit == Outfit.WINTER
	layers.get_node("Rain hat").visible = not wearing_helmet and outfit in [Outfit.RAIN, Outfit.SLUSH]
	layers.get_node("Storm collar").visible = outfit in [Outfit.RAIN, Outfit.SLUSH]

func _fabric(colour: Color, roughness: float, fabric: String) -> StandardMaterial3D:
	var key := "%s/%d/%d" % [fabric, colour.to_rgba32(), roundi(roughness*100)]
	if not fabrics.has(key):
		var finish := StandardMaterial3D.new()
		finish.cull_mode = BaseMaterial3D.CULL_DISABLED
		finish.albedo_color = colour
		finish.roughness = roughness
		if fabric == "striped_scarf":
			finish.albedo_texture = SCARF_TILE
			finish.uv1_scale = Vector3(5,1,1)
			finish.normal_enabled = true
			finish.normal_texture = preload("res://art/surfaces/wool_boucle_nor_gl.jpg")
			finish.normal_scale = .65
		else:
			preload("res://art/surfaces/model_finish.gd").apply(finish, fabric)
		fabrics[key] = finish
	return fabrics[key]

func _piece(parent: Node3D, label: String, mesh: Mesh) -> void:
	var piece := MeshInstance3D.new()
	piece.name = label
	piece.mesh = mesh
	parent.add_child(piece)

func _sew(profile: Array, ribbed := false, slope := 0.0) -> ArrayMesh:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var segments := 96 if ribbed else 40
	var stride := segments + 1
	for row in profile.size():
		var ring: Vector3 = profile[row]
		var height_fraction := float(row)/(profile.size()-1)
		for i in stride:
			var angle := TAU*(i % segments)/segments
			var rib := 1.0 + (.012*cos(24.0*angle) if ribbed else 0.0)
			var h := ring.x - sin(angle)*slope*(1.0-height_fraction)
			surface.set_uv(Vector2(float(i)/segments, 1.0-height_fraction))
			surface.add_vertex(Vector3(cos(angle)*ring.y*rib,h,sin(angle)*ring.z*rib))
			if i < segments and row < profile.size()-1:
				var a := row*stride+i
				var b := a+1
				for vertex in [a,b,a+stride,b,b+stride,a+stride]:
					surface.add_index(vertex)
	surface.generate_normals()
	var arrays := surface.commit_to_arrays()
	var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
	for row in profile.size():
		var first := row*stride
		var last := first+segments
		var shared := (normals[first]+normals[last]).normalized()
		normals[first] = shared
		normals[last] = shared
	arrays[Mesh.ARRAY_NORMAL] = normals
	var tangents := SurfaceTool.new()
	tangents.create_from_arrays(arrays)
	tangents.generate_tangents()
	tangents.optimize_indices_for_cache()
	return tangents.commit()
