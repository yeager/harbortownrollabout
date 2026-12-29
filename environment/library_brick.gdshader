shader_type spatial;

uniform vec4 clay : source_color = vec4(0.58, 0.34, 0.25, 1.0);
uniform vec4 mortar : source_color = vec4(0.52, 0.45, 0.38, 1.0);
uniform float mortar_recess = 0.0;
varying vec3 world_position;
varying vec3 world_surface_normal;

void vertex() {
	world_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	world_surface_normal = MODEL_NORMAL_MATRIX * NORMAL;
}

void fragment() {
	vec2 brick_size = vec2(0.265, 0.077);
	float along_wall = abs(world_surface_normal.x) > abs(world_surface_normal.z)
		? world_position.z : world_position.x;
	vec2 grid = vec2(along_wall, world_position.y) / brick_size;
	grid.x += 0.5 * mod(floor(grid.y), 2.0);
	vec2 tile = floor(grid);
	float variation = fract(sin(dot(tile, vec2(127.1, 311.7))) * 43758.5453);
	vec2 seam_distance = min(fract(grid), 1.0 - fract(grid)) * brick_size;
	vec2 footprint = max(fwidth(vec2(along_wall, world_position.y)), vec2(0.0005));
	vec2 seam = vec2(1.0) - smoothstep(vec2(0.002), vec2(0.005) + footprint, seam_distance);
	float visible_courses = 1.0 - smoothstep(0.022, 0.073, footprint.y);
	float joint = max(seam.x, seam.y) * visible_courses;
	vec3 brick = clay.rgb * mix(1.0, mix(0.87, 1.13, variation), visible_courses);
	ALBEDO = mix(brick, mortar.rgb, joint);
	ROUGHNESS = mix(0.82, 0.96, joint);
	// Flat masonry needs no derivative-based relief. This branch is uniform across the draw.
	if (mortar_recess != 0.0) {
		// Screen derivatives convert the mortar height into a view-space normal.
		float height = -joint * mortar_recess;
		vec3 dx = dFdx(VERTEX);
		vec3 dy = dFdy(VERTEX);
		vec3 tangent_x = cross(dy, NORMAL);
		vec3 tangent_y = cross(NORMAL, dx);
		float area = dot(dx, tangent_x);
		vec3 slope = dFdx(height) * tangent_x + dFdy(height) * tangent_y;
		NORMAL = normalize(NORMAL - sign(area) * slope / max(abs(area), 0.0000001));
	} else {
		NORMAL = normalize(NORMAL);
	}
}
