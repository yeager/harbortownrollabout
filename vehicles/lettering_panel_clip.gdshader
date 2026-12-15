shader_type spatial;

uniform vec4 ink_color : source_color = vec4(0.52, 0.018, 0.026, 1.0);
uniform vec2 panel_0 = vec2(1.0, -1.0);
uniform vec2 panel_1 = vec2(1.0, -1.0);
uniform vec2 panel_2 = vec2(1.0, -1.0);
uniform vec2 panel_3 = vec2(1.0, -1.0);
uniform float glyph_center = 0.0;
uniform float glyph_scale = 1.0;
varying float glyph_x;

void vertex() {
	glyph_x = VERTEX.x;
}

bool within_panel(float x, vec2 panel) {
	return x >= panel.x && x <= panel.y;
}

void fragment() {
	float x = (glyph_x - glyph_center) * glyph_scale;
	if (!(within_panel(x, panel_0) || within_panel(x, panel_1)
		|| within_panel(x, panel_2) || within_panel(x, panel_3))) {
		discard;
	}
	ALBEDO = ink_color.rgb;
	ROUGHNESS = 0.45;
}
