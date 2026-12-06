shader_type spatial;

varying vec3 rim_position;
varying float side_face;

void vertex() {
	rim_position = VERTEX;
	side_face = abs(NORMAL.y);
}

void fragment() {
	float radius = length(rim_position.xz);
	float track = smoothstep(0.65, 0.96, side_face)
		* smoothstep(0.382, 0.390, radius)
		* (1.0 - smoothstep(0.414, 0.418, radius));
	float phase = radius * 3800.0;
	float tooling = sin(phase) * (1.0 - smoothstep(0.7, 2.4, fwidth(phase)));
	ALBEDO = mix(vec3(0.16, 0.18, 0.19), vec3(0.52, 0.55, 0.57) * (1.0 + 0.08 * tooling), track);
	METALLIC = mix(0.42, 0.72, track);
	ROUGHNESS = mix(0.54, 0.34 + 0.035 * tooling, track);
}
