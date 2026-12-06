shader_type spatial;

uniform vec4 stone_color : source_color = vec4(.58, .54, .49, 1.0);
varying vec3 stone_position;

float crystal_at(vec3 cell) {
	return fract(sin(dot(cell, vec3(127.1, 311.7, 74.7))) * 43758.5453);
}

void vertex() {
	stone_position = VERTEX;
}

void fragment() {
	vec3 grid = stone_position * 132.0;
	vec3 cell = floor(grid);
	vec3 blend = smoothstep(vec3(.12), vec3(.88), fract(grid));
	float low = mix(
		mix(crystal_at(cell), crystal_at(cell + vec3(1, 0, 0)), blend.x),
		mix(crystal_at(cell + vec3(0, 1, 0)), crystal_at(cell + vec3(1, 1, 0)), blend.x), blend.y);
	float high = mix(
		mix(crystal_at(cell + vec3(0, 0, 1)), crystal_at(cell + vec3(1, 0, 1)), blend.x),
		mix(crystal_at(cell + vec3(0, 1, 1)), crystal_at(cell + vec3(1, 1, 1)), blend.x), blend.y);
	float grain = mix(low, high, blend.z);
	float coverage = 1.0 - smoothstep(.30, 1.15, length(fwidth(grid)));
	float crystal = mix(.67, 1.24, smoothstep(.12, .91, grain));
	ALBEDO = stone_color.rgb * mix(1.0, crystal, coverage);
	ROUGHNESS = mix(.86, .71, grain * coverage);
}
