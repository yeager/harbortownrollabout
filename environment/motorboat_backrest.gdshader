shader_type spatial;

uniform sampler2D upholstery : source_color, filter_linear_mipmap, repeat_disable;
varying float rear;

void vertex() {
	// Map local metres to the 1.42 m bench shell. The cushion faces positive Z.
	UV = VERTEX.xy / vec2(1.42, 0.43) + 0.5;
	rear = 1.0 - smoothstep(-0.063, -0.040, VERTEX.z);
}

void fragment() {
	vec3 paint = texture(upholstery, UV).rgb;
	ALBEDO = mix(vec3(0.55, 0.58, 0.56), paint, rear);
	ROUGHNESS = 0.42 + 0.21 * rear * (1.0 - paint.r);
}
