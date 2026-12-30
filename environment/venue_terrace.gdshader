shader_type spatial;
render_mode cull_back;

uniform sampler2D mineral : source_color, repeat_enable, filter_linear_mipmap;
varying flat float hardware;
varying float height;

void vertex() {
	// The shared surface also carries the bike spokes above the deck
	// and the louvres beyond the rear wall, under the projecting cap.
	hardware = float(VERTEX.y > 3.11 || (VERTEX.z < -2.365 && VERTEX.y < 2.95));
	height = VERTEX.y;
	vec3 up = abs(NORMAL.y) > 0.9 ? vec3(0., 0., 1.) : vec3(0., 1., 0.);
	UV = vec2(dot(VERTEX, cross(up, NORMAL)), dot(VERTEX, up)) * 0.64;
}

void fragment() {
	float grit = texture(mineral, UV).r;
	float foot = 1.0 - smoothstep(0.18, 0.43, height);
	float shade = (0.78 + 0.38 * grit) * (1.0 - 0.25 * foot);
	ALBEDO = mix(vec3(0.43, 0.42, 0.40) * shade, vec3(0.47), hardware);
	ROUGHNESS = mix(0.90 - 0.12 * grit, 0.38, hardware);
	METALLIC = hardware * 0.78;
}
