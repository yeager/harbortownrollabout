extends SceneTree

func _initialize() -> void:
	create_timer(90).timeout.connect(func(): quit(1))
	run.call_deferred()

func run() -> void:
	var game=load('res://main.tscn').instantiate()
	root.add_child(game)
	game._on_vehicle_selected(game.HEAVY_RECOVERY)
	var panes:Array=[]
	for pattern in ['Wide windscreen*','Door window*']:
		for part in game.vehicle_model.find_children(pattern,'MeshInstance3D',true,false):
			if ['pillar','surround','seal'].any(func(label:String):return label in String(part.name)):
				continue
			panes.append(part)
	assert(panes.size()==3)
	for pane in panes:
		var material=pane.get_active_material(0)
		assert(material is StandardMaterial3D)
		assert(material.transparency==BaseMaterial3D.TRANSPARENCY_ALPHA)
		assert(is_equal_approx(material.albedo_color.a,.24))
	var surrounds:Array=[]
	for pattern in ['Door window surround*','Door window bonded seal*','Cab windscreen surround*','Windscreen bonded seal*']:
		surrounds.append_array(game.vehicle_model.find_children(pattern,'MeshInstance3D',true,false))
	assert(surrounds.size()==6)
	for part in surrounds:
		assert(part.get_active_material(0).transparency==BaseMaterial3D.TRANSPARENCY_DISABLED)
	print('PASS heavy cab: three alpha panes, six opaque frames/seals, suffixed donor names supported')
	game._finish_quit(false)
