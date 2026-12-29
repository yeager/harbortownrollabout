shader_type spatial;

// Opaque insulated panes use the same panoramic light source as the city bus.
uniform sampler2D skyline : source_color, filter_linear, repeat_enable;
varying vec3 reflection;

void vertex() {
	vec3 incident = normalize((MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).xyz);
	vec3 normal = normalize(MODELVIEW_NORMAL_MATRIX * NORMAL);
	reflection = mat3(INV_VIEW_MATRIX) * reflect(incident, normal);
}

void fragment() {
	vec3 ray = normalize(reflection);
	vec2 uv = vec2(atan(ray.x, -ray.z) / TAU + 0.5, acos(clamp(ray.y, -1.0, 1.0)) / PI);
	vec3 light = texture(skyline, uv).rgb;
	float edge = 1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	ALBEDO = vec3(0.055, 0.105, 0.132) + light / (1.0 + light) * (0.50 + 0.32 * edge * edge);
	METALLIC = 0.22;
	ROUGHNESS = 0.17;
}
