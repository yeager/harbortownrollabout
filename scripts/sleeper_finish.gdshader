shader_type spatial;

uniform sampler2D paint : source_color, filter_linear_mipmap_anisotropic;
uniform sampler2D surface : hint_default_white, filter_linear_mipmap;
uniform sampler2D detail : hint_normal, filter_linear_mipmap;
uniform float front_beam;
uniform vec4 lamps;
varying vec3 cab;

void vertex() {
	cab = VERTEX;
}

void fragment() {
	vec3 base = texture(paint, UV).rgb;
	vec3 orm = texture(surface, UV).rgb;
	ALBEDO = base * .88;
	NORMAL_MAP = texture(detail, UV).rgb;
	NORMAL_MAP_DEPTH = .18;
	ROUGHNESS = clamp(orm.g, .35, .78);
	METALLIC = min(.32, orm.b);
	SPECULAR = .32;

	// The lamp centres follow the swept wings, with a separate amber tip.
	float x = abs(cab.x - .012);
	if (cab.z < -3.08) {
		float offset = x - .931;
		vec2 uv = vec2(offset, cab.y - 1.14 - .75 * offset) / vec2(.096, .075);
		float beam = max(0.0, 1.0 - dot(uv, uv));
		if (cab.z < -3.23) {
			EMISSION = vec3(1., .94, .81) * front_beam * beam * (.32 + .55 * beam);
		}
		vec2 signal_uv = (vec2(x, cab.y) - vec2(1.077, 1.189)) / vec2(.025, .04);
		if (lamps.z * cab.x > 0.0 && cab.z > -3.25 && dot(signal_uv, signal_uv) < 1.) {
			EMISSION = vec3(2.6, .54, .008);
		}
	}
	// The two outer clearance lights sit below the middle three.
	if (cab.z < -1.54 && cab.z > -1.8 && front_beam > 0.) {
		float cell = min(min(x, abs(x - .19)), abs(x - .76));
		float height = x > .45 ? 3.097 : 3.109;
		float glow = 1. - smoothstep(.015, .034, length(vec2(cell, cab.y - height)));
		EMISSION += vec3(1.6, .42, .015) * glow;
	}
}
