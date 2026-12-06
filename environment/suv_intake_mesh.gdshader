shader_type spatial;

varying vec2 intake_position;

void vertex() {
	intake_position = VERTEX.xy;
}

void fragment() {
	const vec2 ROW_SPACING = vec2(1.0, 1.7320508);
	vec2 grid = intake_position / 0.035;
	vec2 first = mod(grid, ROW_SPACING) - ROW_SPACING * 0.5;
	vec2 second = mod(grid - ROW_SPACING * 0.5, ROW_SPACING) - ROW_SPACING * 0.5;
	vec2 cell = abs(dot(first, first) < dot(second, second) ? first : second);
	float edge_distance = 0.5 - max(cell.x, dot(cell, vec2(0.5, 0.8660254)));
	float pixel = clamp(length(fwidth(grid)), 0.015, 0.4);
	float web = 1.0 - smoothstep(0.038, 0.058 + pixel, edge_distance);
	float detail_fade = 1.0 - smoothstep(0.22, 0.40, pixel);
	ALBEDO = mix(vec3(0.012, 0.015, 0.018), vec3(0.108, 0.117, 0.123), web * detail_fade);
	ROUGHNESS = mix(0.91, 0.55, web * detail_fade);
}
