shader_type spatial;

uniform float night : hint_range(0.0, 1.0);
uniform bool sealed_pane = false;
varying vec2 pane;
varying vec2 blind_offset;
varying float sky_shift;
varying float room;

void vertex() {
	pane = vec2(VERTEX.x + VERTEX.z, VERTEX.y);
	vec3 center = MODEL_MATRIX[3].xyz;
	blind_offset = vec2(0.0);
	sky_shift = 0.0;
	if (sealed_pane) {
		bool side = abs(VERTEX.x) < .1;
		pane.x = side ? VERTEX.z : VERTEX.x;
		vec3 eye = normalize(transpose(mat3(MODEL_MATRIX)) * (CAMERA_POSITION_WORLD - center) - VERTEX);
		float facing = max(.25, abs(side ? eye.x : eye.z));
		blind_offset = vec2(side ? eye.z : eye.x, eye.y) * (.085 / facing);
		sky_shift = .35 * (1.0 - facing) - .55 * eye.y;
	}
	room = fract(dot(center, vec3(0.1771, 0.321, 0.2723)));
}

void fragment() {
	float lit = smoothstep(0.20, 0.82, night) * step(0.61, room);
	vec2 interior = pane - blind_offset;
	float shade = smoothstep(0.58 - room * 0.52, 0.60 - room * 0.52, interior.y);
	float edge = smoothstep(0.72, 0.89, abs(interior.x));
	float reveal = 1.0 - 0.35 * edge - 0.24 * smoothstep(0.41, 0.59, abs(interior.y));
	vec3 sky = mix(vec3(0.065, 0.145, 0.18), vec3(0.20, 0.36, 0.42), sealed_pane ? clamp(pane.y + 0.52 + sky_shift, 0.0, 1.0) : pane.y + 0.52);
	ALBEDO = mix(sky, vec3(0.35, 0.40, 0.38), shade * 0.6) * reveal * (1.0 - 0.55 * night);
	ROUGHNESS = 0.18 + 0.16 * shade;
	EMISSION = vec3(1.0, 0.68, 0.32) * lit * reveal * (0.50 + room * 0.37 - shade * 0.36);
	if (sealed_pane) {
		float border = min(.885 - abs(pane.x), .59 - abs(pane.y));
		float glass = smoothstep(.016, .024, border);
		ALBEDO = mix(vec3(.021, .034, .038), ALBEDO, glass);
		ROUGHNESS = mix(.76, ROUGHNESS, glass);
		EMISSION *= glass;
	}
}
