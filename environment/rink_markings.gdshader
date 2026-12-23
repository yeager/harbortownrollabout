shader_type spatial;
render_mode cull_back;

uniform sampler2D coverage : filter_linear, repeat_disable;
uniform vec3 rink_origin = vec3(-602.0, -0.0096, -69.0);
uniform vec4 line_color : source_color = vec4(0.7, 0.035, 0.04, 1.0);
varying vec2 rink_point;
uniform float floodlight = 0.0;

void vertex() {
	rink_point = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz - rink_origin.xz;
}

void fragment() {
	vec2 uv = (rink_point + vec2(30.0, 15.0)) / vec2(60.0, 30.0);
	if (texture(coverage, uv).r < 0.5) {
		discard;
	}
	ALBEDO = line_color.rgb * COLOR.rgb;
	ROUGHNESS = 0.24;
	// Approximate the four overlapping pools without lighting the entire street.
	vec2 beam = (sqrt(rink_point * rink_point + vec2(4.0)) - vec2(14.0, 7.0)) * vec2(0.055, 0.09);
	float falloff = 1.0 / (1.0 + dot(beam, beam));
	EMISSION = ALBEDO * vec3(0.92, 0.96, 1.0) * (floodlight * (0.13 + 0.32 * falloff));
}
