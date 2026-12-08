shader_type spatial;

uniform vec4 optic_color : source_color;
uniform bool lit = false;
varying vec3 world_position;

void vertex() {
	world_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 grid = vec2(world_position.x + world_position.z, world_position.y) * 295.0;
	grid.x += 0.5 * mod(floor(grid.y), 2.0);
	float footprint = max(fwidth(world_position.x + world_position.z), fwidth(world_position.y)) * 295.0;
	float detail = 1.0 - smoothstep(0.20, 0.80, footprint);
	float dot_radius = length(fract(grid) - vec2(0.5));
	float dot_mask = 1.0 - smoothstep(0.29, 0.43, dot_radius);
	float intensity = mix(1.0, mix(0.64, 1.38, dot_mask), detail);
	ALBEDO = optic_color.rgb * intensity;
	ROUGHNESS = mix(0.40, 0.26, dot_mask * detail);
	EMISSION = lit ? optic_color.rgb * intensity * 1.3 : vec3(0.0);
}
