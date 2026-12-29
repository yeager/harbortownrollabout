shader_type spatial;
render_mode cull_disabled;

void fragment() {
	// Coordinates follow the blade before pile rotation. The short stalk has U < -0.32.
	vec2 pixel = max(fwidth(UV), vec2(.0001));
	float blade = smoothstep(-.32, -.29, UV.x);
	float across = abs(UV.y);
	float taper = 1.0 - smoothstep(.16, .50, UV.x);
	float rib = 1.0 - smoothstep(.003, .010 + pixel.y, across);
	float phase = UV.x - across * (.55 + .52 * UV.x) - .48 * across * across;
	float gap = abs(fract(phase * 9.0 + .5) - .5);
	float veins = (1.0 - smoothstep(.006, .045 + pixel.x * 5.0, gap))
		* (1.0 - smoothstep(.12, .37, across));
	float detail = 1.0 - smoothstep(.012, .055, max(pixel.x, pixel.y));
	float tissue = max(rib * (.55 + .45 * taper), veins * .64) * blade * detail;
	vec3 tint = COLOR.rgb;
	if (!OUTPUT_IS_SRGB) {
		tint = pow((tint + .055) / 1.055, vec3(2.4));
	}
	ALBEDO = mix(tint, vec3(1.0, .76, .28), tissue * .66);
	ROUGHNESS = .86 - .17 * tissue;
}
