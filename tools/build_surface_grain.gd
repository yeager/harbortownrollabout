extends SceneTree
## Generate seamless linear-data maps. Green modulates roughness, blue modulates metalness.
const SIZE := 128

func _initialize() -> void:
	for brushed in [true, false]:
		var rng := RandomNumberGenerator.new()
		rng.seed = 941 if brushed else 379
		var height := Image.create_empty(SIZE, SIZE, false, Image.FORMAT_RF)
		var packed := Image.create_empty(SIZE, SIZE, false, Image.FORMAT_RGB8)
		var normal := Image.create_empty(SIZE, SIZE, false, Image.FORMAT_RGB8)
		for y in SIZE:
			var groove := rng.randf_range(-.5, .5) if brushed else 0.0
			for x in SIZE:
				var u := TAU * x / SIZE
				var v := TAU * y / SIZE
				var cloud := sin(3*u + cos(4*v)) * cos(5*v + sin(2*u))
				var grain := rng.randf_range(-.5, .5)
				var pit := rng.randf() < .003
				var h := groove + grain * (.19 if brushed else .64) + cloud * .2
				height.set_pixel(x, y, Color(h - (.6 if pit else 0.0), 0, 0))
				var polish := clampf(.93 + .07 * h + .023 * cloud, .82, 1.0)
				packed.set_pixel(x, y, Color(1, 1 if pit else polish, .68 if pit else .99))
		for y in SIZE:
			for x in SIZE:
				var dx := height.get_pixel(posmod(x-1,SIZE),y).r - height.get_pixel((x+1)%SIZE,y).r
				var dy := height.get_pixel(x,posmod(y-1,SIZE)).r - height.get_pixel(x,(y+1)%SIZE).r
				var n := Vector3(dx, -dy, 7.0).normalized() * .5 + Vector3.ONE * .5
				normal.set_pixel(x, y, Color(n.x, n.y, n.z))
		var prefix := "res://art/surfaces/" + ("machined" if brushed else "fine_grain")
		if packed.save_png(prefix + "_rm.png") != OK or normal.save_png(prefix + "_normal.png") != OK:
			quit(1)
			return
	quit()
