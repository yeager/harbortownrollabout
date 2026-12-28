shader_type spatial;
render_mode cull_back;

uniform sampler2D coverage : filter_linear, repeat_disable;
uniform sampler2D ice_detail : filter_linear_mipmap, repeat_enable;
uniform vec3 rink_origin = vec3(-602.0, -0.0096, -69.0);
varying vec2 rink_point;
uniform bool has_ice = true;
uniform float floodlight = 0.0;

void vertex() {
	rink_point = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz - rink_origin.xz;
}

void fragment() {
	float phase_a = rink_point.x * 91.0 + rink_point.y * 37.0;
	float phase_b = rink_point.y * 79.0 - rink_point.x * 11.0;
	float detail_fade = 1.0 - smoothstep(0.5, 1.5, max(fwidth(phase_a), fwidth(phase_b)));
	float grain = sin(phase_a) * sin(phase_b) * detail_fade;
	vec3 concrete = vec3(0.35, 0.39, 0.40) + grain * 0.009;
	if (has_ice) {
		vec2 uv = (rink_point + vec2(30.0, 15.0)) / vec2(60.0, 30.0);
		float prepared = smoothstep(0.15, 0.85, texture(coverage, uv).r);
		// RG stores the tangent slope and B stores the scuffed ice roughness.
		// Mipmaps filter the fine scratches before they become subpixel.
		vec3 detail = texture(ice_detail, rink_point / 6.0).rgb;
		vec3 ice = (vec3(0.54, 0.67, 0.73) + grain * 0.006)
			* (1.0 - max(0.0, detail.b - 0.19) * 0.55);
		ALBEDO = mix(concrete, ice, prepared);
		ROUGHNESS = mix(0.88, detail.b, prepared);
		vec2 slope = (detail.rg * 2.0 - 1.0) * (0.18 * prepared);
		vec3 view_slope = (VIEW_MATRIX * vec4(slope.x, 0.0, slope.y, 0.0)).xyz;
		NORMAL = normalize(NORMAL + view_slope - NORMAL * dot(NORMAL, view_slope));
		SPECULAR = mix(0.25, 0.65, prepared);
	} else {
		ALBEDO = concrete;
		ROUGHNESS = 0.88;
		SPECULAR = 0.25;
	}
	METALLIC = 0.0;
	// Approximate the four overlapping pools without lighting the entire street.
	vec2 beam = (sqrt(rink_point * rink_point + vec2(4.0)) - vec2(14.0, 7.0)) * vec2(0.055, 0.09);
	float falloff = 1.0 / (1.0 + dot(beam, beam));
	EMISSION = ALBEDO * vec3(0.92, 0.96, 1.0) * (floodlight * (0.13 + 0.32 * falloff));
}
