shader_type spatial;

varying vec2 floor_position;

void vertex() {
	floor_position = VERTEX.xz;
}

float hash_chip(vec2 cell) {
	return fract(sin(dot(cell, vec2(127.1, 311.7))) * 43758.5453);
}

vec3 stone_chips(vec2 point, float cells_per_metre, float footprint, vec3 base) {
	vec2 grid = point * cells_per_metre;
	vec2 cell = floor(grid);
	float seed = hash_chip(cell);
	vec2 offset = vec2(hash_chip(cell + vec2(39.0, 0.0)), hash_chip(cell + vec2(0.0, 15.0)));
	vec2 local = fract(grid) - mix(vec2(.38), vec2(.62), offset);
	float angle = seed * 6.2831853;
	vec2 axis = vec2(cos(angle), sin(angle));
	vec2 chip = vec2(dot(local, axis), dot(local, vec2(-axis.y, axis.x)));
	float distance_to_center = max(abs(chip.x) * .75 + abs(chip.y) * .32, abs(chip.y));
	float width = max(footprint * cells_per_metre, .015);
	float edge = mix(.14, .26, seed);
	float coverage = (1.0 - smoothstep(edge - width, edge + width, distance_to_center))
		* (1.0 - smoothstep(.16, .63, width));
	vec3 stone = mix(vec3(.16,.18,.17), vec3(.79,.74,.62), smoothstep(.2,.8,seed));
	return mix(base, stone, coverage);
}

void fragment() {
	float footprint = max(length(dFdx(floor_position)), length(dFdy(floor_position)));
	vec3 base = vec3(.36,.38,.35);
	vec3 coarse = stone_chips(floor_position, 46.0, footprint, base);
	vec2 angled = vec2(floor_position.x + floor_position.y, floor_position.y - floor_position.x) * .707107;
	vec3 composite = stone_chips(angled, 88.0, footprint, coarse);
	vec2 seam_distance = abs(abs(mod(floor_position + .46, .92) - .46) - .46);
	float seam = min(seam_distance.x, seam_distance.y);
	float divider = 1.0 - smoothstep(.0012, .0012 + min(footprint,.012), seam);
	divider *= 1.0 - smoothstep(.004, .024, footprint);
	ALBEDO = mix(composite, vec3(.42,.34,.21), divider);
	ROUGHNESS = mix(.52, .39, divider);
	METALLIC = divider * .65;
}
