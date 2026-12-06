shader_type spatial;

varying vec2 face;

void vertex() {
	face = VERTEX.xz;
}

void fragment() {
	vec2 grid = face / vec2(0.0040, 0.0035);
	vec2 pixel = fwidth(grid);
	grid.x += 0.5 * mod(floor(grid.y), 2.0);
	float distance_to_center = length(fract(grid) - 0.5);
	float softness = clamp(max(pixel.x, pixel.y), 0.025, 0.22);
	float holes = 1.0 - smoothstep(0.26 - softness, 0.26 + softness, distance_to_center);
	float rim = (1.0 - smoothstep(0.31, 0.39, distance_to_center)) * (1.0 - holes);
	float detail_fade = 1.0 - smoothstep(0.32, 0.80, max(pixel.x, pixel.y));
	ALBEDO = vec3(0.085, 0.093, 0.101) * (1.0 + detail_fade * (rim * 0.48 - holes * 0.82));
	METALLIC = 0.22;
	ROUGHNESS = 0.67;
}
