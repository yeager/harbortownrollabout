shader_type spatial;

void fragment() {
	// The contact strip is burnished. The recessed web retains oxide.
	float tread = COLOR.r;
	float hub = smoothstep(0.74, 0.94, COLOR.g);
	ALBEDO = mix(mix(vec3(0.25, 0.225, 0.20), vec3(0.52, 0.29, 0.035), hub),
		vec3(0.54, 0.57, 0.58), tread);
	METALLIC = mix(0.38, 0.77, tread) - 0.37 * hub;
	ROUGHNESS = mix(0.72, 0.25, tread) - 0.26 * hub;
}
