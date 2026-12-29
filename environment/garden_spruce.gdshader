shader_type spatial;
render_mode cull_disabled;

uniform float snow_cover : hint_range(0.0, 1.0);
uniform vec3 powder : source_color = vec3(.87, .92, .96);
varying float slope;

void vertex() {
	slope = (MODEL_NORMAL_MATRIX * NORMAL).y;
}

void fragment() {
	// UVs are metres along and across each branch. The trunk has negative U.
	float leaf = step(0.0, UV.x);
	// Short staggered streaks following each half of the bough, filtered at distance.
	vec2 twig = vec2(UV.x, abs(UV.y));
	vec2 cells = vec2(dot(twig, vec2(68.0, -49.0)), dot(twig, vec2(9.0, 14.0)));
	vec2 pixel = fwidth(cells);
	cells.x += .4 * sin(cells.y * 3.0);
	cells.y += fract(floor(cells.x) * .618);
	float random = fract(dot(floor(cells), vec2(.75488, .56984)));
	vec2 offset = fract(cells) - .5;
	float stroke = 1.0 - smoothstep(.08, .5, length(offset));
	float detail = 1.0 - smoothstep(.2, .75, max(pixel.x, pixel.y));
	float needles = (2.0 * random - 1.0) * stroke * detail * leaf;
	float snow = 0.0;
	if (snow_cover > 0.0) {
		// Each folded branch is two-sided. Leave its underside and trunk bare.
		float up = FRONT_FACING ? slope : -slope;
		float pocket = .52 + .13 * sin(27.0 * UV.x + 14.0 * UV.y)
			+ .07 * sin(42.0 * UV.y - 17.0 * UV.x);
		float edge = smoothstep(.12, .48, abs(UV.y) / max(.04, UV.x));
		float depth = snow_cover * smoothstep(.15, .95, up) * (.86 - .34 * edge) * leaf;
		snow = smoothstep(pocket - .17, pocket + .17, depth);
	}
	ALBEDO = mix(COLOR.rgb * (1.0 + .32 * needles), powder, snow);
	ROUGHNESS = mix(.86 + .07 * needles, .96, snow);
}
