shader_type spatial;

uniform sampler2D steel_grain : filter_linear_mipmap, repeat_enable;
varying vec3 liner_position;

void vertex() {
	liner_position = VERTEX;
}

void fragment() {
	vec2 plane = liner_position.xz;
	float grain = texture(steel_grain, vec2(plane.x * 5.0, plane.y * 0.9)).r;
	float smudge = texture(steel_grain, plane * vec2(1.7, 2.4)).r;
	// Bins and loose material polish the middle of the liner more than its corners.
	float edge = smoothstep(0.45, 0.93, abs(plane.x) + 0.18 * (smudge - 0.5));
	float lip = 1.0 - smoothstep(-3.39, -3.27, plane.y);
	vec3 burnished = vec3(0.33, 0.35, 0.35) * (0.72 + grain * 0.43);
	vec3 dull = vec3(0.16, 0.17, 0.16) + vec3(0.062, 0.049, 0.033) * smudge;
	ALBEDO = mix(burnished, dull, max(edge, lip * 0.75));
	METALLIC = mix(0.58, 0.27, edge);
	ROUGHNESS = mix(0.36 + grain * 0.15, 0.77, max(edge, lip * 0.68));
}
