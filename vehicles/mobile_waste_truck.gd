extends Node3D
## District exhibit. Local -Z points toward the cab.
const Body = preload("res://vehicles/mobile_waste_body.gd")
const Boom = preload("res://vehicles/mobile_waste_boom.gd")
const AXLES: Array[float] = [-3.08, 1.12, 2.44, 3.76]
var stroke: Tween

func _ready() -> void:
	var yard := preload("res://environment/work_vehicle_yard.gd").new()
	yard.city = self
	add_child(yard)
	yard._carrier(self, Body.WHITE, AXLES, 4.60, true, 1, false, true)
	yard._build_work_truck_cockpit(self)
	yard._fit_lift_instruments(self, true)
	Body.build(yard, self)
	Boom.build(yard, self)
	_contact_shade()
	# Keep both warning lights on the raised roof, outside the deflector.
	for beacon: Node3D in find_children("Amber warning beacon*", "Node3D", false, false):
		beacon.position.y = 2.72
		beacon.position.z = -3.76
	var crown := yard._box(self, "Raised cab roof", Vector3(2.12,.34,1.56),
		Vector3(0,2.55,-3.48), Body.WHITE)
	yard._form_carrier_panel(crown,.15)
	var fairing := yard._box(self, "Roof deflector", Vector3(1.38,.22,1.50),
		Vector3(0,3.02,-3.25), Body.WHITE)
	yard._form_carrier_panel(fairing,.10)
	fairing.rotation.x = -.52
	for side in [-1,1]:
		var stay := yard._box(self, "Deflector brace", Vector3(.055,.48,.08),
			Vector3(side*.53,2.94,-2.82), Body.SEAL)
		stay.rotation.x = -.15
	# Street-side fitting stays fixed as the boom sleeve descends.
	var socket := yard._pivot(self, "Street coupling", Vector3(0,0,Boom.DROP_Z - .1))
	yard._cylinder(socket, "Inspection cover", .45, .035, Vector3(0,.0175,0), Body.SEAL)
	yard._cylinder(socket, "Inlet flange", .26, .065, Vector3(0,.0675,0), Body.ALLOY)
	yard._cylinder(socket, "Inlet bore", .148, .002, Vector3(0,.1001,0), Color("#101619"))

func dock() -> void:
	if stroke and stroke.is_valid():
		stroke.kill()
	Boom.deploy(self, 0)
	stroke = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	stroke.tween_method(_lower, 0.0, 1.0, 2.4)

func _lower(fraction: float) -> void:
	Boom.deploy(self, fraction)

func _material(color: Color, roughness := .82, glow := false, finish := "") -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = roughness
	if not finish.is_empty():
		preload("res://art/surfaces/model_finish.gd").apply(material, finish)
	if glow:
		material.emission_enabled = true
		material.emission = color
	return material

# The district's long-range sun shadows lose contact detail beneath the tyres.
# One feathered surface covers all eight contact patches on this level street.
func _contact_shade() -> void:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for z in AXLES:
		for side in [-1, 1]:
			var center := Vector3(side*.97,.009,z)
			for i in 12:
				surface.set_color(Color(0,0,0,.68))
				surface.add_vertex(center)
				surface.set_color(Color(0,0,0,0))
				for step in [i,i+1]:
					var angle: float = TAU*step/12.
					surface.add_vertex(center + Vector3(.43*cos(angle),0,.55*sin(angle)))
	var shade := MeshInstance3D.new()
	shade.name = "Tyre contact"
	shade.mesh = surface.commit()
	shade.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var finish := StandardMaterial3D.new()
	finish.vertex_color_use_as_albedo = true
	finish.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	finish.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	finish.cull_mode = BaseMaterial3D.CULL_DISABLED
	shade.material_override = finish
	add_child(shade)
