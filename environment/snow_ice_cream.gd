extends Node3D
## A snow customer for the ice cream van during free driving.

const TITLE := "Ice cream for a snowman"
const DIRECTIONS := "Drive to the snowman at the square."
const ORDER := "Three scoops of snow, please!"
const SNOW := "Add a scoop of snow"
const BERRY := "Try strawberry"
const PINK := "That gave me a pink moustache! Can I have a scoop of snow?"
const DONE := "Three scoops of snow! Thank you!"
const STOP := Vector3(30, 0, 3)
const SERVING_RADIUS := 4.0
const SCOOP_COUNT := 3

var active := false
var scoops := 0
var moustache: Node3D
var cup: Node3D
var servings: Array[MeshInstance3D] = []

func start(city: Node3D) -> void:
	if moustache == null:
		_build()
	var pavement := Vector3(33.1, 0, 7.3)
	position = Vector3(pavement.x, city._foot_height(pavement.x, pavement.z), pavement.z)
	active = true
	scoops = 0
	moustache.hide()
	cup.hide()
	for serving in servings:
		serving.hide()
	show()

func reset() -> void:
	active = false
	hide()

func near_stop(city: Node3D) -> bool:
	var van: Vector3 = city.ambulance.position
	return Vector2(van.x - STOP.x, van.z - STOP.z).length() < SERVING_RADIUS

func serve(strawberry: bool) -> String:
	if strawberry:
		moustache.show()
		return PINK
	servings[scoops].show()
	cup.show()
	scoops += 1
	if scoops == SCOOP_COUNT:
		active = false
		return DONE
	return ""

func _build() -> void:
	var snow := _paint(Color("#eef8ff"), .86)
	var coal := _paint(Color("#252739"), .79)
	var orange := _paint(Color("#ee7227"), .65)
	var scarf := _paint(Color("#127c89"), .91)
	var gold := _paint(Color("#f5b345"), .74)
	var wood := _paint(Color("#604331"), .84)
	var pink := _paint(Color("#ed5297"), .55)
	_ball(self, Vector3(0, .47, 0), Vector3(1.16, 1.03, 1.08), snow)
	_ball(self, Vector3(0, 1.14, 0), Vector3(.91, .86, .84), snow)
	_ball(self, Vector3(0, 1.78, -.03), Vector3(.76, .72, .71), snow)
	_cylinder(self, Vector3(0, 1.47, -.02), .34, .35, .13, scarf)
	var scarf_end := _ball(self, Vector3(.20, 1.31, -.34), Vector3(.18, .34, .10), scarf)
	scarf_end.rotation.z = .24
	_cylinder(self, Vector3(0, 2.10, -.03), .47, .47, .07, coal)
	_cylinder(self, Vector3(0, 2.24, -.03), .30, .32, .27, coal)
	_cylinder(self, Vector3(0, 2.14, -.03), .322, .328, .066, gold)
	_cylinder(self, Vector3(0, 1.78, -.45), .012, .075, .27, orange).rotation.x = -PI * .5
	for side in [-1, 1]:
		_ball(self, Vector3(side * .15, 1.90, -.339), Vector3(.083, .095, .08), coal)
		var arm := _cylinder(self, Vector3(side * .60, 1.31, 0), .024, .044, .54, wood)
		arm.rotation.z = side * -.98
	for height in [.98, 1.19, 1.37]:
		_ball(self, Vector3(0, height, -.406), Vector3(.093, .093, .064), coal)
	for index in range(-2, 3):
		_ball(self, Vector3(index * .057, 1.66 + absf(index) * .014, -.36), Vector3.ONE * .039, coal)
	moustache = Node3D.new()
	add_child(moustache)
	for side in [-1, 1]:
		var curl := _ball(moustache, Vector3(side * .085, 1.714, -.375), Vector3(.215, .075, .09), pink)
		curl.rotation.z = side * .25
	cup = Node3D.new()
	add_child(cup)
	cup.position = Vector3(.80, 1.50, -.12)
	_cylinder(cup, Vector3.ZERO, .15, .09, .22, gold)
	for index in SCOOP_COUNT:
		servings.append(_ball(cup, Vector3(0, .14 + index * .157, 0), Vector3.ONE * (.28 - index * .028), snow))

func _paint(color: Color, roughness: float) -> StandardMaterial3D:
	var finish := StandardMaterial3D.new()
	finish.albedo_color = color
	finish.roughness = roughness
	return finish

func _ball(parent: Node3D, at: Vector3, dimensions: Vector3, finish: Material) -> MeshInstance3D:
	var shape := SphereMesh.new()
	shape.radial_segments = 24
	shape.rings = 12
	var piece := _part(parent, at, shape, finish)
	piece.scale = dimensions
	return piece

func _cylinder(parent: Node3D, at: Vector3, top: float, bottom: float, height: float, finish: Material) -> MeshInstance3D:
	var shape := CylinderMesh.new()
	shape.top_radius = top
	shape.bottom_radius = bottom
	shape.height = height
	shape.radial_segments = 24
	return _part(parent, at, shape, finish)

func _part(parent: Node3D, at: Vector3, shape: Mesh, finish: Material) -> MeshInstance3D:
	var piece := MeshInstance3D.new()
	piece.mesh = shape
	piece.material_override = finish
	piece.position = at
	parent.add_child(piece)
	return piece
