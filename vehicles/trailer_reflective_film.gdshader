shader_type spatial;
render_mode cull_disabled;

uniform vec4 film_colour : source_color = vec4(0.90, 0.92, 0.90, 1.0);

void fragment() {
	ALBEDO = film_colour.rgb;
	ROUGHNESS = 0.42;
}

void light() {
	float incidence = max(dot(NORMAL, LIGHT), 0.0);
	vec3 incoming = incidence * ATTENUATION * LIGHT_COLOR;
	DIFFUSE_LIGHT += incoming / PI;
	if (!LIGHT_IS_DIRECTIONAL) {
		float source_alignment = smoothstep(0.975, 0.999, dot(LIGHT, VIEW));
		SPECULAR_LIGHT += incoming * film_colour.rgb * source_alignment * 1.8;
	}
}
