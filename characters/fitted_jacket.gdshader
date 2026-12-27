shader_type spatial;

uniform sampler2D fabric : source_color, filter_linear_mipmap;
uniform sampler2D garment : filter_linear_mipmap;
uniform sampler2D normal_map : hint_normal, filter_linear_mipmap;
uniform sampler2D surface : filter_linear_mipmap;
uniform vec3 dye;
uniform vec3 dye_linear;
uniform float base_luminance;

void fragment() {
	vec3 original = texture(fabric, UV).rgb;
	vec3 orm = texture(surface, UV).rgb;
	float light = dot(original, vec3(0.2126, 0.7152, 0.0722));
	vec3 dyed = dye * (light / base_luminance);
	if (!OUTPUT_IS_SRGB) {
		dyed = dye_linear * light;
	}
	ALBEDO = mix(original, min(dyed, vec3(1.0)), smoothstep(0.18, 0.82, texture(garment, UV).r));
	NORMAL_MAP = texture(normal_map, UV).rgb;
	ROUGHNESS = orm.g;
	METALLIC = orm.b;
}
