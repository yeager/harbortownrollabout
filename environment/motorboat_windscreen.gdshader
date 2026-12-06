shader_type spatial;
render_mode blend_mix, cull_back, shadows_disabled;

varying float pane_face;

void vertex() {
	pane_face = abs(NORMAL.z);
}

void fragment() {
	float incidence = clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0);
	float fresnel = pow(1.0 - incidence, 3.0);
	float rim = 1.0 - smoothstep(0.35, 0.93, pane_face);
	ALBEDO = mix(vec3(0.38, 0.59, 0.62), vec3(0.16, 0.34, 0.35), rim);
	ROUGHNESS = mix(0.16, 0.28, rim);
	SPECULAR = 0.50;
	ALPHA = mix(0.14 + 0.49 * fresnel, 0.73, rim);
}
