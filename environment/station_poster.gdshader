shader_type spatial;
render_mode vertex_lighting, specular_disabled;

uniform sampler2D artwork : source_color, filter_linear_mipmap, repeat_disable;

void vertex() {
	// Only the side facing the pumps carries ink. The corner is plain paper.
	UV = NORMAL.z < -0.5 ? vec2(0.5) - VERTEX.xy / vec2(1.42, 0.97) : vec2(0.0);
}

void fragment() {
	ALBEDO = texture(artwork, UV).rgb;
	ROUGHNESS = 0.78;
}
