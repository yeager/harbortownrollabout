shader_type spatial;

void fragment() {
	ALBEDO = vec3(0.35, 0.39, 0.43);
	ROUGHNESS = 0.55;
}

void light() {
	float incidence = max(dot(NORMAL, LIGHT), 0.0);
	float return_to_source = smoothstep(0.975, 0.999, dot(LIGHT, VIEW));
	DIFFUSE_LIGHT += incidence * ATTENUATION * LIGHT_COLOR / PI;
	// Local lights give a narrow return toward an observer near the source.
	if (!LIGHT_IS_DIRECTIONAL) {
		SPECULAR_LIGHT += incidence * return_to_source * ATTENUATION * LIGHT_COLOR * 1.4;
	}
}
