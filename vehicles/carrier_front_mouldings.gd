extends RefCounted
## Shared moulded bumper/skirt geometry. Front-only mode fits common work cabs.
static func build(builder, parent:Node3D, cab:Node3D, body_color:Color, front_only:bool) -> void:
	cab.get_node("Front fascia").hide()
	cab.get_node("Lower skid lip").hide()
	var bumper = builder._pivot(parent,"Container front bumper" if front_only else "Lift lower bumper",Vector3.ZERO)
	# Four separate mouldings leave a recessed air inlet between the lamps.
	for rail in [Vector2(.692,.103),Vector2(.979,.124)]:
		var trim = builder._box(bumper,"Bumper crosspiece",Vector3(1.59,rail.y,.192),
			Vector3(0,rail.x,-4.541),body_color)
		builder._round_lift_panel(trim,.043)
	var backing = builder._box(bumper,"Recessed lower radiator",Vector3(1.43,.194,.037),
		Vector3(0,.829,-4.487),builder.TIRE)
	builder._round_lift_panel(backing,.016)
	for index in 26:
		builder._box(bumper,"Lower grille vertical vane",Vector3(.013,.160,.016),
			Vector3(-.663+index*.053,.833,-4.511),builder.FRAME)
	for y in [.790,.862]:
		builder._box(bumper,"Lower grille cross rail",Vector3(1.43,.015,.025),Vector3(0,y,-4.520),builder.FRAME)
	var valance = builder._box(bumper,"Formed lower valance",Vector3(1.65,.083,.301),Vector3(0,.631,-4.432),builder.FRAME)
	builder._round_lift_panel(valance,.036)
	for side in [-1,1]:
		var suffix := " %s" % side
		var sections: Array[PackedVector3Array] = []
		for edge in [Vector4(-4.633,.674,1.025,.688),Vector4(-4.588,.676,1.121,.643),
			Vector4(-4.463,.711,1.153,.628),Vector4(-4.279,.824,1.157,.665),
			Vector4(-4.111,.888,1.143,.714),Vector4(-3.999,.951,1.132,.754)]:
			var first: float = edge.y if side > 0 else -edge.z
			var last: float = edge.z if side > 0 else -edge.y
			sections.append(builder._lift_well_section(first,last,edge.w,1.017,edge.x))
		var wrap := MeshInstance3D.new()
		wrap.name = "Wrapped bumper corner"+suffix
		wrap.material_override = builder.city._material(body_color,.47,false,"paint")
		bumper.add_child(wrap)
		builder._fit_lift_section_mesh(wrap,sections)
		var bezel = builder._box(bumper,"Recessed auxiliary lamp bezel",Vector3(.208,.091,.045),
			Vector3(side*.898,.773,-4.634),builder.FRAME)
		builder._round_lift_panel(bezel,.021)
		var lamp_center := Vector3(side * .898,.774,-4.653)
		var seal = builder._box(bumper, "Lower lamp lens seal", Vector3(.177,.066,.013), lamp_center, builder.TIRE)
		builder._round_lift_panel(seal, .006)
		var reflector_finish: StandardMaterial3D = builder.city._material(Color("#aebdc3"), .24)
		reflector_finish.metallic = .88
		for offset in [-.041,.041]:
			var reflector = builder._cylinder(bumper, "Lower lamp reflector", .025,.010,
				lamp_center + Vector3(offset,0,-.009), builder.STEEL, Vector3.FORWARD)
			reflector.material_override = reflector_finish
			builder._cylinder(bumper, "Lower lamp optic", .011,.006,
				lamp_center + Vector3(offset,.001,-.014), Color("#e0eef0"), Vector3.FORWARD)
		var lens = builder._box(bumper, "Auxiliary lower lamp lens", Vector3(.161,.056,.010),
			lamp_center + Vector3.FORWARD * .018, Color("#cddbe0"))
		builder._round_lift_panel(lens, .0045)
		var lens_finish: StandardMaterial3D = builder.city._material(Color(.75,.87,.91,.26), .17)
		lens_finish.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		lens.material_override = lens_finish
		lens.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		# The moulding narrows and drops from the bumper into the upper step.
		var step_sections: Array[PackedVector3Array] = []
		for edge: Vector4 in [Vector4(-4.123,.915,1.116,.746), Vector4(-4.060,.910,1.121,.721),
				Vector4(-3.992,.909,1.115,.708), Vector4(-3.902,.925,1.095,.713),
				Vector4(-3.824,.950,1.067,.729)]:
			var first := edge.y if side > 0 else -edge.z
			var last := edge.z if side > 0 else -edge.y
			var top := lerpf(.865, .795, inverse_lerp(-4.123, -3.824, edge.x))
			step_sections.append(builder._lift_well_section(first, last, edge.w, top, edge.x))
		var step_return := MeshInstance3D.new()
		step_return.name = "Moulded bumper step return" + suffix
		step_return.material_override = builder.city._material(Color("#313b40"), .69, false, "rubber")
		bumper.add_child(step_return)
		builder._fit_lift_section_mesh(step_return, step_sections)
		if front_only:
			continue
		for span: Vector2 in [Vector2(-1.07,1.40),Vector2(2.78,3.24)]:
			var hatch_z := (span.x+span.y)*.5
			var length := span.y-span.x
			var guard = builder._box(parent,"Lift chassis side guard %s %s" % [side,span.x],Vector3(.312,.415,length),
				Vector3(side*.92,.855,hatch_z),builder.FRAME)
			builder._round_lift_panel(guard,.058)
			var panel = builder._box(parent,"Lift skirt stamped panel",Vector3(.064,.285,length-.088),
				Vector3(side*1.076,.838,hatch_z),Color("#e2ba42"))
			builder._round_lift_panel(panel,.030)
			builder._box(parent,"Skirt reflector",Vector3(.017,.039,.127),
				Vector3(side*1.115,.773,span.x+.136),builder.AMBER)
			builder._box(parent,"Side guard mounting cleat",Vector3(.285,.098,.16),
				Vector3(side*.747,.737,span.x+.20),builder.FRAME)
		builder._box(parent,"Cab rearmost splash flap",Vector3(.26,.35,.025),
			Vector3(side*.957,.339,-2.445),builder.TIRE)
	var tow_cover = builder._box(bumper,"Tow eye cover",Vector3(.137,.069,.019),
		Vector3(.556,.980,-4.642),Color("#dce4e4"))
	builder._round_lift_panel(tow_cover,.009)

	if front_only:
		return
	parent.get_node("Underrun bar").hide()
	var tail = builder._pivot(parent,"Lift lower rear apron",Vector3(0,0,4.031))
	var beam = builder._box(tail,"Rear underrun crossmember",Vector3(2.22,.177,.17),Vector3(0,.485,0),builder.FRAME)
	builder._round_lift_panel(beam,.048)
	var tread = builder._box(tail,"Rear service step",Vector3(.80,.072,.260),Vector3(0,.612,.018),builder.STEEL)
	builder._round_lift_panel(tread,.032)
	for stripe in range(7):
		builder._box(tail,"Rear step traction strip",Vector3(.63,.010,.015),Vector3(0,.650,-.077+stripe*.029),builder.TIRE)
	for side in [-1,1]:
		var return_panel = builder._box(tail,"Rear lower corner return",Vector3(.305,.264,.198),
			Vector3(side*.917,.595,-.020),builder.WHITE)
		builder._round_lift_panel(return_panel,.062)
		var reflector = builder._box(tail,"Rear bumper red reflector",Vector3(.153,.050,.020),
			Vector3(side*.899,.563,.082),builder.RED)
		builder._round_lift_panel(reflector,.009)
		builder._beam(tail,"Crossmember mounting bracket",Vector3(side*.55,.495,-.068),
			Vector3(side*.55,.736,-.275),.092,.075,builder.FRAME)
	builder._cylinder(tail,"Trailer socket cap",.046,.048,Vector3(.509,.576,.081),builder.TIRE,Vector3.BACK)
