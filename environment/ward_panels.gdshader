shader_type spatial;

// Opaque enamel behind glass on the entrance wing, matte surrounds elsewhere.
varying vec4 finish;

void vertex() {
	finish = INSTANCE_CUSTOM;
	if (!OUTPUT_IS_SRGB) {
		finish.rgb = mix(pow((finish.rgb + 0.055) / 1.055, vec3(2.4)),
			finish.rgb / 12.92, lessThanEqual(finish.rgb, vec3(0.04045)));
	}
	if (finish.a < 0.5) {
		finish.rgb *= 1.0 + (0.5 - UV.y) * 0.22;
	}
}

void fragment() {
	ALBEDO = finish.rgb;
	ROUGHNESS = finish.a;
}
