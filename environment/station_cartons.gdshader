shader_type spatial;

uniform sampler2D print_map : source_color, filter_linear_mipmap, repeat_disable;

void vertex() {
	// Instance alpha is a print index. The opaque fixtures use the white column.
	float column = round((1.0 - COLOR.a) * 4.0);
	bool lid = abs(NORMAL.y) > 0.5;
	vec2 face = lid ? VERTEX.xz : vec2(abs(NORMAL.x) > 0.5 ? VERTEX.z : VERTEX.x, -VERTEX.y);
	UV = column == 0.0 ? vec2(0.125, 0.25)
		: (vec2(column, lid ? 1.0 : 0.0) + 0.5 + face * 0.875) * vec2(0.25, 0.5);
	if (!OUTPUT_IS_SRGB) {
		COLOR.rgb = mix(pow((COLOR.rgb + 0.055) / 1.055, vec3(2.4)),
			COLOR.rgb / 12.92, lessThanEqual(COLOR.rgb, vec3(0.04045)));
	}
}

void fragment() {
	vec4 panel = texture(print_map, UV);
	ALBEDO = panel.rgb * COLOR.rgb;
	ROUGHNESS = panel.a;
}
