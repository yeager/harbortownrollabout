shader_type spatial;

uniform sampler2D grain : filter_linear_mipmap, repeat_enable;
varying vec2 board_uv;
varying vec2 cut;
varying flat float end_face;

void vertex() {
	// All boards run along X. Each plank has its own distance from the pith.
	bool back = VERTEX.y > 0.5;
	float across = VERTEX.y + VERTEX.z;
	board_uv = vec2(VERTEX.x * 0.46 + (back ? 0.38 : 0.0), across * 1.65);
	end_face = step(0.9, abs(NORMAL.x));
	if (back) {
		float height = VERTEX.y - (VERTEX.y > 0.68 ? 0.688 : 0.52);
		cut = vec2(height - 0.045, VERTEX.z + height * 0.142 + 0.35);
	} else {
		float plank = round((VERTEX.z - 0.064) / 0.158);
		cut = vec2(VERTEX.z - 0.064 - 0.158 * plank, VERTEX.y - 0.29 + 0.034 * plank);
	}
}

void fragment() {
	float fiber = texture(grain, board_uv).r - 0.826;
	if (end_face > 0.5) {
		// About four millimetres per ring. Fade the pore rows and the finer
		// radial rays separately as each pattern approaches the pixel grid.
		float radius = length(cut);
		float phase = radius * 245.0 + 0.22 * sin(radius * 194.0) + fiber * 0.65;
		float ray = cut.x / radius * 47.0;
		float pores = smoothstep(0.10, 0.39, abs(fract(phase) - 0.5)) - 0.51;
		float rays = smoothstep(0.36, 0.50, abs(fract(ray) - 0.5)) - 0.14;
		fiber = fiber * 0.4 + 0.15 * pores * (1.0 - smoothstep(0.20, 0.56, fwidth(phase)))
				+ 0.07 * rays * (1.0 - smoothstep(0.09, 0.33, fwidth(ray)));
	}
	ALBEDO = COLOR.rgb * (0.96 + 1.18 * fiber);
	ROUGHNESS = 0.63 - 0.42 * fiber + 0.09 * end_face;
}
