shader_type spatial;

varying vec2 panel;

void vertex() {
	// Fascia half height 1.90 m. Divide the 43 m span into twenty panels.
	panel = VERTEX.xy;
}

void fragment() {
	vec2 edge = vec2(abs(fract(panel.x / 2.15 + 0.5) - 0.5) * 2.15, 1.9 - abs(panel.y));
	vec2 aa = max(fwidth(panel), vec2(0.001));
	float joint = 1.0 - smoothstep(0.0, 0.027 + aa.x, edge.x);
	float trim = 1.0 - smoothstep(0.105 - aa.y, 0.105 + aa.y, edge.y);
	float line = 1.0 - smoothstep(0.025, 0.055 + aa.y, abs(panel.y + 1.57));
	vec3 coating = mix(vec3(0.085, 0.23, 0.35), vec3(0.23, 0.58, 0.68), line);
	ALBEDO = mix(coating * (1.0 - 0.36 * joint), vec3(0.38, 0.48, 0.53), trim);
	METALLIC = 0.08 + 0.50 * trim;
	ROUGHNESS = 0.42 + 0.18 * joint;
}
