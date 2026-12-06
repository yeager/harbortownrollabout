shader_type spatial;

varying vec3 blade_position;

void vertex() {
	blade_position = VERTEX;
}

void fragment() {
	// All four main blades share the same local chord and span.
	float chord = blade_position.x;
	float span = blade_position.z;
	float edge_width = max(fwidth(chord), 0.0004);
	float leading_edge = 1.0 - smoothstep(-0.070 - edge_width, -0.070 + edge_width, chord);
	float end_width = max(fwidth(span), 0.0006);
	float root_fade = 1.0 - smoothstep(1.76 - end_width, 1.76 + end_width, span);
	float strip = leading_edge * root_fade;
	ALBEDO = mix(vec3(0.037, 0.043, 0.049), vec3(0.27, 0.29, 0.30), strip);
	ROUGHNESS = mix(0.51, 0.32, strip);
	METALLIC = mix(0.05, 0.80, strip);
}
