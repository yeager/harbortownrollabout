shader_type spatial;

uniform sampler2D grain : filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 timber : source_color = vec3(0.69, 0.46, 0.275);
varying vec2 grain_uv;
varying float shade;
varying float hardware;

void vertex() {
	// The backrest uses three uncoloured box instances. Seat bolts and
	// spacers have cool vertex colours, unlike the two warm seat boards.
	bool back = COLOR.r > 0.99;
	hardware = COLOR.b > COLOR.r ? 1.0 : 0.0;
	shade = back ? 0.91 + 0.06 * float(INSTANCE_ID) : (VERTEX.x < 0.0 ? 1.0 : 0.90);
	float across = back ? VERTEX.y + 0.16 * float(INSTANCE_ID) : VERTEX.x + VERTEX.y;
	grain_uv = vec2(VERTEX.z * 0.38 + 0.5, across * 1.45 + 0.48);
}

void fragment() {
	float fiber = texture(grain, grain_uv).r;
	ALBEDO = mix(timber * shade * (0.32 + 0.87 * fiber), COLOR.rgb, hardware);
	ROUGHNESS = mix(0.77 - 0.2 * fiber, 0.41, hardware);
	METALLIC = hardware * 0.58;
}
