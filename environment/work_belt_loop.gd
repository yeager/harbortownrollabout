extends Node3D
## Drives a loop of track shoes or conveyor cleats around two end rollers.

var links: Array[Node3D] = []
var moving_links: MultiMesh
var drums: Array[Node3D] = []
var support_rollers: Array[Node3D] = []
var support_roller_radius := 0.0
var straight_length := 0.0
var drum_radius := 0.0
var belt_plane := 0.0
var link_offset := 0.0
var phase := 0.0

# The driven machine moves every link each tick. Keep one render instance per
# loop so the renderer only tracks five moving bounds for all 181 links.
func bind_moving_links() -> void:
	if moving_links or links.is_empty():
		return
	var first := links[0] as MeshInstance3D
	var view := MultiMeshInstance3D.new()
	view.name = first.name + " instances"
	view.material_override = first.material_override
	moving_links = MultiMesh.new()
	moving_links.transform_format = MultiMesh.TRANSFORM_3D
	moving_links.mesh = first.mesh
	moving_links.instance_count = links.size()
	# Enclose every intermediate rotation around either end of the belt.
	var size := first.mesh.get_aabb().size
	var reach := drum_radius + link_offset + Vector2(size.y, size.z).length() * .5
	var extent := Vector3(size.x * .5, reach, straight_length * .5 + reach)
	moving_links.custom_aabb = AABB(Vector3.UP * belt_plane - extent, extent * 2.0)
	for i in links.size():
		moving_links.set_instance_transform(i, links[i].transform)
		links[i].free()
	links.clear()
	view.multimesh = moving_links
	add_child(view)


func advance(distance: float) -> void:
	var arc := PI * drum_radius
	var perimeter := 2.0 * (straight_length + arc)
	phase = fposmod(phase + distance, perimeter)
	var half := straight_length * .5
	var count := moving_links.instance_count if moving_links else links.size()
	for i in count:
		var along := fposmod(perimeter * i / count - phase, perimeter)
		var angle := 0.0
		var z := along - half
		if along >= 2.0 * straight_length + arc:
			angle = PI + (along - 2.0 * straight_length - arc) / drum_radius
			z = -half + drum_radius * sin(angle)
		elif along >= straight_length + arc:
			angle = PI
			z = half - (along - straight_length - arc)
		elif along >= straight_length:
			angle = (along - straight_length) / drum_radius
			z = half + drum_radius * sin(angle)
		var basis := Basis(Vector3.RIGHT, angle)
		var surface := Vector3(0, belt_plane + drum_radius * cos(angle), z)
		var pose := Transform3D(basis, surface + basis.y * link_offset)
		if moving_links:
			moving_links.set_instance_transform(i, pose)
		else:
			links[i].transform = pose
	for drum in drums:
		drum.rotate_x(-distance / drum_radius)
	for roller in support_rollers:
		roller.rotate_x(-distance / support_roller_radius)
