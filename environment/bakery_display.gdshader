shader_type spatial;

uniform float night : hint_range(0.0, 1.0) = 0.0;
uniform vec3 crust : source_color = vec3(.76, .50, .24);
uniform vec3 flour : source_color = vec3(.98, .81, .55);

void fragment() {
	// Diagonal scores on long loaves and a cross on the upper row.
	float slash = abs(fract((UV.x - UV.y * .28) * 2.15 + .5) - .5);
	float cross_cut = abs(abs(UV.x) - abs(UV.y - .68));
	float cut = mix(slash, cross_cut, UV2.x);
	float width = max(.035, fwidth(cut));
	float dust = (1.0 - smoothstep(.07, .07 + width, cut)) * smoothstep(.05, .43, UV.y);
	float top = smoothstep(-.85, .72, UV.y);
	vec3 baked = crust * UV2.y * mix(.48, 1.15, top);
	ALBEDO = mix(baked, flour, dust * .82);
	ROUGHNESS = .81;
	EMISSION = ALBEDO * vec3(1.0, .84, .61) * night * (.09 + .48 * top);
}
