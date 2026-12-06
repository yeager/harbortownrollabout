shader_type spatial;

varying vec2 face_point;

void vertex() {
	face_point = VERTEX.xz;
}

void fragment() {
	vec2 p = face_point + vec2(0.018, -0.015);
	float angle = atan(p.y, p.x);
	float radius = length(p);
	float grain = radius * 245.0 + sin(angle * 3.0 + radius * 21.0) * 0.69
		+ sin(angle * 7.0 - radius * 40.0) * 0.33;
	float rings = smoothstep(0.23, 0.88, cos(grain));
	float detail = 1.0 - smoothstep(0.45, 2.2, fwidth(grain));
	vec3 heart = vec3(0.44, 0.24, 0.105);
	vec3 sapwood = vec3(0.67, 0.46, 0.255);
	ALBEDO = mix(heart, sapwood, smoothstep(0.03, 0.19, radius)) * (1.0 - rings * detail * 0.26);
	ROUGHNESS = 0.89;
}
