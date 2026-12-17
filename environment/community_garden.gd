extends "res://environment/courtyard_park.gd"
## A small productive garden in the vacant strip north of the pocket square.
func build() -> void:
	name = "Workshop community garden"
	var materials := []
	for color in ["#a78d65", "#544431", "#48744c", "#b0a374", "#954e3c", "#485660", "#607d83", "#e2d3ac"]:
		var finish := StandardMaterial3D.new()
		finish.albedo_color = Color(color)
		finish.roughness = .86
		materials.append(finish)
	# A central path joins the park; beds occupy only the already surveyed strip.
	part(materials[3], box, Vector3(0, .018, 0), Vector3(1.6, .035, 5.0))
	part(materials[3], box, Vector3(0, .018, 2.9), Vector3(1.6, .035, .8))
	var leaf := SphereMesh.new()
	leaf.radius = .5
	leaf.height = 1.0
	leaf.radial_segments = 8
	leaf.rings = 3
	for side in [-1, 1]:
		for row in 2:
			if side == -1 and row == 0: continue # Potting shed occupies this corner.
			var at := Vector3(side * 3.3, 0, -.95 + row * 2.2)
			part(materials[0], box, at + Vector3(0, .16, 0), Vector3(3.2, .32, 1.5))
			part(materials[1], box, at + Vector3(0, .33, 0), Vector3(3.0, .04, 1.3))
			obstacles.append(AABB(at + Vector3(-1.6, -2, -.75), Vector3(3.2, 2.6, 1.5)))
			for plant in 12:
				part(materials[2], leaf, at + Vector3(-1.2 + (plant % 6) * .48, .46, -.34 + (plant / 6) * .68), Vector3(.35, .25, .35))
	# Closed timber potting shed, pitched roof and framed windows on every wall.
	var shed := Vector3(-3.3, 0, -1.0)
	part(materials[4], box, shed + Vector3(0, 1.05, 0), Vector3(3.2, 2.1, 1.8))
	var roof := PrismMesh.new()
	roof.size = Vector3(3.5, .85, 2.1)
	part(materials[5], roof, shed + Vector3(0, 2.5, 0))
	for side in [-1, 1]:
		part(materials[7], box, shed + Vector3(side * 1.615, 1.3, 0), Vector3(.06, .83, .8))
		part(materials[6], box, shed + Vector3(side * 1.65, 1.3, 0), Vector3(.025, .67, .64))
		part(materials[7], box, shed + Vector3(.55, 1.3, side * .915), Vector3(.85, .83, .06))
		part(materials[6], box, shed + Vector3(.55, 1.3, side * .95), Vector3(.69, .67, .025))
	part(materials[5], box, shed + Vector3(1.59, .9, 0), Vector3(.08, 1.8, .92))
	part(materials[7], box, shed + Vector3(1.69, .85, .32), Vector3(.05, .06, .06))
	obstacles.append(AABB(shed + Vector3(-1.75, -2, -1.05), Vector3(3.5, 4.93, 2.1)))
	for material in batches:
		var mesh := MeshInstance3D.new()
		mesh.name = "Garden shared finish"
		mesh.mesh = batches[material].commit()
		add_child(mesh)
	batches.clear()
