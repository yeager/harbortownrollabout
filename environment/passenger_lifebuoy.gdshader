shader_type spatial;

varying vec2 ring_position;

void vertex() {
	ring_position = VERTEX.xz;
}

void fragment() {
	float angle = atan(ring_position.y, ring_position.x);
	float distance_to_band = abs(cos(angle * 2.0));
	float edge = max(fwidth(distance_to_band), .01);
	float tape = 1.0 - smoothstep(.19 - edge, .19 + edge, distance_to_band);
	ALBEDO = mix(vec3(.86, .20, .068), vec3(.82, .84, .82), tape);
	ROUGHNESS = mix(.56, .38, tape);
}
