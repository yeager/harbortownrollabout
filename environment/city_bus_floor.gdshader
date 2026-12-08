shader_type spatial;

uniform float aisle_tone : hint_range(0.0, 1.0) = 0.0;

varying vec3 floor_position;
varying float top_face;

float fleck_hash(vec2 tile) {
	return fract(sin(dot(tile, vec2(127.1, 311.7))) * 43758.5453);
}

void vertex() {
	floor_position = VERTEX;
	top_face = NORMAL.y;
}

void fragment() {
	vec2 grid = floor_position.xz * 116.0;
	vec2 tile = floor(grid);
	float seed = fleck_hash(tile);
	vec2 offset = vec2(seed, fleck_hash(tile + vec2(9.0, 3.0))) * 0.46 + 0.27;
	float width = max(fwidth(grid.x), fwidth(grid.y));
	float radius = mix(0.11, 0.26, seed);
	float chip = 1.0 - smoothstep(radius - width * 0.35, radius + width * 0.35, length(fract(grid) - offset));
	chip *= smoothstep(0.65, 0.98, top_face) * (1.0 - smoothstep(0.36, 0.83, width));
	vec3 base = vec3(0.055, 0.066, 0.070);
	vec3 fleck = mix(vec3(0.106, 0.125, 0.127), vec3(0.247, 0.267, 0.240), step(0.84, seed));
	base = mix(base, vec3(0.087, 0.099, 0.105), aisle_tone);
	ALBEDO = mix(base, fleck, chip);
	ROUGHNESS = mix(0.89, 0.75, chip);
}
