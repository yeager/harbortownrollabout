extends RefCounted

# Sample the delivered pane once. The lower seal and upper glass have different rakes.
const STEPS := 32
const SECTIONS := 6
const PIVOTS := [Vector3(-.84, 2.11, 3.904), Vector3(.105, 2.11, 3.904)]
var paths: Array[PackedVector3Array] = []
var links: Array[MeshInstance3D] = []


func fit(city: Node3D, model: Node3D) -> void:
	var pane := model.find_child("Wide windscreen", true, false) as MeshInstance3D
	var glass := TriangleMesh.new()
	glass.create_from_faces(pane.transform * pane.mesh.get_faces())
	var steel: StandardMaterial3D = city._material(Color("#303941"), .38)
	var rubber: StandardMaterial3D = city._material(Color("#14191c"), .8)
	for pivot: Vector3 in PIVOTS:
		var boot: MeshInstance3D = city._tube_between(model, pivot - Vector3.BACK * .055, pivot, .032, rubber)
		boot.name = "Tipper wiper spindle"
		for j in SECTIONS + 1:
			var path := PackedVector3Array()
			for i in STEPS + 1:
				var offset := Vector2(.105 + .665 * j / SECTIONS, .113).rotated(1.24 * i / STEPS)
				var origin := Vector3(pivot.x + offset.x, pivot.y + offset.y * .96, 4.1)
				var hit := glass.intersect_ray(origin, Vector3.FORWARD)
				path.append(hit.position + Vector3.BACK * .0155)
			paths.append(path)
		for j in SECTIONS + 1:
			var link: MeshInstance3D = city._tube_between(model, Vector3.ZERO, Vector3.UP,
				.011 if j < SECTIONS else .014, rubber if j < SECTIONS else steel, 8, 1.)
			link.name = "Tipper wiper blade" if j < SECTIONS else "Tipper wiper arm"
			links.append(link)
	pose(0.)


func pose(progress: float) -> void:
	var sample := clampf(progress, 0., 1.) * STEPS
	var i := mini(int(sample), STEPS - 1)
	var blend := sample - i
	var index := 0
	for pivot: Vector3 in PIVOTS:
		var previous := Vector3.ZERO
		for j in SECTIONS + 1:
			var path := paths[index + j]
			var point := path[i].lerp(path[i + 1], blend)
			if j > 0:
				_span(links[index + j - 1], previous, point)
			if j == SECTIONS / 2:
				_span(links[index + SECTIONS], pivot, point + Vector3.BACK * .018)
			previous = point
		index += SECTIONS + 1


func _span(link: MeshInstance3D, a: Vector3, b: Vector3) -> void:
	var axis := b - a
	var basis := Basis(Quaternion(Vector3.UP, axis.normalized()))
	basis.y *= axis.length() + .003
	link.transform = Transform3D(basis, (a + b) * .5)
