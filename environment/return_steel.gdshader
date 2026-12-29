shader_type spatial;

uniform sampler2D brushing : repeat_enable, filter_linear_mipmap;
uniform sampler2D machining : repeat_enable, filter_linear_mipmap;
uniform sampler2D grain_normal : hint_normal, repeat_enable, filter_linear_mipmap;

varying vec2 sheet_uv;

void vertex() {
	// Keep the horizontal grain continuous across the bent sheet and lip.
	sheet_uv = vec2(VERTEX.x, VERTEX.y - VERTEX.z) * vec2(3.0, 6.0);
}

void fragment() {
	float grain = texture(brushing, sheet_uv).r;
	vec2 finish = texture(machining, UV * 4.0).gb;
	ALBEDO = vec3(.56, .60, .62) * (.36 + .80 * grain);
	ROUGHNESS = .47 * finish.x;
	METALLIC = .48 * finish.y;
	NORMAL_MAP = texture(grain_normal, UV * 4.0).rgb;
	NORMAL_MAP_DEPTH = .38;
}
