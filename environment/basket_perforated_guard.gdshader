shader_type spatial;
render_mode cull_disabled;

uniform vec4 guard_color : source_color = vec4(0.65, 0.17, 0.13, 1.0);

void fragment() {
	vec2 plate = UV * vec2(15.0, 5.0);
	plate.x += 0.5 * mod(floor(plate.y), 2.0);
	float radius = length(fract(plate) - 0.5);
	float frame = min(min(UV.x, 1.0 - UV.x), min(UV.y, 1.0 - UV.y));
	float antialias = max(fwidth(radius), 0.001);
	float solid = smoothstep(0.27 - antialias, 0.27 + antialias, radius);
	float close_detail = 1.0 - smoothstep(0.15, 0.4, max(fwidth(plate.x), fwidth(plate.y)));
	float perforation = step(0.058, frame) * close_detail;
	ALPHA = mix(1.0, solid, perforation);
	ALPHA_SCISSOR_THRESHOLD = 0.5;
	float bevel = smoothstep(0.27, 0.30, radius);
	ALBEDO = guard_color.rgb * mix(1.0, mix(0.57, 1.0, bevel), perforation);
	ROUGHNESS = 0.58;
	METALLIC = 0.14;
}
