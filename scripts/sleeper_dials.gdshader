shader_type spatial;
render_mode cull_disabled;

uniform vec2 dial_turn;
uniform sampler2D scales : source_color, filter_linear_mipmap, repeat_disable;
varying vec3 dial_uv;

void vertex() {
	// Only the two 110 mm front discs receive scale ink.
	bool left = VERTEX.x < -.514;
	vec2 hub = vec2(left ? -.618 : -.410, 2.254);
	dial_uv = vec3(0.);
	if (abs(VERTEX.z + 1.1375) < .0001 && distance(VERTEX.xy, hub) < .056) {
		dial_uv.xy = vec2(left ? .25 : .75, .5) + (VERTEX.xy - hub) * vec2(.5, -1.) / .11;
		dial_uv.z = 1.;
	}
	// The pointers share the lining surface. Leave the caps and dial marks fixed.
	if (VERTEX.z >= -1.136 && VERTEX.z <= -1.130 && COLOR.r > .9 && COLOR.b < .5) {
		if (distance(VERTEX.xy, hub) < .043) {
			float angle = left ? dial_turn.x : dial_turn.y;
			float c = cos(angle);
			float s = sin(angle);
			mat2 turn = mat2(vec2(c, -s), vec2(s, c));
			VERTEX.xy = hub + turn * (VERTEX.xy - hub);
			NORMAL.xy = turn * NORMAL.xy;
		}
	}
	if (!OUTPUT_IS_SRGB) {
		COLOR.rgb = mix(pow((COLOR.rgb + .055) / 1.055, vec3(2.4)),
				COLOR.rgb / 12.92, lessThan(COLOR.rgb, vec3(.04045)));
	}
}

void fragment() {
	ALBEDO = COLOR.rgb;
	if (dial_uv.z > .9999) {
		vec4 ink = texture(scales, dial_uv.xy);
		ALBEDO = mix(ALBEDO, ink.rgb, ink.a);
		EMISSION = ink.rgb * ink.a * .38;
	}
	ROUGHNESS = .79;
	METALLIC = .03;
}
