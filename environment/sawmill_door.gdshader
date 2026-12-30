shader_type spatial;

// A closed 3.2 m by 3 m sectional door with opaque, tinted vision panels.
uniform vec4 enamel : source_color = vec4(0.48, 0.53, 0.57, 1.0);
uniform vec4 sky : source_color = vec4(0.48, 0.65, 0.76, 1.0);
varying vec2 door;

void vertex() {
	door = VERTEX.xy;
}

void fragment() {
	vec2 pixel = max(fwidth(door), vec2(0.001));
	float edge = min(1.6 - abs(door.x), 1.5 - abs(door.y));
	float seam = abs(fract(door.y * 2.0 + 0.5) - 0.5) * 0.5;
	float joint = 1.0 - smoothstep(0.003, 0.007 + pixel.y, seam);
	float frame = 1.0 - smoothstep(0.073, 0.073 + max(pixel.x, pixel.y), edge);
	vec3 steel = enamel.rgb * (1.0 - 0.62 * joint);
	steel = mix(steel, vec3(0.035, 0.043, 0.05), frame);

	// Three rounded seals in the fourth section above the threshold.
	vec2 p = vec2(door.x - clamp(round(door.x), -1.0, 1.0), door.y - 0.25);
	vec2 d = abs(p) - vec2(0.34, 0.11);
	float window = length(max(d, vec2(0.0))) + min(max(d.x, d.y), 0.0) - 0.05;
	float aa = 0.5 * max(pixel.x, pixel.y);
	float seal = 1.0 - smoothstep(-aa, aa, window);
	float glass = 1.0 - smoothstep(-aa, aa, window + 0.032);
	vec3 tint = mix(vec3(0.032, 0.062, 0.079), sky.rgb, smoothstep(-0.09, 0.16, p.y));
	ALBEDO = mix(mix(steel, vec3(0.012), seal), tint, glass);
	ROUGHNESS = mix(0.54 + 0.20 * seal, 0.19, glass);
	METALLIC = 0.32 * (1.0 - seal);
}
