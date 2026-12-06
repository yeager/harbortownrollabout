shader_type spatial;

varying vec3 hair_position;

void vertex() {
	hair_position = VERTEX;
}

void fragment() {
	float angle = atan(hair_position.x, hair_position.z);
	float height = hair_position.y;
	float flow = angle + 0.045 * sin(angle * 4.0 + height * 21.0)
		+ 0.025 * sin(angle * 7.0 - height * 30.0);
	float phase = flow * 74.0;
	float strands = sin(phase) * (1.0 - smoothstep(0.7, 2.6, fwidth(phase)));
	float locks = sin(flow * 15.0) * 0.5 + sin(flow * 23.0) * 0.5;
	float separation = 1.0 - smoothstep(0.09, 0.135, height);
	float warmth = 1.0 - smoothstep(-0.14, 0.09, height);
	vec3 base = mix(vec3(0.225, 0.157, 0.128), vec3(0.292, 0.198, 0.151), warmth);
	ALBEDO = base * (1.0 + separation * (0.17 * locks + 0.10 * strands));
	ROUGHNESS = 0.79 - 0.06 * locks * separation;
}
