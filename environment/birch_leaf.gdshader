shader_type spatial;
render_mode cull_disabled;

void fragment() {
	// Coordinates follow the blade before pile rotation. The short stalk has U < -0.32.
	vec2 pixel = max(fwidth(UV), vec2(.0001));
	float blade = smoothstep(-.32, -.29, UV.x);
	float across = abs(UV.y);
	float taper = 1.0 - smoothstep(.16, .50, UV.x);
	float rib = 1.0 - smoothstep(.003, .010 + pixel.y, across);
	// Offset the lateral veins on opposite sides of the midrib.
	float age = 1.0 - COLOR.a;
	float phase = UV.x - across * (.48 + .22 * age + .52 * UV.x) - .48 * across * across;
	float gap = abs(fract(phase * (7.5 + 2.0 * age) + .5 + age + UV.y * .64) - .5);
	float veins = (1.0 - smoothstep(.006, .045 + pixel.x * 5.0, gap))
		* (1.0 - smoothstep(.12, .37, across));
	float detail = 1.0 - smoothstep(.012, .055, max(pixel.x, pixel.y));
	float tissue = max(rib * (.55 + .45 * taper), veins * .64) * blade * detail;
	// Small patches of dry tissue between ribs break up the solid colour.
	vec2 cell = UV * vec2(19.0, 17.0) + age * 11.0;
	vec2 id = floor(cell);
	float fleck = fract((id.x + 3.17) * (id.y + 2.71) * .137 + age);
	vec2 patch_pos = fract(cell) - .3 - .4 * fract(id.yx * .713 + fleck * vec2(3.1, 7.9));
	float spot = (1.0 - smoothstep(.002, .047, dot(patch_pos, patch_pos)))
		* smoothstep(.76, 1.0, fleck) * detail * blade;
	vec3 tint = COLOR.rgb * (1.0 - spot * vec3(.23, .42, .38));
	if (!OUTPUT_IS_SRGB) {
		tint = pow((tint + .055) / 1.055, vec3(2.4));
	}
	ALBEDO = mix(tint, vec3(1.0, .76, .28), tissue * .66);
	ROUGHNESS = .82 + .09 * spot - .16 * tissue;
	BACKLIGHT = ALBEDO * (.07 * blade - .05 * tissue);
}
