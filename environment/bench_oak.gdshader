shader_type spatial;

uniform sampler2D grain : filter_linear_mipmap, repeat_enable;
varying vec2 board_uv;
varying float side_grain;

void vertex() {
	// Five boards span local X. Offset the two back boards from the seat.
	float across = VERTEX.y + VERTEX.z;
	float offset = VERTEX.y > 0.5 ? 0.38 : 0.0;
	board_uv = vec2(VERTEX.x * 0.46 + offset, across * 1.65);
	side_grain = 1.0 - abs(NORMAL.x);
}

void fragment() {
	// Retain the authored plank tones and darker sawn ends.
	float fiber = (texture(grain, board_uv).r - 0.826) * side_grain;
	ALBEDO = COLOR.rgb * (0.96 + 1.18 * fiber);
	ROUGHNESS = 0.63 - 0.42 * fiber;
}
