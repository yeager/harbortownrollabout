shader_type spatial;
render_mode cull_back, depth_draw_never;

// Each wall is a closed pane. Shade only the first interface from either side.
void fragment() {
	float grazing = 1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	float edge = grazing * grazing * grazing;
	ALBEDO = COLOR.rgb;
	ROUGHNESS = 0.14;
	METALLIC = 0.06;
	SPECULAR = 0.5;
	ALPHA = mix(0.39, 0.77, edge);
}
