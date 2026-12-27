shader_type spatial;

uniform float night : hint_range(0.0, 1.0);
varying vec2 pane;
varying float room;

void vertex() {
	pane = vec2(VERTEX.x + VERTEX.z, VERTEX.y);
	vec3 center = MODEL_MATRIX[3].xyz;
	room = fract(dot(center, vec3(0.1771, 0.321, 0.2723)));
}

void fragment() {
	float lit = smoothstep(0.20, 0.82, night) * step(0.61, room);
	float shade = smoothstep(0.58 - room * 0.52, 0.60 - room * 0.52, pane.y);
	float edge = smoothstep(0.72, 0.89, abs(pane.x));
	float reveal = 1.0 - 0.35 * edge - 0.24 * smoothstep(0.41, 0.59, abs(pane.y));
	vec3 sky = mix(vec3(0.065, 0.145, 0.18), vec3(0.20, 0.36, 0.42), pane.y + 0.52);
	ALBEDO = mix(sky, vec3(0.35, 0.40, 0.38), shade * 0.6) * reveal * (1.0 - 0.55 * night);
	ROUGHNESS = 0.18 + 0.16 * shade;
	EMISSION = vec3(1.0, 0.68, 0.32) * lit * reveal * (0.50 + room * 0.37 - shade * 0.36);
}
