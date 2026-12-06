shader_type spatial;

uniform vec4 topsides : source_color = vec4(0.14, 0.26, 0.34, 1.0);
uniform vec4 bootstripe : source_color = vec4(0.09, 0.13, 0.15, 1.0);
uniform vec4 lower_coat : source_color = vec4(0.25, 0.13, 0.12, 1.0);

uniform vec4 sheer_trim : source_color = vec4(0.90, 0.86, 0.70, 0.0);
uniform float runoff_amount = 1.0;

varying vec3 hull_position;

void vertex() {
	hull_position = VERTEX;
}

void fragment() {
	float y = hull_position.y;
	float paint_variation = sin(hull_position.z * 2.3 + y * 14.0)
		* sin(hull_position.z * 0.81 - y * 17.0);
	float runoff = smoothstep(0.64, 0.96, sin(hull_position.z * 14.72)
		* cos(hull_position.z * 8.19 + hull_position.x * 2.4));
	runoff *= runoff_amount * smoothstep(0.24, 0.63, y) * (1.0 - smoothstep(0.76, 0.89, y));
	float stripe = smoothstep(0.001, 0.013, y) * (1.0 - smoothstep(0.164, 0.178, y));
	float upper = smoothstep(0.02, 0.15, y);
	vec3 paint = topsides.rgb * (1.0 + paint_variation * 0.047 - runoff * 0.11);
	vec3 hull = mix(mix(lower_coat.rgb, paint, upper), bootstripe.rgb, stripe);
	float sheer_stripe = smoothstep(0.692, 0.702, y) * (1.0 - smoothstep(0.752, 0.762, y));
	ALBEDO = mix(hull, sheer_trim.rgb, sheer_stripe * sheer_trim.a);
	ROUGHNESS = clamp(mix(0.76, 0.44, upper) + paint_variation * 0.05 + runoff * 0.14, 0.0, 1.0);
}
