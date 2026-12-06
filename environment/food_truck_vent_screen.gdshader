shader_type spatial;

varying vec3 local_position;
varying vec3 local_normal;

void vertex() {
	local_position = VERTEX;
	local_normal = NORMAL;
}

void fragment() {
	vec2 face = vec2(abs(local_normal.x) > abs(local_normal.z) ? local_position.z : local_position.x,
		local_position.y);
	const float CELLS_PER_METRE = 68.0;
	vec2 grid = face * CELLS_PER_METRE;
	grid.x += 0.5 * mod(floor(grid.y), 2.0);
	float distance_to_center = length(fract(grid) - 0.5);
	float pixel = max(max(length(dFdx(face)), length(dFdy(face))) * CELLS_PER_METRE, 0.02);
	float detail_fade = 1.0 - smoothstep(0.30, 0.75, pixel);
	float hole = 1.0 - smoothstep(0.25 - min(pixel, 0.12), 0.25 + min(pixel, 0.12), distance_to_center);
	float rim = (1.0 - smoothstep(0.30, 0.38, distance_to_center)) * (1.0 - hole);
	float vertical_face = smoothstep(0.65, 0.95, 1.0 - abs(local_normal.y));
	ALBEDO = vec3(0.27, 0.30, 0.32) * (1.0 + detail_fade * vertical_face * (rim * 0.32 - hole * 0.86));
	METALLIC = mix(0.32, 0.05, hole * detail_fade * vertical_face);
	ROUGHNESS = mix(0.52, 0.90, hole * detail_fade * vertical_face);
}
