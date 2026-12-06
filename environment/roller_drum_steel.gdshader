shader_type spatial;
render_mode cull_disabled;

uniform sampler2D steel_grain : filter_linear_mipmap, repeat_enable;
uniform float drum_half_width = 0.60;
uniform float wet : hint_range(0.0, 1.0) = 0.0;
varying vec3 drum_position;

void vertex() {
	drum_position = VERTEX;
}

void fragment() {
	float axial = drum_position.y;
	// Stroke marks circle the drum and rotate with the steel.
	float around = atan(drum_position.z, drum_position.x) / TAU;
	float grain = texture(steel_grain, vec2(axial * 9.0, around * 2.0)).r;
	float streaks = texture(steel_grain, vec2(axial * 1.8, around * 5.0)).r;
	float edge = smoothstep(0.80, 0.99, abs(axial) / drum_half_width + (streaks - 0.5) * 0.15);
	float residue = smoothstep(0.38, 0.75, streaks) * edge;
	vec3 polished = vec3(0.31, 0.35, 0.36) * (0.77 + grain * 0.42);
	vec3 shoulder = vec3(0.18, 0.20, 0.20) + vec3(0.060, 0.047, 0.030) * residue;
	float film = wet * mix(0.64, 0.96, grain) * mix(1.0, 0.70, edge);
	ALBEDO = mix(polished, shoulder, edge * 0.82) * (1.0 - film * 0.32);
	METALLIC = mix(0.54, 0.28, edge);
	ROUGHNESS = mix(mix(0.35 + grain * 0.14, 0.68, edge), 0.18 + edge * 0.18, film);
}
