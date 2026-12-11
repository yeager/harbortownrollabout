shader_type spatial;
render_mode unshaded;

uniform sampler2D dial_face : source_color, filter_linear_mipmap;
uniform float speed_fraction = 0.0;
uniform float rev_fraction = 0.1;

float needle(vec2 point, float fraction) {
	float angle = -2.49 - 4.443185 * fraction;
	vec2 direction = vec2(cos(angle), sin(angle));
	float along = dot(point, direction);
	float across = abs(dot(point, vec2(-direction.y, direction.x)));
	return (1.0 - smoothstep(0.008, 0.016, across)) *
			smoothstep(-0.027, -0.015, along) *
			(1.0 - smoothstep(0.23, 0.25, along));
}

void fragment() {
	vec2 dial = vec2(UV.x * 2.4, 0.49 - UV.y);
	float speed = needle(dial - vec2(0.6, 0.0), speed_fraction);
	float revs = needle(dial - vec2(1.8, 0.0), rev_fraction);
	vec3 face = texture(dial_face, UV).rgb;
	ALBEDO = mix(face, vec3(0.26, 0.65, 1.0), max(speed, revs));
}
