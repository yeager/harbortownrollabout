extends MultiMeshInstance3D
## Fixed rear service entrance. Local +Z faces the service lane.

const FRAME := Color("#37494d")
const ALLOY := Color("#bcc2be")
const DARK := Color("#1b2728")
const PAINT := Color("#894135")

func _init() -> void:
	name = "Station service fittings"
	var pieces := []
	# Cap and shadow line around the existing gold cornice.
	_piece(pieces, Vector3(0,3.338,0), Vector3(12.32,.052,4.72), FRAME)
	_piece(pieces, Vector3(0,3.046,0), Vector3(12.15,.048,4.55), FRAME)
	var door := Vector3(1.2,0,2.2)
	_piece(pieces, door + Vector3(0,1.22,.024), Vector3(1.36,2.24,.06), FRAME)
	_piece(pieces, door + Vector3(0,1.186,.066), Vector3(1.20,2.12,.038), PAINT)
	_piece(pieces, door + Vector3(0,.064,.071), Vector3(1.40,.128,.16), ALLOY)
	_piece(pieces, door + Vector3(0,.316,.09), Vector3(1.14,.32,.014), ALLOY)
	for y in [.35,1.17,2.04]:
		_piece(pieces, door + Vector3(-.609,y,.086), Vector3(.057,.15,.046), ALLOY)
	for y in [1.01,1.28]:
		_piece(pieces, door + Vector3(.47,y,.119), Vector3(.032,.032,.08), ALLOY)
	_piece(pieces, door + Vector3(.47,1.145,.16), Vector3(.032,.316,.032), ALLOY)
	# Tilted rain blades overlap the dark recess behind each grille.
	for x in [-4.6,-2.8,4.1]:
		_piece(pieces, Vector3(x,1.9,2.222), Vector3(1.16,.72,.06), FRAME)
		_piece(pieces, Vector3(x,1.9,2.255), Vector3(1.05,.60,.014), DARK)
		for row in 6:
			_piece(pieces, Vector3(x,1.65+row*.1,2.29), Vector3(1.04,.018,.104), ALLOY, .62)
	var finish := StandardMaterial3D.new()
	finish.vertex_color_use_as_albedo = true
	finish.vertex_color_is_srgb = true
	finish.roughness = .43
	finish.metallic = .35
	var box := BoxMesh.new()
	box.material = finish
	var batch := MultiMesh.new()
	batch.transform_format = MultiMesh.TRANSFORM_3D
	batch.use_colors = true
	batch.mesh = box
	batch.instance_count = pieces.size()
	for i in pieces.size():
		batch.set_instance_transform(i, pieces[i][0])
		batch.set_instance_color(i, pieces[i][1])
	multimesh = batch

func _piece(pieces: Array, at: Vector3, size: Vector3, color: Color, pitch := 0.0) -> void:
	pieces.append([Transform3D(Basis(Vector3.RIGHT,pitch).scaled_local(size), at), color])
