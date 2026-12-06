shader_type spatial;

varying vec3 lens_position;

void vertex() {
	lens_position = VERTEX;
}

void fragment() {
	vec2 grid = lens_position.xy * vec2(165.0, 170.0);
	vec2 footprint = fwidth(grid);
	float detail = 1.0 - smoothstep(0.18, 0.65, max(footprint.x, footprint.y));
	vec2 cell = fract(grid) - vec2(0.5);
	float facet = smoothstep(0.1, 0.48, abs(cell.x) + abs(cell.y));
	float tint = mix(0.65, mix(0.9, 0.42, facet), detail);
	ALBEDO = vec3(0.55, 0.013, 0.025) * tint;
	ROUGHNESS = mix(0.27, mix(0.19, 0.34, facet), detail);
	SPECULAR = 0.46;
}
