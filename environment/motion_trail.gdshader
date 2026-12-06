shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;

void fragment() {
	float across = abs(UV.y * 2.0 - 1.0);
	float soft_edge = 1.0 - smoothstep(0.12, 1.0, across);
	float ripple = sin(UV.x * 64.0 + across * 12.0);
	ALBEDO = COLOR.rgb;
	ALPHA = COLOR.a * soft_edge * mix(0.72, 1.0, ripple * 0.5 + 0.5);
}
