extends RefCounted

# Match authored materials by name so a reordered export keeps its finishes.
# Each profile sets roughness and metallic response.
const PROFILES := {
	"Apricot plaster": [.91, 0.],
	"Window reveal plaster": [.88, 0.],
	"Limestone": [.72, 0.],
	"Plinth mortar": [.96, 0.],
	"Plinth limestone": [.82, 0.],
	"Plinth warm limestone": [.80, 0.],
	"Plinth pale limestone": [.78, 0.],
	"Oxblood joinery": [.46, 0.],
	"Blue window glass": [.17, 0.],
	"Verdigris copper": [.69, .12],
	"Shadow reveal": [.92, 0.],
	"Brick header": [.83, 0.],
	"Iron hardware": [.43, .76],
	"Satin entrance bronze": [.34, .82],
	"Raised oxblood panels": [.42, 0.],
	"Copper seam": [.56, .24],
	"Opal lamp glass": [.31, 0.],
	"Weathered zinc rainwater goods": [.58, .54],
}

static func apply(school: Node3D) -> ShaderMaterial:
	var glass := ShaderMaterial.new()
	glass.shader = preload("res://environment/school_glass.gdshader")
	var facade := school.find_child("Sjöstadsskolan", true, false) as MeshInstance3D
	for index in facade.mesh.get_surface_count():
		var source := facade.mesh.surface_get_material(index) as StandardMaterial3D
		if not source or not PROFILES.has(source.resource_name):
			continue
		var profile: Array = PROFILES[source.resource_name]
		if source.resource_name == "Apricot plaster":
			var plaster := ShaderMaterial.new()
			plaster.shader = preload("res://environment/school_plaster.gdshader")
			plaster.set_shader_parameter("pigment", source.albedo_color)
			plaster.set_shader_parameter("base_roughness", profile[0])
			plaster.set_shader_parameter("mineral", source.detail_albedo)
			plaster.set_shader_parameter("grain_normal", source.detail_normal)
			plaster.set_shader_parameter("grain_rm", source.roughness_texture)
			facade.set_surface_override_material(index, plaster)
			continue
		if source.resource_name == "Verdigris copper":
			var copper := ShaderMaterial.new()
			copper.shader = preload("res://environment/school_copper.gdshader")
			copper.set_shader_parameter("base_roughness", profile[0])
			copper.set_shader_parameter("base_metallic", profile[1])
			facade.set_surface_override_material(index, copper)
			continue
		if source.resource_name == "Blue window glass":
			glass.set_shader_parameter("roughness", profile[0])
			facade.set_surface_override_material(index, glass)
			continue
		var finish := source.duplicate() as StandardMaterial3D
		finish.roughness = profile[0]
		finish.metallic = profile[1]
		if source.resource_name.begins_with("Plinth"):
			finish.albedo_color *= Color(.75, .76, .78)
		facade.set_surface_override_material(index, finish)
	return glass
