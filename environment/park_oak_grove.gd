extends Node3D
## Two light young oaks in the open lawn between picnic and nature play.
## References and placement review: docs/model-reviews/park-oak-grove-20261216/.
const Urban := preload("res://environment/city_infill.gd")
const CENTRES := [Vector3(-13,0,65),Vector3(-10,0,72)]
var lot: Node3D
var roots: Array[Vector3] = []
var crowns: Array[AABB] = []
var leaves: ShaderMaterial
var seasonal_base: StandardMaterial3D
func build(city:Node3D) -> void:
	name = "Workshop park young oak grove"
	position.y = -.2
	lot = Urban.Lot.new()
	lot.name = "Shared oak bark and leaves"
	add_child(lot)
	leaves = ShaderMaterial.new()
	leaves.resource_name = "park grove oak leaves"
	leaves.shader = preload("res://environment/foliage.gdshader")
	leaves.set_shader_parameter("leaf_color",Color("#658440"))
	leaves.set_shader_parameter("leaf_grain",preload("res://art/surfaces/leaf.png"))
	leaves.set_shader_parameter("use_leaf_silhouette",true)
	leaves.set_shader_parameter("leaf_silhouette",preload("res://environment/oak_leaf_mask.svg"))
	seasonal_base = StandardMaterial3D.new()
	seasonal_base.resource_name = "Park grove oak seasonal base"
	seasonal_base.albedo_color = Color("#658440")
	city.foliage_finishes[seasonal_base] = leaves
	var bark:Material = preload("res://environment/bark.tres")
	var palette := {"young_leaves":leaves,"young_bark":bark}
	for at:Vector3 in CENTRES:
		city.city_infill._young_tree(lot,at,palette,city)
		roots.append(to_global(at))
		crowns.append(city.canopy_camera_bounds.back())
	lot.finish()
