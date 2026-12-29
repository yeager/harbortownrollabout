shader_type spatial;

// One opaque 3.46 x 2.15 m bay. Keep the returns metal on oblique views.
varying vec2 position_m;
varying flat float front;

void vertex() {
	position_m = VERTEX.xy;
	front = step(0.9, -NORMAL.z);
}

void fragment() {
	vec2 p = abs(position_m);
	float edge = min(min(1.585 - p.x, 0.925 - p.y), p.x - 0.0425);
	float aa = max(0.001, 0.5 * fwidth(edge));
	float opening = smoothstep(-aa, aa, edge) * front;
	float glass = smoothstep(0.024 - aa, 0.024 + aa, edge) * front;
	float lip = smoothstep(-0.018 - aa, -0.018 + aa, edge) * front;
	vec3 trim = mix(vec3(0.059, 0.085, 0.102), vec3(0.29, 0.34, 0.37), lip);
	trim = mix(trim, vec3(0.014), opening);
	float sky = smoothstep(-0.85, 0.85, position_m.y);
	vec3 pane = mix(vec3(0.046, 0.097, 0.135), vec3(0.22, 0.37, 0.46), sky);
	pane *= 0.74 + 0.26 * smoothstep(0.024, 0.12, edge);
	ALBEDO = mix(trim, pane, glass);
	ROUGHNESS = mix(0.41, 0.18, glass);
	METALLIC = 0.48 * (1.0 - opening);
}
