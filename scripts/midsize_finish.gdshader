shader_type spatial;

uniform sampler2D paint : source_color, filter_linear_mipmap_anisotropic;
uniform sampler2D surface : hint_default_white, filter_linear_mipmap;
uniform sampler2D detail : hint_normal, filter_linear_mipmap;
uniform sampler2D plate : source_color, filter_linear_mipmap, repeat_disable;
uniform vec4 lamps;
uniform float front_beam;
varying vec3 panel;

void vertex() {
	panel = VERTEX;
}

float lens(vec2 uv, vec2 center, vec2 radius) {
	vec2 d = abs(uv - center) / radius;
	return 1.0 - smoothstep(.83, 1.0, max(d.x, d.y));
}

void fragment() {
	vec3 orm = texture(surface, UV).rgb;
	ALBEDO = texture(paint, UV).rgb;
	ROUGHNESS = clamp(orm.g, .31, .88);
	METALLIC = min(.7, orm.b);
	NORMAL_MAP = texture(detail, UV).rgb;
	NORMAL_MAP_DEPTH = .26;
	vec2 face = vec2(abs(panel.x), panel.y);
	bool blink = lamps.z * panel.x > 0.0;
	if (panel.z < -2.32 && face.y > .83) {
		// Projector, top bar and vertical outboard running light.
		float spot = length((face - vec2(.616, 1.069)) / vec2(.069, .051));
		float power = 1.0 - smoothstep(.18, 1.0, spot);
		float strip = lens(face, vec2(.695, 1.119), vec2(.109, .011));
		float edge = lens(face, vec2(.814, 1.016), vec2(.013, .093));
		EMISSION = vec3(1., .966, .905) * front_beam * power;
		EMISSION += max(strip, edge) * (blink ? vec3(2.6,.59,.01) : vec3(.32,.33,.36)*front_beam);
	}
	// The centre stop lamp fits between the two pale cargo lights.
	if (panel.z > .857 && panel.z < .895 && lamps.x > 1.) {
		float stop = lens(face, vec2(0., 1.774), vec2(.064, .018));
		EMISSION += vec3(1., .026, .006) * stop * lamps.x;
	}
	if (panel.z > 2.34) {
		float upper = lens(face, vec2(.813, 1.203), vec2(.040, .046));
		float lower = lens(face, vec2(.813, 1.022), vec2(.040, .044));
		float reverse = lens(face, vec2(.814, 1.111), vec2(.048, .032));
		EMISSION = vec3(1., .022, .006) * lamps.x * max(lower, blink ? 0.0 : upper);
		EMISSION += vec3(.94, .96, 1.) * lamps.y * reverse;
		if (blink) {
			EMISSION += vec3(2.8, .57, .013) * upper;
		}
		vec2 uv = vec2(panel.x / .33, (.705-panel.y) / .084) + .5;
		if (all(greaterThan(uv,vec2(0.))) && all(lessThan(uv,vec2(1.)))) {
			ALBEDO = texture(plate, uv).rgb;
			METALLIC = .05;
			ROUGHNESS = .47;
			NORMAL_MAP_DEPTH = 0.;
		}
	}
}
