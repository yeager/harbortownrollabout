shader_type spatial;

// Body paint only, metres after baking the half-turn around Y.
// The auxiliary high beams and the running light assignments are gameplay choices.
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

float lens(vec2 face, vec2 center, vec2 radius) {
	vec2 d = abs(face - center) / radius;
	return 1.0 - smoothstep(.83, 1.0, max(d.x, d.y));
}

float reflector(vec2 face, vec2 center, vec2 radius) {
	vec2 d = (face - center) / radius;
	return 1.0 - smoothstep(.12, 1.0, dot(d, d));
}

void fragment() {
	vec3 orm = texture(surface, UV).rgb;
	ALBEDO = texture(paint, UV).rgb;
	ROUGHNESS = clamp(orm.g, .31, .88);
	METALLIC = min(.7, orm.b);
	NORMAL_MAP = texture(detail, UV).rgb;
	NORMAL_MAP_DEPTH = .26;
	EMISSION = vec3(0.0);

	vec2 face = vec2(abs(panel.x), panel.y);
	bool left_side = panel.x < 0.0;
	bool blink = lamps.z * panel.x > 0.0;
	vec3 amber = vec3(2.8, .57, .013);
	vec3 warm = vec3(1., .902, .744);
	vec2 registration = vec2(-1.0);
	if (panel.z < -1.76 && face.y < .82) {
		if (panel.z > -1.83 && front_beam > 0.) {
			float main_lens = reflector(face, vec2(left_side ? .596 : .603, .721), vec2(.082, .088));
			EMISSION = warm * front_beam * main_lens;
		}
		if (panel.z < -1.92) {
			if (front_beam > 4.) {
				float auxiliary = reflector(face, vec2(left_side ? .391 : .402, .570), vec2(.069, .078));
				EMISSION = warm * front_beam * auxiliary;
			}
			registration = vec2(-panel.x / .500, (.402 - panel.y) / .106) + .5;
		}
		if (panel.z > -1.88 && panel.z < -1.79 && face.y < .5) {
			if (lamps.x > 0. || front_beam > 0.) {
				float clear_lens = lens(face, vec2(left_side ? .598 : .603, .467), vec2(.027, .021));
				EMISSION += warm * clear_lens * (front_beam > 0. ? .52 : .86);
			}
			if (blink) {
				EMISSION += amber * lens(face, vec2(left_side ? .673 : .685, .467), vec2(.036, .021));
			}
		}
	} else if (panel.z > 2.16 && face.y > .78 && face.y < 1.045) {
		// Upper position, turn, reverse, then lower brake. Leave bumper reflectors unlit.
		float upper = lens(face, vec2(left_side ? .663 : .646, 1.006), vec2(.052, .027));
		float stop = lens(face, vec2(left_side ? .663 : .653, .827), vec2(.060, .029));
		float reverse = lens(face, vec2(left_side ? .663 : .647, .886), vec2(.051, .016));
		float running = lamps.x > 1. ? mix(.18, .75, min(1., front_beam / 3.)) : lamps.x;
		EMISSION = vec3(1., .022, .006) * (running * upper + (lamps.x > 1. ? lamps.x : 0.) * stop);
		EMISSION += vec3(.98, .96, .91) * lamps.y * reverse;
		if (blink) {
			EMISSION += amber * lens(face, vec2(left_side ? .663 : .650, .944), vec2(.052, .023));
		}
		registration = vec2((panel.x + .007) / .442, (.846 - panel.y) / .094) + .5;
	}
	if (all(greaterThan(registration, vec2(0.))) && all(lessThan(registration, vec2(1.)))) {
		ALBEDO = texture(plate, registration).rgb;
		METALLIC = .05;
		ROUGHNESS = .47;
		NORMAL_MAP_DEPTH = 0.;
	}
}
