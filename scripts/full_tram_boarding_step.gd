extends Node3D
## Slides a tread across the gap at the full-length tram's low entrance.

const WIDTH := 1.08
const THICKNESS := .025
const OVERLAP := .024

var tread: MeshInstance3D
var edge: MeshInstance3D

func _init() -> void:
	name = "Sliding boarding step"
	tread = _box("Non-slip tread", Vector3(1, THICKNESS, WIDTH), Color("#495354"))
	edge = _box("Visible step edge", Vector3(.033, .006, WIDTH), Color("#e8bf57"))
	edge.position = Vector3(.479, THICKNESS * .5, 0)
	tread.add_child(edge)
	add_child(tread)
	hide()

func pose(sill: Vector3, platform_contact: Vector3, opening: float) -> void:
	var extension := smoothstep(.34, .94, opening)
	visible = extension > .001
	if not visible:
		return
	var direction := signf(platform_contact.x - sill.x)
	var start := sill - Vector3(direction * OVERLAP, .006, 0)
	var contact := platform_contact + Vector3(direction * OVERLAP, .004, 0)
	var extended := start.lerp(contact, extension)
	# Keep the slide high while it clears the platform edge, then lower the tip.
	extended.y = lerpf(start.y, contact.y, smoothstep(.65, 1.0, extension))
	var run := extended - start
	var slope := Vector3(absf(run.x), run.y, 0).normalized()
	var normal := Vector3(-slope.y, slope.x, 0)
	var handedness := Basis.IDENTITY if direction > 0 else Basis(Vector3.UP, PI)
	var basis := handedness * Basis(slope, normal, Vector3.BACK)
	tread.transform = Transform3D(basis.scaled_local(Vector3(run.length(), 1, 1)),
		(start + extended) * .5 - basis.y * THICKNESS * .5)

func _box(part_name: String, size: Vector3, color: Color) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	var finish := StandardMaterial3D.new()
	finish.albedo_color = color
	finish.roughness = .78
	var part := MeshInstance3D.new()
	part.name = part_name
	part.mesh = mesh
	part.material_override = finish
	return part
