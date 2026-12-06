shader_type spatial;

varying vec2 core_position;

void vertex() {
	core_position = VERTEX.xy;
}

void fragment() {
	vec2 pitch = core_position / vec2(0.014, 0.036);
	vec2 pixel = clamp(fwidth(pitch), vec2(0.01), vec2(0.45));
	float resolution = 1.0 - smoothstep(0.26, 0.45, max(pixel.x, pixel.y));
	float fin_distance = abs(fract(pitch.x + 0.20 * sin(pitch.y * TAU)) - 0.5);
	float fins = 1.0 - smoothstep(0.11, 0.11 + pixel.x, fin_distance);
	float tube_distance = abs(fract(pitch.y) - 0.5);
	float tubes = 1.0 - smoothstep(0.07, 0.07 + pixel.y, tube_distance);
	ALBEDO = vec3(0.022, 0.026, 0.028)
		+ resolution * (fins * vec3(0.10, 0.105, 0.107) + tubes * vec3(0.050, 0.061, 0.066));
	METALLIC = 0.20 + resolution * fins * 0.31;
	ROUGHNESS = 0.76 - resolution * fins * 0.21;
}
