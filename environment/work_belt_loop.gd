extends Node3D
## Drives a loop of track shoes or conveyor cleats around two end rollers.

var links: Array[Node3D] = []
var drums: Array[Node3D] = []
var support_rollers: Array[Node3D] = []
var support_roller_radius := 0.0
var straight_length := 0.0
var drum_radius := 0.0
var belt_plane := 0.0
var link_offset := 0.0
var phase := 0.0

func advance(distance: float) -> void:
	var arc := PI * drum_radius
	var perimeter := 2.0 * (straight_length + arc)
	phase = fposmod(phase + distance, perimeter)
	var half := straight_length * .5
	for i in links.size():
		var along := fposmod(perimeter * i / links.size() - phase, perimeter)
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
		links[i].transform = Transform3D(basis, surface + basis.y * link_offset)
	for drum in drums:
		drum.rotate_x(-distance / drum_radius)
	for roller in support_rollers:
		roller.rotate_x(-distance / support_roller_radius)
