shader_type spatial;

uniform sampler2D print_map : source_color, filter_linear_mipmap, repeat_disable;

void vertex() {
	// Instance alpha is a print index. The opaque fixtures use the white column.
	float column = round((1.0 - COLOR.a) * 4.0);
	// Flatten the seal and shoulders for the fixtures in this same batch.
	bool lid = abs(NORMAL.y) > 0.5 || (VERTEX.y > 0.3 && abs(NORMAL.x) < 0.5);
	if (column == 0.0 && VERTEX.y > 0.0) {
		VERTEX.y = 0.5;
		if (lid) { NORMAL = vec3(0.0, 1.0, 0.0); }
	}
	float panel_y = clamp((VERTEX.y + 0.5) / 0.77, 0.0, 1.0);
	vec2 face = lid ? VERTEX.xz : vec2(abs(NORMAL.x) > 0.5 ? VERTEX.z : VERTEX.x, 0.5 - panel_y);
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
