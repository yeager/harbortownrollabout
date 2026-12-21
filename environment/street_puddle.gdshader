shader_type spatial;
global uniform float harbor_scene_time;
render_mode blend_mix, depth_draw_never, cull_back;
uniform float fill = 0.0;
uniform float rain = 0.0;
varying vec2 world_xz;
void vertex() {
	world_xz = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz;
}
void fragment() {
	vec2 p = (UV - 0.5) * 2.0;
	float bank = length(p) + 0.05 * sin(world_xz.x * 7.0 + world_xz.y * 3.0)
		+ 0.04 * sin(world_xz.y * 11.0 - world_xz.x * 5.0);
	float water = 1.0 - smoothstep(fill * 0.90 - 0.06, fill * 0.90 + 0.01, bank);
	vec2 cell = world_xz * 2.4;
	float seed = fract(dot(floor(cell), vec2(0.315, 0.737)));
	float age = fract(harbor_scene_time * 1.7 + seed);
	float ring = length(fract(cell) - 0.5) - 0.42 * age;
	float ripple = (1.0 - smoothstep(0.0, 0.04, abs(ring))) * (1.0 - age) * rain;
	float sky = pow(1.0 - max(dot(NORMAL, VIEW), 0.0), 3.0);
	ALBEDO = mix(vec3(0.023,0.041,0.052), vec3(0.34,0.47,0.55), sky) + ripple * 0.12;
	ROUGHNESS = 0.095 + ripple * 0.18;
	SPECULAR = 0.65;
	ALPHA = water * smoothstep(0.0, 0.35, fill) * 0.85;
}
