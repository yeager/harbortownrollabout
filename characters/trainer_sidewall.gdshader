shader_type spatial;

varying vec3 shoe_position;

void vertex() {
	shoe_position = VERTEX;
}

void fragment() {
	float y = shoe_position.y;
	float border = max(fwidth(y), 0.00015);
	float stripe = 1.0 - smoothstep(0.0014 - border, 0.0014 + border, abs(y + 0.028));
	vec2 length_height = vec2(shoe_position.x, y * 1.17);
	vec2 grid = vec2(length_height.x + length_height.y, length_height.x - length_height.y) * 195.0;
	vec2 diamond = abs(fract(grid) - 0.5);
	float footprint = max(fwidth(grid.x), fwidth(grid.y));
	float raised = 1.0 - smoothstep(0.26 - footprint * 0.35, 0.26 + footprint * 0.35, max(diamond.x, diamond.y));
	float toe = 1.0 - smoothstep(-0.15, -0.115, shoe_position.z);
	raised *= toe * (1.0 - smoothstep(0.31, 0.75, footprint));
	vec3 rubber = mix(vec3(0.247, 0.224, 0.198), vec3(0.311, 0.278, 0.248), raised);
	ALBEDO = mix(rubber, vec3(0.077, 0.083, 0.083), stripe);
	ROUGHNESS = mix(0.91, 0.78, raised);
}
