shader_type spatial;
render_mode cull_back;

uniform sampler2D coverage : filter_linear, repeat_disable;
uniform vec3 rink_origin = vec3(-602.0, -0.0096, -69.0);
varying vec2 rink_point;

void vertex() {
	rink_point = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz - rink_origin.xz;
}

void fragment() {
	vec2 uv = (rink_point + vec2(30.0, 15.0)) / vec2(60.0, 30.0);
	float prepared = smoothstep(0.15, 0.85, texture(coverage, uv).r);
	float phase_a = rink_point.x * 91.0 + rink_point.y * 37.0;
	float phase_b = rink_point.y * 79.0 - rink_point.x * 11.0;
	float detail_fade = 1.0 - smoothstep(0.5, 1.5, max(fwidth(phase_a), fwidth(phase_b)));
	float grain = sin(phase_a) * sin(phase_b) * detail_fade;
	vec3 concrete = vec3(0.35, 0.39, 0.40) + grain * 0.009;
	vec3 ice = vec3(0.78, 0.89, 0.94) + grain * 0.006;
	ALBEDO = mix(concrete, ice, prepared);
	ROUGHNESS = mix(0.88, 0.19, prepared);
	METALLIC = 0.0;
	SPECULAR = mix(0.25, 0.65, prepared);
}
