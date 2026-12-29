shader_type spatial;

uniform vec4 enamel : source_color;
uniform sampler2D finish_grain : filter_linear_mipmap, repeat_enable;
uniform sampler2D fine_normal : hint_normal, filter_linear_mipmap, repeat_enable;
varying vec2 sheet;

void vertex() {
	// Both hopper cheeks and the compactor share the truck's original local axes.
	sheet = VERTEX.zy;
}

void fragment() {
	// Leave the sign area smooth. The lower return takes most of the road spray.
	float grain = texture(finish_grain, sheet * vec2(0.42, 0.65)).r;
	float lower = 1.0 - smoothstep(1.23, 1.76, sheet.y + (grain - 0.84) * 0.45);
	float wear = lower * clamp((1.0 - grain) * 2.4, 0.0, 1.0);
	ALBEDO = enamel.rgb * (1.0 - 0.26 * wear);
	ROUGHNESS = 0.39 + 0.31 * wear + (grain - 0.84) * 0.18;
	SPECULAR = 0.32;
	NORMAL_MAP = texture(fine_normal, UV * 24.0).rgb;
	NORMAL_MAP_DEPTH = 0.18;
}
