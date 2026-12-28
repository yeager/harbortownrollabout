shader_type spatial;

uniform float night : hint_range(0.0, 1.0);
uniform vec4 sky_top : source_color = vec4(0.42, 0.58, 0.64, 1.0);
uniform vec4 sky_base : source_color = vec4(0.21, 0.34, 0.38, 1.0);
uniform vec4 curtain : source_color = vec4(0.61, 0.60, 0.52, 1.0);

void fragment() {
	// UV2 holds curtain drop and occupancy, shared by all four corners.
	float shade = 1.0 - smoothstep(UV2.x - 0.015, UV2.x + 0.015, UV.y);
	vec3 sky = mix(sky_top.rgb, sky_base.rgb, UV.y);
	ALBEDO = mix(sky, curtain.rgb, shade);
	ROUGHNESS = 0.21 + 0.14 * shade;
	METALLIC = 0.12;
	EMISSION = vec3(1.0, 0.55, 0.23) * night * UV2.y * (0.72 - 0.24 * UV.y) * (1.0 - 0.6 * shade);
}
