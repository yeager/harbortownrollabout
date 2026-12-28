shader_type spatial;

uniform vec3 enamel : source_color;
uniform vec3 bezel : source_color = vec3(0.24, 0.29, 0.33);
uniform vec3 recess : source_color = vec3(0.075, 0.10, 0.13);
uniform vec3 vane : source_color = vec3(0.38, 0.43, 0.47);
varying vec3 panel;

void vertex() {
	panel = VERTEX;
}

float coverage(float distance_to_edge, float feather) {
	return 1.0 - smoothstep(-feather, feather, distance_to_edge);
}

void fragment() {
	// Both flanks share a metre-scale graphic. Positive Z points to the nose.
	float z = panel.z;
	float y = panel.y;
	float aa = max(0.001, max(fwidth(z), fwidth(y)) * 0.65);
	float side = smoothstep(0.17, 0.26, abs(panel.x));
	float sweep = y - 0.79 + abs(z - 0.38) * 0.38;
	float taper = max(0.0, 1.0 - abs(z - 0.41) * 1.55);
	float stripe = coverage(abs(sweep) - 0.055 * taper, aa) * taper;
	float piping = coverage(abs(sweep + 0.091 * taper) - 0.013 * taper, aa) * taper;

	// Recessed grille impression under the shoulder. Filter the slats at distance.
	float u = z + (y - 0.57) * 0.5;
	vec2 edge = abs(vec2(u - 0.41, y - 0.563)) - vec2(0.132, 0.057);
	float slot = length(max(edge, vec2(0.0))) + min(max(edge.x, edge.y), 0.0);
	float surround = coverage(slot - 0.029, aa) * side;
	float insert = coverage(slot - 0.014, aa) * side;
	float phase = u * 22.0;
	float slat = max(0.0, cos(TAU * phase)) * (1.0 - smoothstep(0.16, 0.51, fwidth(phase)));

	vec3 paint = mix(enamel, vec3(0.67, 0.83, 0.92), stripe * side);
	paint = mix(paint, vec3(0.01, 0.48, 0.75), piping * side);
	ALBEDO = mix(mix(paint, bezel, surround),
		mix(recess, vane, slat), insert);
	ROUGHNESS = mix(0.33, 0.63 - 0.22 * slat, surround);
	METALLIC = 0.06 * (1.0 - surround);
	CLEARCOAT = 0.36 * (1.0 - surround);
	CLEARCOAT_ROUGHNESS = 0.23;
}
