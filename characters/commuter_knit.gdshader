shader_type spatial;
render_mode cull_disabled;

uniform sampler2D fabric : source_color, filter_linear_mipmap;
uniform sampler2D normal_map : hint_normal, filter_linear_mipmap;
uniform sampler2D surface : filter_linear_mipmap;
uniform vec3 dye : source_color;

// The olive knit is the only yellow-green region of the commuter atlas.
// Require both channels to separate it from the warm skin and neutral denim.
void fragment() {
	vec3 original = texture(fabric, UV).rgb;
	vec3 orm = texture(surface, UV).rgb;
	float green = original.g;
	float knit = smoothstep(.18, .39, (green - original.b) / max(green, .001))
		* smoothstep(.76, .93, green / max(original.r, .001));
	float reference = OUTPUT_IS_SRGB ? .30 : .07324;
	ALBEDO = mix(original, min(vec3(1.), dye * (green / reference)), knit);
	NORMAL_MAP = texture(normal_map, UV).rgb;
	ROUGHNESS = orm.g;
	METALLIC = orm.b;
}
