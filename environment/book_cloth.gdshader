shader_type spatial;

uniform sampler2D weave : repeat_enable, filter_linear_mipmap;

varying float spine_top;

// UV contains face coordinates. UV2 carries the physical face size for cloth.
// Zero width denotes the printed artwork and negative width denotes page stock.
void vertex() {
	// Only the deep, spine-out volumes have exposed pages between two boards.
	spine_top = step(.9, NORMAL.y) * step(.10, UV2.y);
	if (!OUTPUT_IS_SRGB) {
		COLOR.rgb = pow((COLOR.rgb + .055) / 1.055, vec3(2.4));
	}
}

void fragment() {
	float thread = texture(weave, UV * UV2 * vec2(5., 10.)).r;
	float cloth = step(.001, UV2.x);
	float paper = step(.001, -UV2.x);
	vec2 inset = min(UV, 1.0 - UV) * UV2;
	float leaves = spine_top * smoothstep(.004, .010, min(inset.x, inset.y));
	float shoulder = smoothstep(.31, .5, abs(UV.x - .5));
	float foot = 1.0 - smoothstep(.0, .13, UV.y);
	float binding = .49 + .65 * thread - .21 * shoulder - .16 * foot;
	ALBEDO = COLOR.rgb * mix(1., binding, cloth);
	vec3 stock = OUTPUT_IS_SRGB ? vec3(.929, .886, .773) : vec3(.847, .761, .558);
	ALBEDO = mix(ALBEDO, stock, leaves);
	ROUGHNESS = mix(.47 + cloth * (.43 - .19 * thread) + .38 * paper, .85, leaves);
}
