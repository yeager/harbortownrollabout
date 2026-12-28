shader_type spatial;
render_mode unshaded, depth_draw_never;

// One plane spans both tyres. Fold at the midpoint between the two axles.
void fragment() {
	vec2 offset = abs((UV - 0.5) * vec2(0.48, 2.26));
	offset.y -= 0.78;
	vec2 p = offset / vec2(0.24, 0.337);
	float falloff = max(0.0, 1.0 - dot(p, p));
	ALBEDO = vec3(0.012, 0.012, 0.014);
	ALPHA = 0.62 * falloff * falloff;
}
